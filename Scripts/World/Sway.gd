extends Node2D
## Arka plan objeleri için hafif süzülme, sallanma veya göz kırpma.

enum Motion { FLOAT, SWING, BLINK, PULSE }
@export var motion := Motion.FLOAT
@export var amount := 8.0
@export var speed := 0.6
@export var phase := 0.0

var clock := 0.0
@onready var home := position
@onready var home_scale := scale
@onready var home_alpha := modulate.a

func _process(delta: float) -> void:
	clock += delta
	var t := clock * speed + phase
	match motion:
		Motion.FLOAT:
			position.y = home.y + sin(t) * amount
			rotation = sin(t * 0.7) * amount * 0.004
		Motion.SWING:
			rotation = sin(t) * deg_to_rad(amount)
		Motion.BLINK:
			var k := fmod(t, 5.0)
			scale.y = home_scale.y * (absf(k - 0.15) / 0.15 if k < 0.3 else 1.0)
		Motion.PULSE:
			modulate.a = home_alpha * (0.72 + 0.28 * sin(t))
