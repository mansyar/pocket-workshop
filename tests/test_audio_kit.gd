extends GdToolsTest

## Phase 1 audio kit checks (FR-1, FR-2, FR-3, NFR-1, NFR-2): committed assets,
## 16-bit mono PCM headers and levels, seamless loop markers, the looping OGG
## stream, and the documented deterministic regeneration script. Pure byte/header
## checks plus the imported stream; no audio hardware is required.

const SFX_DIR := "res://assets/audio/sfx/"
const SFX_CUES: Array[String] = [
	"place",
	"rotate",
	"invalid",
	"valve_toggle",
	"pulse_hum",
	"bloom",
	"card_complete",
	"ui_click",
]
const AMBIENT_PATH := "res://assets/audio/ambient/garden_ambience.ogg"
const SYNTH_SCRIPT_PATH := "res://tools/audio/synth_audio.py"
const AUDIO_README_PATH := "res://tools/audio/README.md"
const SUPPORTED_SAMPLE_RATES: Array[int] = [44100, 48000]
const MAX_SFX_DURATION_SECONDS := 2.0
const MIN_AMBIENT_SECONDS := 12.0
const MAX_AMBIENT_SECONDS := 30.0
const EXPECTED_PULSE_HUM_SECONDS := 2.0
const PULSE_HUM_DURATION_TOLERANCE := 0.02
const MAX_PULSE_HUM_START_ABS := 0.002
const EXPECTED_AMBIENT_SECONDS := 24.0
const AMBIENT_DURATION_TOLERANCE := 0.25
const MAX_PEAK_DBFS := -1.0


func test_all_nine_audio_assets_exist_and_are_nonempty() -> void:
	for cue: String in SFX_CUES:
		var path := SFX_DIR + cue + ".wav"
		assert_true(FileAccess.file_exists(path), "missing SFX asset: " + path)
		assert_gt(FileAccess.get_file_as_bytes(path).size(), 44, "SFX asset too small: " + path)
	assert_true(FileAccess.file_exists(AMBIENT_PATH), "missing ambient asset")
	assert_gt(FileAccess.get_file_as_bytes(AMBIENT_PATH).size(), 1024, "ambient asset too small")


func test_sfx_wavs_are_valid_16bit_mono_pcm_within_limits() -> void:
	for cue: String in SFX_CUES:
		var path := SFX_DIR + cue + ".wav"
		var info := _parse_wav(path)
		assert_eq(int(info["audio_format"]), 1, "%s should be PCM" % cue)
		assert_eq(int(info["channels"]), 1, "%s should be mono" % cue)
		assert_eq(int(info["bits_per_sample"]), 16, "%s should be 16-bit" % cue)
		assert_eq(int(info["block_align"]), 2, "%s block align" % cue)
		assert_true(
			SUPPORTED_SAMPLE_RATES.has(int(info["sample_rate"])),
			"%s sample rate should be 44.1 or 48 kHz" % cue
		)
		var duration := float(info["frames"]) / float(info["sample_rate"])
		assert_gt(duration, 0.0, "%s duration should be positive" % cue)
		assert_lte(duration, MAX_SFX_DURATION_SECONDS, "%s should be <= 2 s" % cue)
		assert_eq(int(info["clipped_samples"]), 0, "%s must have no clipped samples" % cue)
		assert_gt(int(info["peak"]), 0, "%s must not be silent" % cue)
		var peak_linear := float(info["peak"]) / 32768.0
		var peak_dbfs := linear_to_db(peak_linear)
		assert_lte(peak_dbfs, MAX_PEAK_DBFS + 0.0001, "%s peak must be <= -1 dBFS" % cue)


func test_pulse_hum_wav_is_loopable_at_its_seam() -> void:
	var path := SFX_DIR + "pulse_hum.wav"
	var info := _parse_wav(path)
	var bytes: PackedByteArray = info["bytes"]
	var data_offset := int(info["data_offset"])
	var sample_count := int(info["frames"])
	assert_gte(sample_count, 2)
	var duration := float(sample_count) / float(info["sample_rate"])
	assert_between(
		duration,
		EXPECTED_PULSE_HUM_SECONDS - PULSE_HUM_DURATION_TOLERANCE,
		EXPECTED_PULSE_HUM_SECONDS + PULSE_HUM_DURATION_TOLERANCE,
		"pulse_hum duration should be ~2.0 s"
	)
	var first_sample := bytes.decode_s16(data_offset)
	var first_norm := absf(float(first_sample) / 32768.0)
	assert_lte(
		first_norm, MAX_PULSE_HUM_START_ABS, "pulse_hum should start near zero (|x[0]| <= 0.002)"
	)
	var last_sample := bytes.decode_s16(data_offset + (sample_count - 1) * 2)
	var seam_step := absi(first_sample - last_sample)
	var max_step := 0
	var previous := first_sample
	for index: int in range(1, sample_count):
		var current := bytes.decode_s16(data_offset + index * 2)
		max_step = maxi(max_step, absi(current - previous))
		previous = current
	assert_lte(seam_step, max_step, "pulse_hum seam step should not exceed a normal sample step")


func test_ambient_ogg_loads_as_looping_vorbis_within_duration_range() -> void:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(AMBIENT_PATH)
	assert_gte(bytes.size(), 4)
	assert_eq(bytes.slice(0, 4).get_string_from_ascii(), "OggS", "ambient should be an Ogg stream")
	var stream: Variant = load(AMBIENT_PATH)
	assert_not_null(stream, "ambient OGG should load")
	assert_is_instance_of(stream, "AudioStreamOggVorbis")
	var vorbis: AudioStreamOggVorbis = stream as AudioStreamOggVorbis
	assert_true(vorbis.loop, "ambient stream should have looping enabled")
	assert_between(
		vorbis.get_length(), MIN_AMBIENT_SECONDS, MAX_AMBIENT_SECONDS, "ambient loop length"
	)
	assert_between(
		vorbis.get_length(),
		EXPECTED_AMBIENT_SECONDS - AMBIENT_DURATION_TOLERANCE,
		EXPECTED_AMBIENT_SECONDS + AMBIENT_DURATION_TOLERANCE,
		"ambient loop length should be ~24.0 s"
	)


func test_synthesis_script_is_committed_and_documents_regeneration() -> void:
	assert_true(FileAccess.file_exists(SYNTH_SCRIPT_PATH), "synthesis script missing")
	var script_text := FileAccess.get_file_as_string(SYNTH_SCRIPT_PATH)
	assert_string_contains(script_text, "python tools/audio/synth_audio.py")
	assert_string_contains(script_text, "numpy")
	assert_string_contains(script_text, "scipy")
	assert_string_contains(script_text, "ffmpeg")
	assert_string_contains(script_text, "garden_ambience.ogg")
	for cue: String in SFX_CUES:
		assert_string_contains(script_text, cue, "synthesis script should cover " + cue)
	assert_true(FileAccess.file_exists(AUDIO_README_PATH), "tools/audio/README.md missing")
	var readme_text := FileAccess.get_file_as_string(AUDIO_README_PATH)
	assert_string_contains(readme_text, "python tools/audio/synth_audio.py")
	assert_string_contains(readme_text, "ffmpeg")


func _parse_wav(path: String) -> Dictionary:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	assert_gte(bytes.size(), 44, "WAV too small: " + path)
	assert_eq(bytes.slice(0, 4).get_string_from_ascii(), "RIFF", "RIFF magic: " + path)
	assert_eq(bytes.slice(8, 12).get_string_from_ascii(), "WAVE", "WAVE magic: " + path)
	var info := {
		"bytes": bytes,
		"audio_format": 0,
		"channels": 0,
		"sample_rate": 0,
		"block_align": 0,
		"bits_per_sample": 0,
		"data_offset": -1,
		"frames": 0,
		"peak": 0,
		"clipped_samples": 0,
	}
	var offset := 12
	var saw_fmt := false
	while offset + 8 <= bytes.size():
		var chunk_id := bytes.slice(offset, offset + 4).get_string_from_ascii()
		var chunk_size := int(bytes.decode_u32(offset + 4))
		var body := offset + 8
		assert_lte(body + chunk_size, bytes.size(), "chunk overruns file: " + path)
		if chunk_id == "fmt ":
			info["audio_format"] = int(bytes.decode_u16(body))
			info["channels"] = int(bytes.decode_u16(body + 2))
			info["sample_rate"] = int(bytes.decode_u32(body + 4))
			info["block_align"] = int(bytes.decode_u16(body + 12))
			info["bits_per_sample"] = int(bytes.decode_u16(body + 14))
			saw_fmt = true
		elif chunk_id == "data":
			info["data_offset"] = body
			info["frames"] = chunk_size / 2
		offset = body + chunk_size + (chunk_size & 1)
	assert_true(saw_fmt, "missing fmt chunk: " + path)
	assert_gte(int(info["data_offset"]), 0, "missing data chunk: " + path)
	if int(info["data_offset"]) >= 0:
		_measure_samples(info, path)
	return info


func _measure_samples(info: Dictionary, path: String) -> void:
	var bytes: PackedByteArray = info["bytes"]
	var data_offset := int(info["data_offset"])
	var frames := int(info["frames"])
	var peak := 0
	var clipped := 0
	for index: int in range(frames):
		var sample := absi(int(bytes.decode_s16(data_offset + index * 2)))
		if sample > peak:
			peak = sample
		if sample >= 32767:
			clipped += 1
	info["peak"] = peak
	info["clipped_samples"] = clipped
	if clipped > 0:
		assert_true(false, "%s has clipped samples: %d" % [path, clipped])
