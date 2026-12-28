extends CanvasLayer
## Oyun içi arayüz: sayaç, bölüm adı, uyarı mesajı ve panellerin (duraklat, öldün, tamamlandı) yönetimi.

@onready var counter: Label = %Count
@onready var chapter: Label = %Chapter
@onready var teddy_icon: TextureRect = %Teddy
@onready var hud: Control = %Hud
@onready var card: Control = %TitleCard
@onready var message: Label = %Message
@onready var message_panel: Control = %MessagePanel
@onready var message_timer: Timer = $MessageTimer
@onready var pause_menu: Control = %PauseMenu
@onready var game_over: Control = %GameOver
@onready var complete: Control = %LevelComplete

var _ended := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.progress_changed.connect(_set_progress)
	GameManager.exit_locked.connect(_show_remaining)
	GameManager.player_died.connect(_on_player_died)
	GameManager.level_completed.connect(_on_level_completed)
	GameManager.checkpoint_reached.connect(_on_checkpoint)
	%PauseButton.pressed.connect(_open_pause)
	message_panel.hide()
	_set_progress(GameManager.score, GameManager.total_coins)
	_show_card.call_deferred()

func _show_card() -> void:
	var level: int = GameManager.current_level
	if level <= 0:
		card.hide()
		chapter.hide()
		return
	chapter.text = "Bölüm %d" % level
	if not GameManager.checkpoint.is_empty():
		card.hide()
		return
	%CardChapter.text = "BÖLÜM %d" % level
	%CardTitle.text = GameManager.level_name(level)
	card.modulate.a = 0.0
	card.show()
	var tween := create_tween()
	tween.tween_property(card, "modulate:a", 1.0, 0.5).set_delay(0.3)
	tween.tween_interval(1.5)
	tween.tween_property(card, "modulate:a", 0.0, 0.7)
	tween.tween_callback(card.hide)

func _set_progress(collected: int, total: int) -> void:
	counter.text = "%d / %d" % [collected, total]
	if collected > 0:
		teddy_icon.pivot_offset = teddy_icon.size * 0.5
		var tween := create_tween()
		tween.tween_property(teddy_icon, "scale", Vector2(1.3, 1.3), 0.08)
		tween.tween_property(teddy_icon, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if total > 0 and collected == total:
		_show_message("Hepsi burada! Şimdi yatağına git.")

func _show_remaining(remaining: int) -> void:
	_show_message("%d ayıcık daha seni bekliyor" % remaining)

func _on_checkpoint() -> void:
	_show_message("Gece lambası yandı")

func _show_message(text: String) -> void:
	message.text = text
	message_panel.show()
	message_panel.modulate.a = 0.0
	create_tween().tween_property(message_panel, "modulate:a", 1.0, 0.18)
	message_timer.start()

func _on_message_timeout() -> void:
	var tween := create_tween()
	tween.tween_property(message_panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(message_panel.hide)

func _on_player_died() -> void:
	_ended = true
	game_over.open()

func _on_level_completed(level: int) -> void:
	_ended = true
	if level >= GameManager.LEVELS.size():
		SceneTransition.go_to(GameManager.ENDING, SceneTransition.Mode.WHITE)
	else:
		hud.hide()
		complete.open(level)

func _open_pause() -> void:
	if not _ended and not get_tree().paused and not SceneTransition.transitioning:
		pause_menu.open()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Pause") and not get_tree().paused:
		_open_pause()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and DisplayServer.get_name() != "headless" and not get_tree().root.has_meta("no_autopause"):
		_open_pause()
