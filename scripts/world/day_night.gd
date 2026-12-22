class_name SDDayNight
extends CanvasModulate

const CYCLE_SECONDS: float = 270.0
var phase: float = 0.64
var interior: bool = true
var advancing: bool = true
var brightness: float = 1.0

func _process(delta: float) -> void:
	if advancing:
		phase = fposmod(phase + delta / CYCLE_SECONDS, 1.0)
	_update_light()

func _update_light() -> void:
	var daylight: float = clampf((sin((phase - 0.21) * TAU) + 0.45) / 1.45, 0.0, 1.0)
	var night: Color = Color(0.30, 0.39, 0.51)
	var dusk: Color = Color(0.72, 0.77, 0.82)
	var current: Color = night.lerp(dusk, daylight)
	if interior:
		current = current.lerp(Color(0.57, 0.60, 0.65), 0.50)
	color = Color(minf(current.r * brightness, 1.0), minf(current.g * brightness, 1.0), minf(current.b * brightness, 1.0))

func preview_next() -> void:
	phase = 0.84 if phase < 0.75 else 0.40
	_update_light()

func period_key() -> StringName:
	if phase >= 0.76 or phase <= 0.22:
		return &"NIGHT"
	return &"DAY" if phase < 0.59 else &"DUSK"
