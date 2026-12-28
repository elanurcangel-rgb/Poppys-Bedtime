extends Node2D
## Açılış ve final animasyonlarının oynatıcısı. Bütün hareketler AnimationPlayer'daki "story" animasyonundadır.

@export_file("*.tscn") var next_scene := ""
@export var next_mode := 0
@export var track := "menu"
@export var marks_intro_seen := false

const STAGE := Vector2(1152, 648)
var leaving := false
var _bars: Array[ColorRect] = []
@onready var stage: Node2D = $Stage
@onready var player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	AudioManager.play_music(track)
	get_viewport().size_changed.connect(_fit)
	_fit()
	player.animation_finished.connect(func(_name: StringName) -> void: _leave())
	%Skip.pressed.connect(_leave)
	player.play(&"story")

func _fit() -> void:
	var view := get_viewport_rect().size
	stage.scale = Vector2.ONE * minf(view.x / STAGE.x, view.y / STAGE.y)
	stage.position = (view - STAGE * stage.scale) * 0.5
	_fit_bars(view)

## 16:9 dışındaki ekranlarda sahnenin çevresi siyah şeritle kapanır.
func _fit_bars(view: Vector2) -> void:
	if _bars.is_empty():
		var holder := CanvasLayer.new()
		add_child(holder)
		for i in 4:
			var bar := ColorRect.new()
			bar.color = Color("08080a")
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(bar)
			_bars.append(bar)
	var edge := stage.position
	var places: Array[Rect2] = [
		Rect2(0, 0, edge.x, view.y), Rect2(view.x - edge.x, 0, edge.x, view.y),
		Rect2(0, 0, view.x, edge.y), Rect2(0, view.y - edge.y, view.x, edge.y),
	]
	for i in 4:
		_bars[i].position = places[i].position
		_bars[i].size = places[i].size

func _leave() -> void:
	if leaving:
		return
	leaving = true
	if marks_intro_seen:
		GameManager.intro_seen = true
		GameManager.save_game()
	SceneTransition.go_to(next_scene, next_mode as SceneTransition.Mode)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("Pause"):
		get_viewport().set_input_as_handled()
		_leave()

## AnimationPlayer'daki çağrı izleri tarafından kullanılır.
func sound(sound_name: String, volume := -4.0) -> void:
	if not leaving:
		AudioManager.play(sound_name, volume)
