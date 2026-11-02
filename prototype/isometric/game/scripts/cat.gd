class_name AdventureCat
extends CharacterBody2D

@export_range(0, 1) var player_index: int = 0
@export var speed: float = 150.0
var controls_enabled: bool = true
var moving: bool = false
var facing: float = 1.0
var gait_time: float = 0.0

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if controls_enabled:
		var prefix := "cat%d_" % player_index
		direction = Input.get_vector(prefix + "left", prefix + "right", prefix + "up", prefix + "down")
	moving = not direction.is_zero_approx()
	if direction.x != 0:
		facing = signf(direction.x)
	velocity = direction * speed
	move_and_slide()
	if moving:
		gait_time += delta

func wants_interaction() -> bool:
	return controls_enabled and Input.is_action_pressed("cat%d_interact" % player_index)
