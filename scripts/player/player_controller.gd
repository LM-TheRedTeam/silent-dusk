class_name MinhController
extends CharacterBody2D

const WALK_SPEED: float = 126.0
const RUN_SPEED: float = 225.0
const CROUCH_SPEED: float = 67.0
const GRAVITY: float = 1250.0
const STAND_HEIGHT: float = 155.0
const CROUCH_HEIGHT: float = 118.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var torch: PointLight2D = $Flashlight
var facing: int = 1
var input_enabled: bool = true
var interacting: float = 0.0
var interaction_pose: StringName = &"interact"
var gait_phase: float = 0.0
var footfall: bool = false
const GAIT_LENGTHS: Dictionary = {&"walk": 112.0, &"run": 152.0, &"crouch": 82.0}
var flashlight_enabled: bool = false
var look_ahead: float = 0.0
var hurt_timer: float = 0.0
var combat_pose: StringName = &""
var dodge_timer: float = 0.0
var pipe_swing: bool = false
var impact_hold: float = 0.0
var pipe_art: Node2D
var actor_scale: float = 1.0
var contact_shadow: Sprite2D

func _ready() -> void:
	var frames: SpriteFrames = SDActorFrames.minh_frames()
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	var shadow: Sprite2D = Sprite2D.new()
	contact_shadow = shadow
	shadow.texture = preload("res://assets/lighting/contact_shadow.png")
	shadow.position = Vector2(0, -1)
	shadow.scale = Vector2(1.30,1.0)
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

func _physics_process(delta: float) -> void:
	var direction: float = Input.get_axis("move_left", "move_right") if input_enabled else 0.0
	var crouch: bool = input_enabled and interacting <= 0.0 and Input.is_action_pressed("crouch")
	var body: CollisionShape2D = $CollisionShape2D
	var shape: RectangleShape2D = body.shape as RectangleShape2D
	var height: float = (CROUCH_HEIGHT if crouch else STAND_HEIGHT) * actor_scale
	shape.size = Vector2(42.0 * actor_scale,height)
	body.position.y = -height/2.0
	var run: bool = input_enabled and Input.is_action_pressed("sprint") and not crouch
	var speed: float = (CROUCH_SPEED if crouch else (RUN_SPEED if run else WALK_SPEED)) * actor_scale
	impact_hold = maxf(0.0,impact_hold-delta)
	interacting = maxf(0.0, interacting - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	if interacting > 0.0 or hurt_timer > 0.0 or not combat_pose.is_empty():
		direction = 0.0
	# Brake before reversing; never flip a moving sprite against its displacement.
	var opposite: bool = direction * velocity.x < 0.0
	var target_speed: float = 0.0 if opposite else direction * speed
	var acceleration: float = 1550.0 if opposite else (850.0 if direction != 0.0 else 1250.0)
	velocity.x = move_toward(velocity.x, target_speed, acceleration * delta * actor_scale)
	if interacting > 0.0:
		velocity.x = 0.0
	if combat_pose == &"dodge" and dodge_timer > 0.0 and input_enabled:
		velocity.x = -float(facing) * 290.0 * actor_scale
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	var before: Vector2 = position
	move_and_slide()
	var distance: float = absf(position.x-before.x)
	footfall = false
	if combat_pose != &"dodge" and interacting <= 0.0 and hurt_timer <= 0.0 and combat_pose.is_empty():
		if absf(velocity.x)>1.0:
			facing = 1 if velocity.x > 0 else -1
		elif absf(direction)>0.1:
			facing = 1 if direction > 0 else -1
	sprite.flip_h = facing < 0
	_refresh_torch()
	if hurt_timer > 0.0:
		_play(&"hurt")
	elif not combat_pose.is_empty():
		_play(combat_pose)
	elif interacting > 0.0:
		_play(interaction_pose)
	elif absf(velocity.x) > 8.0:
		_play(&"crouch" if crouch else (&"run" if run else &"walk"))
	elif crouch:
		_play(&"crouch_idle")
	else:
		_play(&"idle")
	pipe_art.visible = pipe_swing and combat_pose == &"punch"
	if pipe_art.visible:
		var progress: float = clampf(float(sprite.frame)/5.0,0.0,1.0)
		pipe_art.position = Vector2(float(facing)*(23.0+44.0*sin(PI*progress)),-112.0) * actor_scale
		pipe_art.rotation = float(facing)*lerpf(-1.1,0.9,progress)
		pipe_art.scale = Vector2(1.35*float(facing),1.35) * actor_scale
	sprite.speed_scale = 1.0
	if GAIT_LENGTHS.has(sprite.animation):
		# Advance by actual ground displacement, not input or wall-clock time.
		var previous: float = gait_phase
		var advance: float = distance / (float(GAIT_LENGTHS[sprite.animation])*actor_scale)
		footfall = floori((previous+advance)*2.0)>floori(previous*2.0)
		gait_phase = fposmod(previous+advance,1.0)
		var frame_position: float = gait_phase * sprite.sprite_frames.get_frame_count(sprite.animation)
		sprite.speed_scale = 0.0
		sprite.set_frame_and_progress(floori(frame_position),fposmod(frame_position,1.0))
	if impact_hold > 0.0:
		sprite.speed_scale = 0.0
	look_ahead = lerpf(look_ahead, float(facing) * 65.0 * actor_scale if absf(velocity.x) > 12.0 else 0.0, minf(delta * 4.0, 1.0))
	camera.offset.x = look_ahead

func _play(name: StringName) -> void:
	if sprite.animation != name:
		if not GAIT_LENGTHS.has(sprite.animation) and GAIT_LENGTHS.has(name):
			gait_phase = 0.0
		sprite.play(name)
	elif not sprite.is_playing() and sprite.sprite_frames.get_animation_loop(name):
		sprite.play(name)

func take_footfall() -> bool:
	var result: bool = footfall
	footfall = false
	return result

func begin_combat_pose(pose: StringName) -> void:
	combat_pose = pose
	sprite.speed_scale = 1.0
	dodge_timer = 0.25 if pose == &"dodge" else 0.0
	sprite.play(pose)

func play_hurt() -> void:
	hurt_timer = 0.36
	cancel_interaction()
	sprite.speed_scale = 1.0
	sprite.play(&"hurt")

func toggle_flashlight() -> void:
	flashlight_enabled = not flashlight_enabled
	_refresh_torch()

func _refresh_torch() -> void:
	torch.enabled = flashlight_enabled
	torch.rotation = 0.0 if facing > 0 else PI
	torch.position.x = 12.0 * facing * actor_scale

func play_interaction(pose: StringName = &"interact", target_x: float = INF) -> void:
	interaction_pose = pose
	interacting = 0.48
	velocity.x = 0.0
	if is_finite(target_x) and absf(target_x-global_position.x)>2.0:
		facing = 1 if target_x > global_position.x else -1
	sprite.flip_h = facing < 0
	sprite.speed_scale = 1.0
	sprite.stop()
	sprite.play(pose)

func cancel_interaction() -> void:
	interacting = 0.0
	interaction_pose = &"interact"


## Preserve foot pivot, collider and light reach as the area unit changes.
func configure_actor_scale(value: float) -> void:
	actor_scale = value
	sprite.scale = Vector2.ONE * value
	sprite.position.y = SDActorFrames.OFFSET * value
	contact_shadow.scale = Vector2(1.30,1.0) * value
	torch.position.y = -110.0 * value
	torch.texture_scale = value
	torch.offset = Vector2(228,0) * value
	var body: CollisionShape2D = $CollisionShape2D
	(body.shape as RectangleShape2D).size = Vector2(42.0, STAND_HEIGHT) * value
	body.position.y = -STAND_HEIGHT * value / 2.0
	_refresh_torch()

func logical_speed() -> float:
	return absf(velocity.x) / actor_scale

func configure_camera(width: int, top: int = 0) -> void:
	camera.limit_left = 0
	camera.limit_right = width
	camera.limit_top = top
	camera.limit_bottom = top + 540
	camera.position.y = -158.0 + top
	camera.zoom = Vector2.ONE
	camera.offset = Vector2.ZERO
	look_ahead = 0.0
	camera.reset_smoothing()
