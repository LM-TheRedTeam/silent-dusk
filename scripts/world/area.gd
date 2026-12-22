class_name SDLocation
extends Node2D

@export var area_id: StringName
@export var world_width: int = 3520
@export var interior: bool = false
## Uniform world units per authored actor pixel, never a transform on the whole CharacterBody.
@export_range(0.5, 1.0, 0.05) var actor_scale: float = 1.0
@export var location_key: StringName
@export var spawn_default: Vector2 = Vector2(290, 427)

func spawn_point(marker: StringName) -> Vector2:
	var node: Marker2D = get_node_or_null(NodePath("Spawns/" + String(marker))) as Marker2D
	return node.global_position if node != null else spawn_default

func nearest_interaction(player: MinhController) -> SDInteraction:
	var closest: SDInteraction = null
	var distance: float = 76.0 * actor_scale
	for child: Node in $Interactions.get_children():
		var point: SDInteraction = child as SDInteraction
		if point != null and point.visible:
			var d: float = absf(point.global_position.x - player.global_position.x)
			if d <= distance:
				closest = point
				distance = d
	return closest

func update_indicators(player: MinhController, selected: SDInteraction, enabled: bool) -> void:
	for child: Node in $Interactions.get_children():
		var point: SDInteraction = child as SDInteraction
		if point != null:
			point.update_indicator(player.global_position.x, point == selected, enabled)
