class_name CatCameraRig
extends Node3D

var target: AdventureCat3D
var yaw: float = 0
var pitch: float = -0.22
var arm: SpringArm3D
var camera: Camera3D

func _ready() -> void:
	arm = SpringArm3D.new()
	arm.name = "CameraCollisionArm"
	arm.spring_length = 2.5
	arm.margin = 0.14
	arm.collision_mask = 1
	arm.rotation.x = pitch
	add_child(arm)
	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.fov = 76
	camera.near = 0.08
	camera.far = 55
	arm.add_child(camera)
	camera.current = true
	if target:
		arm.add_excluded_object(target.get_rid())
		reset()

func reset() -> void:
	yaw = 0
	pitch = -0.22
	rotation.y = yaw
	arm.rotation.x = pitch
	if target:
		global_position = target.global_position+Vector3(0,0.48,0)
		target.camera_yaw = yaw

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if target.controls_enabled:
		var prefix := "cat%d_" % target.player_index
		yaw -= Input.get_axis(prefix+"look_left",prefix+"look_right")*1.9*delta
		pitch = clampf(pitch-Input.get_axis(prefix+"look_up",prefix+"look_down")*delta,-0.65,0.05)
	rotation.y = yaw
	arm.rotation.x = pitch
	target.camera_yaw = yaw
	global_position = global_position.lerp(target.global_position+Vector3(0,0.48,0),1-exp(-14*delta))

	# Render-layer filtering is per viewport; the other player still sees this cat.
	var own_layer := 1 << (target.player_index+1)
	camera.cull_mask = ((1 << 20)-1) & ~own_layer if arm.get_hit_length()<0.65 else ((1 << 20)-1)
