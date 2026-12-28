@tool
extends Area2D
## Zamanlı dikenler: gizli -> titreyerek uyarı -> dışarıda -> gizli. Yalnızca dışarıdayken öldürür.

@export var hidden_time := 1.4
@export var warn_time := 0.6
@export var out_time := 0.9
@export var phase := 0.0

const HIDDEN_Y := 52.0
var clock := 0.0
var state := -1
@onready var art: Node2D = $Art
@onready var hit: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	clock = phase
	art.position.y = HIDDEN_Y
	hit.disabled = true

func cycle() -> float:
	return hidden_time + warn_time + out_time

func _physics_process(delta: float) -> void:
	clock = fmod(clock + delta, cycle())
	var now := 0 if clock < hidden_time else (1 if clock < hidden_time + warn_time else 2)
	if now != state:
		state = now
		hit.set_deferred("disabled", state != 2)
		if state == 1:
			AudioManager.play_at("thorn_warn", global_position, -9.0)
		elif state == 2:
			AudioManager.play_at("thorn_out", global_position, -8.0)
	match state:
		0: art.position.y = move_toward(art.position.y, HIDDEN_Y, 260.0 * delta)
		1:
			art.position.y = move_toward(art.position.y, 37.0, 90.0 * delta)
			art.position.x = sin(clock * 55.0) * 1.8
		2:
			art.position.y = move_toward(art.position.y, 0.0, 900.0 * delta)
			art.position.x = 0.0
