extends Node2D
func _draw() -> void:
	draw_line(Vector2(-15,7),Vector2(15,-5),Color("#243332"),7.0,false)
	draw_line(Vector2(-15,6),Vector2(15,-6),Color("#7a8680"),4.0,false)
	draw_line(Vector2(-14,5),Vector2(14,-7),Color("#b9b6a0"),1.0,false)
	draw_circle(Vector2(-15,7),2.5,Color("#343f3a"))
