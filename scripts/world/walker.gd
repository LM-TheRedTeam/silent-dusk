class_name SDWalker
extends Node2D
## First infected encounter: a quiet crouched passer can avoid its frontal attention.
signal struck
signal spotted
enum State {IDLE, INVESTIGATE, CHASE, SEARCH}
var state: State = State.IDLE
var facing: int = -1
var suspicion: float = 0.0
var cooldown: float = 0.0
var lost: float = 0.0
var origin: float
var actor: AnimatedSprite2D
var groan: AudioStreamPlayer2D

func _ready() -> void:
	origin = position.x
	actor = AnimatedSprite2D.new()
	actor.position = Vector2(0, -58)
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"walk")
	frames.set_animation_speed(&"walk", 6.0)
	frames.set_animation_loop(&"walk", true)
	var atlas: Texture2D = preload("res://assets/characters/walker_atlas.png")
	for i: int in range(8):
		var cell: AtlasTexture = AtlasTexture.new()
		cell.atlas = atlas
		cell.region = Rect2(i * 128, 0, 128, 128)
		frames.add_frame(&"walk", cell)
	actor.sprite_frames = frames
	add_child(actor)
	actor.flip_h = true
	groan = AudioStreamPlayer2D.new()
	groan.stream = preload("res://audio/voice/cues/male_older/cue_3.ogg")
	groan.pitch_scale = 0.57
	groan.volume_db = -12.0
	groan.max_distance = 420.0
	add_child(groan)
	actor.frame = 0

func tick(delta: float, player: MinhController, crouched: bool) -> void:
	var dx: float = player.global_position.x - global_position.x
	var distance: float = absf(dx)
	var moving: float = absf(player.velocity.x)
	cooldown = maxf(0.0, cooldown - delta)
	var heard: bool = (moving > 165.0 and distance < 260.0) or (moving > 90.0 and distance < 115.0)
	var seen: bool = not crouched and signf(dx) == float(facing) and distance < 190.0
	if state != State.CHASE:
		if heard or seen:
			suspicion = minf(1.0, suspicion + delta * (4.0 if heard else 2.7))
			state = State.INVESTIGATE
			facing = 1 if dx > 0.0 else -1
			if suspicion >= 0.75:
				state = State.CHASE
				lost = 0.0
				groan.play()
				spotted.emit()
		else:
			suspicion = maxf(0.0, suspicion - delta * 1.8)
			if suspicion <= 0.0:
				state = State.IDLE
	else:
		if distance > 310.0:
			lost += delta
			if lost >= 1.7:
				state = State.SEARCH
				suspicion = 0.0
				lost = 0.0
		else:
			lost = 0.0
			facing = 1 if dx > 0.0 else -1
			if distance > 24.0:
				position.x = clampf(position.x + float(facing) * 91.0 * delta, 730.0, 1335.0)
			elif cooldown <= 0.0:
				cooldown = 1.6
				struck.emit()
	if state == State.SEARCH:
		position.x = move_toward(position.x, origin, 34.0 * delta)
		if absf(position.x-origin) < 2.0:
			state = State.IDLE
	actor.flip_h = facing < 0
	if state == State.CHASE or state == State.SEARCH:
		if not actor.is_playing(): actor.play(&"walk")
	else:
		actor.pause()
