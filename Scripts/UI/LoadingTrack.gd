@tool
extends Control
## Loading göstergesi: Poppy ilerledikçe kesik çizgi, tebeşir çizgisine dönüşür.

@export_range(0.0, 1.0) var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()

func _draw() -> void:
	var y := size.y * 0.5
	draw_dashed_line(Vector2(0, y), Vector2(size.x, y), Color("55535c"), 2.0, 7.0, true, true)
	var points := PackedVector2Array()
	var end := size.x * progress
	var x := 0.0
	while x < end:
		points.append(Vector2(x, y + sin(x * 0.11) * 0.9 + sin(x * 0.037) * 0.8))
		x += 6.0
	points.append(Vector2(end, y))
	if points.size() > 1:
		draw_polyline(points, Color("f7f4ef"), 3.4, true)
