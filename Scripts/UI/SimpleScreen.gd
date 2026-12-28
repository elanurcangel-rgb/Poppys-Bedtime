extends Control
## Credits ve oyun sonu ekranları.

@export var track := "menu"

func _ready() -> void:
	GameManager.current_level = 0
	AudioManager.play_music(track)
	if has_node("%Stats"):
		var total := 0.0
		for level: int in GameManager.best_times:
			total += GameManager.best_times[level]
		var text := "Bütün ayıcıklar evde."
		if GameManager.best_times.size() == GameManager.LEVELS.size():
			text += "   En iyi toplam süre  %s" % GameManager.time_text(total)
		%Stats.text = text
	if has_node("%Levels"):
		%Levels.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.LEVEL_SELECT))
	if has_node("%Credits"):
		%Credits.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.CREDITS))
	%Menu.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.MENU))
	%Menu.grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneTransition.go_to(GameManager.MENU)
