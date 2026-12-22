class_name SDVoicePlayer
extends AudioStreamPlayer
## Original non-language speech cues. Localized text carries the meaning.
const PROFILES: Array[StringName] = [&"minh", &"male_young", &"male_older", &"female_young", &"female_older", &"child"]
const MINH_LINES: Dictionary = {&"INTRO": 1, &"MINH_RECEIPT": 2, &"MINH_REPAIR": 3, &"MINH_MEDICINE": 1, &"MINH_MEAL": 2}

func play_line(key: StringName) -> bool:
	# A line selects a short emotional cue, never synthesized English dialogue.
	stop()
	if not MINH_LINES.has(key):
		return false
	return play_profile(&"minh", int(MINH_LINES[key]))

func play_profile(profile: StringName, variant: int = 1) -> bool:
	stop()
	if profile not in PROFILES or variant < 1 or variant > 3:
		return false
	var path: String = "res://audio/voice/cues/%s/cue_%d.ogg" % [profile, variant]
	if not ResourceLoader.exists(path, "AudioStream"):
		return false
	stream = load(path) as AudioStream
	if stream == null:
		return false
	volume_db = -9.0
	play()
	return true
