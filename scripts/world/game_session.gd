class_name SDSession
extends Node2D

const AREAS: Dictionary = {
	&"rental_room": preload("res://scenes/areas/rental_room.tscn"),
	&"street": preload("res://scenes/areas/street.tscn"),
	&"corridor": preload("res://scenes/areas/corridor.tscn"),
	&"room04": preload("res://scenes/areas/room04.tscn"),
	&"reception": preload("res://scenes/areas/reception.tscn")
}

@onready var area_host: Node2D = $AreaHost
@onready var player: MinhController = $Minh
@onready var lighting: SDDayNight = $Lighting
@onready var weather: SDWeather = $Weather/WeatherFX
@onready var hud: SDHUD = $HUD
@onready var ambience: SDAmbience = $Ambience
var area: SDLocation
var current_area_id: StringName
var transitioning: bool = false
var paused: bool = false
var evidence: SDEvidenceLog = SDEvidenceLog.new()
var voice: SDVoicePlayer = SDVoicePlayer.new()
var inventory: SDLodgingInventory = SDLodgingInventory.new()
var health: int = 100
var dead: bool = false
var wake: SDWakeSequence
var waking: bool = false
var walker: SDWalker
var warned: bool = false
var walker_memory: Dictionary = {}
var foley: SDLodgingFoley = SDLodgingFoley.new()
var combat: SDCombat = SDCombat.new()
var combat_audio: AudioStreamPlayer2D = AudioStreamPlayer2D.new()

func _ready() -> void:
	add_child(voice)
	add_child(foley)
	player.add_child(combat_audio)
	combat_audio.volume_db = -16.0
	combat_audio.max_distance = 380.0
	hud.resume_requested.connect(_toggle_pause)
	hud.retry_requested.connect(func() -> void: get_tree().reload_current_scene())
	hud.menu_requested.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn"))
	App.settings_changed.connect(_apply_atmosphere)
	change_area_now(&"rental_room", &"start")
	_begin_wake()

func change_area_now(id: StringName, spawn: StringName) -> bool:
	if not AREAS.has(id):
		return false
	if is_instance_valid(walker):
		walker_memory = {"x": walker.position.x, "state": walker.state, "facing": walker.facing, "last_known": walker.last_known, "health": walker.health}
	if is_instance_valid(area):
		area_host.remove_child(area)
		area.queue_free()
	var packed: PackedScene = AREAS[id] as PackedScene
	area = packed.instantiate() as SDLocation
	area_host.add_child(area)
	current_area_id = id
	walker = area.get_node_or_null("Walker") as SDWalker
	if walker != null:
		if not walker_memory.is_empty():
			walker.position.x = float(walker_memory["x"])
			walker.facing = int(walker_memory["facing"])
			walker.last_known = float(walker_memory.get("last_known", walker.position.x))
			walker.health = int(walker_memory.get("health", 100))
			if walker.health <= 0:
				walker.restore_corpse()
			else:
				walker.state = SDWalker.State.IDLE if int(walker_memory["state"]) == SDWalker.State.IDLE else SDWalker.State.SEARCH
		walker.struck.connect(_on_hit)
		walker.spotted.connect(func() -> void: hud.flash_status(tr("DANGER_ALERT")))
	for node: Node in area.get_node("Interactions").get_children():
		var point: SDInteraction = node as SDInteraction
		if point != null and not point.pickup_id.is_empty() and inventory.collected.has(point.pickup_id):
			point.hide()
	hud.status.text = ""
	hud.goal.text = tr("GOAL_TRUCK") if id == &"street" else tr("GOAL_SEARCH")
	player.global_position = area.spawn_point(spawn)
	player.velocity = Vector2.ZERO
	player.configure_camera(area.world_width)
	lighting.interior = area.interior
	_apply_atmosphere()
	hud.location.text = tr(area.location_key)
	return true

func _apply_atmosphere() -> void:
	lighting.brightness = App.brightness
	weather.active = App.rain_enabled and is_instance_valid(area) and not area.interior
	if is_instance_valid(area):
		ambience.set_exterior(not area.interior)

func _process(_delta: float) -> void:
	if not is_instance_valid(area):
		return
	hud.period.text = tr("STORY_DATE") + "  /  " + tr(lighting.period_key())
	if paused or transitioning or waking or dead or hud.note_open or hud.journal.visible or hud.bag.visible:
		hud.prompt.text = ""
		return
	var interaction: SDInteraction = area.nearest_interaction(player)
	hud.prompt.text = tr("PROMPT") % tr(interaction.prompt_key) if interaction != null else ""

func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if waking:
		if event.is_action_pressed("interact"):
			_finish_wake()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inventory") and not transitioning and not paused and combat.action == SDCombat.Action.NONE:
		_toggle_bag()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("bandage") and not transitioning and not paused and not hud.note_open and not hud.journal.visible:
		_use_bandage()
		get_viewport().set_input_as_handled()
		return
	if hud.bag.visible:
		if event.is_action_pressed("pause_game"):
			_toggle_bag()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("journal") and not transitioning and not paused and combat.action == SDCombat.Action.NONE:
		_toggle_journal()
		get_viewport().set_input_as_handled()
		return
	if hud.journal.visible:
		if event.is_action_pressed("pause_game"):
			_toggle_journal()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause_game"):
		if hud.note_open:
			_close_note()
		elif not transitioning:
			_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if paused or transitioning:
		return
	if not hud.note_open and event.is_action_pressed("punch"):
		start_combat(SDCombat.Action.PUNCH)
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("push"):
		start_combat(SDCombat.Action.PUSH)
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("dodge"):
		start_combat(SDCombat.Action.DODGE)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		interact_nearby()
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("flashlight"):
		player.toggle_flashlight()
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("preview_time"):
		lighting.preview_next()
		get_viewport().set_input_as_handled()

func start_combat(action: SDCombat.Action) -> bool:
	if paused or transitioning or waking or dead or hud.note_open or hud.journal.visible or hud.bag.visible:
		return false
	if not combat.begin(action, player):
		if combat.stamina < 18.0:
			hud.flash_status(tr("COMBAT_TIRED"))
		return false
	combat_audio.stream = preload("res://audio/foley/effort.wav") if action == SDCombat.Action.DODGE else preload("res://audio/foley/swing.wav")
	combat_audio.play()
	if is_instance_valid(walker):
		walker.hear_noise(player.global_position, 120.0 if action == SDCombat.Action.DODGE else 155.0)
	return true

func interact_nearby() -> void:
	if combat.action != SDCombat.Action.NONE:
		return
	if paused or transitioning or waking or dead or hud.journal.visible or hud.bag.visible:
		return
	if hud.note_open:
		_close_note()
		return
	var point: SDInteraction = area.nearest_interaction(player)
	if point == null:
		return
	player.play_interaction()
	if not point.pickup_id.is_empty():
		if inventory.collect(point.pickup_id, point.item_id):
			point.hide()
			hud.flash_status(tr("ITEM_TAKEN") % tr(point.item_id))
		return
	if point.is_door():
		_travel(point.target_area, point.target_spawn)
	elif not point.narrative_key.is_empty():
		player.input_enabled = false
		var first_read: bool = false
		if point.record_evidence:
			first_read = evidence.discover(point.narrative_key, point.prompt_key)
		hud.show_note(point.narrative_key, point.prompt_key, point.thought_key if first_read else &"")
		if first_read:
			voice.play_line(point.thought_key)

func _close_note() -> void:
	voice.stop()
	hud.close_note()
	player.input_enabled = true

func _toggle_journal() -> void:
	if hud.bag.visible:
		hud.bag.hide()
	if hud.note_open:
		_close_note()
	if hud.journal.visible:
		hud.journal.hide()
		hud.prompt.show()
		player.input_enabled = true
	else:
		voice.stop()
		hud.journal.open_records(evidence.records)
		hud.prompt.hide()
		player.input_enabled = false

func _travel(destination: StringName, spawn: StringName) -> void:
	voice.stop()
	foley.open_door()
	if is_instance_valid(walker):
		walker.hear_noise(player.global_position, 160.0)
	transitioning = true
	player.input_enabled = false
	var out: Tween = create_tween()
	out.tween_property(hud.fade, "color:a", 1.0, 0.26)
	await out.finished
	change_area_now(destination, spawn)
	if is_instance_valid(walker):
		walker.hear_noise(player.global_position, 115.0)
	var across: Tween = create_tween()
	across.tween_property(hud.fade, "color:a", 0.0, 0.32)
	await across.finished
	transitioning = false
	player.input_enabled = true

func _toggle_pause() -> void:
	if transitioning or waking or dead:
		return
	paused = not paused
	player.input_enabled = not paused
	player.set_physics_process(not paused)
	if paused:
		player.sprite.pause()
	else:
		player.sprite.play()
	ambience.stream_paused = paused
	voice.stream_paused = paused
	foley.stream_paused = paused
	combat_audio.stream_paused = paused
	if is_instance_valid(walker):
		walker.groan.stream_paused = paused
		walker.impact_audio.stream_paused = paused
		walker.step_audio.stream_paused = paused
		if paused:
			walker.actor.pause()
		elif walker.state != SDWalker.State.DEAD:
			walker.actor.play()
	lighting.advancing = not paused
	weather.set_process(not paused)
	hud.show_pause(paused)

func _begin_wake() -> void:
	waking = true
	player.input_enabled = false
	player.sprite.hide()
	player.position = Vector2(425, 427)
	player.camera.reset_smoothing()
	wake = SDWakeSequence.new()
	wake.position = Vector2(425, 369)
	wake.z_index = 5
	add_child(wake)
	wake.animation_finished.connect(_finish_wake)
	hud.flash_status(tr("WAKE_SKIP"))
	hud.fade.color.a = 1.0
	var fade_in: Tween = create_tween()
	fade_in.tween_property(hud.fade, "color:a", 0.0, 0.65)

func _finish_wake() -> void:
	if not waking:
		return
	waking = false
	if is_instance_valid(wake):
		wake.queue_free()
	player.sprite.show()
	player.input_enabled = true
	hud.status.text = ""
	hud.set_intro()
	voice.play_line(&"INTRO")

func _physics_process(delta: float) -> void:
	if paused or transitioning or waking or dead or hud.note_open or hud.bag.visible or hud.journal.visible:
		return
	var hit_contact: bool = combat.tick(delta, player, walker)
	hud.update_stamina(combat.stamina)
	if hit_contact:
		if is_instance_valid(walker) and walker.state == SDWalker.State.DEAD:
			hud.flash_status(tr("INFECTED_DOWN"))
		# A tiny, short camera impulse, separate from locomotion camera smoothing.
		player.camera.offset.y = 2.5
		var shake: Tween = create_tween()
		shake.tween_property(player.camera, "offset:y", 0.0, 0.12)
	var crouched: bool = Input.is_action_pressed("crouch")
	var step: bool = foley.step(delta, absf(player.velocity.x), area.interior, crouched)
	if not is_instance_valid(walker):
		return
	if not warned and walker.state != SDWalker.State.DEAD and absf(player.global_position.x-walker.global_position.x) < 390.0:
		warned = true
		hud.flash_status(tr("COMBAT_HINT"))
	if step:
		walker.hear_noise(player.global_position, 50.0 if crouched else (295.0 if absf(player.velocity.x) > 165.0 else 125.0))
	walker.tick(delta, player, crouched)

func _toggle_bag() -> void:
	if hud.note_open:
		_close_note()
	if hud.journal.visible:
		hud.journal.hide()
	if hud.bag.visible:
		hud.bag.hide()
		hud.prompt.show()
		player.input_enabled = true
	else:
		hud.show_bag(inventory)
		hud.prompt.hide()
		player.input_enabled = false

func _use_bandage() -> void:
	if health >= 100:
		hud.flash_status(tr("NO_HEAL"))
	elif inventory.consume(&"BANDAGE"):
		health = mini(100, health + 25)
		hud.update_health(health)
		hud.flash_status(tr("HEALED"))
	else:
		hud.flash_status(tr("NO_BANDAGE"))
	if hud.bag.visible:
		hud.show_bag(inventory)

func _on_hit() -> void:
	if dead:
		return
	combat.cancel(player)
	health = maxi(0, health - 25)
	player.play_hurt()
	hud.update_health(health)
	player.sprite.modulate = Color(1.0, 0.43, 0.43)
	var hit: Tween = create_tween()
	hit.tween_property(player.sprite, "modulate", Color.WHITE, 0.32)
	if health == 0:
		dead = true
		player.input_enabled = false
		player.set_physics_process(false)
		hud.show_defeat()
