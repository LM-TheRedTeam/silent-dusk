class_name SDSession
extends Node2D

const AREAS: Dictionary = {
	&"rental_room": preload("res://scenes/areas/rental_room.tscn"),
	&"street": preload("res://scenes/areas/street.tscn")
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

func _ready() -> void:
	add_child(voice)
	hud.resume_requested.connect(_toggle_pause)
	hud.menu_requested.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn"))
	App.settings_changed.connect(_apply_atmosphere)
	change_area_now(&"rental_room", &"start")
	hud.set_intro()
	voice.play_line(&"INTRO")

func change_area_now(id: StringName, spawn: StringName) -> bool:
	if not AREAS.has(id):
		return false
	if is_instance_valid(area):
		area_host.remove_child(area)
		area.queue_free()
	var packed: PackedScene = AREAS[id] as PackedScene
	area = packed.instantiate() as SDLocation
	area_host.add_child(area)
	current_area_id = id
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
	if paused or transitioning or hud.note_open or hud.journal.visible:
		hud.prompt.text = ""
		return
	var interaction: SDInteraction = area.nearest_interaction(player)
	hud.prompt.text = tr("PROMPT") % tr(interaction.prompt_key) if interaction != null else ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("journal") and not transitioning and not paused:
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
	if event.is_action_pressed("interact"):
		interact_nearby()
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("flashlight"):
		player.toggle_flashlight()
		get_viewport().set_input_as_handled()
	elif not hud.note_open and event.is_action_pressed("preview_time"):
		lighting.preview_next()
		get_viewport().set_input_as_handled()

func interact_nearby() -> void:
	if paused or transitioning or hud.journal.visible:
		return
	if hud.note_open:
		_close_note()
		return
	var point: SDInteraction = area.nearest_interaction(player)
	if point == null:
		return
	player.play_interaction()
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
	transitioning = true
	player.input_enabled = false
	var out: Tween = create_tween()
	out.tween_property(hud.fade, "color:a", 1.0, 0.26)
	await out.finished
	change_area_now(destination, spawn)
	var across: Tween = create_tween()
	across.tween_property(hud.fade, "color:a", 0.0, 0.32)
	await across.finished
	transitioning = false
	player.input_enabled = true

func _toggle_pause() -> void:
	if transitioning:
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
	lighting.advancing = not paused
	weather.set_process(not paused)
	hud.show_pause(paused)
