extends CanvasLayer
## Sahne geçişleri. LOADING: Poppy yatağına koşarken sahne arka planda yüklenir.

enum Mode { FADE, LOADING, WHITE }

## Koşu en az bu kadar görünür; yükleme daha uzun sürerse gösterge onu bekler.
@export var minimum_run := 1.1
@export var fade_time := 0.35

const POPPY_FRAMES := preload("res://Assets/Dream/Poppy/poppy_frames.tres")
var transitioning := false

@onready var cover: ColorRect = %Cover
@onready var loading: Control = %Loading
@onready var runner: AnimatedSprite2D = %Runner
@onready var track: Control = %Track
@onready var title: Label = %LevelTitle
@onready var chapter: Label = %Chapter
@onready var bed: Sprite2D = %Bed

func _ready() -> void:
	layer = 50
	runner.sprite_frames = POPPY_FRAMES
	process_mode = Node.PROCESS_MODE_ALWAYS
	cover.hide()
	loading.hide()

## Eski çağrılarla uyumluluk.
func load_scene(target: PackedScene) -> bool:
	return go_to(target.resource_path, Mode.LOADING) if target else false

func go_to(path: String, mode := Mode.FADE) -> bool:
	if transitioning or path.is_empty():
		return false
	transitioning = true
	_change(path, mode)
	return true

func reload() -> bool:
	if transitioning:
		return false
	transitioning = true
	await _cover_in(Color.BLACK, 0.18)
	get_tree().paused = false
	get_tree().reload_current_scene()
	await get_tree().scene_changed
	transitioning = false
	await _cover_out(0.25)
	return true

func _change(path: String, mode: Mode) -> void:
	var tint := Color("f7f4ef") if mode == Mode.WHITE else Color.BLACK
	await _cover_in(tint, 0.8 if mode == Mode.WHITE else fade_time)
	get_tree().paused = false
	ResourceLoader.load_threaded_request(path)
	if mode == Mode.LOADING:
		await _run_to_bed(path)
	var progress := []
	while ResourceLoader.load_threaded_get_status(path, progress) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var scene := ResourceLoader.load_threaded_get(path) as PackedScene
	if scene == null:
		push_error("Sahne yüklenemedi: " + path)
		scene = load(GameManager.MENU)
	get_tree().change_scene_to_packed(scene)
	await get_tree().scene_changed
	await get_tree().process_frame
	loading.hide()
	transitioning = false
	await _cover_out(0.9 if mode == Mode.WHITE else fade_time + 0.1)

func _run_to_bed(path: String) -> void:
	var level := 0
	for i in GameManager.LEVELS.size():
		if GameManager.LEVELS[i].path == path:
			level = i + 1
	chapter.text = "BÖLÜM %d" % level if level else ""
	title.text = GameManager.level_name(level) if level else "Yükleniyor"
	_place(0.0)
	runner.scale = Vector2(0.36, 0.36)
	runner.rotation = 0.0
	runner.play(&"Walk")
	loading.show()
	await _cover_out(0.22)
	var shown := 0.0
	var progress := [0.0]
	while shown < 1.0:
		var status := ResourceLoader.load_threaded_get_status(path, progress)
		var ready_part: float = 1.0 if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS else progress[0] * 0.9
		shown = move_toward(shown, ready_part, get_process_delta_time() / minimum_run)
		_place(shown)
		await get_tree().process_frame
	# Yatağa küçük bir sıçrayış
	runner.play(&"Jump")
	var hop := create_tween().set_parallel()
	hop.tween_property(runner, "position:x", bed.position.x + 26.0, 0.34)
	hop.tween_property(runner, "position:y", runner.position.y - 74.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	hop.tween_property(runner, "position:y", runner.position.y - 34.0, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.2)
	hop.tween_property(bed, "scale", bed.scale * Vector2(1.05, 0.93), 0.08).set_delay(0.32)
	hop.chain().tween_property(bed, "scale", bed.scale, 0.1)
	await hop.finished
	await _cover_in(Color.BLACK, 0.2)

func _place(amount: float) -> void:
	runner.position = Vector2(lerpf(-250.0, 118.0, amount), -34.0)
	track.set(&"progress", amount)

func _cover_in(tint: Color, time: float) -> void:
	cover.color = Color(tint, cover.color.a if cover.visible else 0.0)
	cover.show()
	var tween := create_tween()
	tween.tween_property(cover, "color:a", 1.0, time)
	await tween.finished

func _cover_out(time: float) -> void:
	var tween := create_tween()
	tween.tween_property(cover, "color:a", 0.0, time)
	await tween.finished
	cover.hide()
