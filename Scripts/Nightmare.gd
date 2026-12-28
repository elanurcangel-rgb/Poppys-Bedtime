extends "res://Scripts/Enemy.gd"
## Kâbus yaratığı: devriye gezer; Poppy'yi görünce durup dişlerini gösterir, atılır, sonra yorulur.

@export var sight := 260.0
@export var warn_time := 0.6
@export var charge_speed := 270.0
@export var charge_time := 0.85
@export var tired_time := 1.3

enum Mood { PATROL, WARN, CHARGE, TIRED }
var mood := Mood.PATROL
var mood_time := 0.0
var target: Node2D

func _ready():
	direction = start_direction
	origin_x = global_position.x
	hit_color = Color("#77757f")
	sprite.play("walk")
	update_direction_visuals()
	for player in get_tree().get_nodes_in_group("Player"):
		add_collision_exception_with(player)

func _physics_process(delta):
	if is_dead:
		return
	mood_time += delta
	if not is_on_floor():
		velocity += get_gravity() * delta
	match mood:
		Mood.PATROL:
			velocity.x = direction * speed
			if mood_time > 0.5 and _sees_player():
				direction = 1 if target.global_position.x > global_position.x else -1
				update_direction_visuals()
				_feel(Mood.WARN, "alert")
				AudioManager.play_at("growl", global_position, -3.0)
		Mood.WARN:
			velocity.x = 0.0
			sprite.offset.x = sin(mood_time * 60.0) * 4.0
			if mood_time >= warn_time:
				sprite.offset.x = 0.0
				_feel(Mood.CHARGE, "charge")
		Mood.CHARGE:
			velocity.x = direction * charge_speed
			if mood_time >= charge_time:
				_feel(Mood.TIRED, "tired")
		Mood.TIRED:
			velocity.x = 0.0
			if mood_time >= tired_time:
				_feel(Mood.PATROL, "walk")
	move_and_slide()
	if is_on_floor() and velocity.x != 0.0 and should_turn():
		if mood == Mood.CHARGE:
			velocity.x = 0.0
			_feel(Mood.TIRED, "tired")
		else:
			turn_around()

func _feel(next: Mood, animation: String) -> void:
	mood = next
	mood_time = 0.0
	sprite.play(animation)

func _sees_player() -> bool:
	if target == null:
		target = get_tree().get_first_node_in_group("Player")
	if target == null or not target.movement_enabled:
		return false
	var gap := target.global_position - global_position
	return absf(gap.x) < sight and absf(gap.x) > 30.0 and absf(gap.y) < 90.0
