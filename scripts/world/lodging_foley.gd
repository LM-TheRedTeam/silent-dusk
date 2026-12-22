class_name SDLodgingFoley
extends AudioStreamPlayer
## Short original procedural impact/creak cues; no recordings and no runtime files.
var floor_step: AudioStreamWAV
var road_step: AudioStreamWAV
var door: AudioStreamWAV
var elapsed: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 14032
	floor_step = _make(0.13, 95.0, 0.25, false)
	road_step = _make(0.18, 68.0, 0.58, false)
	door = _make(0.31, 118.0, 0.32, true)
	volume_db = -23.0

func _make(duration: float, frequency: float, noise: float, creak: bool) -> AudioStreamWAV:
	var rate: int = 16000
	var count: int = int(duration * rate)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var filtered: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / rate
		var fraction: float = t / duration
		filtered = lerpf(filtered, rng.randf_range(-1.0, 1.0), 0.24)
		var envelope: float = minf(fraction * 35.0, 1.0) * pow(1.0 - fraction, 2.5)
		var tone: float = sin(TAU * frequency * t) * 0.25
		if creak:
			tone += sin(TAU * (460.0 - 210.0 * fraction) * t) * 0.11
		var wave: float = (tone + filtered * noise) * envelope
		data.encode_s16(i * 2, int(clampf(wave, -1.0, 1.0) * 32767))
	var result: AudioStreamWAV = AudioStreamWAV.new()
	result.format = AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate = rate
	result.data = data
	return result

func step(delta: float, speed: float, indoor: bool, crouched: bool) -> bool:
	if speed < 10.0:
		elapsed = 0.0
		return false
	elapsed += delta
	var interval: float = 0.56 if crouched else (0.27 if speed > 165.0 else 0.40)
	if elapsed >= interval:
		elapsed = 0.0
		stream = floor_step if indoor else road_step
		pitch_scale = rng.randf_range(0.9, 1.12)
		volume_db = -30.0 if crouched else (-20.0 if speed > 165.0 else -24.0)
		play()
		return true
	return false

func open_door() -> void:
	stream = door
	pitch_scale = 1.0
	volume_db = -18.0
	play()
