extends Node

var failures: int = 0
var checks: int = 0

func _ready() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)

func _frames(count: int) -> void:
	for i: int in range(count):
		await get_tree().physics_frame

func _run() -> void:
	await get_tree().process_frame
	var app: Node = get_tree().root.get_node("App")
	check(app != null, "App autoload")
	check(InputMap.has_action("interact") and InputMap.action_get_events("move_left").size() >= 4, "Keyboard and controller mappings")
	check(TranslationServer.translate(&"AREA_ROOM") != &"AREA_ROOM", "Localization registered")
	var initial_locale: String = TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	check(TranslationServer.translate(&"MENU_NEW") == &"New game", "English catalog")
	TranslationServer.set_locale("vi")
	check(TranslationServer.translate(&"MENU_NEW") == &"Trò chơi mới", "Vietnamese catalog")
	TranslationServer.set_locale(initial_locale)
	var menu: Control = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate() as Control
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	check(menu.get_node("Margin/Content/Options").get_child_count() == 7, "Main menu has seven entries")
	check(not menu.has_node("Margin/Content/Subtitle") and not menu.has_node("Margin/Content/Tagline"), "Menu displays title without subtitle or tagline")
	var atmosphere: Node2D = menu.get_node("Atmosphere")
	var walker: AnimatedSprite2D = atmosphere.get("walker")
	check(walker.is_playing() and walker.sprite_frames.get_frame_count(&"walk") == 8, "Menu uses animated Minh atlas")
	var old_x: float = walker.position.x
	await get_tree().create_timer(0.25).timeout
	check(walker.position.x > old_x and not walker.flip_h, "Menu Minh walks toward sunset")
	var options: VBoxContainer = menu.get_node("Margin/Content/Options")
	check((options.get_child(0) as Button).disabled and (options.get_child(2) as Button).disabled, "Unavailable save actions remain disabled")
	(options.get_child(3) as Button).pressed.emit()
	check(options.get_child_count() == 6, "Settings reachable")
	(options.get_child(5) as Button).pressed.emit()
	check(options.get_child_count() == 7, "Settings back returns to main menu")
	(options.get_child(4) as Button).pressed.emit()
	check(options.get_child_count() == 2, "Guide reachable")
	(options.get_child(1) as Button).pressed.emit()
	(options.get_child(5) as Button).pressed.emit()
	check(options.get_child_count() == 2, "Credits reachable")
	(options.get_child(1) as Button).pressed.emit()
	check((options.get_child(1) as Button).has_focus(), "New game receives keyboard focus")
	menu.queue_free()
	await get_tree().process_frame
	var session: SDSession = (load("res://scenes/main/game_session.tscn") as PackedScene).instantiate() as SDSession
	get_tree().root.add_child(session)
	await _frames(4)
	check(session.current_area_id == &"rental_room", "Prologue opens in rental room")
	check(session.player.is_on_floor(), "Character lands on collision floor")
	check(session.player.sprite.sprite_frames.get_frame_count(&"walk") == 8 and session.player.sprite.sprite_frames.get_frame_count(&"run") == 8, "Animation frames initialized")
	check(not session.weather.active, "Rain excluded from interior")
	var start_x: float = session.player.position.x
	Input.action_press("move_right")
	await _frames(30)
	check(session.player.position.x > start_x + 20.0 and session.player.sprite.animation == &"walk", "Walk moves character and selects animation")
	Input.action_press("sprint")
	await _frames(18)
	check(session.player.velocity.x > 170.0 and session.player.sprite.animation == &"run", "Sprint changes speed and animation")
	Input.action_release("sprint")
	Input.action_press("crouch")
	await _frames(20)
	check(session.player.velocity.x < 85.0 and session.player.sprite.animation == &"crouch", "Crouch changes speed and animation")
	Input.action_release("crouch")
	Input.action_release("move_right")
	session.player.toggle_flashlight()
	check(session.player.torch.enabled, "Flashlight toggles real light node")
	session.player.toggle_flashlight()
	check(not session.player.torch.enabled, "Flashlight switches off")
	session.player.position = Vector2(948, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	check(session.hud.note_open and not session.player.input_enabled, "Phone story interaction blocks movement")
	session.interact_nearby()
	check(not session.hud.note_open and session.player.input_enabled, "Close narrative interaction")
	check(session.evidence.records.has(&"PHONE_TEXT"), "Phone clue recorded")
	session.interact_nearby()
	session.interact_nearby()
	check(session.evidence.records.size() == 1, "Repeated clue never duplicates")
	session.player.position = Vector2(830, 427)
	await _frames(2)
	session.interact_nearby()
	check(session.evidence.records.has(&"REPAIR_TEXT") and session.hud.note_body.text.contains(tr("MINH_REPAIR")), "Repair ticket explains truck and triggers Minh thought")
	session.interact_nearby()
	session._toggle_journal()
	check(session.hud.journal.visible and not session.player.input_enabled and session.hud.journal.entries.item_count == 2, "Journal lists discovered evidence and blocks movement")
	session._toggle_journal()
	check(not session.hud.journal.visible and session.player.input_enabled, "Closing journal restores movement")
	check(not session.voice.play_line(&"MISSING_TEST_LINE"), "Unknown voice cue falls back to silent subtitles without error")
	var all_voices: bool = true
	for profile: StringName in SDVoicePlayer.PROFILES:
		for variant: int in range(1, 4):
			all_voices = all_voices and session.voice.play_profile(profile, variant)
	check(all_voices, "All six voice profiles and eighteen nonverbal clips load")
	check(session.voice.play_line(&"MINH_REPAIR"), "Minh deep vocal cue plays")
	session.voice.stop()

	session.player.position = Vector2(145, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"street" and not session.transitioning, "Door transition from lodging to street")
	check(session.player.camera.limit_right == 3520, "Street camera bounds")
	check(session.weather.active == bool(app.get("rain_enabled")), "Outdoor rain honors setting")
	session.player.position = Vector2(101, 427)
	await _frames(2)
	session.interact_nearby()
	check(session.evidence.records.has(&"NEWS_EARLY_TEXT"), "Outdoor newspaper records epidemic clue")
	session.interact_nearby()

	check(session.area.get_node("Sky") is Parallax2D and session.area.get_node("Near") is Parallax2D, "Parallax environment layers")
	var phase: float = session.lighting.phase
	session.lighting.preview_next()
	check(absf(session.lighting.phase - phase) > 0.1, "Day/night preview changes phase")
	session.player.position = Vector2(489, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"rental_room" and session.player.position.x < 240.0, "Return to lodging from street")
	check(not session.weather.active, "Indoor weather restored")
	check(session.evidence.records.size() == 3, "Evidence survives area transitions")
	check(not session.change_area_now(&"unknown", &"start"), "Unknown area rejected")
	session.ambience.stop()
	await get_tree().create_timer(0.15).timeout
	session.queue_free()
	await get_tree().process_frame
	print("PHASE 1 SMOKE: ", checks - failures, "/", checks, " passed")
	get_tree().quit(0 if failures == 0 else 1)
