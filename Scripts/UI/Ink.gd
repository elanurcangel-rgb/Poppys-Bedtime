class_name Ink
## Elle çizilmiş hissi veren ortak arayüz çizimleri ve renkler. Vektörel olduğu için her çözünürlükte nettir.

const BLACK := Color("0c0b0e")
const DARK := Color("1b1a1f")
const GREY := Color("77757f")
const CHALK := Color("a3a2a8")
const PAPER := Color("f7f4ef")
const VELVET := Color("8a2438")

## Köşeleri yuvarlak, kenarları hafif titrek kapalı çizgi.
static func outline(rect: Rect2, radius: float, wobble := 1.4, seed_value := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	radius = minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	var corners := [rect.position + Vector2(rect.size.x - radius, radius), rect.end - Vector2(radius, radius), rect.position + Vector2(radius, rect.size.y - radius), rect.position + Vector2(radius, radius)]
	for c in 4:
		for i in 7:
			points.append(corners[c] + Vector2.UP.rotated((c + i / 6.0) * PI * 0.5) * radius)
		var from := points[points.size() - 1]
		var to: Vector2 = corners[(c + 1) % 4] + Vector2.UP.rotated((c + 1) * PI * 0.5) * radius
		var steps := int(from.distance_to(to) / 16.0)
		for i in range(1, steps):
			points.append(from.lerp(to, float(i) / steps))
	for i in points.size():
		var p := points[i]
		points[i] = p + Vector2(sin(p.y * 0.09 + p.x * 0.05 + seed_value * 2.1), cos(p.x * 0.07 + p.y * 0.04 + seed_value * 1.7)) * wobble
	return points

static func fill_shape(item: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	item.draw_colored_polygon(points, color)

static func stroke(item: CanvasItem, points: PackedVector2Array, color: Color, width: float) -> void:
	var closed := points.duplicate()
	closed.append(points[0])
	closed.append(points[1])
	item.draw_polyline(closed, color, width, true)

static func star(item: CanvasItem, at: Vector2, radius: float, fill: Color, line: Color, turn := 0.0) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(at + Vector2.UP.rotated(turn + i * PI / 5) * radius * (1.0 if i % 2 == 0 else 0.54))
	item.draw_colored_polygon(points, fill)
	stroke(item, points, line, 2.2)
