@tool
extends StaticBody2D
## Kaybolan bulut platform. TOUCH: üstüne basınca uyanır ve dağılır. CYCLE: düzenli belirir/kaybolur.

enum Kind { TOUCH, CYCLE }
@export var kind := Kind.TOUCH
@export var warn_time := 0.75
@export var gone_time := 1.7
## Yalnızca CYCLE: uyarıdan önce katı kaldığı süre.
@export var solid_time := 1.5
@export var phase := 0.0

enum State { SOLID, WARN, GONE }
var state := State.SOLID
var timer := 0.0
@onready var sprite: Sprite2D = $Sprite2D
@onready var hit: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor

func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	if kind == Kind.CYCLE:
		timer = fmod(phase, solid_time + warn_time + gone_time)
		if timer >= solid_time + warn_time:
			timer -= solid_time + warn_time
			_enter(State.GONE, false)
		elif timer >= solid_time:
			timer -= solid_time
			_enter(State.WARN, false)

func _physics_process(delta: float) -> void:
	timer += delta
	match state:
		State.SOLID:
			sprite.position = Vector2(0, sin(Time.get_ticks_msec() * 0.002 + position.x) * 1.5)
			if (kind == Kind.CYCLE and timer >= solid_time) or (kind == Kind.TOUCH and _stood_on()):
				_enter(State.WARN)
		State.WARN:
			sprite.position = Vector2(sin(timer * 52.0) * 2.4, 2.0)
			sprite.modulate.a = 1.0 - 0.35 * timer / warn_time
			if timer >= warn_time:
				_enter(State.GONE)
		State.GONE:
			var ahead := gone_time - timer
			sprite.modulate.a = 0.13 + (0.22 * (0.5 + 0.5 * sin(timer * 22.0)) if ahead < 0.45 else 0.0)
			if timer >= gone_time:
				_enter(State.SOLID)

func _stood_on() -> bool:
	for body in sensor.get_overlapping_bodies():
		if body.is_in_group("Player") and body.is_on_floor():
			return true
	return false

func _enter(next: State, reset := true) -> void:
	state = next
	if reset:
		timer = 0.0
	hit.set_deferred("disabled", state == State.GONE)
	sprite.frame = 0 if state != State.WARN else 1
	match state:
		State.SOLID:
			sprite.modulate.a = 1.0
			var tween := create_tween()
			tween.tween_property(sprite, "scale", Vector2(0.37, 0.29), 0.07)
			tween.tween_property(sprite, "scale", Vector2(0.333, 0.333), 0.12)
		State.WARN:
			AudioManager.play_at("cloud_warn", global_position, -8.0)
		State.GONE:
			AudioManager.play_at("cloud_poof", global_position, -7.0)
			if is_node_ready():
				$Puff.restart()
