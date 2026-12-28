@tool
extends Area2D
## Göz tuzağı: açıkken üzerinden geçilebilir. İris kızarınca kapanmak üzeredir.

@export var open_time := 1.7
@export var alert_time := 0.65
@export var shut_time := 0.7
@export var phase := 0.0

const CLOSING := 0.09
const OPENING := 0.22
var clock := 0.0
var state := -1
@onready var sprite: Sprite2D = $Sprite2D
@onready var hit: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	clock = phase
	hit.disabled = true

func cycle() -> float:
	return open_time + alert_time + CLOSING + shut_time + OPENING

func _physics_process(delta: float) -> void:
	clock = fmod(clock + delta, cycle())
	var limits := [open_time, open_time + alert_time, open_time + alert_time + CLOSING, open_time + alert_time + CLOSING + shut_time, INF]
	var now := 0
	while clock >= limits[now]:
		now += 1
	if now != state:
		state = now
		sprite.frame = [0, 1, 2, 3, 2][state]
		hit.set_deferred("disabled", state != 2 and state != 3)
		if state == 1:
			AudioManager.play_at("eye_warn", global_position, -13.0)
		elif state == 2:
			AudioManager.play_at("eye_snap", global_position, -5.0)
			var tween := create_tween()
			tween.tween_property(sprite, "scale:y", sprite.scale.x * 0.86, 0.08)
			tween.tween_property(sprite, "scale:y", sprite.scale.x, 0.14)
	sprite.position.x = sin(clock * 48.0) * 1.6 if state == 1 else 0.0
