extends CharacterBody2D
## Poppy: yürüme, zıplama, çift zıplama. Temel hareket değerleri özgün haliyle korunmuştur.

@export var move_speed := 400.0
@export var jump_force := 650.0
@export var gravity := 1800.0
@export var stomp_bounce := 450.0
@export var double_jump := false
@export var fall_limit_y := 840.0
## Yere inmeden hemen önce basılan zıplama tuşu bu süre boyunca hatırlanır.
@export var jump_buffer := 0.1

var movement_enabled := true
var air_jump_available := true
var previous_feet_y := 0.0
var jump_animation: Tween
var _buffer := 0.0
var _was_on_floor := true
var _fall_speed := 0.0

@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var particle_trails: CPUParticles2D = $ParticleTrails
@onready var death_particles: CPUParticles2D = $DeathParticles
@onready var rest_sprite_scale := player_sprite.scale

func _physics_process(delta: float) -> void:
	if not movement_enabled:
		return
	previous_feet_y = global_position.y
	_buffer = maxf(_buffer - delta, 0.0)
	if is_on_floor():
		air_jump_available = true
	else:
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("Jump"):
		if is_on_floor():
			jump()
		elif double_jump and air_jump_available:
			air_jump_available = false
			jump()
			_puff()
		else:
			_buffer = jump_buffer
	elif _buffer > 0.0 and is_on_floor():
		_buffer = 0.0
		jump()
	velocity.x = Input.get_axis("Left", "Right") * move_speed
	_fall_speed = velocity.y
	move_and_slide()
	if is_on_floor() and not _was_on_floor and _fall_speed > 260.0:
		_land()
	_was_on_floor = is_on_floor()
	if global_position.y > fall_limit_y:
		die()

func _process(_delta: float) -> void:
	particle_trails.emitting = movement_enabled and is_on_floor() and not is_zero_approx(velocity.x)
	if not movement_enabled:
		return
	if not is_on_floor():
		_show_air_pose()
	elif absf(velocity.x) > 5.0:
		player_sprite.play("Walk", 2.4)
	else:
		player_sprite.play("Idle")
	if not is_zero_approx(velocity.x):
		player_sprite.flip_h = velocity.x < 0.0

## Havadaki kare zamana değil dikey hıza bağlıdır; böylece poz hep doğru anda görünür.
func _show_air_pose() -> void:
	player_sprite.animation = &"Jump"
	player_sprite.pause()
	if velocity.y < -330.0:
		player_sprite.frame = 1
	elif velocity.y < 120.0:
		player_sprite.frame = 2
	else:
		player_sprite.frame = 3

func jump() -> void:
	_squash(Vector2(0.82, 1.2), 0.08, 0.12)
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force

func _land() -> void:
	_squash(Vector2(1.14, 0.86), 0.05, 0.12)
	AudioManager.play("land", -10.0)
	_puff()

func _squash(amount: Vector2, time_in: float, time_out: float) -> void:
	if jump_animation:
		jump_animation.kill()
	jump_animation = create_tween()
	jump_animation.tween_property(player_sprite, "scale", rest_sprite_scale * amount, time_in)
	jump_animation.tween_property(player_sprite, "scale", rest_sprite_scale, time_out)

func _puff() -> void:
	var puff := get_node_or_null("Puff") as CPUParticles2D
	if puff:
		puff.restart()

func die() -> void:
	if not movement_enabled:
		return
	movement_enabled = false
	velocity = Vector2.ZERO
	if jump_animation:
		jump_animation.kill()
	GameManager.deaths += 1
	AudioManager.death_sfx.play()
	death_particles.emitting = true
	var animation := create_tween()
	animation.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	animation.tween_interval(0.3)
	await animation.finished
	GameManager.player_died.emit()
	if GameManager.player_died.get_connections().is_empty():
		AudioManager.respawn_sfx.play()
		GameManager.retry()

func _on_collision_body_entered(body: Node2D) -> void:
	if not movement_enabled or not body.is_in_group("Traps"):
		return
	if body.is_in_group("enemy") and velocity.y > 0.0:
		var near_center := absf(global_position.x - body.global_position.x) <= 38.0
		if near_center and previous_feet_y <= body.stomp_top_y() + 8.0:
			body.take_hit()
			velocity.y = -stomp_bounce
			air_jump_available = true
			return
	die()

func _on_collision_area_entered(area: Area2D) -> void:
	if area.is_in_group("Traps"):
		die()

func _unhandled_input(event: InputEvent) -> void:
	if movement_enabled and event.is_action_pressed("Restart"):
		movement_enabled = false
		get_viewport().set_input_as_handled()
		GameManager.restart_level()
