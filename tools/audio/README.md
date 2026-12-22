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
- `assets/audio/sfx/pulse_hum.wav`
- `assets/audio/sfx/bloom.wav`
- `assets/audio/sfx/card_complete.wav`
- `assets/audio/sfx/ui_click.wav`
- `assets/audio/ambient/garden_ambience.ogg`

SFX are 16-bit mono PCM WAV at 48 kHz, at most 2.0 s long, peak-normalized at
or below -1 dBFS with no clipped samples. `pulse_hum.wav` and
`garden_ambience.ogg` are seamless loops (whole-cycle periodic synthesis). The
ambient master is synthesized at 48 kHz mono and encoded to OGG Vorbis with
`ffmpeg -fflags +bitexact` and stripped metadata.

Re-running reproduces byte-identical WAV files. OGG Vorbis is lossy and
encoder-version dependent; on the same ffmpeg/libvorbis build the output is
byte-identical as well, but byte equality across different ffmpeg builds is not
guaranteed even though the decoded audio matches.

All generated assets are original to Pocket Workshop and licensed CC BY 4.0;
see `CREDITS.md`.
