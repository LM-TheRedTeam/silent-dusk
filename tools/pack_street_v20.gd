extends SceneTree
## Pack original AI-assisted facade plates to native world pixel resolution.
## godot --headless --path . --script tools/pack_street_v20.gd -- MID.png END.png SKY.png NEAR.png
## Keeps the existing coordinate grid, street floor, and all game objects.
const WIDTH: int = 4693
const HEIGHT: int = 720
func _initialize() -> void:
	var paths: PackedStringArray = OS.get_cmdline_user_args()
	if paths.size() != 4:
		push_error("Expected middle, end, sky and near source images")
		quit(1)
		return
	var first: Image = read_image(ProjectSettings.globalize_path("res://assets/environment/street_calibrated.webp"))
	var mid: Image = read_image(paths[0])
	var end: Image = read_image(paths[1])
	var sky: Image = read_image(paths[2])
	var near: Image = read_image(paths[3])
	if mid.get_size()!=Vector2i(1774,886) or end.get_size()!=Vector2i(1870,841):
		push_error("Unexpected source dimensions; review the layout mapping.")
		quit(1)
		return
	var street: Image = Image.create(WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
	var start: Image = first.get_region(Rect2i(0,0,1177,540))
	start.resize(1569,HEIGHT,Image.INTERPOLATE_NEAREST)
	street.blit_rect(start,Rect2i(Vector2i.ZERO,start.get_size()),Vector2i.ZERO)
	# Per-facade horizontal mapping keeps hotel/restaurant/pharmacy/warehouse centers.
	# Y landings: door head ~350-360, door feet 543, curb 569; road finishes 720.
	place_plate(street,mid,[0,620,1190,1774],[1569,2067,2500,2933],[0,491,740,770,886],[0,360,543,569,720])
	place_plate(street,end,[0,315,1060,1870],[2933,3353,3984,WIDTH],[0,420,625,665,841],[0,350,543,569,720])
	# Store runtime assets only. Source plates are preserved separately, never modified.
	if street.save_webp("res://assets/environment/street_visual_v20.webp",true,0.94) != OK:
		quit(1)
		return
	sky.resize(2172,720,Image.INTERPOLATE_NEAREST)
	if sky.save_webp("res://assets/environment/sky_visual_v20.webp",true,0.94) != OK:
		quit(1)
		return
	near.resize(2600,720,Image.INTERPOLATE_NEAREST)
	if near.save_webp("res://assets/environment/near_visual_v20.webp",true,0.94) != OK:
		quit(1)
		return
	print("Native street and sky packed: ",street.get_size()," / ",sky.get_size())
	quit()

func read_image(path: String) -> Image:
	var image: Image=Image.load_from_file(path)
	image.convert(Image.FORMAT_RGBA8)
	return image

func place_plate(target: Image, source: Image, sx: Array, tx: Array, sy: Array, ty: Array) -> void:
	for col: int in range(sx.size()-1):
		for row: int in range(sy.size()-1):
			var piece: Image=source.get_region(Rect2i(sx[col],sy[row],sx[col+1]-sx[col],sy[row+1]-sy[row]))
			piece.resize(tx[col+1]-tx[col],ty[row+1]-ty[row],Image.INTERPOLATE_NEAREST)
			target.blit_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),Vector2i(tx[col],ty[row]))
