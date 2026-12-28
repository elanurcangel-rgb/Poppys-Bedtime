extends Area2D
## Gece lambası: kontrol noktası. Yakılınca Poppy ölse de buradan devam eder.

var lit := false
@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Sprite2D = $Glow

func _ready() -> void:
	glow.modulate.a = 0.0
	var saved: Variant = GameManager.checkpoint.get("position")
	if saved != null and (saved as Vector2).distance_to(global_position) < 8.0:
		_light(false)

func _on_body_entered(body: Node2D) -> void:
	if lit or not body.is_in_group("Player") or not body.movement_enabled:
		return
	_light(true)
	GameManager.save_checkpoint(global_position)

func _light(animate: bool) -> void:
	lit = true
	sprite.frame = 1
	if not animate:
		glow.modulate.a = 1.0
		return
	AudioManager.play("checkpoint", -4.0)
	var tween := create_tween().set_parallel()
	tween.tween_property(glow, "modulate:a", 1.0, 0.5)
	tween.tween_property(sprite, "scale", sprite.scale * Vector2(0.9, 1.14), 0.1)
	tween.chain().tween_property(sprite, "scale", sprite.scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
