class_name SDWalker
extends Node2D
## Perception is local: sound samples and last visible position, never omniscient pursuit.
signal struck
signal spotted
enum State {IDLE, INVESTIGATE, CHASE, SEARCH, PATROL, ATTACK, STAGGER, DEAD}
var state: State = State.IDLE
var facing: int = 1
var suspicion: float = 0.0
var cooldown: float = 0.0
var origin: float
var last_known: float
var state_time: float = 0.0
var unheard: float = 10.0
var attack_hit: bool = false
var actor: AnimatedSprite2D
var groan: AudioStreamPlayer2D
var patrol_target: float
var health: int = 100
var knockback: float = 0.0
var impact_audio: AudioStreamPlayer2D
var step_audio: AudioStreamPlayer2D
var step_clock: float = 0.0
var impact_hold: float = 0.0
var actor_scale: float = 1.0
var contact_shadow: Sprite2D
const COVER_MASK: int = 4
@export var runner: bool = false
@export var patrol_min: float = 720.0
@export var patrol_max: float = 1370.0
const WALK_SPEED: float = 35.0
const CHASE_SPEED: float = 105.0

func _ready() -> void:
	origin = position.x
	last_known = origin
	patrol_target = origin + 95.0
	var shadow: Sprite2D = Sprite2D.new()
	contact_shadow = shadow
	shadow.texture = preload("res://assets/lighting/contact_shadow.png")
	shadow.position = Vector2(0, -1)
	shadow.scale = Vector2(1.3, 1.0)
	add_child(shadow)
	actor = AnimatedSprite2D.new()
	actor.position = Vector2(0, SDActorFrames.OFFSET)
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames: SpriteFrames = SDActorFrames.infected_frames(runner)
	actor.sprite_frames = frames
	add_child(actor)
	actor.play(&"idle")
	groan = AudioStreamPlayer2D.new()
	groan.stream = preload("res://audio/voice/cues/male_older/cue_3.ogg")
	groan.pitch_scale = 0.57
	groan.volume_db = -12.0
	groan.max_distance = 490.0
	add_child(groan)
	impact_audio = AudioStreamPlayer2D.new()
	impact_audio.stream = preload("res://audio/foley/impact.wav")
	impact_audio.volume_db = -15.0
	impact_audio.max_distance = 430.0
	add_child(impact_audio)
	groan.attenuation = 1.4
	step_audio = AudioStreamPlayer2D.new()
	step_audio.stream = preload("res://audio/foley/impact.wav")
	step_audio.pitch_scale = 1.45
	step_audio.volume_db = -28.0
	step_audio.max_distance = 320.0
	step_audio.attenuation = 1.6
	add_child(step_audio)

func configure_actor_scale(value: float) -> void:
	actor_scale = value
	actor.scale = Vector2.ONE * value
	actor.position.y = SDActorFrames.OFFSET * value
	contact_shadow.scale = Vector2(1.3,1.0) * value
	patrol_target = origin + 95.0 * value

func _clear_path(start: Vector2, end: Vector2) -> bool:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start, end, COVER_MASK)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func can_see(player: MinhController, crouched: bool) -> bool:
	if state == State.DEAD:
		return false
	var dx: float = player.global_position.x - global_position.x
	var distance: float = absf(dx) / actor_scale
	var max_range: float = 118.0 if crouched else 235.0
	if player.flashlight_enabled and signf(dx) != float(player.facing):
		max_range += 100.0
	if state == State.CHASE:
		max_range += 45.0
	if distance > max_range or (distance > 31.0 and signf(dx) != float(facing)):
		return false
	return _clear_path(global_position + Vector2(0, -125)*actor_scale, player.global_position + Vector2(0, -58 if crouched else -125)*actor_scale)

func hear_noise(source: Vector2, radius: float) -> bool:
	if state == State.DEAD:
		return false
	var blocked: bool = not _clear_path(global_position + Vector2(0, -65)*actor_scale, source + Vector2(0, -18)*actor_scale)
	var effective: float = radius * actor_scale * (0.56 if blocked else 1.0)
	if global_position.distance_to(source) > effective:
		return false
	last_known = source.x
	unheard = 0.0
	if state not in [State.CHASE, State.ATTACK, State.STAGGER]:
		suspicion = maxf(suspicion, 0.36)
		_enter(State.INVESTIGATE)
	return true

func _enter(next: State) -> void:
	if state == next:
		return
	state = next
	state_time = 0.0
	if next == State.CHASE:
		groan.play()
		spotted.emit()
	elif next == State.ATTACK:
		attack_hit = false
		actor.play(&"attack")
	elif next == State.SEARCH:
		suspicion = 0.0

func receive_impact(damage: int, direction: int, distance: float) -> void:
	if state == State.DEAD:
		return
	health = maxi(0, health-damage)
	knockback = float(direction)*distance*actor_scale
	state_time = 0.0
	state = State.DEAD if health <= 0 else State.STAGGER
	actor.play(&"fall" if state == State.DEAD else &"hurt")
	impact_hold = 0.055
	actor.speed_scale = 0.0
	actor.modulate = Color(1.18,0.85,0.76)
	var flash: Tween = create_tween()
	flash.tween_property(actor,"modulate",Color.WHITE,0.14)
	groan.stop()
	impact_audio.play()

func restore_corpse() -> void:
	impact_hold = 0.0
	actor.speed_scale = 1.0
	actor.flip_h = facing < 0
	health = 0
	state = State.DEAD
	actor.play(&"fall")
	actor.set_frame_and_progress(7, 1.0)
	actor.pause()

func _advance(target: float, speed: float, delta: float) -> bool:
	target = clampf(target, patrol_min, patrol_max)
	var diff: float = target - global_position.x
	if absf(diff) < 4.0 * actor_scale:
		return false
	facing = 1 if diff > 0.0 else -1
	position.x = move_toward(position.x, target, speed * delta * actor_scale)
	return true

func tick(delta: float, player: MinhController, crouched: bool) -> void:
	state_time += delta
	if impact_hold > 0.0:
		impact_hold = maxf(0.0,impact_hold-delta)
		if impact_hold == 0.0: actor.speed_scale = 1.0
	if state in [State.STAGGER, State.DEAD]:
		var step: float = knockback * minf(1.0, delta*9.0)
		position.x = clampf(position.x+step, patrol_min, patrol_max)
		knockback -= step
		if state == State.STAGGER and state_time >= 0.53:
			cooldown = maxf(cooldown, 0.25)
			_enter(State.CHASE)
		return
	unheard += delta
	cooldown = maxf(0.0, cooldown - delta)
	var distance: float = absf(player.global_position.x - global_position.x) / actor_scale
	var visible: bool = can_see(player, crouched)
	var walking: bool = false
	if visible:
		last_known = player.global_position.x
		unheard = 0.0
		suspicion = minf(1.0, suspicion + delta * (4.8 if distance < 45.0 else (2.2 if crouched else 3.4)))
		if suspicion >= 0.78 and state not in [State.CHASE, State.ATTACK]:
			_enter(State.CHASE)
		elif state in [State.IDLE, State.PATROL, State.SEARCH]:
			_enter(State.INVESTIGATE)
	elif state not in [State.CHASE, State.ATTACK]:
		suspicion = maxf(0.0, suspicion - delta * 0.45)
	match state:
		State.IDLE:
			if state_time > 3.2:
				patrol_target = origin + 95.0 * actor_scale if facing > 0 else origin - 75.0 * actor_scale
				_enter(State.PATROL)
		State.PATROL:
			walking = _advance(patrol_target, WALK_SPEED, delta)
			if not walking:
				facing = -facing
				_enter(State.IDLE)
		State.INVESTIGATE:
			walking = _advance(last_known, 54.0, delta) if absf(last_known-global_position.x) > 28.0 * actor_scale else false
			if unheard > 1.65 and not walking:
				_enter(State.SEARCH)
		State.CHASE:
			if visible and distance < 38.0 and cooldown <= 0.0:
				facing = 1 if player.global_position.x > global_position.x else -1
				_enter(State.ATTACK)
			elif unheard > 1.25 and absf(last_known-global_position.x) < 12.0 * actor_scale:
				_enter(State.SEARCH)
			elif unheard > 3.0:
				_enter(State.SEARCH)
			elif absf(last_known-global_position.x) > 26.0 * actor_scale:
				walking = _advance(last_known, 155.0 if runner else CHASE_SPEED, delta)
		State.SEARCH:
			if state_time < 1.8:
				walking = _advance(last_known + (46.0 if state_time < 0.9 else -42.0) * actor_scale, 38.0, delta)
			elif state_time < 3.2:
				facing = 1 if state_time < 2.5 else -1
			else:
				walking = _advance(origin, WALK_SPEED, delta)
				if not walking:
					_enter(State.IDLE)
		State.ATTACK:
			# Commit to the telegraph: a dodge during wind-up really avoids damage.
			if state_time >= (0.24 if runner else 0.30) and not attack_hit:
				attack_hit = true
				if distance <= 66.0 and signf(player.global_position.x-global_position.x) == float(facing) and visible:
					struck.emit()
			if state_time >= (0.60 if runner else 0.70):
				cooldown = 0.55 if runner else 0.65
				_enter(State.CHASE if unheard < 1.25 else State.SEARCH)
	if walking:
		step_clock += delta
		if step_clock >= (0.43 if state == State.CHASE else 0.67):
			step_clock = 0.0
			step_audio.play()
	else:
		step_clock = 0.0
	actor.flip_h = facing < 0
	if state != State.ATTACK:
		var animation: StringName = &"walk" if walking else &"idle"
		if actor.animation != animation:
			actor.play(animation)
		actor.speed_scale = (2.0 if runner else 1.6) if state == State.CHASE else 0.85
	else:
		actor.speed_scale = 1.0
