class_name SDWeather
extends Node2D

const DROP_COUNT: int = 165
var drops: PackedVector2Array = PackedVector2Array()
var speeds: PackedFloat32Array = PackedFloat32Array()
var active: bool = true
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 2032
	for i: int in range(DROP_COUNT):
		drops.append(Vector2(rng.randf_range(0, 960), rng.randf_range(0, 540)))
		speeds.append(rng.randf_range(240, 540))

func _process(delta: float) -> void:
	if not active:
		queue_redraw()
		return
	for i: int in range(drops.size()):
		var p: Vector2 = drops[i] + Vector2(-speeds[i] * 0.19, speeds[i]) * delta
		if p.y > 558.0 or p.x < -20.0:
			p = Vector2(rng.randf_range(0, 1030), -20.0)
		drops[i] = p
	queue_redraw()

func _draw() -> void:
	if not active:
		return
	for i: int in range(drops.size()):
		var length: float = speeds[i] / 37.0
		draw_line(drops[i], drops[i] + Vector2(2.5, -length), Color(0.71, 0.82, 0.87, 0.20), 1.0)
