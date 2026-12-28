extends Overlay

@onready var settings: Control = %Settings

func _ready() -> void:
	super()
	%Resume.pressed.connect(close)
	%Restart.pressed.connect(func() -> void: choose(GameManager.restart_level))
	%SettingsButton.pressed.connect(_open_settings)
	%Levels.pressed.connect(func() -> void: choose(SceneTransition.go_to.bind(GameManager.LEVEL_SELECT)))
	%Menu.pressed.connect(func() -> void: choose(SceneTransition.go_to.bind(GameManager.MENU)))
	settings.closed.connect(func() -> void:
		panel.show()
		%SettingsButton.grab_focus())

func open() -> void:
	get_tree().paused = true
	panel.show()
	settings.hide()
	reveal()

func close() -> void:
	AudioManager.play("ui_back", -8.0)
	get_tree().paused = false
	conceal()

func _open_settings() -> void:
	panel.hide()
	settings.open()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or busy or not get_tree().paused:
		return
	if event.is_action_pressed("Pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if settings.visible:
			settings.close()
		else:
			close()
