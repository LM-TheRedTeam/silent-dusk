class_name SDActorFrames
extends RefCounted
## Runtime frame catalog: original pose textures, shared timing only.
const CELL: int = 224
const BASELINE: int = 216
const OFFSET: float = -104.0
const MINH: Texture2D = preload("res://assets/characters/minh_hd.webp")
const WALKER: Texture2D = preload("res://assets/characters/walker_hd.webp")
const RUNNER: Texture2D = preload("res://assets/characters/runner_hd.webp")
const LAN: Texture2D = preload("res://assets/characters/survivor_lan_hd.webp")
const BAY: Texture2D = preload("res://assets/characters/survivor_bay_hd.webp")
const MOTION: Texture2D = preload("res://assets/characters/minh_motion_v21.webp")
const WALK: Array[int] = [0,1,2,3,4,5,2,3]

static func add(frames: SpriteFrames, atlas: Texture2D, name: StringName, indices: Array[int], fps: float, loop: bool) -> void:
	frames.add_animation(name)
	frames.set_animation_loop(name, loop)
	frames.set_animation_speed(name, fps)
	for i: int in indices:
		var region: AtlasTexture = AtlasTexture.new()
		region.atlas = atlas
		region.region = Rect2((i%4)*CELL, floori(float(i)/4.0)*CELL,CELL,CELL)
		region.filter_clip = true
		frames.add_frame(name,region)

static func minh_frames() -> SpriteFrames:
	var f: SpriteFrames = SpriteFrames.new()
	f.remove_animation(&"default")
	add(f,MINH,&"idle",[0,0,0,0],3.0,true)
	add(f,MOTION,&"walk",WALK,8.8,true)
	add(f,MOTION,&"run",[8,8,9,9,10,10,11,11],13.0,true)
	add(f,MINH,&"crouch",[7,8,8,7,8,8],7.0,true)
	add(f,MOTION,&"interact",[12,12,13,13,12],10.0,false)
	add(f,MOTION,&"door",[12,12,13,13,12],10.0,false)
	add(f,MOTION,&"pickup_low",[14,14,15,15,14],10.0,false)
	add(f,MOTION,&"pickup_high",[12,12,13,13,12],10.0,false)
	add(f,MINH,&"crouch_idle",[7,7,7,7],3.0,true)
	add(f,MINH,&"hurt",[11,10,10,10,11,0],13.0,false)
	# Contact begins at 0.22s; third frame is the extended arm.
	add(f,MINH,&"punch",[11,12,13,13,11,0],10.0,false)
	add(f,MINH,&"push",[11,11,14,14,11,0],10.0,false)
	add(f,MINH,&"dodge",[11,15,15,15,11,0],12.0,false)
	return f

static func infected_frames(runner: bool) -> SpriteFrames:
	var atlas: Texture2D = RUNNER if runner else WALKER
	var f: SpriteFrames = SpriteFrames.new()
	f.remove_animation(&"default")
	add(f,atlas,&"walk",[0,1,1,0,0,1,1,0],6.0,true)
	add(f,atlas,&"idle",[0,0,0,0],2.5,true)
	add(f,atlas,&"attack",[0,0,2,2,2,0],10.0,false)
	add(f,atlas,&"hurt",[3,3,3,0],12.0,false)
	add(f,atlas,&"fall",[4,5,6,7,8,9,10,11],12.0,false)
	return f
