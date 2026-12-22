extends Node2D
## Tiny animated dust motes in the two backlit windows; no full-screen fog wash.
var elapsed: float = 0.0
var particles: Array[Vector3] = []

func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2032
	for center: float in [398.0, 1140.0]:
		for i: int in range(25):
			particles.append(Vector3(center+rng.randf_range(-120, 145), rng.randf_range(125, 410), rng.randf_range(0, TAU)))

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	for p: Vector3 in particles:
		var offset: Vector2 = Vector2(sin(elapsed * 0.19 + p.z)*18.0, fposmod(p.y - 125.0 - elapsed * 3.0, 285.0)+125.0)
		var alpha: float = 0.12 + 0.19 * (0.5 + 0.5*sin(elapsed*0.7+p.z))
		draw_rect(Rect2(Vector2(roundf(p.x+offset.x), roundf(offset.y)), Vector2(1, 1)), Color(1.0, 0.83, 0.57, alpha))
