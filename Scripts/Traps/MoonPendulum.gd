@tool
extends Node2D
## Sallanan ay: sabit periyotlu bir sarkaç. Yolu soluk bir yay ile gösterilir.

@export var length := 220.0:
	set(value):
		length = value
		_layout()
@export_range(5.0, 85.0) var swing_degrees := 48.0:
	set(value):
		swing_degrees = value
		queue_redraw()
@export var period := 2.8
@export var phase := 0.0

var clock := 0.0

func _ready() -> void:
	_layout()
	clock = phase
	if Engine.is_editor_hint():
		set_physics_process(false)

func _layout() -> void:
	var weight := get_node_or_null("Arm/Weight") as Node2D
	if weight:
		weight.position.y = length
		($Arm/Rope as Line2D).points = PackedVector2Array([Vector2.ZERO, Vector2(0, length - 38.0)])
	queue_redraw()

func _physics_process(delta: float) -> void:
	clock += delta
	$Arm.rotation = deg_to_rad(swing_degrees) * sin(clock * TAU / period)

func _draw() -> void:
	var a := deg_to_rad(swing_degrees)
	var points := PackedVector2Array()
	for i in 33:
		points.append(Vector2.DOWN.rotated(lerpf(-a, a, i / 32.0)) * length)
	for i in range(0, 32, 2):
		draw_line(points[i], points[i + 1], Color(0.64, 0.23, 0.3, 0.45), 2.0, true)
	draw_circle(Vector2.ZERO, 7.0, Color("8e8c93"), true, -1.0, true)
