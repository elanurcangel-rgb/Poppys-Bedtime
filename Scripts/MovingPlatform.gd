extends AnimatableBody2D

@export var travel := Vector2(152, 0)
@export var travel_seconds := 2.1
@export var stop_seconds := 0.45

func _ready() -> void:
	var start := position
	var motion := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_interval(stop_seconds)
	motion.tween_property(self, "position", start + travel, travel_seconds)
	motion.tween_interval(stop_seconds)
	motion.tween_property(self, "position", start, travel_seconds)
