extends Node
# Optional render QA, needs a graphical display and working Compatibility context.
func _ready() -> void:
	call_deferred("_capture")

func _capture() -> void:
	App.tutorial_path = "user://preview110_tutorials.cfg"
	App.tutorial_seen.clear()
	var menu: Control = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var folder: String = OS.get_environment("SD_PREVIEW_DIR")
	if folder.is_empty():
		folder = "user://"
	DirAccess.make_dir_recursive_absolute(folder)
	get_viewport().get_texture().get_image().save_png(folder.path_join("menu.png"))
	menu._show_guide()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("tutorial_guide.png"))
	remove_child(menu)
	menu.queue_free()
	var scene: SDSession = (load("res://scenes/main/game_session.tscn") as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_wake.png"))
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("room.png"))
	scene.player.position = Vector2(830, 427)
	scene.hud.queue_tutorial(&"INTERACT")
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("interaction_tutorial.png"))
	scene.player.camera.reset_smoothing()
	await get_tree().physics_frame
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("prologue_repair.png"))
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	scene.player.position = Vector2(948, 427)
	await get_tree().physics_frame
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	scene._toggle_journal()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("prologue_journal.png"))
	scene._toggle_journal()
	scene.change_area_now(&"corridor", &"start")
	scene.player.position = Vector2(760, 427)
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_corridor.png"))
	scene.hud.tutorial_queue.clear()
	scene.hud.tutorial_remaining = 0.0
	for id: StringName in SDTutorialCatalog.IDS: App.tutorial_seen[id] = true
	scene.walker.position.x = 1160
	scene.walker.state = SDWalker.State.IDLE
	scene.walker.facing = -1
	scene.player.position.x = 940
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("character_scale.png"))
	# Controlled rendering fixture: capture actual punch contact and fall animation.
	scene.walker.position.x = 1040.0
	scene.walker.facing = -1
	scene.walker.state = SDWalker.State.ATTACK
	scene.walker.state_time = 0.0
	scene.player.position.x = 965.0
	scene.player.facing = 1
	scene.player.interacting = 0.0
	scene.player.camera.reset_smoothing()
	scene.start_combat(SDCombat.Action.PUNCH)
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("combat_contact.png"))
	await get_tree().create_timer(0.75).timeout
	scene.walker.health = 25
	scene.walker.position.x = 1040.0
	scene.walker.facing = -1
	scene.walker.state = SDWalker.State.ATTACK
	scene.walker.state_time = 0.0
	scene.player.position.x = 965.0
	scene.player.facing = 1
	scene.player.hurt_timer = 0.0
	scene.combat.recovery = 0.0
	scene.start_combat(SDCombat.Action.PUNCH)
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("combat_fall.png"))
	scene.change_area_now(&"room04", &"start")
	scene.player.position = Vector2(600, 427)
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_room04.png"))
	scene.player.position.x = 865
	await get_tree().physics_frame
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	scene._toggle_bag()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("survival_bag.png"))
	scene._toggle_bag()
	scene.change_area_now(&"reception", &"start")
	scene.player.position = Vector2(600, 427)
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_reception.png"))
	scene.change_area_now(&"street", &"start")
	scene.player.toggle_flashlight()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("street.png"))
	scene.player.position.x = 870.0 * SDSaveManager.STREET_EXPANSION
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("survivor_lan.png"))
	scene.player.position.x = 915.0 * SDSaveManager.STREET_EXPANSION
	await get_tree().physics_frame
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("survivor_dialogue.png"))
	scene.interact_nearby()
	await get_tree().create_timer(0.50).timeout
	scene.player.position.x = 1610.0 * SDSaveManager.STREET_EXPANSION
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("survivor_bay.png"))
	scene.player.position.x = 2640.0 * SDSaveManager.STREET_EXPANSION
	scene.walker.position.x = 2850.0 * SDSaveManager.STREET_EXPANSION
	scene.walker.facing = -1
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("runner_hd.png"))
	scene.player.position = Vector2(1375.0 * SDSaveManager.STREET_EXPANSION, 427)
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("street_motel.png"))
	scene.player.position = Vector2(2120.0 * SDSaveManager.STREET_EXPANSION, 427)
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("street_pharmacy.png"))
	scene.ambience.stop()
	scene.voice.stop()
	scene.foley.stop()
	scene.combat_audio.stop()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.15).timeout
	print("Rendered menu, lodging sequence, evidence and street sections to ", folder)
	get_tree().quit()
