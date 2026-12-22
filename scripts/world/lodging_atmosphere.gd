extends Node2D
## Tiny animated dust motes in the two backlit windows; no full-screen fog wash.
@export var window_centers: PackedFloat32Array = PackedFloat32Array([398.0, 1140.0])
var elapsed: float = 0.0
var lights: Array[PointLight2D] = []
var base_energies: Array[float] = []
var particles: Array[Vector3] = []

func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2032
	for node: Node in get_parent().get_children():
		if node is PointLight2D:
			lights.append(node as PointLight2D)
			base_energies.append((node as PointLight2D).energy)
	for center: float in window_centers:
		for i: int in range(25):
			particles.append(Vector3(center+rng.randf_range(-120, 145), rng.randf_range(125, 410), rng.randf_range(0, TAU)))

func _process(delta: float) -> void:
	elapsed += delta
	for i: int in range(lights.size()):
		lights[i].energy = base_energies[i] * (1.0 + 0.034*sin(elapsed*0.85+i*1.7)+0.012*sin(elapsed*5.1+i))
	queue_redraw()

func _draw() -> void:
	for p: Vector3 in particles:
		var offset: Vector2 = Vector2(sin(elapsed * 0.19 + p.z)*18.0, fposmod(p.y - 125.0 - elapsed * 3.0, 285.0)+125.0)
		var alpha: float = 0.12 + 0.19 * (0.5 + 0.5*sin(elapsed*0.7+p.z))
		draw_rect(Rect2(Vector2(roundf(p.x+offset.x), roundf(offset.y)), Vector2(1, 1)), Color(1.0, 0.83, 0.57, alpha))
