class_name SDWalker
extends Node2D
## Perception is local: sound samples and last visible position, never omniscient pursuit.
signal struck
signal spotted
enum State {IDLE, INVESTIGATE, CHASE, SEARCH, PATROL, ATTACK}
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
const COVER_MASK: int = 4
const WALK_SPEED: float = 35.0
const CHASE_SPEED: float = 105.0

func _ready() -> void:
	origin = position.x
	last_known = origin
	patrol_target = origin + 95.0
	var shadow: Sprite2D = Sprite2D.new()
	shadow.texture = preload("res://assets/lighting/contact_shadow.png")
	shadow.position = Vector2(0, -1)
	add_child(shadow)
	actor = AnimatedSprite2D.new()
	actor.position = Vector2(0, -58)
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	var atlas: Texture2D = preload("res://assets/characters/walker_polished.png")
	for row: int in range(3):
		var names: Array[StringName] = [&"walk", &"idle", &"attack"]
		var counts: Array[int] = [8, 4, 6]
		var rates: Array[float] = [6.0, 2.5, 10.0]
		var key: StringName = names[row]
		frames.add_animation(key)
		frames.set_animation_speed(key, rates[row])
		frames.set_animation_loop(key, row != 2)
		for i: int in range(counts[row]):
			var cell: AtlasTexture = AtlasTexture.new()
			cell.atlas = atlas
			cell.region = Rect2(i * 128, row * 128, 128, 128)
			frames.add_frame(key, cell)
	actor.sprite_frames = frames
	add_child(actor)
	actor.play(&"idle")
	groan = AudioStreamPlayer2D.new()
	groan.stream = preload("res://audio/voice/cues/male_older/cue_3.ogg")
	groan.pitch_scale = 0.57
	groan.volume_db = -12.0
	groan.max_distance = 490.0
	add_child(groan)

func _clear_path(start: Vector2, end: Vector2) -> bool:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start, end, COVER_MASK)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func can_see(player: MinhController, crouched: bool) -> bool:
	var dx: float = player.global_position.x - global_position.x
	var distance: float = absf(dx)
	var max_range: float = 118.0 if crouched else 235.0
	if player.flashlight_enabled and signf(dx) != float(player.facing):
		max_range += 100.0
	if state == State.CHASE:
		max_range += 45.0
	if distance > max_range or (distance > 31.0 and signf(dx) != float(facing)):
		return false
	return _clear_path(global_position + Vector2(0, -94), player.global_position + Vector2(0, -48 if crouched else -86))

func hear_noise(source: Vector2, radius: float) -> bool:
	var blocked: bool = not _clear_path(global_position + Vector2(0, -65), source + Vector2(0, -18))
	var effective: float = radius * (0.56 if blocked else 1.0)
	if global_position.distance_to(source) > effective:
		return false
	last_known = source.x
	unheard = 0.0
	if state != State.CHASE and state != State.ATTACK:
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

func _advance(target: float, speed: float, delta: float) -> bool:
	target = clampf(target, 720.0, 1370.0)
	var diff: float = target - global_position.x
	if absf(diff) < 4.0:
		return false
	facing = 1 if diff > 0.0 else -1
	position.x = move_toward(position.x, target, speed * delta)
	return true

func tick(delta: float, player: MinhController, crouched: bool) -> void:
	state_time += delta
	unheard += delta
	cooldown = maxf(0.0, cooldown - delta)
	var distance: float = absf(player.global_position.x - global_position.x)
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
				patrol_target = origin + 95.0 if facing > 0 else origin - 75.0
				_enter(State.PATROL)
		State.PATROL:
			walking = _advance(patrol_target, WALK_SPEED, delta)
			if not walking:
				facing = -facing
				_enter(State.IDLE)
		State.INVESTIGATE:
			walking = _advance(last_known, 54.0, delta) if absf(last_known-global_position.x) > 28.0 else false
			if unheard > 1.65 and not walking:
				_enter(State.SEARCH)
		State.CHASE:
			if visible and distance < 38.0 and cooldown <= 0.0:
				facing = 1 if player.global_position.x > global_position.x else -1
				_enter(State.ATTACK)
			elif unheard > 1.25 and absf(last_known-global_position.x) < 12.0:
				_enter(State.SEARCH)
			elif unheard > 3.0:
				_enter(State.SEARCH)
			elif absf(last_known-global_position.x) > 26.0:
				walking = _advance(last_known, CHASE_SPEED, delta)
		State.SEARCH:
			if state_time < 1.8:
				walking = _advance(last_known + (46.0 if state_time < 0.9 else -42.0), 38.0, delta)
			elif state_time < 3.2:
				facing = 1 if state_time < 2.5 else -1
			else:
				walking = _advance(origin, WALK_SPEED, delta)
				if not walking:
					_enter(State.IDLE)
		State.ATTACK:
			# Commit to the telegraph: a dodge during wind-up really avoids damage.
			if state_time >= 0.30 and not attack_hit:
				attack_hit = true
				if distance <= 48.0 and signf(player.global_position.x-global_position.x) == float(facing) and visible:
					struck.emit()
			if state_time >= 0.70:
				cooldown = 0.65
				_enter(State.CHASE if unheard < 1.25 else State.SEARCH)
	actor.flip_h = facing < 0
	if state != State.ATTACK:
		var animation: StringName = &"walk" if walking else &"idle"
		if actor.animation != animation:
			actor.play(animation)
		actor.speed_scale = 1.6 if state == State.CHASE else 0.85
	else:
		actor.speed_scale = 1.0
