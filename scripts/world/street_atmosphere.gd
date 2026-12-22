class_name SDStreetAtmosphere
extends Node2D
## World-space, low-cost rain ripples on the road. Camera motion does not move their world positions.
const POP_COUNT: int = 60
const PERIOD: float = 1.8
var positions: PackedVector2Array = PackedVector2Array()
var phase_offsets: PackedFloat32Array = PackedFloat32Array()
var elapsed: float = 0.0
var active: bool = false

func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 32020
	var width: float = float((get_parent() as SDLocation).world_width)
	for i: int in range(POP_COUNT):
		positions.append(Vector2((float(i)+rng.randf())/POP_COUNT*width,rng.randf_range(446.0,473.0)))
		phase_offsets.append(rng.randf_range(0.0,PERIOD))
	queue_redraw()

func set_rain_enabled(value: bool) -> void:
	active = value
	if not value:
		elapsed = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if not active:
		return
	elapsed = fposmod(elapsed+delta,PERIOD)
	queue_redraw()

func _draw() -> void:
	if not active:
		return
	for i: int in range(positions.size()):
		var age: float = fposmod(elapsed+phase_offsets[i],PERIOD)
		if age > 0.48:
			continue
		var p: float = age/0.48
		var radius: float = 1.0+5.0*p
		draw_set_transform(positions[i],0.0,Vector2(1.0,0.33))
		draw_arc(Vector2.ZERO,radius,0.0,TAU,12,Color(0.86,0.77,0.70,0.24*(1.0-p)),1.0)
	draw_set_transform(Vector2.ZERO)
