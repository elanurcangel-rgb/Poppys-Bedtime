extends Area2D
## Toplanabilir ayıcık: süzülür, ara sıra gözünü kırpar, toplanınca yıldızlara karışır.

@export var amplitude := 4.0
@export var frequency := 2.6

var elapsed := 0.0
@onready var base_y := position.y
@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("collectibles")
	elapsed = fmod(position.x * 0.013, TAU)
	sprite.frame = int(position.x) % 4

func _process(delta: float) -> void:
	elapsed += delta
	position.y = base_y + amplitude * sin(frequency * elapsed)
	sprite.rotation = 0.06 * sin(frequency * 0.6 * elapsed)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player") or not body.movement_enabled or not is_in_group("collectibles"):
		return
	remove_from_group("collectibles")
	set_process(false)
	GameManager.add_score(self)
	AudioManager.play("teddy_all" if GameManager.remaining_coins() == 0 else "teddy", -3.0)
	$Stars.restart()
	$Glow.hide()
	var animation := create_tween()
	animation.tween_property(sprite, "scale", sprite.scale * 1.35, 0.09).set_trans(Tween.TRANS_BACK)
	animation.tween_property(sprite, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	animation.parallel().tween_property(sprite, "position:y", -34.0, 0.2)
	animation.parallel().tween_property(sprite, "rotation", 0.9, 0.2)
	animation.tween_interval(0.5)
	animation.tween_callback(queue_free)
