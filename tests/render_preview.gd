extends Node
# Optional render QA, needs a graphical display and working Compatibility context.
func _ready() -> void:
	call_deferred("_capture")

func _capture() -> void:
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
	scene.player.camera.reset_smoothing()
	await get_tree().physics_frame
	scene.interact_nearby()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("prologue_repair.png"))
	scene.interact_nearby()
	scene.player.position = Vector2(948, 427)
	await get_tree().physics_frame
	scene.interact_nearby()
	scene.interact_nearby()
	scene._toggle_journal()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("prologue_journal.png"))
	scene._toggle_journal()
	scene.change_area_now(&"corridor", &"start")
	scene.player.position = Vector2(835, 427)
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_corridor.png"))
	scene.change_area_now(&"room04", &"start")
	scene.player.position = Vector2(600, 427)
	scene.player.camera.reset_smoothing()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("lodging_room04.png"))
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
	scene.player.position = Vector2(1375, 427)
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("street_motel.png"))
	scene.player.position = Vector2(2120, 427)
	scene.player.camera.reset_smoothing()
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("street_pharmacy.png"))
	scene.ambience.stop()
	scene.voice.stop()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.15).timeout
	print("Rendered menu, lodging sequence, evidence and street sections to ", folder)
	get_tree().quit()
