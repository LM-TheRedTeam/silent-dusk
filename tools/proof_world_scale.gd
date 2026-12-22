extends SceneTree
## CPU geometry proof using current scene art, positions and actual atlas.
## No live lighting, gameplay, HUD or weather; not a screenshot.
func _initialize() -> void:
	var street: SDLocation = (load("res://scenes/areas/street.tscn") as PackedScene).instantiate() as SDLocation
	var folder: String = OS.get_environment("SD_PREVIEW_DIR")
	if folder.is_empty(): folder = "/tmp/sd_world_scale"
	DirAccess.make_dir_recursive_absolute(folder)
	var start: Vector2 = street.get_node("Spawns/start").position
	var lan: Node2D = street.get_node("Interactions/Lan")
	proof(street,start.x,lan.position.x,"survivor_lan_hd.webp",folder.path_join("native_street.png"))
	var runner: Node2D = street.get_node("Walker")
	proof(street,runner.position.x-210.0,runner.position.x,"runner_hd.webp",folder.path_join("native_runner.png"))
	proof(street,1820.0,2240.0,"survivor_bay_hd.webp",folder.path_join("native_motel.png"))
	proof(street,2736.0,2240.0,"survivor_bay_hd.webp",folder.path_join("native_pharmacy.png"))
	proof(street,4260.0,runner.position.x,"runner_hd.webp",folder.path_join("native_evacuation.png"))
	street.free()
	print("Native-scale CPU art proofs: ",folder)
	quit()

func image_for(path: String) -> Image:
	var im: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	im.convert(Image.FORMAT_RGBA8)
	return im

func proof(street: SDLocation, player_x: float, other_x: float, atlas: String, out: String) -> void:
	var frame: Image = Image.create(960,540,false,Image.FORMAT_RGBA8)
	frame.fill(Color("#182233"))
	var left: int = clampi(roundi(player_x)-480,0,street.world_width-960)
	var top: int = street.camera_top
	for name: String in ["Sky","Far","Near"]:
		var parallax: Parallax2D = street.get_node(name)
		var art: Sprite2D = parallax.get_node("Art")
		layer(frame,art,Vector2(left*parallax.scroll_scale.x,top))
	for name: String in ["Architecture","EvidenceArt"]:
		layer(frame,street.get_node(name),Vector2(left,top))
	actor(frame,"minh_hd.webp",roundi(player_x)-left,427-top,false)
	actor(frame,atlas,roundi(other_x)-left,427-top,true)
	layer(frame,street.get_node("Foreground"),Vector2(left,top))
	frame.save_png(out)

func layer(frame: Image, sprite: Sprite2D, camera_origin: Vector2) -> void:
	var im: Image = image_for(sprite.texture.resource_path)
	im.resize(roundi(im.get_width()*sprite.scale.x),roundi(im.get_height()*sprite.scale.y),Image.INTERPOLATE_NEAREST)
	if sprite.modulate.a < 1.0:
		for y: int in range(im.get_height()):
			for x: int in range(im.get_width()):
				var c: Color=im.get_pixel(x,y)
				c.a *= sprite.modulate.a
				im.set_pixel(x,y,c)
	var dst: Vector2i = Vector2i((sprite.position-camera_origin).round())
	var intersect: Rect2i = Rect2i(dst,im.get_size()).intersection(Rect2i(Vector2i.ZERO,frame.get_size()))
	if intersect.has_area():
		frame.blend_rect(im,Rect2i(intersect.position-dst,intersect.size),intersect.position)

func actor(frame: Image, atlas: String, x: int, ground: int, flip: bool) -> void:
	var pose: Image = image_for("res://assets/characters/"+atlas).get_region(Rect2i(0,0,224,224))
	if flip: pose.flip_x()
	frame.blend_rect(pose,Rect2i(Vector2i.ZERO,pose.get_size()),Vector2i(x-112,ground-216))
