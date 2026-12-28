extends Area2D
## Bölüm sonundaki yatak. Bütün ayıcıklar toplanmadan geçiş vermez.

## Boş bırakılırsa GameManager'daki bölüm sırası kullanılır.
@export_file("*.tscn") var next_scene_path := ""

var transitioning := false
@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Node2D = get_node_or_null("Glow")

func _ready() -> void:
	GameManager.progress_changed.connect(_on_progress_changed)
	if glow:
		glow.modulate.a = 0.0

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player") or not body.movement_enabled or transitioning:
		return
	var remaining := GameManager.remaining_coins()
	if remaining > 0:
		AudioManager.play("locked", -6.0)
		GameManager.exit_locked.emit(remaining)
		var shake := create_tween()
		for i in 4:
			shake.tween_property(sprite, "rotation", 0.03 * (1 if i % 2 == 0 else -1), 0.05)
		shake.tween_property(sprite, "rotation", 0.0, 0.05)
		return
	transitioning = true
	body.movement_enabled = false
	_climb_in(body)

## Poppy yatağa atlar, sonra bölüm tamamlanır.
func _climb_in(body: Node2D) -> void:
	AudioManager.play("level_complete", -4.0)
	body.velocity = Vector2.ZERO
	var poppy: AnimatedSprite2D = body.player_sprite
	poppy.animation = &"Jump"
	poppy.pause()
	poppy.frame = 2
	body.z_index = 3
	var target := global_position + Vector2(8, 6) * global_scale
	var hop := create_tween()
	hop.tween_property(body, "global_position:x", target.x, 0.42)
	hop.parallel().tween_property(body, "global_position:y", target.y - 74.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.parallel().tween_property(body, "global_position:y", target.y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.24)
	hop.tween_callback(func() -> void:
		poppy.play(&"Sleep"))
	hop.tween_property(sprite, "scale", sprite.scale * Vector2(1.06, 0.92), 0.07)
	hop.tween_property(sprite, "scale", sprite.scale, 0.12)
	hop.tween_interval(0.45)
	hop.tween_callback(_finish)

func _finish() -> void:
	GameManager.complete_level()
	if GameManager.level_completed.get_connections().is_empty():
		var path := next_scene_path if next_scene_path else GameManager.next_scene_after(GameManager.current_level)
		SceneTransition.go_to(path, SceneTransition.Mode.LOADING)

func _on_progress_changed(collected: int, total: int) -> void:
	if total > 0 and collected == total:
		if glow:
			create_tween().tween_property(glow, "modulate:a", 1.0, 0.8)
		for body in get_overlapping_bodies():
			_on_body_entered(body)
