extends Control

@onready var settings: Control = %Settings
@onready var buttons: Control = %Buttons

func _ready() -> void:
	get_tree().paused = false
	GameManager.current_level = 0
	AudioManager.play_music("menu")
	var fresh: bool = GameManager.unlocked <= 1 and not GameManager.intro_seen
	%Play.text = "Uykuya Dal" if fresh else "Devam Et"
	%Play.pressed.connect(_play)
	%Levels.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.LEVEL_SELECT))
	%SettingsButton.pressed.connect(func() -> void:
		buttons.get_parent().hide()
		settings.open())
	%Credits.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.CREDITS))
	%Quit.pressed.connect(func() -> void: get_tree().quit())
	settings.closed.connect(func() -> void:
		buttons.get_parent().show()
		%SettingsButton.grab_focus())
	%Play.grab_focus.call_deferred()
	var children := buttons.get_children()
	for i in children.size():
		children[i].modulate.a = 0.0
		create_tween().tween_property(children[i], "modulate:a", 1.0, 0.35).set_delay(0.15 + i * 0.07)

func _play() -> void:
	if GameManager.unlocked <= 1 and not GameManager.intro_seen:
		SceneTransition.go_to(GameManager.INTRO)
	else:
		GameManager.play_level(GameManager.unlocked)

func _unhandled_input(event: InputEvent) -> void:
	if settings.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		settings.close()
