@tool
class_name InkSlider
extends HSlider
## Yıldız tutamaçlı ses ayarı.

var _hover := false

func _ready() -> void:
	for style in ["slider", "grabber_area", "grabber_area_highlight"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for icon in ["grabber", "grabber_highlight", "grabber_disabled"]:
		add_theme_icon_override(icon, _clear_icon())
	custom_minimum_size.y = maxf(custom_minimum_size.y, 38.0)
	value_changed.connect(func(_v: float) -> void: queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(_set_hover.bind(true))
	mouse_exited.connect(_set_hover.bind(false))

func _set_hover(on: bool) -> void:
	_hover = on
	queue_redraw()

func _clear_icon() -> Texture2D:
	return ImageTexture.create_from_image(Image.create(30, 34, false, Image.FORMAT_RGBA8))

func _draw() -> void:
	var y := size.y * 0.5
	var hot := has_focus() or _hover
	var x := 15.0 + (size.x - 30.0) * ratio
	draw_dashed_line(Vector2(8, y), Vector2(size.x - 8, y), Ink.GREY, 2.6, 7.0, true, true)
	if x > 12.0:
		draw_line(Vector2(8, y), Vector2(x, y), Ink.PAPER, 4.0, true)
	Ink.star(self, Vector2(x, y), 15.0 if hot else 12.5, Ink.VELVET if hot else Ink.PAPER, Ink.PAPER if hot else Ink.BLACK)
