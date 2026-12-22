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
	App.tutorial_path = "user://qa17_tutorials.cfg"
	SDSaveManager.path = "user://qa17_save.cfg"
	for path: String in [App.tutorial_path,SDSaveManager.path,SDSaveManager.path+".bak"]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	App.load_tutorials()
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
	var guide: SDTutorialGuide
	for child: Node in menu.get_children():
		if child is SDTutorialGuide: guide = child
	check(is_instance_valid(guide) and guide.visible, "Guide reachable")
	guide.closed.emit()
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
	check(session.waking and not session.player.input_enabled and session.wake.sprite_frames.get_frame_count(&"wake") == 6, "Wake animation plays and locks movement")
	await get_tree().create_timer(2.0).timeout
	check(not session.waking and session.player.input_enabled and session.player.sprite.visible, "Wake sequence hands control back")
	check(session.player.is_on_floor(), "Character lands on collision floor")
	check(session.player.sprite.sprite_frames.get_frame_count(&"walk") == 8 and session.player.sprite.sprite_frames.get_frame_count(&"run") == 8, "Animation frames initialized")
	check((session.player.sprite.sprite_frames.get_frame_texture(&"walk",0) as AtlasTexture).atlas == SDActorFrames.MOTION, "Walk uses new distinct motion art")
	check(session.player.sprite.sprite_frames.has_animation(&"door") and session.player.sprite.sprite_frames.has_animation(&"pickup_low") and session.player.sprite.sprite_frames.has_animation(&"pickup_high"), "Interaction poses have distinct animation tracks")
	check((session.get_node("Grade") as CanvasLayer).layer < (session.get_node("HUD") as CanvasLayer).layer and (session.get_node("Grade/Screen") as ColorRect).material is ShaderMaterial,"Noir grade applied to world below HUD")
	check((session.player.sprite.sprite_frames.get_frame_texture(&"idle",0) as AtlasTexture).atlas == SDActorFrames.MINH,"Minh uses unique HD atlas")
	check((session.player.get_node("CollisionShape2D").shape as RectangleShape2D).size.y==155.0 and session.player.sprite.position.y==-104.0,"Adult collider and foot baseline match HD frame")
	check(not session.weather.active, "Rain excluded from interior")
	await _frames(3)
	var med: SDInteraction = session.area.get_node("Interactions/Medicine")
	var water: SDInteraction = session.area.get_node("Interactions/Water02")
	check(med.indicator.visible and med.indicator.focused and water.indicator.visible and not water.indicator.focused, "World indicators focus the same nearest interaction")
	check(App.tutorial_seen.has(&"MOVE") and session.hud.tutorial_active == &"MOVE", "Movement tutorial shown once")
	check(not App.mark_tutorial_seen(&"MOVE"), "Duplicate tutorial suppressed")
	App.load_tutorials()
	check(App.tutorial_seen.has(&"MOVE"), "Tutorial history reloads from disk")

	var start_x: float = session.player.position.x
	Input.action_press("move_right")
	await _frames(30)
	check(session.player.position.x > start_x + 20.0 and session.player.sprite.animation == &"walk", "Walk moves character and selects animation")
	check(session.player.sprite.speed_scale == 0.0 and session.player.gait_phase > 0.0,"Walk phase advances from displacement, not free-running playback")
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
	check(is_instance_valid(session.pending_interaction) and not session.hud.note_open and session.player.sprite.animation==&"interact","Inspect waits for reach pose before opening note")
	await get_tree().create_timer(0.50).timeout
	check(session.hud.note_open and not session.player.input_enabled, "Phone story interaction blocks movement")
	await _frames(2)
	check(not (session.area.get_node("Interactions/Phone") as SDInteraction).indicator.visible, "Interaction marker hidden while reading")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(not session.hud.note_open and session.player.input_enabled, "Close narrative interaction")
	check(session.evidence.records.has(&"PHONE_TEXT"), "Phone clue recorded")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.evidence.records.size() == 1, "Repeated clue never duplicates")
	session.player.position = Vector2(830, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.evidence.records.has(&"REPAIR_TEXT") and session.hud.note_body.text.contains(tr("MINH_REPAIR")), "Repair ticket explains truck and triggers Minh thought")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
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

	session.player.position = Vector2(552, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	check(session.inventory.count(&"WATER")==0 and water.visible and session.player.sprite.animation==&"pickup_low","Low pickup stays in world until animation contact")
	session.interact_nearby()
	check(session.pending_interaction==water,"Repeated use cannot duplicate pickup action")
	session._cancel_interaction()
	check(session.inventory.count(&"WATER")==0 and water.visible,"Cancelling before contact leaves item uncollected")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.inventory.count(&"WATER") == 1 and not session.area.get_node("Interactions/Water02").visible, "Actual water pickup enters bag and disappears")
	check(session.foley.floor_step != null and session.foley.road_step != null and session.foley.door != null, "Distinct procedural step and door sounds initialized")
	session._toggle_bag()
	check(session.hud.bag.visible and not session.player.input_enabled, "Backpack opens and locks movement")
	session._toggle_bag()
	session.player.position = Vector2(145, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	check(session.current_area_id==&"rental_room" and not session.transitioning and session.player.sprite.animation==&"door","Door waits for handle pose before travel")
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"corridor" and not session.transitioning, "Room exits into corridor")
	session.player.position = Vector2(598, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"room04", "Room 04 is accessible")
	session.player.position = Vector2(671, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.inventory.count(&"BANDAGE") == 1, "Bandage collected")
	session.player.position = Vector2(746, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.inventory.count(&"BATTERY") == 1, "Battery collected")
	session.player.position = Vector2(122, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"corridor", "Return from Room 04")
	# Perception and timing: real ray occlusion, range, last-known target and dodging.
	var infected: SDWalker = session.walker
	infected.position.x = 1030
	infected.facing = -1
	infected.state = SDWalker.State.IDLE
	infected.state_time = 0.0
	session.player.position = Vector2(810, 427)
	session.player.velocity = Vector2.ZERO
	Input.action_press("crouch")
	await _frames(2)
	check(not infected.can_see(session.player, true), "Crouch behind cart occludes vision")
	check(infected.can_see(session.player, false), "Standing above cart is visible")
	check(not infected.hear_noise(session.player.global_position, 50.0), "Quiet footsteps out of hearing range")
	check(infected.hear_noise(session.player.global_position, 440.0), "Loud noise travels through attenuating cover")
	check(infected.state == SDWalker.State.INVESTIGATE and absf(infected.last_known - 810.0) < 1.0, "Investigation records sound position")
	session.player.position = Vector2(680, 427)
	await _frames(12)
	check(absf(infected.last_known - 810.0) < 1.0, "Unseen player does not update remembered position")
	Input.action_release("crouch")
	infected.position.x = 1030
	infected.facing = -1
	session.player.position = Vector2(945, 427)
	await _frames(38)
	check(infected.state in [SDWalker.State.CHASE, SDWalker.State.ATTACK], "Standing in frontal range alerts walker")
	session.player.position.x = infected.position.x - 18
	infected.cooldown = 0.0
	await _frames(4)
	check(infected.state == SDWalker.State.ATTACK and session.health == 100, "Attack has a readable wind-up")
	session.player.position.x = infected.position.x - 95
	await _frames(22)
	check(session.health == 100, "Retreat during wind-up avoids damage")
	await _frames(32)
	infected.cooldown = 0.0
	infected.facing = -1
	session.player.position.x = infected.position.x - 18
	await _frames(25)
	check(session.health == 75, "Committed attack damages only in reach")
	session._use_bandage()
	check(session.health == 100 and session.inventory.count(&"BANDAGE") == 0, "Bandage restores condition and is consumed")
	session.player.position = Vector2(1423, 427)
	session.player.velocity = Vector2.ZERO
	await _frames(24)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"reception", "Corridor connects to reception")
	check(not session.walker_memory.is_empty() and int(session.walker_memory["state"]) in [SDWalker.State.CHASE, SDWalker.State.ATTACK, SDWalker.State.SEARCH], "Walker state remembered when leaving")
	session.player.position = Vector2(490, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.evidence.records.has(&"RECEIPT_TEXT"), "Receipt relocated to reception")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	session.player.position = Vector2(590, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.inventory.count(&"FOOD") == 1, "Crackers collected at reception")
	session.player.position = Vector2(892, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.evidence.records.has(&"MEAL_TEXT"), "Cold meal hints at Aunt Hanh")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	session.player.position = Vector2(1133, 427)
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"street" and not session.transitioning, "Reception exits onto street")
	check(session.player.camera.limit_right == 4693, "Street camera bounds")
	check(session.weather.active == bool(app.get("rain_enabled")), "Outdoor rain honors setting")
	var street_fx: SDStreetAtmosphere=session.area.get_node("StreetAtmosphere") as SDStreetAtmosphere
	check(street_fx.positions.size()==60 and street_fx.active==session.weather.active,"World-space street rain ripples honor rain setting")
	var old_rain: bool=App.rain_enabled
	App.rain_enabled=false
	session._apply_atmosphere()
	check(not street_fx.active and not session.weather.active,"Rain toggle disables ripples and screen rain together")
	App.rain_enabled=true
	session._apply_atmosphere()
	check(street_fx.active and street_fx.positions[0].y>=446.0 and street_fx.positions[0].y<=473.0,"Ripple locations remain on road below ground")
	session._toggle_pause()
	check(not street_fx.is_processing(),"Street atmosphere pauses with game")
	session._toggle_pause()
	check(street_fx.is_processing(),"Street atmosphere resumes with game")
	App.rain_enabled=old_rain
	session._apply_atmosphere()
	check((session.area.get_node("Sky/Art") as Sprite2D).texture.resource_path.ends_with("sky_visual_v21.webp"),"Outdoor sky uses new cold noir parallax texture")
	var near_layer: Parallax2D=session.area.get_node("Near")
	var near_art: Sprite2D=near_layer.get_node("Art")
	check(near_art.texture.resource_path.ends_with("near_visual_v20.webp") and near_art.texture.get_width()>=960+(session.area.world_width-960)*near_layer.scroll_scale.x,"Detailed near layer covers entire street camera traversal")
	session.player.position = session.area.get_node("Interactions/EarlyPaper").position
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.evidence.records.has(&"NEWS_EARLY_TEXT"), "Outdoor newspaper records epidemic clue")
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout

	check(session.area.get_node("Sky") is Parallax2D and session.area.get_node("Near") is Parallax2D, "Parallax environment layers")
	var phase: float = session.lighting.phase
	session.lighting.preview_next()
	check(absf(session.lighting.phase - phase) > 0.1, "Day/night preview changes phase")
	session.player.position = session.area.get_node("Interactions/Lodging").position
	session.player.velocity = Vector2.ZERO
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await get_tree().create_timer(0.85).timeout
	check(session.current_area_id == &"reception", "Return to lodging reception from street")
	check(not session.area.get_node("Interactions/CrackersDesk").visible, "Collected food stays absent on return")
	check(session.change_area_now(&"rental_room", &"from_street") and not session.area.get_node("Interactions/Water02").visible, "Collected water stays absent across area reload")
	check(not session.weather.active, "Indoor weather restored")
	check(session.evidence.records.size() == 5, "Evidence survives area transitions")
	check(not session.change_area_now(&"unknown", &"start"), "Unknown area rejected")
	# Verify real timed combat in the same corridor after all story checks.
	check(InputMap.has_action("punch") and InputMap.has_action("push") and InputMap.has_action("dodge"), "Combat input actions registered")
	session.change_area_now(&"corridor", &"start")
	infected = session.walker
	infected.position.x = 1040
	infected.state = SDWalker.State.ATTACK
	infected.state_time = 0.0
	infected.facing = -1
	session.player.position.x = 995
	session.player.facing = 1
	session.player.interacting = 0.0
	session.player.hurt_timer = 0.0
	session.combat.stamina = 100.0
	session.combat.recovery = 0.0
	check(session.start_combat(SDCombat.Action.PUNCH), "Punch starts and spends stamina")
	check(session.combat.stamina == 76.0 and session.player.sprite.animation == &"punch", "Punch uses dedicated animation and stamina")
	check(not session.start_combat(SDCombat.Action.PUNCH), "Attack spam blocked during committed action")
	await _frames(5)
	check(infected.health == 100, "No damage before punch contact frame")
	await _frames(13)
	check(infected.health == 75 and infected.state == SDWalker.State.STAGGER, "Punch lands and interrupts infected")
	await _frames(43)
	check(session.combat.action == SDCombat.Action.NONE, "Combat recovery releases player")
	session.player.position.x = infected.position.x - 42
	session.player.facing = 1
	session.player.hurt_timer = 0.0
	session.combat.recovery = 0.0
	infected.state = SDWalker.State.ATTACK
	infected.state_time = 0.0
	var before_x: float = infected.position.x
	check(session.start_combat(SDCombat.Action.PUSH), "Shove starts")
	await _frames(23)
	check(infected.health == 75 and infected.position.x > before_x + 15.0, "Shove creates space without health damage")
	await _frames(39)
	session.player.position.x = 940
	session.player.facing = 1
	session.player.hurt_timer = 0.0
	session.combat.recovery = 0.0
	var dodge_x: float = session.player.position.x
	check(session.start_combat(SDCombat.Action.DODGE), "Backstep starts")
	await _frames(16)
	check(session.player.position.x < dodge_x - 35.0, "Backstep actually moves player away")
	await _frames(42)
	session.combat.stamina = 5.0
	session.combat.recovery = 0.0
	check(not session.start_combat(SDCombat.Action.PUNCH), "Exhaustion prevents attack")
	await _frames(100)
	check(session.combat.stamina > 5.0, "Stamina regenerates after delay")
	# Final strike and corpse persistence; remaining health set for isolated lethal test.
	infected.position.x = 1040
	infected.health = 25
	infected.state = SDWalker.State.ATTACK
	infected.state_time = 0.0
	infected.facing = -1
	session.player.position.x = 995
	session.player.facing = 1
	session.player.hurt_timer = 0.0
	session.combat.stamina = 100.0
	session.combat.recovery = 0.0
	check(session.start_combat(SDCombat.Action.PUNCH), "Final strike starts")
	await _frames(22)
	check(infected.state == SDWalker.State.DEAD and infected.health == 0 and infected.actor.animation == &"fall", "Lethal hit triggers fall")
	await _frames(55)
	var safe_health: int = session.health
	await _frames(30)
	check(session.health == safe_health and not infected.hear_noise(session.player.position, 300.0), "Dead infected cannot attack or hear")
	session.change_area_now(&"reception", &"start")
	session.change_area_now(&"corridor", &"start")
	check(session.walker.state == SDWalker.State.DEAD and session.walker.actor.frame == 7, "Corpse remains dead on area re-entry")
	# Survival & save round trip using isolated QA files.
	var inv: SDLodgingInventory = SDLodgingInventory.new()
	check(inv.collect(&"p",&"PIPE") and inv.toggle_pipe() and inv.pipe_durability==100, "Pipe can be picked up and equipped")
	for i: int in range(5): inv.wear_pipe()
	check(inv.count(&"PIPE")==0 and not inv.pipe_equipped and inv.pipe_durability==0, "Pipe breaks after five confirmed durability uses")
	for i: int in range(20): inv.collect(StringName("water_"+str(i)),&"WATER")
	check(inv.weight()<=inv.CAPACITY and inv.count(&"WATER")==13, "Backpack enforces weight capacity")
	var condition: SDSurvival = SDSurvival.new()
	condition.hunger=20
	condition.thirst=10
	condition.fatigue=70
	check(condition.regen_factor()<0.5,"Needs reduce stamina recovery")
	condition.eat()
	condition.drink()
	condition.rest()
	check(condition.hunger==52 and condition.thirst==50 and condition.fatigue==35,"Food, water and rest alter needs")
	condition.bleeding=true
	check(condition.tick(24.0,false)==3,"Bleeding has delayed damage")
	session.change_area_now(&"room04",&"start")
	session.player.position.x=865
	await _frames(2)
	session.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(session.inventory.count(&"PIPE")==1 and not (session.area.get_node("Interactions/Pipe04") as SDInteraction).is_visible_in_tree(),"Pipe collectible appears once in Room 04")
	session._toggle_bag()
	session.hud.equip_requested.emit()
	check(session.inventory.pipe_equipped,"Bag equips pipe")
	session.needs.thirst=30
	session.hud.use_water_requested.emit()
	check(session.needs.thirst>70 and session.inventory.count(&"WATER")==0,"Bag drink consumes collected water")
	session._toggle_bag()
	session._toggle_pause()
	check(session._save_game(),"Safe manual save written")
	var saved: Dictionary=SDSaveManager.read()
	check(not saved.is_empty() and saved["area"]==&"room04" and saved["pipe_equipped"],"Save preserves area, inventory, equipment")
	App.pending_save=saved
	var restored: SDSession=(load("res://scenes/main/game_session.tscn") as PackedScene).instantiate()
	add_child(restored)
	await _frames(2)
	check(not restored.waking and restored.current_area_id==&"room04" and restored.inventory.pipe_equipped and restored.inventory.count(&"WATER")==0,"Loaded session restores state without replaying wake")
	check(not restored.area.get_node("Interactions/Pipe04").visible and restored.evidence.records.size()==session.evidence.records.size(),"Loaded pickups and journal persist")
	# Only the restored session should own collision geometry and input during subsequent checks.
	session.get_parent().remove_child(session)
	restored.change_area_now(&"corridor",&"start")
	check(restored.walker.state==SDWalker.State.DEAD,"Saved defeated infected stays dead after load")
	restored.change_area_now(&"street",&"start")
	check(restored.walker.runner and is_equal_approx(restored.walker.patrol_min,2500.0*4.0/3.0),"Street runner has separate patrol range")
	restored.walker.receive_impact(100,1,0)
	restored.change_area_now(&"corridor",&"start")
	check(restored.walker.state==SDWalker.State.DEAD and not restored.walker.runner,"Corridor and street enemies have separate memories")
	restored.change_area_now(&"street",&"start")
	check(restored.walker.state==SDWalker.State.DEAD,"Runner corpse persists on return")
	var lan: SDSurvivor = restored.area.get_node("Interactions/Lan") as SDSurvivor
	var bay: SDSurvivor = restored.area.get_node("Interactions/Bay") as SDSurvivor
	check(lan.identity!=bay.identity and lan.voice_profile!=bay.voice_profile,"Two unique survivor identities and voices")
	check((lan.actor.sprite_frames.get_frame_texture(&"idle",0) as AtlasTexture).atlas != (bay.actor.sprite_frames.get_frame_texture(&"idle",0) as AtlasTexture).atlas,"Survivors have independent texture assets")
	check((restored.walker.actor.sprite_frames.get_frame_texture(&"idle",0) as AtlasTexture).atlas==SDActorFrames.RUNNER,"Runner uses dedicated HD atlas")
	check(restored.area.get_node("Architecture").texture.resource_path.ends_with("street_visual_v21.webp"),"Street uses integrated HD facade texture")
	restored.player.position.x = lan.position.x
	restored.player.velocity = Vector2.ZERO
	await _frames(2)
	var evidence_before: int = restored.evidence.records.size()
	restored.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(restored.hud.note_open and lan.talking and not restored.player.input_enabled,"Lan dialogue plays a talk pose and locks movement")
	check(restored.voice.playing and restored.evidence.records.size()==evidence_before,"Dialogue has voice cue without fake journal entry")
	restored.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(not lan.talking and not restored.hud.note_open and restored.player.input_enabled,"Closing dialogue restores NPC idle and movement")
	restored.player.position.x = bay.position.x
	await _frames(2)
	restored.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	check(bay.talking and restored.hud.note_title.text==tr("NPC_BAY"),"Bay has independent dialogue")
	restored.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	# Canonical native world units and 1:1 camera in every area.
	check(SDLocation.ACTOR_SCALE==1.0 and restored.player.sprite.scale==Vector2.ONE,"Street player retains native 160px pose")
	check(restored.walker.actor.scale==Vector2.ONE and lan.actor.scale==Vector2.ONE and bay.actor.scale==Vector2.ONE,"Every exterior character uses native atlas size")
	var body: CollisionShape2D=restored.player.get_node("CollisionShape2D")
	check((body.shape as RectangleShape2D).size==Vector2(42.0,155.0) and is_equal_approx(body.position.y,-77.5),"Exterior collider matches indoor dimensions")
	check(is_equal_approx(restored.player.sprite.position.y,SDActorFrames.OFFSET) and is_equal_approx(restored.walker.actor.position.y,SDActorFrames.OFFSET),"Exterior sprite foot baseline remains fixed")
	check(is_equal_approx(restored.player.torch.position.y,-110.0) and is_equal_approx(restored.player.torch.texture_scale,1.0),"Exterior torch retains indoor dimensions")
	check(is_equal_approx(lan.indicator.position.y,lan.indicator_offset.y) and lan.indicator.scale==Vector2.ONE,"NPC icon follows head without shrinking icon")
	check(restored.player.camera.zoom==Vector2.ONE and restored.player.camera.limit_top==-64,"Street camera reframes without zooming characters")
	var architecture: Sprite2D=restored.area.get_node("Architecture")
	check(architecture.scale==Vector2.ONE and architecture.texture.get_size()==Vector2(4693,720) and is_equal_approx(architecture.position.y+427.0*4.0/3.0,427.0),"Native HD facade maintains enlarged world grid and ground baseline")
	check(is_equal_approx(lan.position.x,950.0*4.0/3.0) and is_equal_approx(restored.area.get_node("Interactions/Lodging").position.x,489.0*4.0/3.0),"NPC and door anchors follow enlarged architecture")
	restored.player.position.x=lan.position.x+80.0
	check(restored.area.nearest_interaction(restored.player)==null,"Exterior interaction uses same indoor maximum reach")
	restored.player.position.x=lan.position.x+70.0
	check(restored.area.nearest_interaction(restored.player)==lan,"Exterior interaction remains reachable")
	restored.player.position.x=3520.0
	restored.walker.position.x=3610.0
	restored.walker.state=SDWalker.State.IDLE
	restored.walker.health=100
	restored.player.facing=1
	restored.player.interacting=0.0
	restored.player.hurt_timer=0.0
	var exterior_combat: SDCombat=SDCombat.new()
	check(exterior_combat.begin(SDCombat.Action.PUNCH,restored.player),"Exterior punch can start")
	check(not exterior_combat.tick(0.23,restored.player,restored.walker) and restored.walker.health==100,"Exterior punch cannot hit beyond indoor reach")
	exterior_combat.cancel(restored.player)
	exterior_combat.recovery=0.0
	restored.walker.position.x=3600.0
	check(exterior_combat.begin(SDCombat.Action.PUNCH,restored.player) and exterior_combat.tick(0.23,restored.player,restored.walker) and restored.walker.health==75,"Exterior punch connects at same reach as indoors")
	exterior_combat.cancel(restored.player)
	restored.change_area_now(&"reception",&"from_street")
	check(restored.player.sprite.scale==Vector2.ONE and (body.shape as RectangleShape2D).size==Vector2(42,155) and restored.player.camera.limit_top==0 and restored.player.camera.zoom==Vector2.ONE,"Returning indoors preserves actor and resets camera framing")
	restored.change_area_now(&"street",&"start")
	check(restored.player.sprite.scale==Vector2.ONE and is_equal_approx(restored.player.sprite.position.y,-104.0),"Repeated area changes preserve native actor scale")
	restored.player.position.x=restored.area.spawn_point(&"start").x
	Input.action_press("move_right")
	await _frames(45)
	check(is_equal_approx(restored.player.velocity.x,126.0) and restored.player.sprite.animation==&"walk","Outdoor walk speed matches indoor movement")
	Input.action_press("sprint")
	await _frames(45)
	check(absf(restored.player.velocity.x-225.0)<1.0 and restored.player.sprite.animation==&"run","Outdoor sprint matches indoor movement")
	Input.action_release("sprint")
	Input.action_release("move_right")
	var street_save: Dictionary=SDSaveManager.read()
	street_save.erase("street_layout")
	street_save["area"]=&"street"
	street_save["position"]=Vector2(530.0,427.0)
	street_save["street_walker"]={"x":2780.0,"last_known":2850.0,"state":SDWalker.State.DEAD,"facing":1,"health":0}
	restored._restore_game(street_save)
	check(restored.current_area_id==&"street" and restored.player.sprite.scale==Vector2.ONE and restored.player.position.is_equal_approx(Vector2(530.0*4.0/3.0,427.0)),"Legacy save migrates position to enlarged street and keeps native sprite")
	check(restored.walker.health==0 and is_equal_approx(restored.walker.position.x,2780.0*4.0/3.0) and is_equal_approx(restored.walker.last_known,2850.0*4.0/3.0),"Legacy runner memory migrates without resurrecting corpse")
	var migrated: Dictionary=SDSaveManager.migrate_street_layout(street_save)
	check(SDSaveManager.migrate_street_layout(migrated)==migrated,"Street save migration is idempotent")
	check(is_equal_approx((restored.area.get_node("Interactions/Lan") as SDInteraction).interaction_scale,1.0),"Outdoor marker discovery uses full native distance")
	restored.queue_free()
	await get_tree().process_frame
	session.ambience.stop()
	await get_tree().create_timer(0.15).timeout
	session.queue_free()
	await get_tree().process_frame
	print("PHASE 1 SMOKE: ", checks - failures, "/", checks, " passed")
	get_tree().quit(0 if failures == 0 else 1)
