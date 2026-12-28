@tool
class_name LevelCard
extends Button
## Bölüm seçme kartı: küçük illüstrasyon, bölüm adı, en iyi süre veya kilit.

const ART := preload("res://Assets/Dream/UI/level_cards.png")
const LOCK := preload("res://Assets/Dream/UI/lock.png")

@export_range(1, 5) var level := 1
var open := true
var heat := 0.0

func _ready() -> void:
	for style in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if Engine.is_editor_hint():
		set_process(false)
		return
	focus_entered.connect(func() -> void: AudioManager.play("ui_move", -10.0))
	mouse_entered.connect(func() -> void:
		if not disabled: grab_focus())
	pressed.connect(func() -> void: AudioManager.play("ui_click", -5.0))
	resized.connect(func() -> void: pivot_offset = size * 0.5)

func setup(number: int, is_open: bool) -> void:
	level = number
	open = is_open
	disabled = not is_open
	focus_mode = Control.FOCUS_ALL if is_open else Control.FOCUS_NONE
	queue_redraw()

func _process(delta: float) -> void:
	var target := 1.0 if open and (has_focus() or is_hovered()) else 0.0
	if heat != target:
		heat = move_toward(heat, target, delta * 7.0)
		scale = Vector2.ONE * (1.0 + 0.05 * heat)
		queue_redraw()

func _draw() -> void:
	var picture := Rect2(Vector2(8, 8), Vector2(size.x - 16, (size.x - 16) * 190.0 / 280.0))
	var part := ART.get_size() / Vector2(5, 1)
	draw_texture_rect_region(ART, picture, Rect2(Vector2(part.x * (level - 1), 0), part), Color.WHITE if open else Color(0.35, 0.35, 0.38))
	var frame := Ink.outline(picture.grow(3), 14.0, 1.5, level)
	Ink.stroke(self, frame, Ink.PAPER if heat > 0.0 else (Ink.CHALK if open else Ink.GREY), 3.0 + 1.6 * heat)
	if not open:
		var lock_size := Vector2(38, 44)
		draw_texture_rect(LOCK, Rect2(picture.get_center() - lock_size * 0.5, lock_size), false)
	var font := get_theme_font("font")
	var bold := get_theme_font("bold", "Fonts") if has_theme_font("bold", "Fonts") else font
	var y := picture.end.y + 32.0
	var tint := Ink.PAPER if open else Ink.GREY
	draw_string(bold, Vector2(0, y), "Bölüm %d" % level, HORIZONTAL_ALIGNMENT_CENTER, size.x, 19, tint)
	draw_string(font, Vector2(0, y + 24), GameManager.level_name(level) if not Engine.is_editor_hint() else "…", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Ink.CHALK if open else Ink.GREY)
	if open and not Engine.is_editor_hint() and GameManager.best_times.has(level):
		draw_string(font, Vector2(0, y + 47), "En iyi  %s" % GameManager.time_text(GameManager.best_times[level]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Ink.GREY.lightened(0.15))
