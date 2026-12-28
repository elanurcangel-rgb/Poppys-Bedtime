extends Overlay

func _ready() -> void:
	super()
	%Retry.pressed.connect(_retry)
	%Menu.pressed.connect(func() -> void: choose(SceneTransition.go_to.bind(GameManager.MENU)))

func open() -> void:
	%Hint.text = "Gece lambasından devam edeceksin" if not GameManager.checkpoint.is_empty() else "Derin bir nefes al ve yeniden dene"
	reveal()

func _retry() -> void:
	choose(func() -> void:
		AudioManager.respawn_sfx.play()
		GameManager.retry())

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("Restart") or event.is_action_pressed("Jump")):
		get_viewport().set_input_as_handled()
		_retry()
