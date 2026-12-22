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
var active_survivor: SDSurvivor
var pending_interaction: SDInteraction
var interaction_elapsed: float = 0.0
const INTERACTION_CONTACT: float = 0.28
var warned: bool = false
var walker_memory: Dictionary = {}
var street_walker_memory: Dictionary = {}
var foley: SDLodgingFoley = SDLodgingFoley.new()
var combat: SDCombat = SDCombat.new()
var needs: SDSurvival = SDSurvival.new()
var combat_audio: AudioStreamPlayer2D = AudioStreamPlayer2D.new()

func _ready() -> void:
	add_child(voice)
	add_child(foley)
	player.add_child(combat_audio)
	combat_audio.volume_db = -16.0
	combat_audio.max_distance = 380.0
	hud.resume_requested.connect(_toggle_pause)
	hud.save_requested.connect(_save_game)
	hud.use_food_requested.connect(func() -> void: _use_supply(&"FOOD"))
	hud.use_water_requested.connect(func() -> void: _use_supply(&"WATER"))
	hud.equip_requested.connect(_equip_pipe)
	hud.rest_requested.connect(_rest)
	hud.retry_requested.connect(func() -> void: get_tree().reload_current_scene())
	hud.menu_requested.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn"))
	App.settings_changed.connect(_apply_atmosphere)
	if not App.pending_save.is_empty():
		var saved: Dictionary = App.pending_save.duplicate(true)
		App.pending_save.clear()
		_restore_game(saved)
	else:
		change_area_now(&"rental_room", &"start")
		_begin_wake()

func change_area_now(id: StringName, spawn: StringName) -> bool:
	if not AREAS.has(id):
		return false
	_cancel_interaction()
	_remember_walker()
	if is_instance_valid(area):
		area_host.remove_child(area)
		area.queue_free()
	var packed: PackedScene = AREAS[id] as PackedScene
	area = packed.instantiate() as SDLocation
	area_host.add_child(area)
	current_area_id = id
	player.configure_actor_scale(SDLocation.ACTOR_SCALE)
	walker = area.get_node_or_null("Walker") as SDWalker
	if walker != null:
		walker.configure_actor_scale(SDLocation.ACTOR_SCALE)
		var memory: Dictionary = street_walker_memory if id == &"street" else walker_memory
		if not memory.is_empty():
			walker.position.x = float(memory["x"])
			walker.facing = int(memory["facing"])
			walker.last_known = float(memory.get("last_known", walker.position.x))
			walker.health = int(memory.get("health", 100))
			if walker.health <= 0:
				walker.restore_corpse()
			else:
				walker.state = SDWalker.State.IDLE if int(memory["state"]) == SDWalker.State.IDLE else SDWalker.State.SEARCH
		walker.struck.connect(_on_hit)
		walker.spotted.connect(func() -> void: hud.flash_status(tr("DANGER_ALERT")))
	for node: Node in area.get_node("Interactions").get_children():
		var point: SDInteraction = node as SDInteraction
		if point != null:
			point.interaction_scale = SDLocation.ACTOR_SCALE
		if point is SDSurvivor:
			(point as SDSurvivor).configure_actor_scale(SDLocation.ACTOR_SCALE)
		if point != null and not point.pickup_id.is_empty() and inventory.collected.has(point.pickup_id):
			point.hide()
	hud.status.text = ""
	hud.goal.text = tr("GOAL_TRUCK") if id == &"street" else tr("GOAL_SEARCH")
	player.global_position = area.spawn_point(spawn)
	player.velocity = Vector2.ZERO
	player.configure_camera(area.world_width, area.camera_top)
	lighting.interior = area.interior
	_apply_atmosphere()
	hud.location.text = tr(area.location_key)
	return true

func _apply_atmosphere() -> void:
	lighting.brightness = App.brightness
	weather.active = App.rain_enabled and is_instance_valid(area) and not area.interior
	if is_instance_valid(area):
		ambience.set_exterior(not area.interior)
		var street_fx: SDStreetAtmosphere = area.get_node_or_null("StreetAtmosphere") as SDStreetAtmosphere
		if street_fx != null:
			street_fx.set_rain_enabled(weather.active)
			street_fx.set_process(not paused)

func _process(delta: float) -> void:
	if not is_instance_valid(area):
		return
	hud.period.text = tr("STORY_DATE") + "  /  " + tr(lighting.period_key())
	var blocked: bool = paused or transitioning or waking or dead or hud.note_open or hud.journal.visible or hud.bag.visible
	hud.tick_tutorial(delta,blocked)
	if blocked or player.interacting > 0.0 or is_instance_valid(pending_interaction) or combat.action != SDCombat.Action.NONE:
		area.update_indicators(player, null, false)
		hud.prompt.text = ""
		return
	var interaction: SDInteraction = area.nearest_interaction(player)
	area.update_indicators(player, interaction, true)
	if interaction != null: hud.queue_tutorial(&"INTERACT")
	hud.prompt.text = tr("PROMPT") % tr(interaction.prompt_key) if interaction != null else ""

func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if is_instance_valid(hud.guide):
		if event.is_action_pressed("pause_game"):
			hud.close_guide()
			get_viewport().set_input_as_handled()
		return
	if waking:
		if event.is_action_pressed("interact"):
			_finish_wake()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inventory") and not is_instance_valid(pending_interaction) and not transitioning and not paused and combat.action == SDCombat.Action.NONE:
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
	if event.is_action_pressed("journal") and not is_instance_valid(pending_interaction) and not transitioning and not paused and combat.action == SDCombat.Action.NONE:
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
		hud.queue_tutorial(&"LIGHT")
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("preview_time"):
		lighting.preview_next()
		get_viewport().set_input_as_handled()

func start_combat(action: SDCombat.Action) -> bool:
	if paused or transitioning or waking or dead or hud.note_open or hud.journal.visible or hud.bag.visible:
		return false
	if action == SDCombat.Action.PUNCH and inventory.pipe_equipped and inventory.pipe_durability > 0:
		action = SDCombat.Action.STRIKE
	if not combat.begin(action, player):
		if combat.stamina < 18.0:
			hud.flash_status(tr("COMBAT_TIRED"))
		return false
	combat_audio.stream = preload("res://audio/foley/effort.wav") if action == SDCombat.Action.DODGE else preload("res://audio/foley/swing.wav")
	combat_audio.play()
	player.pipe_swing = action == SDCombat.Action.STRIKE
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
	if is_instance_valid(pending_interaction) or player.interacting > 0.0 or player.hurt_timer > 0.0:
		return
	var point: SDInteraction = area.nearest_interaction(player)
	if point == null:
		return
	if point is SDSurvivor:
		active_survivor = point as SDSurvivor
		active_survivor.begin_talk()
		player.input_enabled = false
		player.facing = 1 if point.global_position.x > player.global_position.x else -1
		hud.show_note(point.narrative_key,active_survivor.speaker_key)
		voice.play_profile(active_survivor.voice_profile,1)
		return
	pending_interaction = point
	interaction_elapsed = 0.0
	player.play_interaction(point.action_pose(), point.global_position.x)

func _cancel_interaction() -> void:
	pending_interaction = null
	interaction_elapsed = 0.0
	player.cancel_interaction()

func _tick_interaction(delta: float) -> void:
	if not is_instance_valid(pending_interaction):
		return
	if not pending_interaction.visible or player.hurt_timer > 0.0 or absf(player.global_position.x-pending_interaction.global_position.x)>76.0:
		_cancel_interaction()
		return
	interaction_elapsed += delta
	if interaction_elapsed < INTERACTION_CONTACT:
		return
	var point: SDInteraction = pending_interaction
	pending_interaction = null
	interaction_elapsed = 0.0
	_commit_interaction(point)

func _commit_interaction(point: SDInteraction) -> void:
	if not point.pickup_id.is_empty():
		if inventory.collect(point.pickup_id, point.item_id):
			point.hide()
			hud.flash_status(tr("ITEM_TAKEN") % tr(point.item_id))
			hud.queue_tutorial(&"BAG")
			if point.item_id in [&"WATER",&"FOOD"]: hud.queue_tutorial(&"NEEDS")
			if point.item_id == &"PIPE": hud.queue_tutorial(&"WEAPON")
		elif not inventory.collected.has(point.pickup_id):
			hud.flash_status(tr("BAG_FULL"))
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
	_cancel_interaction()
	if is_instance_valid(active_survivor):
		active_survivor.end_talk()
	active_survivor = null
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
	if destination == &"street": hud.queue_tutorial(&"SAVE")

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
	var street_fx: SDStreetAtmosphere = area.get_node_or_null("StreetAtmosphere") as SDStreetAtmosphere
	if street_fx != null:
		street_fx.set_process(not paused)
	hud.show_pause(paused)

func _begin_wake() -> void:
	waking = true
	player.input_enabled = false
	player.sprite.hide()
	player.position = Vector2(425, 427)
	player.camera.reset_smoothing()
	wake = SDWakeSequence.new()
	wake.position = Vector2(425, 323)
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
	hud.queue_tutorial(&"MOVE")
	voice.play_line(&"INTRO")

func _physics_process(delta: float) -> void:
	if paused or transitioning or waking or dead or hud.note_open or hud.bag.visible or hud.journal.visible:
		return
	_tick_interaction(delta)
	if transitioning or hud.note_open:
		return
	var damage: int = needs.tick(delta,player.logical_speed()>165.0)
	if damage > 0:
		health = maxi(0,health-damage)
		hud.update_health(health)
		if health == 0:
			_cancel_interaction()
			dead = true
			player.input_enabled = false
			player.set_physics_process(false)
			hud.show_defeat()
			return
	hud.update_needs(needs)
	combat.regen_scale = needs.regen_factor()
	var was_strike: bool = combat.action == SDCombat.Action.STRIKE
	var hit_contact: bool = combat.tick(delta, player, walker)
	player.pipe_swing = combat.action == SDCombat.Action.STRIKE
	if hit_contact and was_strike:
		inventory.wear_pipe()
		if inventory.pipe_durability == 0: hud.flash_status(tr("PIPE_BROKEN"))
	hud.update_stamina(combat.stamina)
	if hit_contact:
		player.impact_hold = 0.055
		if is_instance_valid(walker) and walker.state == SDWalker.State.DEAD:
			hud.flash_status(tr("INFECTED_DOWN"))
		# A tiny, short camera impulse, separate from locomotion camera smoothing.
		player.camera.offset.y = 3.5
		player.camera.offset.x -= float(player.facing)*4.0
		var shake: Tween = create_tween()
		shake.tween_property(player.camera, "offset:y", 0.0, 0.12)
	var crouched: bool = Input.is_action_pressed("crouch")
	var step: bool = player.take_footfall()
	if step:
		foley.contact_step(player.logical_speed(),area.interior,crouched)
	if not is_instance_valid(walker):
		return
	if not warned and walker.state != SDWalker.State.DEAD and absf(player.global_position.x-walker.global_position.x) < 390.0 * SDLocation.ACTOR_SCALE:
		warned = true
		hud.queue_tutorial(&"STEALTH")
		hud.queue_tutorial(&"COMBAT")
	if step:
		walker.hear_noise(player.global_position, 50.0 if crouched else (295.0 if player.logical_speed() > 165.0 else 125.0))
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
		hud.show_bag(inventory,needs)
		hud.prompt.hide()
		player.input_enabled = false

func _use_bandage() -> void:
	if health >= 100 and not needs.bleeding:
		hud.flash_status(tr("NO_HEAL"))
	elif inventory.consume(&"BANDAGE"):
		health = mini(100, health + 25)
		needs.bleeding = false
		needs.damage_clock = 0.0
		hud.update_health(health)
		hud.flash_status(tr("HEALED"))
	else:
		hud.flash_status(tr("NO_BANDAGE"))
	if hud.bag.visible:
		hud.show_bag(inventory,needs)

func _on_hit() -> void:
	if dead:
		return
	combat.cancel(player)
	_cancel_interaction()
	health = maxi(0, health - 25)
	needs.bleeding = true
	hud.queue_tutorial(&"HEAL")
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

func _use_supply(item: StringName) -> void:
	if not hud.bag.visible or dead or item not in [&"WATER",&"FOOD"]:
		return
	if inventory.consume(item):
		if item == &"WATER": needs.drink()
		else: needs.eat()
		hud.flash_status(tr("ITEM_USED") % tr(item))
	else:
		hud.flash_status(tr("ITEM_MISSING"))
	hud.show_bag(inventory,needs)

func _equip_pipe() -> void:
	if hud.bag.visible and inventory.toggle_pipe():
		hud.show_bag(inventory,needs)

func _rest() -> void:
	if not hud.bag.visible or current_area_id not in [&"rental_room",&"room04"] or needs.bleeding or needs.fatigue < 10.0:
		hud.flash_status(tr("REST_UNAVAILABLE"))
		return
	needs.rest()
	lighting.phase = fposmod(lighting.phase+0.06,1.0)
	hud.show_bag(inventory,needs)

func _save_game() -> bool:
	if not paused or dead or waking or transitioning or is_instance_valid(pending_interaction) or combat.action != SDCombat.Action.NONE or (is_instance_valid(walker) and walker.state != SDWalker.State.DEAD and absf(walker.position.x-player.position.x)<260.0 * SDLocation.ACTOR_SCALE):
		hud.flash_status(tr("SAVE_UNSAFE"))
		return false
	_remember_walker()
	var data: Dictionary = {"area":current_area_id,"position":player.position,"facing":player.facing,"health":health,"stamina":combat.stamina,"needs":needs.snapshot(),"inventory":inventory.items.duplicate(true),"collected":inventory.collected.duplicate(true),"evidence":evidence.records.duplicate(true),"walker":walker_memory.duplicate(true),"street_walker":street_walker_memory.duplicate(true),"pipe_durability":inventory.pipe_durability,"pipe_equipped":inventory.pipe_equipped,"torch":player.flashlight_enabled,"phase":lighting.phase}
	var ok: bool = SDSaveManager.write(data)
	hud.flash_status(tr("SAVE_OK") if ok else tr("SAVE_FAILED"))
	return ok

func _restore_game(data: Dictionary) -> void:
	data = SDSaveManager.migrate_street_layout(data)
	# Do not overwrite loaded enemy memory with the session being replaced.
	walker = null
	inventory.items = data["inventory"].duplicate(true)
	inventory.collected = data["collected"].duplicate(true)
	inventory.pipe_durability = clampi(int(data.get("pipe_durability",0)),0,100)
	inventory.pipe_equipped = bool(data.get("pipe_equipped",false)) and inventory.count(&"PIPE")>0 and inventory.pipe_durability>0
	needs.restore(data["needs"])
	evidence.records = data["evidence"].duplicate(true)
	walker_memory = data["walker"].duplicate(true)
	street_walker_memory = data.get("street_walker", {}).duplicate(true)
	health = int(data["health"])
	combat.stamina = clampf(float(data.get("stamina",100.0)),0,100)
	change_area_now(StringName(data["area"]),&"start")
	var pos: Vector2 = data["position"]
	player.position = Vector2(clampf(pos.x,36.0,float(area.world_width)-36.0),427.0)
	player.facing = 1 if int(data.get("facing",1))>=0 else -1
	player.flashlight_enabled = bool(data.get("torch",false))
	player._refresh_torch()
	player.camera.reset_smoothing()
	lighting.phase = fposmod(float(data.get("phase",0.64)),1.0)
	hud.update_health(health)
	hud.update_stamina(combat.stamina)
	hud.update_needs(needs)

func _remember_walker() -> void:
	if not is_instance_valid(walker):
		return
	var memory: Dictionary = {"x":walker.position.x,"state":walker.state,"facing":walker.facing,"last_known":walker.last_known,"health":walker.health}
	if current_area_id == &"street":
		street_walker_memory = memory
	else:
		walker_memory = memory
