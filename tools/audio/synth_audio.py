"""Deterministic local audio synthesis for Pocket Workshop / Signal Garden.

Regenerates the original eight-cue SFX kit and the looping garden ambience
without network access. Development-only tooling: requires Python 3.13 with
numpy/scipy and `ffmpeg` on PATH (for OGG Vorbis encoding).

Usage (from the repository root):

    python tools/audio/synth_audio.py

Outputs (all original, CC BY 4.0, see CREDITS.md):

    assets/audio/sfx/place.wav          (16-bit mono PCM, 48 kHz)
    assets/audio/sfx/rotate.wav
    assets/audio/sfx/invalid.wav
    assets/audio/sfx/valve_toggle.wav
    assets/audio/sfx/pulse_hum.wav      (seamless loop)
    assets/audio/sfx/bloom.wav
    assets/audio/sfx/card_complete.wav
    assets/audio/sfx/ui_click.wav
    assets/audio/ambient/garden_ambience.ogg  (16 s seamless loop, Vorbis)

All random sources use fixed seeds and all parameters are fixed, so re-running
the script reproduces byte-identical WAV files. OGG Vorbis is lossy; with
`-fflags +bitexact` and stripped metadata the encode is reproducible on the
same ffmpeg/libvorbis build, and always decodes to the same synthesized loop.
"""

from __future__ import annotations

import math
import shutil
import subprocess
import tempfile
import wave
from collections.abc import Callable
from pathlib import Path

import numpy as np
from scipy import signal

SR = 48000
ROOT = Path(__file__).resolve().parents[2]
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
AMBIENT_DIR = ROOT / "assets" / "audio" / "ambient"

# Peak ceilings per cue in dBFS (all <= -1 dBFS, gentle tactile direction).
PEAK_DBFS: dict[str, float] = {
    "place": -3.0,
    "rotate": -4.0,
    "invalid": -4.0,
    "valve_toggle": -4.0,
    "pulse_hum": -8.0,
    "bloom": -3.0,
    "card_complete": -2.0,
    "ui_click": -6.0,
}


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


def _write_wav(path: Path, samples: np.ndarray, peak_db: float) -> None:
    normalized = _normalize(samples, peak_db)
    pcm = np.clip(np.round(normalized * 32767.0), -32767, 32767).astype("<i2")
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SR)
        handle.writeframes(pcm.tobytes())


def synth_place() -> np.ndarray:
    """Soft earthy tap: short low thump with a tiny woody grain."""
    rng = np.random.default_rng(101)
    t = _t(0.16)
    env = (1.0 - np.exp(-t / 0.003)) * np.exp(-t / 0.04)
    body = _glide(t, 185.0, 92.0, 0.025) * env
    grain = _lowpass(rng.standard_normal(t.size), 1400.0) * np.exp(-t / 0.018) * 0.28
    return _fade_edges(body + grain, 0.001, 0.02)


def synth_rotate() -> np.ndarray:
    """Soft wooden swish with a gentle rising blip."""
    rng = np.random.default_rng(202)
    t = _t(0.18)
    swish_env = np.exp(-((t - 0.055) ** 2) / (2.0 * 0.035**2))
    swish = _bandpass(rng.standard_normal(t.size), 900.0, 2600.0) * swish_env * 0.55
    blip_env = (1.0 - np.exp(-t / 0.004)) * np.exp(-t / 0.05)
    blip = _glide(t, 300.0, 430.0, 0.05) * blip_env * 0.45
    return _fade_edges(swish + blip, 0.002, 0.02)


def synth_invalid() -> np.ndarray:
    """Gentle soft nudge: two low rounded 'boop' bumps, low-passed."""
    t = _t(0.30)
    first = np.zeros_like(t)
    second = np.zeros_like(t)
    n1 = int(round(0.10 * SR))
    env1 = np.sin(np.linspace(0.0, np.pi, n1)) ** 1.5
    first[:n1] = _glide(t[:n1], 196.0, 178.0, 0.05) * env1
    start2 = int(round(0.13 * SR))
    n2 = t.size - start2
    env2 = np.sin(np.linspace(0.0, np.pi, n2)) ** 1.5
    second[start2:] = _glide(t[:n2], 174.0, 158.0, 0.05) * env2
    tone = _lowpass(first + 0.85 * second, 520.0, order=2)
    return _fade_edges(tone, 0.004, 0.02)


def synth_valve_toggle() -> np.ndarray:
    """Two soft tactile ticks (click-clack) for a valve open/close or filter switch."""
    rng = np.random.default_rng(303)
    t = _t(0.20)
    out = np.zeros_like(t)
    for onset, pitch, amp in ((0.0, 170.0, 1.0), (0.058, 132.0, 0.7)):
        start = int(round(onset * SR))
        local_t = np.arange(t.size - start, dtype=np.float64) / SR
        tick_env = (1.0 - np.exp(-local_t / 0.0015)) * np.exp(-local_t / 0.012)
        tick = _bandpass(rng.standard_normal(local_t.size), 1100.0, 3000.0) * tick_env * 0.5
        thup = np.sin(2.0 * np.pi * pitch * local_t) * np.exp(-local_t / 0.02) * 0.5
        out[start:] += (tick + thup) * amp
    return _fade_edges(_lowpass(out, 3400.0), 0.001, 0.02)


def synth_pulse_hum() -> np.ndarray:
    """Clean loopable hum: 1 s periodic bed with whole-cycle harmonics."""
    t = _t(1.0)
    # All frequencies and LFO rates are integer Hz, so the 1 s buffer wraps
    # sample-accurately with no fade or seam.
    hum = (
        0.62 * np.sin(2.0 * np.pi * 110.0 * t)
        + 0.22 * np.sin(2.0 * np.pi * 220.0 * t + 0.3)
        + 0.09 * np.sin(2.0 * np.pi * 330.0 * t + 0.7)
        + 0.04 * np.sin(2.0 * np.pi * 440.0 * t + 1.1)
    )
    tremolo = 0.86 + 0.08 * np.sin(2.0 * np.pi * 2.0 * t) + 0.06 * np.sin(2.0 * np.pi * 3.0 * t)
    return hum * tremolo


def synth_bloom() -> np.ndarray:
    """Soft ascending three-note chime sparkle for flowers blooming."""
    t = _t(0.60)
    out = np.zeros_like(t)
    for onset, freq, amp in ((0.0, 523.25, 0.80), (0.07, 659.25, 0.90), (0.14, 783.99, 1.0)):
        start = int(round(onset * SR))
        local_t = np.arange(t.size - start, dtype=np.float64) / SR
        env = (1.0 - np.exp(-local_t / 0.005)) * np.exp(-local_t / 0.16)
        bell = (
            np.sin(2.0 * np.pi * freq * local_t)
            + 0.22 * np.sin(2.0 * np.pi * 2.0 * freq * local_t)
            + 0.07 * np.sin(2.0 * np.pi * 3.0 * freq * local_t)
        ) * env * amp
        out[start:] += bell
    return _fade_edges(_lowpass(out, 4200.0), 0.002, 0.03)


def synth_card_complete() -> np.ndarray:
    """Warm four-note chime phrase for completing a card."""
    t = _t(1.60)
    out = np.zeros_like(t)
    notes = (
        (0.00, 392.00, 0.75),  # G4
        (0.18, 523.25, 0.85),  # C5
        (0.36, 659.25, 0.95),  # E5
        (0.56, 783.99, 1.00),  # G5
    )
    for onset, freq, amp in notes:
        start = int(round(onset * SR))
        local_t = np.arange(t.size - start, dtype=np.float64) / SR
        env = (1.0 - np.exp(-local_t / 0.008)) * np.exp(-local_t / 0.48)
        bell = (
            np.sin(2.0 * np.pi * freq * local_t)
            + 0.26 * np.sin(2.0 * np.pi * 2.0 * freq * local_t + 0.2)
            + 0.10 * np.sin(2.0 * np.pi * 3.0 * freq * local_t + 0.4)
        ) * env * amp
        out[start:] += bell
    return _fade_edges(_lowpass(out, 4500.0, order=2), 0.003, 0.08)


def synth_ui_click() -> np.ndarray:
    """Tiny soft UI click for buttons, tabs, toggles and navigation."""
    rng = np.random.default_rng(404)
    t = _t(0.075)
    click = _bandpass(rng.standard_normal(t.size), 1400.0, 3400.0) * np.exp(-t / 0.007) * 0.6
    blip = _glide(t, 920.0, 600.0, 0.02) * np.exp(-t / 0.018) * 0.5
    return _fade_edges(click + blip, 0.001, 0.01)


def synth_ambient() -> np.ndarray:
    """16 s soft seamless-loop garden ambience: warm pad, breeze, light chimes."""
    duration = 16.0
    n = int(round(duration * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(505)

    # All tones lie on the 1/16 Hz grid so every partial wraps seamlessly.
    grid = 1.0 / duration
    pad_notes = (
        (130.8125, 0.34, 0.125, 0.0),
        (196.0000, 0.26, 0.1875, 0.9),
        (261.6250, 0.20, 0.2500, 1.7),
        (329.6250, 0.16, 0.1250, 2.3),
        (493.8750, 0.09, 0.1875, 3.1),
    )
    pad = np.zeros(n, dtype=np.float64)
    for freq, amp, lfo_rate, phase in pad_notes:
        center = round(freq / grid) * grid
        detune = round(0.0625 / grid) * grid
        lfo = 0.78 + 0.22 * np.sin(2.0 * np.pi * lfo_rate * t + phase)
        pad += amp * lfo * (
            np.sin(2.0 * np.pi * (center - detune) * t + phase)
            + 0.65 * np.sin(2.0 * np.pi * (center + detune) * t + phase + 0.5)
        )

    # Soft looping breeze: filtered noise crossfaded tail-to-head.
    xfade = int(round(0.75 * SR))
    raw = rng.standard_normal(n + xfade)
    breeze = _bandpass(raw, 180.0, 900.0, order=2)
    loop = breeze[:n].copy()
    ramp = np.linspace(0.0, 1.0, xfade, endpoint=False)
    loop[:xfade] = breeze[:xfade] * ramp + breeze[n : n + xfade] * (1.0 - ramp)
    breeze_lfo = 0.55 + 0.25 * np.sin(2.0 * np.pi * (1.0 / duration) * t + 0.4)
    breeze_lfo += 0.15 * np.sin(2.0 * np.pi * (3.0 / duration) * t + 1.2)
    breeze = loop * breeze_lfo * 0.16

    # Sparse, very soft chime droplets placed away from the loop seam.
    chimes = np.zeros(n, dtype=np.float64)
    for onset, freq, amp in (
        (2.4, 659.25, 0.09),
        (5.9, 783.99, 0.075),
        (9.6, 587.33, 0.08),
        (12.8, 523.25, 0.07),
        (14.4, 783.99, 0.06),
    ):
        start = int(round(onset * SR))
        local_len = int(round(0.9 * SR))
        local_t = np.arange(local_len, dtype=np.float64) / SR
        env = (1.0 - np.exp(-local_t / 0.01)) * np.exp(-local_t / 0.32)
        droplet = np.sin(2.0 * np.pi * freq * local_t) * env * amp
        droplet = _lowpass(droplet, 2600.0)
        end = min(start + local_len, n)
        chimes[start:end] += droplet[: end - start]

    mix = 0.55 * pad + breeze + chimes
    return _normalize(mix, -10.0)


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
        "4",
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


def main() -> None:
    for name, synth in SFX_SYNTH.items():
        path = SFX_DIR / f"{name}.wav"
        _write_wav(path, synth(), PEAK_DBFS[name])
        print(_measure(path))

    with tempfile.TemporaryDirectory(prefix="pw-audio-") as tmp:
        ambient_wav = Path(tmp) / "garden_ambience.wav"
        _write_wav(ambient_wav, synth_ambient(), -10.0)
        print(_measure(ambient_wav, "<ambient master>"))
        ogg_path = AMBIENT_DIR / "garden_ambience.ogg"
        encode_ogg(ambient_wav, ogg_path)
    print(f"{ogg_path.relative_to(ROOT).as_posix()}: {ogg_path.stat().st_size} bytes (OGG Vorbis)")


if __name__ == "__main__":
    main()
