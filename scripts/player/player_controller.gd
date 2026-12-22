class_name MinhController
extends CharacterBody2D

const WALK_SPEED: float = 126.0
const RUN_SPEED: float = 225.0
const CROUCH_SPEED: float = 67.0
const GRAVITY: float = 1250.0
const FRAME_SIZE: Vector2i = Vector2i(128, 128)
const ATLAS: Texture2D = preload("res://assets/characters/minh_combat.png")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var torch: PointLight2D = $Flashlight
var facing: int = 1
var input_enabled: bool = true
var interacting: float = 0.0
var flashlight_enabled: bool = false
var look_ahead: float = 0.0
var hurt_timer: float = 0.0
var combat_pose: StringName = &""
var dodge_timer: float = 0.0
var pipe_swing: bool = false
var pipe_art: Node2D

func _ready() -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation("default")
	_add_animation(frames, &"idle", 0, 4, 3.0, true)
	_add_animation(frames, &"walk", 1, 8, 8.8, true)
	_add_animation(frames, &"run", 2, 8, 13.0, true)
	_add_animation(frames, &"crouch", 3, 6, 7.0, true)
	_add_animation(frames, &"interact", 4, 4, 9.0, false)
	_add_animation(frames, &"crouch_idle", 5, 4, 3.0, true)
	_add_animation(frames, &"hurt", 6, 6, 13.0, false)
	_add_animation(frames, &"punch", 7, 6, 10.0, false)
	_add_animation(frames, &"push", 8, 6, 10.0, false)
	_add_animation(frames, &"dodge", 9, 6, 12.0, false)
	var shadow: Sprite2D = Sprite2D.new()
	shadow.texture = preload("res://assets/lighting/contact_shadow.png")
	shadow.position = Vector2(0, -1)
	shadow.z_index = -1
	add_child(shadow)
	sprite.sprite_frames = frames
	sprite.play(&"idle")
	pipe_art = Node2D.new()
	pipe_art.set_script(preload("res://scripts/world/pipe_art.gd"))
	pipe_art.z_index = 1
	add_child(pipe_art)
	pipe_art.hide()
	_refresh_torch()

func _add_animation(frames: SpriteFrames, name: StringName, row: int, count: int, fps: float, loop: bool) -> void:
	frames.add_animation(name)
	frames.set_animation_speed(name, fps)
	frames.set_animation_loop(name, loop)
	for i: int in range(count):
		var texture: AtlasTexture = AtlasTexture.new()
		texture.atlas = ATLAS
		texture.region = Rect2(i * FRAME_SIZE.x, row * FRAME_SIZE.y, FRAME_SIZE.x, FRAME_SIZE.y)
		frames.add_frame(name, texture)

func _physics_process(delta: float) -> void:
	var direction: float = Input.get_axis("move_left", "move_right") if input_enabled else 0.0
	var crouch: bool = input_enabled and Input.is_action_pressed("crouch")
	var run: bool = input_enabled and Input.is_action_pressed("sprint") and not crouch
	var speed: float = CROUCH_SPEED if crouch else (RUN_SPEED if run else WALK_SPEED)
	interacting = maxf(0.0, interacting - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	if interacting > 0.0 or hurt_timer > 0.0 or not combat_pose.is_empty():
		direction = 0.0
	velocity.x = move_toward(velocity.x, direction * speed, (850.0 if direction != 0.0 else 1250.0) * delta)
	if combat_pose == &"dodge" and dodge_timer > 0.0 and input_enabled:
		velocity.x = -float(facing) * 290.0
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if absf(direction) > 0.1:
		facing = 1 if direction > 0 else -1
	sprite.flip_h = facing < 0
	_refresh_torch()
	if hurt_timer > 0.0:
		_play(&"hurt")
	elif not combat_pose.is_empty():
		_play(combat_pose)
	elif interacting > 0.0:
		_play(&"interact")
	elif absf(velocity.x) > 8.0:
		_play(&"crouch" if crouch else (&"run" if run else &"walk"))
	elif crouch:
		_play(&"crouch_idle")
	else:
		_play(&"idle")
	pipe_art.visible = pipe_swing and combat_pose == &"punch"
	if pipe_art.visible:
		var progress: float = clampf(float(sprite.frame)/5.0,0.0,1.0)
		pipe_art.position = Vector2(float(facing)*(18.0+22.0*sin(PI*progress)),-80.0)
		pipe_art.rotation = float(facing)*lerpf(-1.1,0.9,progress)
		pipe_art.scale.x = float(facing)
	sprite.speed_scale = clampf(absf(velocity.x) / speed, 0.45, 1.15) if sprite.animation in [&"walk", &"run", &"crouch"] else 1.0
	look_ahead = lerpf(look_ahead, float(facing) * 65.0 if absf(velocity.x) > 12.0 else 0.0, minf(delta * 4.0, 1.0))
	camera.offset.x = look_ahead

func _play(name: StringName) -> void:
	if sprite.animation != name:
		var gait: Array[StringName] = [&"walk", &"run", &"crouch"]
		var phase: float = (sprite.frame + sprite.frame_progress) / sprite.sprite_frames.get_frame_count(sprite.animation)
		var preserve: bool = sprite.animation in gait and name in gait
		sprite.play(name)
		if preserve:
			var target: float = phase * sprite.sprite_frames.get_frame_count(name)
			sprite.set_frame_and_progress(int(target), fposmod(target, 1.0))
	elif not sprite.is_playing() and name not in [&"hurt", &"interact", &"punch", &"push", &"dodge"]:
		sprite.play(name)

func begin_combat_pose(pose: StringName) -> void:
	combat_pose = pose
	dodge_timer = 0.25 if pose == &"dodge" else 0.0
	sprite.play(pose)

func play_hurt() -> void:
	hurt_timer = 0.36
	interacting = 0.0
	sprite.play(&"hurt")

func toggle_flashlight() -> void:
	flashlight_enabled = not flashlight_enabled
	_refresh_torch()

func _refresh_torch() -> void:
	torch.enabled = flashlight_enabled
	torch.rotation = 0.0 if facing > 0 else PI
	torch.position.x = 12.0 * facing

func play_interaction() -> void:
	interacting = 0.45
	sprite.stop()
	sprite.play(&"interact")

func configure_camera(width: int) -> void:
	camera.limit_left = 0
	camera.limit_right = width
	camera.limit_top = 0
	camera.limit_bottom = 540
	camera.offset = Vector2.ZERO
	look_ahead = 0.0
	camera.reset_smoothing()
