extends Node2D

const DEFAULT_CANVAS := Vector2(1280.0, 720.0)
const GRID_SPACING := 96.0


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	if size == Vector2.ZERO:
		size = DEFAULT_CANVAS

	draw_rect(Rect2(Vector2.ZERO, size), Color("0b1220"), true)

	var grid_color := Color("243b53")
	for x in range(0, int(size.x), int(GRID_SPACING)):
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), grid_color, 1.0)
	for y in range(0, int(size.y), int(GRID_SPACING)):
		draw_line(Vector2(0.0, y), Vector2(size.x, y), grid_color, 1.0)

	draw_rect(Rect2(size * 0.17, size * 0.16), Color("4fd1c544"), true)
	draw_rect(Rect2(size * 0.17, size * 0.16), Color("98e2c6"), false, 3.0)

	draw_circle(size * Vector2(0.78, 0.34), 36.0, Color("f79009"))
	draw_circle(size * Vector2(0.72, 0.66), 64.0, Color("7c3aed55"))

