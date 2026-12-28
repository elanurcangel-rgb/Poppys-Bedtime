@tool
extends Area2D
## Süzülen gölge: noktalı çizgiyle gösterilen rota üzerinde düzenli gidip gelir. Ezilemez.

@export var travel := Vector2(0, 220):
	set(value):
		travel = value
		queue_redraw()
@export var period := 3.4
@export var phase := 0.0

var clock := 0.0
var offset := Vector2.ZERO
@onready var origin := position
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	clock = phase
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	sprite.play(&"float")

func _physics_process(delta: float) -> void:
	clock += delta
	offset = travel * (0.5 - 0.5 * cos(clock * TAU / period))
	position = origin + offset
	if absf(travel.x) > 1.0:
		sprite.flip_h = sin(clock * TAU / period) * travel.x < 0.0
	sprite.rotation = 0.07 * sin(clock * 2.3)
	queue_redraw()

func _draw() -> void:
	var count := int(travel.length() / 22.0)
	for i in count + 1:
		draw_circle(travel * (float(i) / maxi(count, 1)) - offset, 2.2, Color(0.64, 0.63, 0.67, 0.42), true, -1.0, true)
