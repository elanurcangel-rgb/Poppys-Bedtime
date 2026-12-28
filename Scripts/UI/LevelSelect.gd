extends Control

func _ready() -> void:
	GameManager.current_level = 0
	AudioManager.play_music("menu")
	var cards := %Cards.get_children()
	for i in cards.size():
		var level := i + 1
		var open: bool = level <= GameManager.unlocked
		var card: Button = cards[i]
		card.setup(level, open)
		card.pressed.connect(func() -> void: GameManager.play_level(level))
	%Intro.pressed.connect(func() -> void: SceneTransition.go_to(GameManager.INTRO))
	%Back.pressed.connect(_back)
	(cards[GameManager.unlocked - 1] as Control).grab_focus.call_deferred()

func _back() -> void:
	SceneTransition.go_to(GameManager.MENU)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
