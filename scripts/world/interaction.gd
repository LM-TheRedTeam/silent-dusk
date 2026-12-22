class_name SDInteraction
extends Marker2D

@export var prompt_key: StringName
@export var target_area: StringName
@export var target_spawn: StringName = &"start"
@export var narrative_key: StringName

func is_door() -> bool:
	return not target_area.is_empty()
@export var record_evidence: bool = false
@export var thought_key: StringName
@export var pickup_id: StringName
@export var item_id: StringName

## World-space icon anchor; separate from ground-level interaction range.
@export var indicator_offset: Vector2 = Vector2(0, -92)
var indicator: SDInteractionIndicator
var interaction_scale: float = 1.0

func _ready() -> void:
	indicator = SDInteractionIndicator.new()
	indicator.kind = SDInteractionIndicator.Kind.DOOR if is_door() else (SDInteractionIndicator.Kind.PICKUP if not pickup_id.is_empty() else SDInteractionIndicator.Kind.INSPECT)
	indicator.position = indicator_offset
	if indicator.kind == SDInteractionIndicator.Kind.PICKUP:
		var art: Node2D = get_node_or_null("PickupArt") as Node2D
		if art != null:
			indicator.position = art.position + Vector2(0, -28)
	add_child(indicator)

func update_indicator(player_x: float, selected: bool, enabled: bool) -> void:
	if indicator != null:
		indicator.present(enabled and visible and absf(global_position.x-player_x) <= 175.0 * interaction_scale, selected and enabled and visible)


func action_pose() -> StringName:
	if is_door():
		return &"door"
	if not pickup_id.is_empty():
		var art: Node2D = get_node_or_null("PickupArt") as Node2D
		return &"pickup_low" if art == null or art.position.y > -65.0 else &"pickup_high"
	return &"interact"
