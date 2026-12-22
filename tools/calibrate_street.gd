extends SceneTree
## Offline spatial calibration of existing art, not a repaint.
## godot --headless --path . --script tools/calibrate_street.gd
const WIDTH: int = 3520
const HEIGHT: int = 540
const GROUND: int = 427
const STREET_SCALE: float = 0.75

func _initialize() -> void:
	var original: Image = read_image("res://assets/environment/street_hd.webp")
	var evidence: Image = read_image("res://assets/environment/evidence_street.png")
	var street: Image = calibrate(original)
	var clues: Image = calibrate(evidence)
	if street.save_webp("res://assets/environment/street_calibrated.webp", false) != OK or clues.save_webp("res://assets/environment/evidence_street_calibrated.webp", false) != OK:
		quit(1)
		return
	# CPU layout proof from actual runtime atlas pixels, not a gameplay render.
	var folder: String = OS.get_environment("SD_PREVIEW_DIR")
	if not folder.is_empty():
		DirAccess.make_dir_recursive_absolute(folder)
		proof(original, evidence, 530, 950, "survivor_lan_hd.webp", 1.0, folder.path_join("street_before.png"))
		proof(street, clues, 530, 950, "survivor_lan_hd.webp", STREET_SCALE, folder.path_join("street_after.png"))
		proof(original, evidence, 2640, 2850, "runner_hd.webp", 1.0, folder.path_join("runner_before.png"))
		proof(street, clues, 2640, 2850, "runner_hd.webp", STREET_SCALE, folder.path_join("runner_after.png"))
		print("CPU scale proofs written to ", folder)
	print("Street calibration complete; no world coordinates changed.")
	quit()

func read_image(path: String) -> Image:
	var result: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	result.convert(Image.FORMAT_RGBA8)
	return result

func source_y(x: int, y: int) -> int:
	# Roof/horizon band and ground plane remain anchored. The first HD strip
	# had taller openings; the older strip had openings about 110px high.
	var blend: float = smoothstep(1175.0, 1280.0, float(x))
	var source_lintel: float = lerpf(230.0, 318.0, blend)
	if y > 80 and y <= 270:
		return roundi(lerpf(80.0, source_lintel, float(y-80)/190.0))
	if y > 270 and y < GROUND:
		return roundi(lerpf(source_lintel, float(GROUND), float(y-270)/157.0))
	return y

func calibrate(source: Image) -> Image:
	assert(source.get_size() == Vector2i(WIDTH, HEIGHT))
	var result: Image = source.duplicate()
	for x: int in range(WIDTH):
		for y: int in range(81,GROUND):
			result.set_pixel(x,y,source.get_pixel(x,source_y(x,y)))
	return result

func proof(street: Image, evidence: Image, player_x: int, other_x: int, other_atlas: String, actor_scale: float, path: String) -> void:
	var frame: Image = Image.create(960,540,false,Image.FORMAT_RGBA8)
	frame.fill(Color("#182233"))
	var left: int = clampi(player_x-480,0,WIDTH-960)
	for item: Array in [["sky.png",0.08],["far.png",0.2],["near.png",0.54]]:
		var layer: Image = read_image("res://assets/environment/"+str(item[0]))
		frame.blend_rect(layer,Rect2i(roundi(left*float(item[1])),0,960,540),Vector2i.ZERO)
	frame.blend_rect(street,Rect2i(left,0,960,540),Vector2i.ZERO)
	frame.blend_rect(evidence,Rect2i(left,0,960,540),Vector2i.ZERO)
	draw_actor(frame,"minh_hd.webp",player_x-left,actor_scale,false)
	draw_actor(frame,other_atlas,other_x-left,actor_scale,true)
	frame.save_png(path)

func draw_actor(frame: Image, atlas: String, x: int, value: float, flip: bool) -> void:
	var pose: Image = read_image("res://assets/characters/"+atlas).get_region(Rect2i(0,0,224,224))
	if flip: pose.flip_x()
	pose.resize(roundi(224*value),roundi(224*value),Image.INTERPOLATE_NEAREST)
	frame.blend_rect(pose,Rect2i(Vector2i.ZERO,pose.get_size()),Vector2i(x-roundi(112*value),GROUND-roundi(216*value)))
