@tool
class_name InkPanel
extends PanelContainer
## Tebeşir konturlu panel.

@export var fill := Color(0.047, 0.043, 0.055, 0.97):
	set(value):
		fill = value
		queue_redraw()
@export var line := Color("a3a2a8"):
	set(value):
		line = value
		queue_redraw()
@export var radius := 26.0
@export var line_width := 2.8
@export var padding := Vector2(34, 28):
	set(value):
		padding = value
		_pad()

func _ready() -> void:
	_pad()

func _pad() -> void:
	var box := StyleBoxEmpty.new()
	box.content_margin_left = padding.x
	box.content_margin_right = padding.x
	box.content_margin_top = padding.y
	box.content_margin_bottom = padding.y
	add_theme_stylebox_override("panel", box)

func _draw() -> void:
	var shape := Ink.outline(Rect2(Vector2(3, 3), size - Vector2(6, 6)), radius, 1.6, size.x * 0.01)
	Ink.fill_shape(self, shape, fill)
	Ink.stroke(self, shape, line, line_width)
