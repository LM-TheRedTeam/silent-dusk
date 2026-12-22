class_name SDWakeSequence
extends AnimatedSprite2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var anim: SpriteFrames = SpriteFrames.new()
	anim.remove_animation(&"default")
	anim.add_animation(&"wake")
	anim.set_animation_loop(&"wake", false)
	anim.set_animation_speed(&"wake", 4.0)
	var atlas: Texture2D = preload("res://assets/characters/minh_wake_hd.webp")
	for i: int in range(6):
		var tex: AtlasTexture = AtlasTexture.new()
		tex.atlas = atlas
		tex.region = Rect2((i%4)*224, floori(float(i)/4.0)*224,224,224)
		anim.add_frame(&"wake", tex, 1.6 if i == 0 else 1.0)
	sprite_frames = anim
	play(&"wake")
