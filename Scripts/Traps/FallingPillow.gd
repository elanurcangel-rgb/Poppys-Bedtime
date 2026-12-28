@tool
extends Area2D
## Düşen yastık: Poppy altına yaklaşınca uyanır, titrer, düşer, sonra ipiyle geri çekilir.

## Asılı olduğu noktadan yere kadar olan mesafe.
@export var drop := 260.0:
	set(value):
		drop = value
		queue_redraw()
@export var trigger_width := 150.0
@export var shake_time := 0.55
@export var rest_time := 0.7
@export var rise_time := 1.5

enum State { ASLEEP, SHAKE, FALL, REST, RISE }
var state := State.ASLEEP
var timer := 0.0
var speed := 0.0
var player: Node2D
@onready var body: Node2D = $Body
@onready var sprite: Sprite2D = $Body/Sprite2D
@onready var hit: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	hit.disabled = true

func _physics_process(delta: float) -> void:
	timer += delta
	match state:
		State.ASLEEP:
			body.rotation = sin(timer * 1.6) * 0.03
			if player == null:
				player = get_tree().get_first_node_in_group("Player")
			elif timer > 0.35:
				var offset := player.global_position - global_position
				if absf(offset.x) < trigger_width * 0.5 and offset.y > 0.0 and offset.y < drop + 60.0:
					_set_state(State.SHAKE)
					AudioManager.play_at("pillow_shake", global_position, -4.0)
		State.SHAKE:
			body.rotation = sin(timer * 58.0) * 0.07
			body.position.y = -6.0 * minf(timer / shake_time, 1.0)
			if timer >= shake_time:
				_set_state(State.FALL)
				speed = 120.0
				hit.set_deferred("disabled", false)
		State.FALL:
			body.rotation = 0.0
			speed += 2600.0 * delta
			body.position.y = minf(body.position.y + speed * delta, drop)
			if body.position.y >= drop - 0.5:
				_set_state(State.REST)
				AudioManager.play_at("pillow_thud", global_position + Vector2(0, drop), -2.0)
				$Dust.position.y = drop + 28.0
				$Dust.restart()
				var squash := create_tween()
				squash.tween_property(sprite, "scale", Vector2(0.38, 0.27), 0.06)
				squash.tween_property(sprite, "scale", Vector2(0.333, 0.333), 0.16)
		State.REST:
			if timer > 0.12 and not hit.disabled:
				hit.set_deferred("disabled", true)
			if timer >= rest_time:
				_set_state(State.RISE)
		State.RISE:
			body.position.y = drop * (1.0 - smoothstep(0.0, 1.0, timer / rise_time))
			if timer >= rise_time:
				body.position.y = 0.0
				_set_state(State.ASLEEP)
	hit.position.y = body.position.y
	queue_redraw()

func _set_state(next: State) -> void:
	state = next
	timer = 0.0
	sprite.frame = 1 if state in [State.SHAKE, State.FALL] else 0

func _draw() -> void:
	var y := 0.0 if Engine.is_editor_hint() else body.position.y
	draw_line(Vector2(0, -900), Vector2(0, y - 26.0), Color("6b6972"), 2.4, true)
	# Yerdeki gölge, düşeceği yeri önceden gösterir.
	var near := 0.35 if state == State.ASLEEP else 0.95
	var points := PackedVector2Array()
	for i in 25:
		points.append(Vector2(cos(i * TAU / 24) * 44.0, drop + 30.0 + sin(i * TAU / 24) * 5.0))
	draw_polyline(points, Color(Color("a13a4d"), near), 2.4, true)
