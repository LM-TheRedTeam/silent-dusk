class_name SDAmbience
extends AudioStreamPlayer
## Original synthetic rain bed. Temporary sound-design prototype, no recorded assets.
func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2032
	var sample_rate: int = 16000
	var sample_count: int = sample_rate * 3
	var data: PackedByteArray = PackedByteArray()
	data.resize(sample_count * 2)
	var smooth: float = 0.0
	for i: int in range(sample_count):
		var random_sample: float = rng.randf_range(-1.0, 1.0)
		smooth = lerpf(smooth, random_sample, 0.12)
		var wind: float = sin(float(i) / float(sample_count) * TAU) * 0.04
		var sample: float = clampf(random_sample * 0.13 + smooth * 0.50 + wind, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	var audio: AudioStreamWAV = AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = sample_rate
	audio.stereo = false
	audio.data = data
	audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
	audio.loop_begin = 0
	audio.loop_end = sample_count
	stream = audio
	volume_db = -22.0
	play()

func set_exterior(exterior: bool) -> void:
	volume_db = -22.0 if exterior else -33.0

func _exit_tree() -> void:
	stop()
	stream = null
