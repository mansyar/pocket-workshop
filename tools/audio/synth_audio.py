"""Deterministic local audio synthesis for Pocket Workshop / Signal Garden.

Regenerates the original eight-cue SFX kit and the looping garden ambience
without network access. Development-only tooling: requires Python 3.13 with
numpy/scipy and `ffmpeg` on PATH (for OGG Vorbis encoding).

Usage (from the repository root):

    python tools/audio/synth_audio.py
    python tools/audio/synth_audio.py --verify

Outputs (all original, CC BY 4.0, see CREDITS.md):

    assets/audio/sfx/place.wav          (16-bit mono PCM, 48 kHz)
    assets/audio/sfx/rotate.wav
    assets/audio/sfx/invalid.wav
    assets/audio/sfx/valve_toggle.wav
    assets/audio/sfx/pulse_hum.wav      (2.0 s seamless loop)
    assets/audio/sfx/bloom.wav
    assets/audio/sfx/card_complete.wav
    assets/audio/sfx/ui_click.wav
    assets/audio/ambient/garden_ambience.ogg  (24 s seamless loop, Vorbis)

All random sources use fixed seeds and all parameters are fixed, so re-running
the script reproduces byte-identical WAV files. OGG Vorbis is lossy; with
`-fflags +bitexact` and stripped metadata the encode is reproducible on the
same ffmpeg/libvorbis build, and always decodes to the same synthesized loop.
"""

from __future__ import annotations

import argparse
import math
import shutil
import subprocess
import sys
import tempfile
import wave
from collections.abc import Callable, Sequence
from pathlib import Path

import numpy as np
from scipy import signal

SR = 48000
ROOT = Path(__file__).resolve().parents[2]
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
AMBIENT_DIR = ROOT / "assets" / "audio" / "ambient"

# Soft-knee peak ceilings per cue in dBFS (all <= -1.5 dBFS, gentle tactile direction).
PEAK_DBFS: dict[str, float] = {
    "place": -3.0,
    "rotate": -4.0,
    "invalid": -7.0,
    "valve_toggle": -4.0,
    "pulse_hum": -15.0,
    "bloom": -3.0,
    "card_complete": -2.0,
    "ui_click": -7.5,
}

# Active RMS mastering targets per cue in dBFS (docs/ART_SOUND_EVALUATION.md §8.3).
ACTIVE_RMS_DBFS: dict[str, float] = {
    "place": -18.0,
    "rotate": -19.0,
    "invalid": -22.0,
    "valve_toggle": -18.5,
    "pulse_hum": -26.5,
    "bloom": -16.5,
    "card_complete": -14.5,
    "ui_click": -23.5,
}

MOBILE_BAND_CUES: tuple[str, ...] = ("place", "invalid", "valve_toggle", "rotate")
AMBIENT_DURATION_S = 24.0
AMBIENT_PEAK_DBFS = -10.0
AMBIENT_RMS_DBFS = -23.5
PULSE_HUM_DURATION_S = 2.0
MAX_DC_OFFSET = 1e-4
MIN_MOBILE_BAND_RATIO = 0.50
MAX_ZERO_PHASE_START = 0.002
MAX_OGG_SEAM_RATIO = 2.0
MAX_OGG_HF_SPIKE_DB = 3.0
MAX_PEAK_CEILING_DBFS = -1.5

# ITU-R BS.1770 K-weighting biquad coefficients for 48 kHz.
_K_SHELF_B = np.array([1.53512485958697, -2.69169618940638, 1.19839281085285])
_K_SHELF_A = np.array([1.0, -1.69065929318241, 0.73248077421585])
_K_HPF_B = np.array([1.0, -2.0, 1.0])
_K_HPF_A = np.array([1.0, -1.99004745483398, 0.99007225036621])


def _t(duration: float) -> np.ndarray:
    return np.arange(int(round(duration * SR)), dtype=np.float64) / SR


def _fade_edges(samples: np.ndarray, fade_in: float = 0.002, fade_out: float = 0.008) -> np.ndarray:
    out = samples.copy()
    n_in = min(int(fade_in * SR), out.size // 2)
    n_out = min(int(fade_out * SR), out.size // 2)
    if n_in > 0:
        out[:n_in] *= np.linspace(0.0, 1.0, n_in, endpoint=False)
    if n_out > 0:
        out[-n_out:] *= np.linspace(1.0, 0.0, n_out, endpoint=False)
    return out


def _lowpass(samples: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, cutoff, btype="low", fs=SR, output="sos")
    return signal.sosfilt(sos, samples)


def _bandpass(samples: np.ndarray, low: float, high: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, [low, high], btype="bandpass", fs=SR, output="sos")
    return signal.sosfilt(sos, samples)


def _highpass(samples: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, cutoff, btype="high", fs=SR, output="sos")
    return signal.sosfilt(sos, samples)


def _dc_block(samples: np.ndarray, cutoff: float = 30.0, order: int = 2) -> np.ndarray:
    """Zero-phase high-pass DC blocker removing subsonic offset and rumble."""
    sos = signal.butter(order, cutoff, btype="high", fs=SR, output="sos")
    min_len = 3 * (2 * sos.shape[0] + 1)
    if samples.size > min_len:
        filtered = signal.sosfiltfilt(sos, samples)
    else:
        filtered = signal.sosfilt(sos, samples)
    return filtered - float(np.mean(filtered))


def _modal_hit(
    t: np.ndarray,
    modes: Sequence[tuple[float, float, float, float]],
    exciter_noise: np.ndarray | None = None,
    rng: np.random.Generator | None = None,
) -> np.ndarray:
    """Bank of damped resonant modes with optional filtered impact exciter."""
    out = np.zeros_like(t, dtype=np.float64)
    for freq_hz, amp, decay_s, phase in modes:
        attack_s = min(0.0018, max(0.0004, decay_s * 0.12))
        env = (1.0 - np.exp(-t / attack_s)) * np.exp(-t / decay_s)
        out += amp * np.sin(2.0 * np.pi * freq_hz * t + phase) * env
    if exciter_noise is not None:
        out += exciter_noise
    elif rng is not None:
        burst = _bandpass(rng.standard_normal(t.size), 1200.0, 3600.0)
        out += burst * np.exp(-t / 0.006) * 0.12
    return out


def _soft_saturate(samples: np.ndarray, drive: float = 1.25) -> np.ndarray:
    """Gentle normalized tanh saturation for warm rounded peaks."""
    if drive <= 0.0:
        return samples.copy()
    peak = float(np.max(np.abs(samples)))
    if peak <= 0.0:
        return samples.copy()
    scaled = samples / peak
    return (np.tanh(drive * scaled) / math.tanh(drive)) * peak


def _mini_room(
    samples: np.ndarray,
    taps_ms_gain: Sequence[tuple[float, float]],
    cutoff: float = 2800.0,
) -> np.ndarray:
    """Deterministic early-reflection tap network inside the cue buffer."""
    wet = np.zeros_like(samples, dtype=np.float64)
    for delay_ms, gain in taps_ms_gain:
        delay = int(round((delay_ms / 1000.0) * SR))
        if 0 < delay < samples.size:
            wet[delay:] += samples[:-delay] * gain
    if np.any(wet):
        wet = _lowpass(wet, cutoff, order=2)
    return samples + wet


def _active_rms(samples: np.ndarray, gate_db_below_peak: float = 24.0) -> float:
    """Compute RMS across active 10 ms windows (immune to trailing silence)."""
    if samples.size == 0:
        return 0.0
    win = max(1, min(int(round(0.010 * SR)), samples.size))
    hop = max(1, win // 2)
    frame_rms_list: list[float] = []
    frame_sq_means: list[float] = []
    if samples.size <= win:
        return float(np.sqrt(np.mean(samples**2)))
    for start in range(0, samples.size - win + 1, hop):
        seg = samples[start : start + win]
        ms = float(np.mean(seg**2))
        frame_sq_means.append(ms)
        frame_rms_list.append(math.sqrt(ms))
    peak_frame = max(frame_rms_list)
    if peak_frame <= 0.0:
        return 0.0
    threshold = peak_frame * (10.0 ** (-gate_db_below_peak / 20.0))
    active = [ms for ms, r in zip(frame_sq_means, frame_rms_list, strict=True) if r >= threshold]
    if not active:
        return float(np.sqrt(np.mean(samples**2)))
    return math.sqrt(sum(active) / len(active))


def _soft_limit(samples: np.ndarray, ceiling_db: float, knee_db: float = 2.0) -> np.ndarray:
    """Smooth C1 soft-knee limiter keeping sample peaks strictly <= ceiling_db."""
    ceiling_lin = 10.0 ** (min(ceiling_db, MAX_PEAK_CEILING_DBFS) / 20.0)
    thresh_lin = 10.0 ** ((min(ceiling_db, MAX_PEAK_CEILING_DBFS) - knee_db) / 20.0)
    head = ceiling_lin - thresh_lin
    abs_x = np.abs(samples)
    out = samples.copy()
    mask = abs_x > thresh_lin
    if np.any(mask) and head > 0.0:
        excess = abs_x[mask] - thresh_lin
        limited = thresh_lin + head * np.tanh(excess / head)
        out[mask] = np.sign(samples[mask]) * limited
    peak = float(np.max(np.abs(out)))
    if peak > ceiling_lin:
        out *= ceiling_lin / peak
    return out


def _master_cue(
    samples: np.ndarray,
    target_active_rms_db: float,
    peak_ceiling_db: float,
) -> np.ndarray:
    """Gain-stage to target active RMS with a soft-knee ceiling <= -1.5 dBFS."""
    ceiling_db = min(peak_ceiling_db, MAX_PEAK_CEILING_DBFS)
    target_rms = 10.0 ** (target_active_rms_db / 20.0)
    cur_rms = _active_rms(samples)
    if cur_rms <= 0.0:
        raise ValueError("cannot master silent buffer")
    out = samples.copy()
    for _ in range(5):
        rms = _active_rms(out)
        if rms <= 0.0:
            break
        out = out * (target_rms / rms)
        out = _soft_limit(out, ceiling_db)
        err_db = 20.0 * math.log10(max(_active_rms(out), 1e-12) / target_rms)
        if abs(err_db) < 0.05:
            break
    return out


def _glide(t: np.ndarray, f_start: float, f_end: float, decay: float) -> np.ndarray:
    """Sine whose frequency glides exponentially from f_start to f_end."""
    freq = f_end + (f_start - f_end) * np.exp(-t / decay)
    phase = 2.0 * np.pi * np.cumsum(freq) / SR
    return np.sin(phase)


def _normalize(samples: np.ndarray, peak_db: float) -> np.ndarray:
    peak = float(np.max(np.abs(samples)))
    if peak <= 0.0:
        raise ValueError("cannot normalize silent buffer")
    target = 10.0 ** (peak_db / 20.0)
    return samples * (target / peak)


def _write_wav(path: Path, samples: np.ndarray) -> None:
    """Write pre-mastered float64 mono buffer as 16-bit PCM WAV."""
    ceiling_lin = 10.0 ** (MAX_PEAK_CEILING_DBFS / 20.0)
    peak = float(np.max(np.abs(samples)))
    if peak <= 0.0:
        raise ValueError("cannot write silent buffer")
    out = samples * (ceiling_lin / peak) if peak > ceiling_lin else samples
    pcm = np.clip(np.round(out * 32767.0), -32767, 32767).astype("<i2")
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SR)
        handle.writeframes(pcm.tobytes())


def _cyclic_lowpass(samples: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    """Zero-phase low-pass applied cyclically so periodic loops stay seamless."""
    pad = min(int(round(0.25 * SR)), samples.size // 2)
    tiled = np.concatenate([samples[-pad:], samples, samples[:pad]])
    sos = signal.butter(order, cutoff, btype="low", fs=SR, output="sos")
    filtered = signal.sosfiltfilt(sos, tiled)
    return filtered[pad : pad + samples.size]


def _cyclic_noise_band(
    rng: np.random.Generator,
    n: int,
    low: float,
    high: float,
    xfade_s: float = 1.0,
    seam_taper_s: float = 0.025,
) -> np.ndarray:
    """Create a cyclic filtered-noise loop with its crossfade placed at midpoint."""
    xfade = min(int(round(xfade_s * SR)), n // 4)
    raw = rng.standard_normal(n + xfade)
    filtered = _bandpass(raw, low, high, order=2)
    loop = filtered[:n].copy()
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, xfade, endpoint=False))
    loop[:xfade] = filtered[:xfade] * ramp + filtered[n : n + xfade] * (1.0 - ramp)
    # Shift the crossfade seam to t = duration / 2 away from the loop boundary.
    loop = np.roll(loop, n // 2)
    # Gently taper the non-periodic residual at the 0/T boundary for clean Vorbis/loop wraps.
    taper = min(int(round(seam_taper_s * SR)), n // 8)
    if taper > 0:
        win = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, taper, endpoint=False))
        loop[:taper] *= win
        loop[-taper:] *= win[::-1]
    return loop


def synth_place() -> np.ndarray:
    """Warm terracotta & wooden tile settle (0.150 s, mobile-audible)."""
    rng = np.random.default_rng(101)
    t = _t(0.150)
    # Primary body with subtle downward pitch bend on impact.
    bend_env = (1.0 - np.exp(-t / 0.0012)) * np.exp(-t / 0.022)
    bend_body = _glide(t, 290.0, 235.0, 0.012) * bend_env * 0.28
    # Terracotta/wood modal resonances for crisp phone-speaker clarity.
    modes = [
        (560.0, 0.64, 0.022, 0.0),
        (1140.0, 0.36, 0.013, 0.2),
        (1780.0, 0.14, 0.008, 0.0),
    ]
    earthy = _bandpass(rng.standard_normal(t.size), 700.0, 2400.0)
    earthy *= (1.0 - np.exp(-t / 0.0008)) * np.exp(-t / 0.014) * 0.44
    air_tap = _bandpass(rng.standard_normal(t.size), 2200.0, 3800.0)
    air_tap *= (1.0 - np.exp(-t / 0.0005)) * np.exp(-t / 0.006) * 0.20
    body = bend_body + _modal_hit(t, modes, exciter_noise=earthy + air_tap)
    warm = _soft_saturate(_dc_block(body), drive=1.3)
    spaced = _mini_room(warm, [(6.0, 0.15), (13.0, 0.11)], cutoff=3400.0)
    return _dc_block(_fade_edges(spaced, 0.001, 0.025))


def synth_rotate() -> np.ndarray:
    """Crisp cedar turn & soft pebble detent click (0.160 s)."""
    rng = np.random.default_rng(202)
    t = _t(0.160)
    pink = _lowpass(rng.standard_normal(t.size), 3800.0, order=1)
    env_low = np.exp(-((t - 0.035) ** 2) / (2.0 * 0.026**2))
    env_high = np.exp(-((t - 0.065) ** 2) / (2.0 * 0.026**2))
    swish_low = _bandpass(pink, 900.0, 1600.0, order=2) * env_low
    swish_high = _bandpass(pink, 1700.0, 3100.0, order=2) * env_high
    swish = (swish_low * 0.8 + swish_high * 1.1) * 0.42

    # Woody detent snap at t = 48 ms.
    snap = np.zeros_like(t)
    start = int(round(0.048 * SR))
    lt = np.arange(t.size - start, dtype=np.float64) / SR
    tick = _bandpass(rng.standard_normal(lt.size), 1800.0, 3400.0) * np.exp(-lt / 0.004) * 0.26
    snap[start:] = _modal_hit(
        lt,
        [(480.0, 0.44, 0.018, 0.0), (1040.0, 0.28, 0.010, 0.1)],
        exciter_noise=tick,
    )
    mix = _soft_saturate(_dc_block(swish + snap), drive=1.15)
    return _dc_block(_fade_edges(mix, 0.002, 0.025))


def synth_invalid() -> np.ndarray:
    """Soft muted hollow-wood double-tap + dust puff (0.240 s, gentle nudge)."""
    rng = np.random.default_rng(252)
    t = _t(0.240)
    out = np.zeros_like(t)
    for onset, freq, amp in ((0.0, 355.0, 0.78), (0.095, 315.0, 0.58)):
        start = int(round(onset * SR))
        lt = np.arange(t.size - start, dtype=np.float64) / SR
        knock = _modal_hit(
            lt,
            [
                (freq, amp, 0.042, 0.0),
                (freq * 2.76, amp * 0.30, 0.014, 0.0),
            ],
        )
        out[start:] += _lowpass(knock, 1250.0, order=2)

    # Soft paper/dust puff under knock 1.
    puff_env = (1.0 - np.exp(-t / 0.008)) * np.exp(-t / 0.045)
    puff = _bandpass(rng.standard_normal(t.size), 550.0, 1450.0, order=2) * puff_env * 0.26
    mix = _lowpass(_dc_block(out + puff), 1650.0, order=2)
    return _dc_block(_fade_edges(mix, 0.004, 0.035))


def synth_valve_toggle() -> np.ndarray:
    """Two-stage tactile brass-and-wood garden latch (0.180 s, zero DC)."""
    rng = np.random.default_rng(303)
    t = _t(0.180)
    out = np.zeros_like(t)

    # Release click at t = 0 ms.
    click1 = _bandpass(rng.standard_normal(t.size), 1800.0, 4200.0)
    click1 *= (1.0 - np.exp(-t / 0.0006)) * np.exp(-t / 0.006) * 0.60
    out += _modal_hit(
        t,
        [(430.0, 0.48, 0.018, 0.0), (1480.0, 0.34, 0.026, 0.0)],
        exciter_noise=click1,
    )

    # Latch settle at t = 62 ms.
    start2 = int(round(0.062 * SR))
    lt2 = np.arange(t.size - start2, dtype=np.float64) / SR
    click2 = _bandpass(rng.standard_normal(lt2.size), 1500.0, 3400.0)
    click2 *= (1.0 - np.exp(-lt2 / 0.0007)) * np.exp(-lt2 / 0.007) * 0.46
    out[start2:] += _modal_hit(
        lt2,
        [(350.0, 0.56, 0.022, 0.0), (820.0, 0.42, 0.016, 0.1)],
        exciter_noise=click2,
    )

    mix = _soft_saturate(_dc_block(out), drive=1.25)
    return _dc_block(_fade_edges(mix, 0.001, 0.025))


def synth_pulse_hum() -> np.ndarray:
    """Whisper-soft 2.0 s zero-phase open fifth + rhythmic brook shimmer loop."""
    rng = np.random.default_rng(353)
    t = _t(PULSE_HUM_DURATION_S)
    n = t.size
    # All frequencies lie on the 0.5 Hz grid with zero initial phase so x[0] == 0.
    bed = (
        0.16 * np.sin(2.0 * np.pi * 131.0 * t)
        + 0.28 * np.sin(2.0 * np.pi * 196.0 * t)
        + 0.36 * np.sin(2.0 * np.pi * 294.0 * t)
        + 0.30 * np.sin(2.0 * np.pi * 392.0 * t)
        + 0.18 * np.sin(2.0 * np.pi * 588.0 * t)
    )
    breath = (
        0.86
        + 0.09 * np.sin(2.0 * np.pi * 0.5 * t)
        + 0.05 * np.sin(2.0 * np.pi * 1.5 * t)
    )
    # Soft brook shimmer synced to 2.0 Hz (0.25 s tick tempo), seam-tapered.
    brook = _cyclic_noise_band(rng, n, 900.0, 2800.0, xfade_s=0.35, seam_taper_s=0.020)
    brook_peak = float(np.max(np.abs(brook)))
    if brook_peak > 0.0:
        brook /= brook_peak
    brook_mod = 0.75 + 0.25 * np.sin(2.0 * np.pi * 2.0 * t)
    mix = bed * breath + brook * brook_mod * 0.26
    return _cyclic_lowpass(mix, 3200.0, order=2)


def _kalimba_note(
    lt: np.ndarray,
    freq: float,
    amp: float,
    rng: np.random.Generator,
    fund_decay: float = 0.24,
    attack_s: float = 0.003,
) -> np.ndarray:
    env1 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / fund_decay)
    env2 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / (fund_decay * 0.55))
    env3 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / (fund_decay * 0.32))
    env4 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / (fund_decay * 0.20))
    voice = (
        np.sin(2.0 * np.pi * freq * lt) * env1
        + 0.38 * np.sin(2.0 * np.pi * 2.0 * freq * lt) * env2
        + 0.20 * np.sin(2.0 * np.pi * 3.01 * freq * lt) * env3
        + 0.10 * np.sin(2.0 * np.pi * 4.03 * freq * lt) * env4
    )
    mallet = _bandpass(rng.standard_normal(lt.size), 2200.0, 4800.0)
    mallet *= (1.0 - np.exp(-lt / 0.0006)) * np.exp(-lt / 0.004) * 0.11
    return (voice + mallet) * amp


def synth_bloom() -> np.ndarray:
    """Sparkling kalimba-bell blossom flourish (0.720 s)."""
    rng = np.random.default_rng(383)
    t = _t(0.720)
    out = np.zeros_like(t)
    notes = (
        (0.000, 523.25, 0.80),   # C5
        (0.065, 659.25, 0.90),   # E5
        (0.130, 783.99, 1.00),   # G5
        (0.195, 1046.50, 0.58),  # C6 sparkle
    )
    for onset, freq, amp in notes:
        start = int(round(onset * SR))
        lt = np.arange(t.size - start, dtype=np.float64) / SR
        out[start:] += _kalimba_note(lt, freq, amp, rng, fund_decay=0.24, attack_s=0.003)

    # Subtle water-droplet chirp under note 1.
    chirp_n = int(round(0.038 * SR))
    ct = np.arange(chirp_n, dtype=np.float64) / SR
    chirp_env = np.sin(np.linspace(0.0, np.pi, chirp_n)) ** 1.4
    out[:chirp_n] += _glide(ct, 880.0, 1320.0, 0.025) * chirp_env * 0.10

    spaced = _mini_room(_dc_block(out), [(11.0, 0.16), (19.0, 0.11), (31.0, 0.08), (47.0, 0.05)], cutoff=3800.0)
    warm = _lowpass(_soft_saturate(spaced, drive=1.1), 6200.0, order=2)
    return _dc_block(_fade_edges(warm, 0.002, 0.060))


def _harp_note(
    lt: np.ndarray,
    freq: float,
    amp: float,
    rng: np.random.Generator,
    fund_decay: float = 0.58,
) -> np.ndarray:
    attack_s = 0.005
    env1 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / fund_decay)
    env2 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / 0.30)
    env3 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / 0.16)
    env4 = (1.0 - np.exp(-lt / attack_s)) * np.exp(-lt / 0.09)
    voice = (
        np.sin(2.0 * np.pi * freq * lt) * env1
        + 0.40 * np.sin(2.0 * np.pi * 2.0 * freq * lt + 0.15) * env2
        + 0.22 * np.sin(2.0 * np.pi * 3.0 * freq * lt + 0.30) * env3
        + 0.10 * np.sin(2.0 * np.pi * 4.02 * freq * lt) * env4
    )
    hammer = _bandpass(rng.standard_normal(lt.size), 1600.0, 3800.0)
    hammer *= (1.0 - np.exp(-lt / 0.001)) * np.exp(-lt / 0.005) * 0.09
    return (voice + hammer) * amp


def synth_card_complete() -> np.ndarray:
    """Warm storybook harp-chime cadence & postcard settle (1.850 s)."""
    rng = np.random.default_rng(393)
    t = _t(1.850)
    out = np.zeros_like(t)
    lead = (
        (0.00, 392.00, 0.62, 0.42),  # G4
        (0.13, 523.25, 0.72, 0.44),  # C5
        (0.26, 587.33, 0.78, 0.46),  # D5
        (0.40, 659.25, 0.85, 0.48),  # E5
    )
    for onset, freq, amp, decay in lead:
        start = int(round(onset * SR))
        lt = np.arange(t.size - start, dtype=np.float64) / SR
        out[start:] += _harp_note(lt, freq, amp, rng, fund_decay=decay)

    # Resolve chord with staggered 12 ms harp-strum offsets.
    chord = (
        (0.560, 261.63, 0.38),   # C4
        (0.572, 392.00, 0.42),   # G4
        (0.584, 659.25, 0.78),   # E5
        (0.596, 783.99, 0.88),   # G5
        (0.608, 1046.50, 0.52),  # C6
    )
    for onset, freq, amp in chord:
        start = int(round(onset * SR))
        lt = np.arange(t.size - start, dtype=np.float64) / SR
        out[start:] += _harp_note(lt, freq, amp, rng, fund_decay=0.58)

    # Cozy postcard-stamp wood settle at t = 0.56 s.
    stamp_start = int(round(0.560 * SR))
    stamp_t = np.arange(t.size - stamp_start, dtype=np.float64) / SR
    out[stamp_start:] += _modal_hit(stamp_t, [(280.0, 0.16, 0.024, 0.0)])

    spaced = _mini_room(_dc_block(out), [(14.0, 0.16), (27.0, 0.12), (43.0, 0.08), (68.0, 0.05)], cutoff=3800.0)
    warm = _lowpass(_soft_saturate(spaced, drive=1.15), 6500.0, order=2)
    return _dc_block(_fade_edges(warm, 0.003, 0.140))


def synth_ui_click() -> np.ndarray:
    """Delicate paper-tag & wood-bead tap (0.055 s)."""
    rng = np.random.default_rng(404)
    t = _t(0.055)
    paper = _bandpass(rng.standard_normal(t.size), 2200.0, 5200.0)
    paper *= (1.0 - np.exp(-t / 0.0005)) * np.exp(-t / 0.006) * 0.72
    bead = _modal_hit(
        t,
        [(1180.0, 0.38, 0.007, 0.0), (2480.0, 0.42, 0.004, 0.0)],
        exciter_noise=paper,
    )
    light = _highpass(bead, 220.0, order=2)
    return _dc_block(_fade_edges(light, 0.0008, 0.012), cutoff=120.0)


def synth_ambient() -> np.ndarray:
    """24 s Vorbis-safe seamless-loop garden ambience: Cmaj9 pad, breeze, glints."""
    duration = AMBIENT_DURATION_S
    n = int(round(duration * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(505)

    # Zero-phase Cmaj9 open pad snapped strictly to the 1/24 Hz grid so x[0] == 0
    # and both value and slope wrap cleanly across 0/24 s.
    grid = 1.0 / duration
    pad_notes = (
        (130.8333, 0.14, 1.0 * grid, 2.0 * grid),   # C3
        (196.0000, 0.22, 1.0 * grid, 3.0 * grid),   # G3
        (329.6250, 0.25, 2.0 * grid, 1.0 * grid),   # E4
        (493.8750, 0.18, 1.0 * grid, 4.0 * grid),   # B4
        (587.3333, 0.12, 2.0 * grid, 3.0 * grid),   # D5
    )
    pad = np.zeros(n, dtype=np.float64)
    for freq, amp, lfo_a, lfo_b in pad_notes:
        center = round(freq / grid) * grid
        detune = grid
        lfo = 0.82 + 0.12 * np.cos(2.0 * np.pi * lfo_a * t) + 0.06 * np.sin(2.0 * np.pi * lfo_b * t)
        pad += amp * lfo * (
            np.sin(2.0 * np.pi * (center - detune) * t)
            + 0.65 * np.sin(2.0 * np.pi * (center + detune) * t)
        )

    # Sunlit leaf breeze with crossfade centered at t = 12.0 s (away from 0/24 s seam)
    # and a gentle seam taper so Vorbis MDCT frame boundaries remain seamless.
    air = _cyclic_noise_band(rng, n, 320.0, 1050.0, xfade_s=2.0, seam_taper_s=0.045)
    air_peak = float(np.max(np.abs(air)))
    if air_peak > 0.0:
        air /= air_peak
    rustle = _cyclic_noise_band(rng, n, 1200.0, 2800.0, xfade_s=2.0, seam_taper_s=0.045)
    rustle_peak = float(np.max(np.abs(rustle)))
    if rustle_peak > 0.0:
        rustle /= rustle_peak
    breeze_lfo = 0.62 + 0.25 * np.sin(2.0 * np.pi * grid * t)
    breeze_lfo += 0.13 * np.sin(2.0 * np.pi * 3.0 * grid * t)
    breeze = (air * 0.14 + rustle * 0.075) * breeze_lfo

    # Sparse distant garden glints safely inside [2.5, 21.5] s.
    glints = np.zeros(n, dtype=np.float64)
    for onset, freq, amp in (
        (3.2, 659.25, 0.065),   # E5 wind-chime
        (10.8, 783.99, 0.055),  # G5 wind-chime
        (17.9, 1174.66, 0.040), # D6 wind-chime
    ):
        start = int(round(onset * SR))
        local_len = int(round(1.1 * SR))
        lt = np.arange(local_len, dtype=np.float64) / SR
        chime = _modal_hit(
            lt,
            [
                (freq, amp, 0.48, 0.0),
                (freq * 2.0, amp * 0.22, 0.22, 0.0),
            ],
        )
        chime = _lowpass(chime, 3200.0, order=2)
        end = min(start + local_len, n)
        glints[start:end] += chime[: end - start]

    for onset, amp in ((6.5, 0.045), (14.2, 0.040), (20.4, 0.038)):
        start = int(round(onset * SR))
        local_len = int(round(0.035 * SR))
        lt = np.arange(local_len, dtype=np.float64) / SR
        env = np.sin(np.linspace(0.0, np.pi, local_len)) ** 1.4
        drop = _lowpass(_glide(lt, 950.0, 1450.0, 0.025) * env * amp, 2800.0, order=2)
        end = min(start + local_len, n)
        glints[start:end] += drop[: end - start]

    mix = 0.55 * pad + breeze + glints
    mix = _master_cue(mix, AMBIENT_RMS_DBFS, AMBIENT_PEAK_DBFS)
    # Re-apply a tiny 12 ms zero taper to protect exact 0/24 s Vorbis boundary.
    return _fade_edges(mix, 0.012, 0.012)


SFX_SYNTH: dict[str, Callable[[], np.ndarray]] = {
    "place": synth_place,
    "rotate": synth_rotate,
    "invalid": synth_invalid,
    "valve_toggle": synth_valve_toggle,
    "pulse_hum": synth_pulse_hum,
    "bloom": synth_bloom,
    "card_complete": synth_card_complete,
    "ui_click": synth_ui_click,
}


def encode_ogg(wav_path: Path, ogg_path: Path) -> None:
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg is None:
        raise RuntimeError("ffmpeg was not found on PATH")
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    command = [
        ffmpeg,
        "-y",
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        str(wav_path),
        "-map_metadata",
        "-1",
        "-fflags",
        "+bitexact",
        "-c:a",
        "libvorbis",
        "-q:a",
        "5",
        "-ac",
        "1",
        "-ar",
        str(SR),
        str(ogg_path),
    ]
    subprocess.run(command, check=True)


def _measure(path: Path, label: str | None = None) -> str:
    with wave.open(str(path), "rb") as handle:
        frames = handle.getnframes()
        rate = handle.getframerate()
        channels = handle.getnchannels()
        width = handle.getsampwidth()
        data = np.frombuffer(handle.readframes(frames), dtype="<i2")
    peak = int(np.max(np.abs(data))) if data.size else 0
    clipped = int(np.sum(np.abs(data) >= 32767))
    peak_db = 20.0 * math.log10(max(peak, 1) / 32768.0)
    name = label if label is not None else path.relative_to(ROOT).as_posix()
    return (
        f"{name}: {rate} Hz, {channels} ch, "
        f"{width * 8}-bit, {frames / rate:.3f} s, peak {peak_db:.2f} dBFS, clipped={clipped}"
    )


def _dbfs(linear: float) -> float:
    return 20.0 * math.log10(max(linear, 1e-12))


def _k_lufs(samples: np.ndarray) -> float:
    """Approximate integrated K-weighted loudness (ITU-R BS.1770, 48 kHz)."""
    if samples.size == 0:
        return -120.0
    stage1 = signal.lfilter(_K_SHELF_B, _K_SHELF_A, samples)
    stage2 = signal.lfilter(_K_HPF_B, _K_HPF_A, stage1)
    mean_sq = float(np.mean(stage2**2))
    if mean_sq <= 1e-16:
        return -120.0
    return -0.691 + 10.0 * math.log10(mean_sq)


def _spectral_metrics(samples: np.ndarray, rate: int = SR) -> tuple[float, float]:
    """Return (spectral centroid Hz, 300-3500 Hz energy fraction)."""
    if samples.size == 0:
        return 0.0, 0.0
    win = np.hanning(samples.size) if samples.size > 16 else np.ones(samples.size)
    nfft = max(1024, 1 << int(math.ceil(math.log2(samples.size))))
    spec = np.fft.rfft(samples * win, n=nfft)
    power = np.abs(spec) ** 2
    total = float(np.sum(power))
    if total <= 0.0:
        return 0.0, 0.0
    freqs = np.fft.rfftfreq(nfft, d=1.0 / rate)
    centroid = float(np.sum(freqs * power) / total)
    mobile_mask = (freqs >= 300.0) & (freqs <= 3500.0)
    mobile_ratio = float(np.sum(power[mobile_mask]) / total)
    return centroid, mobile_ratio


def _read_wav_float(path: Path) -> tuple[np.ndarray, int, int, int, int]:
    """Read WAV returning (float64 samples [-1..1], sr, ch, width, clipped)."""
    with wave.open(str(path), "rb") as handle:
        frames = handle.getnframes()
        rate = handle.getframerate()
        channels = handle.getnchannels()
        width = handle.getsampwidth()
        raw = handle.readframes(frames)
    if width == 2:
        pcm = np.frombuffer(raw, dtype="<i2")
        clipped = int(np.sum(np.abs(pcm) >= 32767))
        samples = pcm.astype(np.float64) / 32768.0
    else:
        clipped = 0
        samples = np.array([], dtype=np.float64)
    return samples, rate, channels, width, clipped


def decode_ogg(ogg_path: Path) -> np.ndarray:
    """Decode OGG Vorbis file to mono 48 kHz float64 PCM via ffmpeg."""
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg is None:
        raise RuntimeError("ffmpeg was not found on PATH")
    command = [
        ffmpeg,
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        str(ogg_path),
        "-f",
        "f64le",
        "-acodec",
        "pcm_f64le",
        "-ac",
        "1",
        "-ar",
        str(SR),
        "pipe:1",
    ]
    result = subprocess.run(command, check=True, capture_output=True)
    return np.frombuffer(result.stdout, dtype="<f8").copy()


def _seam_metrics(samples: np.ndarray) -> dict[str, float]:
    """Measure loop wrap step, RMS step ratio, and > 4 kHz seam spike (dB)."""
    if samples.size < 2:
        return {"seam_step": 0.0, "rms_step": 0.0, "ratio": 0.0, "hf_spike_db": 0.0}
    diffs = np.diff(samples)
    rms_step = float(np.sqrt(np.mean(diffs**2)))
    max_step = float(np.max(np.abs(diffs)))
    seam_step = float(abs(samples[0] - samples[-1]))
    ratio = seam_step / max(rms_step, 1e-12)
    step_vs_max = seam_step / max(max_step, 1e-12)

    # Measure > 4 kHz energy in a 40 ms wrap window centered across the seam.
    hf_spike_db = 0.0
    half_win = int(round(0.020 * SR))
    win = 2 * half_win
    if samples.size >= win * 4:
        # Tile briefly so filtering does not create an artificial edge at 0/N.
        pad = min(int(round(0.25 * SR)), samples.size // 2)
        tiled = np.concatenate([samples[-pad:], samples, samples[:pad]])
        hf_tiled = _highpass(tiled, 4000.0, order=4)
        hf = hf_tiled[pad : pad + samples.size]
        seam_seg = np.concatenate([hf[-half_win:], hf[:half_win]])
        seam_hf_rms = float(np.sqrt(np.mean(seam_seg**2)))
        interior_rms: list[float] = []
        for start in range(win, samples.size - 2 * win, win):
            seg = hf[start : start + win]
            interior_rms.append(float(np.sqrt(np.mean(seg**2))))
        ref_hf_rms = float(np.median(interior_rms)) if interior_rms else seam_hf_rms
        hf_spike_db = _dbfs(seam_hf_rms) - _dbfs(ref_hf_rms)

    return {
        "seam_step": seam_step,
        "rms_step": rms_step,
        "max_step": max_step,
        "ratio": ratio,
        "step_vs_max": step_vs_max,
        "hf_spike_db": hf_spike_db,
    }


def verify_assets() -> int:
    """Verify all committed WAV cues and decoded garden_ambience.ogg against DSP targets."""
    failures: list[str] = []
    active_rms_map: dict[str, float] = {}
    rms_map: dict[str, float] = {}

    header = (
        f"{'asset':<22} {'dur':>6} {'peak':>7} {'rms':>7} {'actRMS':>7} "
        f"{'kLUFS':>7} {'dcOff':>9} {'centHz':>7} {'mob%':>6}"
    )
    print(header)
    print("-" * len(header))

    for name in SFX_SYNTH:
        path = SFX_DIR / f"{name}.wav"
        if not path.exists():
            failures.append(f"{name}: missing file {path.relative_to(ROOT).as_posix()}")
            continue
        samples, rate, channels, width, clipped = _read_wav_float(path)
        dur = samples.size / float(rate) if rate > 0 else 0.0
        peak_db = _dbfs(float(np.max(np.abs(samples)))) if samples.size else -120.0
        rms_db = _dbfs(float(np.sqrt(np.mean(samples**2)))) if samples.size else -120.0
        act_db = _dbfs(_active_rms(samples))
        k_db = _k_lufs(samples)
        dc = float(np.mean(samples)) if samples.size else 0.0
        centroid, mobile_ratio = _spectral_metrics(samples, rate)

        active_rms_map[name] = act_db
        rms_map[name] = rms_db

        print(
            f"{name + '.wav':<22} {dur:6.3f} {peak_db:7.2f} {rms_db:7.2f} {act_db:7.2f} "
            f"{k_db:7.2f} {dc:+9.2e} {centroid:7.1f} {mobile_ratio * 100.0:5.1f}%"
        )

        if rate != SR:
            failures.append(f"{name}: expected {SR} Hz, got {rate} Hz")
        if channels != 1:
            failures.append(f"{name}: expected mono, got {channels} ch")
        if width != 2:
            failures.append(f"{name}: expected 16-bit PCM, got {width * 8}-bit")
        if dur <= 0.0 or dur > 2.0:
            failures.append(f"{name}: duration {dur:.3f} s outside (0, 2.0]")
        if clipped != 0:
            failures.append(f"{name}: {clipped} clipped samples")
        if peak_db > -1.0 + 1e-4:
            failures.append(f"{name}: peak {peak_db:.2f} dBFS > -1.0 dBFS")
        if abs(dc) >= MAX_DC_OFFSET:
            failures.append(f"{name}: DC offset {dc:+.2e} >= {MAX_DC_OFFSET:.0e}")
        if name in MOBILE_BAND_CUES and mobile_ratio < MIN_MOBILE_BAND_RATIO:
            failures.append(
                f"{name}: 300-3500 Hz energy {mobile_ratio * 100.0:.1f}% < "
                f"{MIN_MOBILE_BAND_RATIO * 100.0:.0f}%"
            )
        if name == "pulse_hum":
            if abs(dur - PULSE_HUM_DURATION_S) > 0.01:
                failures.append(
                    f"pulse_hum: expected ~{PULSE_HUM_DURATION_S:.3f} s, got {dur:.3f} s"
                )
            x0 = abs(float(samples[0])) if samples.size else 1.0
            if x0 > MAX_ZERO_PHASE_START:
                failures.append(f"pulse_hum: |x[0]| = {x0:.5f} > {MAX_ZERO_PHASE_START:.3f}")
            seam = _seam_metrics(samples)
            print(
                f"  -> pulse_hum seam: |x[0]|={x0:.5f}, |x[0]-x[-1]|={seam['seam_step']:.5f}, "
                f"ratio={seam['ratio']:.2f}x RMS step, vs_max={seam['step_vs_max']:.2f}x"
            )
            if seam["seam_step"] > seam["max_step"]:
                failures.append(
                    f"pulse_hum: seam step {seam['seam_step']:.5f} > max step {seam['max_step']:.5f}"
                )

    # Loudness hierarchy on active RMS.
    required_keys = (
        "card_complete",
        "bloom",
        "place",
        "valve_toggle",
        "rotate",
        "invalid",
        "ui_click",
        "pulse_hum",
    )
    if all(k in active_rms_map for k in required_keys):
        pairs = [
            ("card_complete", "bloom"),
            ("bloom", "place"),
            ("bloom", "valve_toggle"),
            ("bloom", "rotate"),
            ("place", "invalid"),
            ("valve_toggle", "invalid"),
            ("rotate", "invalid"),
            ("place", "ui_click"),
            ("valve_toggle", "ui_click"),
            ("rotate", "ui_click"),
            ("invalid", "pulse_hum"),
            ("ui_click", "pulse_hum"),
        ]
        for louder, quieter in pairs:
            if active_rms_map[louder] <= active_rms_map[quieter]:
                failures.append(
                    f"loudness order violated: {louder} ({active_rms_map[louder]:.2f} dBFS) "
                    f"must be > {quieter} ({active_rms_map[quieter]:.2f} dBFS)"
                )

    ogg_path = AMBIENT_DIR / "garden_ambience.ogg"
    if not ogg_path.exists():
        failures.append(f"garden_ambience.ogg: missing file {ogg_path.relative_to(ROOT).as_posix()}")
    else:
        amb = decode_ogg(ogg_path)
        dur = amb.size / float(SR)
        peak_db = _dbfs(float(np.max(np.abs(amb)))) if amb.size else -120.0
        rms_db = _dbfs(float(np.sqrt(np.mean(amb**2)))) if amb.size else -120.0
        act_db = _dbfs(_active_rms(amb))
        k_db = _k_lufs(amb)
        dc = float(np.mean(amb)) if amb.size else 0.0
        centroid, mobile_ratio = _spectral_metrics(amb, SR)
        seam = _seam_metrics(amb)
        print(
            f"{'garden_ambience.ogg':<22} {dur:6.3f} {peak_db:7.2f} {rms_db:7.2f} {act_db:7.2f} "
            f"{k_db:7.2f} {dc:+9.2e} {centroid:7.1f} {mobile_ratio * 100.0:5.1f}%"
        )
        print(
            f"  -> ambient seam: |x[0]-x[-1]|={seam['seam_step']:.5f}, "
            f"rms_step={seam['rms_step']:.5f}, ratio={seam['ratio']:.2f}x RMS step, "
            f">4kHz spike={seam['hf_spike_db']:+.2f} dB"
        )
        if abs(dur - AMBIENT_DURATION_S) > 0.2:
            failures.append(
                f"garden_ambience.ogg: expected ~{AMBIENT_DURATION_S:.1f} s, got {dur:.3f} s"
            )
        if seam["ratio"] > MAX_OGG_SEAM_RATIO:
            failures.append(
                f"garden_ambience.ogg: seam step ratio {seam['ratio']:.2f}x > "
                f"{MAX_OGG_SEAM_RATIO:.1f}x RMS step"
            )
        if seam["hf_spike_db"] > MAX_OGG_HF_SPIKE_DB:
            failures.append(
                f"garden_ambience.ogg: >4 kHz seam spike {seam['hf_spike_db']:+.2f} dB > "
                f"+{MAX_OGG_HF_SPIKE_DB:.1f} dB"
            )

    if failures:
        print("\nFAIL:")
        for item in failures:
            print(f"  - {item}")
        return 1
    print("\nPASS: all DSP verification checks succeeded.")
    return 0


def main() -> None:
    parser = argparse.ArgumentParser(description="Synthesize or verify Pocket Workshop audio kit.")
    parser.add_argument(
        "--verify",
        action="store_true",
        help="Measure committed WAV/OGG assets against DSP targets without regenerating.",
    )
    args = parser.parse_args()
    if args.verify:
        sys.exit(verify_assets())

    for name, synth in SFX_SYNTH.items():
        path = SFX_DIR / f"{name}.wav"
        mastered = _master_cue(synth(), ACTIVE_RMS_DBFS[name], PEAK_DBFS[name])
        _write_wav(path, mastered)
        print(_measure(path))

    with tempfile.TemporaryDirectory(prefix="pw-audio-") as tmp:
        ambient_wav = Path(tmp) / "garden_ambience.wav"
        _write_wav(ambient_wav, synth_ambient())
        print(_measure(ambient_wav, "<ambient master>"))
        ogg_path = AMBIENT_DIR / "garden_ambience.ogg"
        encode_ogg(ambient_wav, ogg_path)
    print(f"{ogg_path.relative_to(ROOT).as_posix()}: {ogg_path.stat().st_size} bytes (OGG Vorbis)")


if __name__ == "__main__":
    main()
