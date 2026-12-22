class_name SDSurvivor
extends SDInteraction
## Unique identity asset; shared code controls presentation, not appearance.
@export var identity: StringName = &"lan"
@export var voice_profile: StringName = &"female_young"
@export var speaker_key: StringName
var actor: AnimatedSprite2D
var talking: bool = false
var actor_scale: float = 1.0
var contact_shadow: Sprite2D

func _ready() -> void:
	super._ready()
	indicator.kind = SDInteractionIndicator.Kind.TALK
	actor = AnimatedSprite2D.new()
	actor.position = Vector2(0,SDActorFrames.OFFSET)
	actor.z_index = 4
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var atlas: Texture2D = SDActorFrames.LAN if identity == &"lan" else SDActorFrames.BAY
	var f: SpriteFrames = SpriteFrames.new()
	f.remove_animation(&"default")
	SDActorFrames.add(f,atlas,&"idle",[0,0,3,0],0.7,true)
	SDActorFrames.add(f,atlas,&"talk",[0,2,2,0],3.0,true)
	actor.sprite_frames = f
	add_child(actor)
	var shadow: Sprite2D = Sprite2D.new()
	contact_shadow = shadow
	shadow.texture = preload("res://assets/lighting/contact_shadow.png")
	shadow.position = Vector2(0,-1)
	shadow.scale = Vector2(1.1,1)
	shadow.z_index = 3
	add_child(shadow)
	actor.play(&"idle")

func configure_actor_scale(value: float) -> void:
	actor_scale = value
	actor.scale = Vector2.ONE * value
	actor.position.y = SDActorFrames.OFFSET * value
	contact_shadow.scale = Vector2(1.1,1.0) * value
	# Icon remains full-sized for readability, but follows the head.
	indicator.position = indicator_offset * value

func update_indicator(player_x: float, selected: bool, enabled: bool) -> void:
	super.update_indicator(player_x, selected, enabled)
	if actor != null and selected and absf(player_x-global_position.x)>10.0:
		actor.flip_h = player_x<global_position.x

func begin_talk() -> void:
	talking = true
	actor.play(&"talk")

func end_talk() -> void:
	talking = false
	actor.play(&"idle")
