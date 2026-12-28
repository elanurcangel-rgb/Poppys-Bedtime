extends Overlay

var level := 1

func _ready() -> void:
	super()
	%Next.pressed.connect(func() -> void: choose(func() -> void:
		SceneTransition.go_to(GameManager.next_scene_after(level), SceneTransition.Mode.LOADING)))
	%Replay.pressed.connect(func() -> void: choose(GameManager.play_level.bind(level)))
	%Menu.pressed.connect(func() -> void: choose(SceneTransition.go_to.bind(GameManager.MENU)))

func open(finished_level: int) -> void:
	level = finished_level
	%Title.text = GameManager.level_name(level)
	%Teddies.text = "%d / %d ayıcık" % [GameManager.score, GameManager.total_coins]
	%Time.text = "Süre  %s" % GameManager.time_text(GameManager.level_time)
	reveal()
