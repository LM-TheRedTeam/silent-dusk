extends Node2D
## Decorative layer only: no input, gameplay state or menu navigation.

const ART: Texture2D = preload("res://assets/ui/menu_sunset.webp")
const ATLAS: Texture2D = preload("res://assets/characters/minh_atlas.png")
const CYCLE: float = 11.0
var elapsed: float = 3.6
var walker: AnimatedSprite2D
var backdrop: Sprite2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop = Sprite2D.new()
	backdrop.texture = ART
	backdrop.position = Vector2(480, 270)
	backdrop.scale = Vector2(1.025, 1.025)
	add_child(backdrop)
	backdrop.show_behind_parent = true
	walker = AnimatedSprite2D.new()
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"walk")
	frames.set_animation_loop(&"walk", true)
	frames.set_animation_speed(&"walk", 8.8)
	for i: int in range(8):
		var frame_texture: AtlasTexture = AtlasTexture.new()
		frame_texture.atlas = ATLAS
		frame_texture.region = Rect2(i * 128, 128, 128, 128)
		frames.add_frame(&"walk", frame_texture)
	walker.sprite_frames = frames
	walker.scale = Vector2(0.89, 0.89)
	add_child(walker)
	walker.play(&"walk")
	_update_scene()

func _process(delta: float) -> void:
	elapsed += delta
	_update_scene()

func _update_scene() -> void:
	var phase: float = fposmod(elapsed, CYCLE) / CYCLE
	var fade: float = smoothstep(0.0, 0.13, phase) * (1.0 - smoothstep(0.86, 1.0, phase))
	walker.position = Vector2(roundf(475.0 + 457.0 * phase), 404.0)
	# Warm rim tint integrates the gameplay sprite into the gold-hour scene.
	walker.modulate = Color(1.0, 0.80, 0.61, fade)
	backdrop.position.x = roundf(480.0 + sin(elapsed * 0.12) * 8.0)
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(walker):
		return
	var foot: Vector2 = walker.position + Vector2(0, 51)
	var a: float = walker.modulate.a
	draw_colored_polygon(PackedVector2Array([
		foot + Vector2(-18, -1), foot + Vector2(9, -2),
		foot + Vector2(-57, 12), foot + Vector2(-93, 12)
	]), Color(0.07, 0.08, 0.14, a * 0.34))
	# Subtle drifting dust; pixel-aligned, bounded work, no gameplay effects.
	for i: int in range(28):
		var x: float = fposmod(float(i * 79) + elapsed * (4.0 + float(i % 4)), 590.0) + 370.0
		var y: float = 165.0 + fposmod(float(i * 47) + sin(elapsed * 0.45 + i) * 6.0, 320.0)
		var alpha: float = 0.14 + (sin(elapsed * 0.8 + i) + 1.0) * 0.12
		draw_rect(Rect2(roundf(x), roundf(y), 1 if i % 3 else 2, 1), Color(1.0, 0.73, 0.38, alpha))
