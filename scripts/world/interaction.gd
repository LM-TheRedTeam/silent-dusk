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
