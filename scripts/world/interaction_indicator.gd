class_name SDInteractionIndicator
extends Node2D
## Small world-space pictogram; no light bloom, no constant markers across the map.
enum Kind {DOOR, PICKUP, INSPECT, TALK}
var kind: Kind = Kind.INSPECT
var focused: bool = false

func _ready() -> void:
	z_index = 24
	var surface: CanvasItemMaterial = CanvasItemMaterial.new()
	surface.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = surface
	hide()

func present(value: bool, selected: bool) -> void:
	visible = value
	if focused != selected:
		focused = selected
		queue_redraw()

func _draw() -> void:
	var ink: Color = Color("#f7deb0") if focused else Color("#ddd9ca")
	var rim: Color = Color("#e6bd77") if focused else Color("#9c9b8e")
	var radius: float = 13.0 if focused else 10.0
	draw_circle(Vector2(1, 2), radius+1.0, Color(0.02, 0.02, 0.02, 0.65))
	draw_circle(Vector2.ZERO, radius, Color(0.07, 0.11, 0.12, 0.94))
	draw_arc(Vector2.ZERO, radius-0.5, 0.0, TAU, 24, rim, 1.0, false)
	var scale_icon: float = 1.0 if focused else 0.82
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE*scale_icon)
	match kind:
		Kind.DOOR:
			draw_rect(Rect2(-6, -7, 9, 14), ink, false, 1.2)
			draw_line(Vector2(-1, 0), Vector2(7, 0), ink, 1.6)
			draw_polyline(PackedVector2Array([Vector2(4,-3),Vector2(7,0),Vector2(4,3)]), ink, 1.6)
		Kind.PICKUP:
			draw_rect(Rect2(-6, 1, 12, 5), ink, false, 1.2)
			draw_line(Vector2(0, -7), Vector2(0, 2), ink, 1.6)
			draw_polyline(PackedVector2Array([Vector2(-3,-1),Vector2(0,2),Vector2(3,-1)]), ink, 1.6)
		Kind.TALK:
			draw_rect(Rect2(-7,-6,14,10),ink,false,1.4)
			draw_polyline(PackedVector2Array([Vector2(-3,4),Vector2(-5,7),Vector2(0,4)]),ink,1.4)
			for x: int in [-3,0,3]:
				draw_circle(Vector2(x,-1),0.8,ink)
		Kind.INSPECT:
			draw_arc(Vector2(-2,-2), 4.5, 0, TAU, 16, ink, 1.6, false)
			draw_line(Vector2(1.5,1.5), Vector2(6,6), ink, 1.8)
	draw_set_transform(Vector2.ZERO)
	# The small pointer visually ties the marker to the object below.
	draw_colored_polygon(PackedVector2Array([Vector2(-3,radius-1),Vector2(3,radius-1),Vector2(0,radius+4)]), rim)
