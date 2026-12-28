extends Node2D
## Her bölümün kökü: müziği başlatır, ayıcıkları sayar, kontrol noktasını uygular.

@export_range(0, 5) var level_number := 0

func _ready() -> void:
	GameManager.enter_level(level_number)
	if level_number > 0:
		AudioManager.play_music(GameManager.LEVELS[level_number - 1].music)
	var total := get_tree().get_node_count_in_group("collectibles")
	var already := 0
	if not GameManager.checkpoint.is_empty():
		$Player.global_position = GameManager.checkpoint.position
		for path: NodePath in GameManager.checkpoint.collected:
			var teddy := get_node_or_null(path)
			if teddy:
				teddy.remove_from_group("collectibles")
				teddy.queue_free()
				already += 1
		var camera := $Player.get_node_or_null("Camera2D") as Camera2D
		if camera:
			camera.reset_smoothing.call_deferred()
	GameManager.start_level(total, already)

func _process(delta: float) -> void:
	GameManager.level_time += delta
