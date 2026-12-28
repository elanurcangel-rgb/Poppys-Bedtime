@tool
class_name InkButton
extends Button
## Poppy'nin çizgisiyle çizilen buton: normal, hover, focus, pressed ve disabled durumları vardır.

enum Rank { PRIMARY, SECONDARY, QUIET }
@export var rank := Rank.SECONDARY:
	set(value):
		rank = value
		_restyle()

var heat := 0.0
var wiggle := 0.0
var _tick := 0

func _ready() -> void:
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var box := StyleBoxEmpty.new()
		box.set_content_margin_all(10.0)
		box.content_margin_left = 30.0
		box.content_margin_right = 30.0
		add_theme_stylebox_override(style, box)
	# Yazıyı _draw çizer; Button kendi yazısını yalnızca ölçü için kullanır.
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(state, Color.TRANSPARENT)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_restyle()
	if Engine.is_editor_hint():
		set_process(false)
		return
	focus_entered.connect(func() -> void:
		if is_visible_in_tree(): AudioManager.play("ui_move", -10.0))
	mouse_entered.connect(func() -> void:
		if focus_mode != Control.FOCUS_NONE:
			if not disabled: grab_focus())
	pressed.connect(func() -> void: AudioManager.play("ui_click", -5.0))
	resized.connect(func() -> void: pivot_offset = size * 0.5)
	pivot_offset = size * 0.5

func _restyle() -> void:
	queue_redraw()

func _process(delta: float) -> void:
	var target := 1.0 if (has_focus() or is_hovered()) and not disabled else 0.0
	var before := heat
	heat = move_toward(heat, target, delta * 7.0)
	if heat > 0.0:
		_tick += 1
		if _tick % 10 == 0:
			wiggle = fmod(wiggle + 1.0, 3.0)
			queue_redraw()
	if before != heat:
		queue_redraw()
	scale = Vector2.ONE * (0.97 if button_pressed or is_pressed() else 1.0 + 0.025 * heat)

func _draw() -> void:
	var rect := Rect2(Vector2(4, 4), size - Vector2(8, 8))
	var line := Ink.outline(rect, 18.0, 1.3, wiggle)
	var down := is_pressed()
	var text_color := Ink.PAPER
	if disabled:
		Ink.stroke(self, line, Color(Ink.GREY, 0.5), 2.0)
		text_color = Ink.GREY
	elif down:
		Ink.fill_shape(self, line, Ink.VELVET)
		Ink.stroke(self, line, Ink.PAPER, 3.0)
	else:
		var base := Ink.PAPER if rank == Rank.PRIMARY else Color(Ink.DARK, 0.0 if rank == Rank.QUIET else 0.92)
		Ink.fill_shape(self, line, base.lerp(Ink.PAPER, heat))
		if rank != Rank.QUIET or heat > 0.0:
			Ink.stroke(self, line, Ink.CHALK.lerp(Ink.PAPER, heat) if rank != Rank.QUIET else Color(Ink.PAPER, heat), 2.6)
		if rank == Rank.PRIMARY:
			text_color = Ink.BLACK
		else:
			text_color = (Ink.PAPER if rank == Rank.SECONDARY else Ink.CHALK).lerp(Ink.BLACK, heat)
	if heat > 0.05 and not down:
		for side in [-1.0, 1.0]:
			Ink.star(self, Vector2(size.x * 0.5 + side * (size.x * 0.5 + 10.0 * heat), size.y * 0.5), 10.0 * heat, Ink.VELVET, Ink.PAPER, sin(wiggle * 2.0) * 0.15)
	var font := get_theme_font("font")
	var font_size := get_theme_font_size("font_size")
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var at := Vector2((size.x - text_size.x) * 0.5, (size.y - text_size.y) * 0.5 + font.get_ascent(font_size))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
