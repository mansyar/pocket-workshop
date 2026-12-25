# Audio synthesis tools

Development-only tooling for Pocket Workshop's original Signal Garden audio kit.
Nothing in this directory ships in exported builds (`tools/*` is excluded from
the Windows and Android export presets), and no runtime dependency on Python or
ffmpeg is added.

## Regenerate all nine audio assets

Requires Python 3.13 with `numpy` and `scipy`, plus `ffmpeg` (with `libvorbis`)
on `PATH`. No network access is used.

From the repository root:

```sh
python tools/audio/synth_audio.py
```

The script deterministically synthesizes and overwrites:

- `assets/audio/sfx/place.wav`
- `assets/audio/sfx/rotate.wav`
- `assets/audio/sfx/invalid.wav`
- `assets/audio/sfx/valve_toggle.wav`
- `assets/audio/sfx/pulse_hum.wav` (2.0 s seamless loop)
- `assets/audio/sfx/bloom.wav`
- `assets/audio/sfx/card_complete.wav`
- `assets/audio/sfx/ui_click.wav`
- `assets/audio/ambient/garden_ambience.ogg` (24.0 s seamless loop)

SFX are 16-bit mono PCM WAV at 48 kHz, at most 2.0 s long, mastered to
Active RMS targets with a soft-knee peak ceiling (`<= -1.5 dBFS`) and no
clipped samples. `pulse_hum.wav` is a 2.000 s zero-phase seamless loop
(whole-cycle partials on the 0.5 Hz grid plus seam-tapered brook shimmer).
`garden_ambience.ogg` is a 24.0 s zero-phase seamless loop (Cmaj9 pad,
crossfaded breeze centered away from the 0/24 s boundary, and sparse glints),
encoded from the 48 kHz mono master to OGG Vorbis with
`ffmpeg -map_metadata -1 -fflags +bitexact -c:a libvorbis -q:a 5 -ac 1 -ar 48000`.

## Verify DSP targets

Run the automated DSP verifier without regenerating assets:

```sh
python tools/audio/synth_audio.py --verify
```

`--verify` checks:

- WAV format headers (48 kHz, 16-bit mono PCM, `<= 2.0 s`), zero clipped
  samples, and peak ceiling `<= -1.0 dBFS`
- DC offset `< 1e-4` across all eight WAV cues
- Active-RMS loudness hierarchy
  (`card_complete > bloom > place/valve_toggle/rotate > invalid/ui_click > pulse_hum`)
- Mobile-speaker presence (`>= 50%` spectral energy in `300–3500 Hz`) for
  `place`, `invalid`, `valve_toggle`, and `rotate`
- `pulse_hum.wav` duration (`~2.000 s`), zero-phase start (`|x[0]| <= 0.002`),
  and wrap seam step (`<= max interior step`)
- Decoded `garden_ambience.ogg` duration (`~24.0 s`), wrap seam step ratio
  (`<= 2.0x` RMS step), and `> 4 kHz` seam burst spike (`<= +3.0 dB`)

Re-running reproduces byte-identical WAV files. OGG Vorbis is lossy and
encoder-version dependent; on the same ffmpeg/libvorbis build the output is
byte-identical as well, but byte equality across different ffmpeg builds is not
guaranteed even though the decoded audio matches.

All generated assets are original to Pocket Workshop and licensed CC BY 4.0;
see `CREDITS.md`.
