class_name AdventureCat3D
extends CharacterBody3D

@export_range(0,1) var player_index: int = 0
@export var speed: float = 2.6
## Cat-to-cat hitboxes in model space: [segment start, segment end, radius].
## The spine capsule and head sphere follow the model as it turns; the room uses the upright capsule in cat.tscn.
const HITBOXES := [[Vector3(0,0.31,-0.12),Vector3(0,0.31,0.26),0.19],[Vector3(0,0.49,-0.29),Vector3(0,0.49,-0.29),0.215]]
var controls_enabled: bool = true
var moving: bool = false
var camera_yaw: float = 0.0
var gait_time: float = 0.0
var social_time: float = 0.0
var interaction: String = ""
var partner: AdventureCat3D
var is_groomer: bool = false
var model: Node3D

func _ready() -> void:
	model = CatModel3D.new()
	model.name = "CatModel"
	add_child(model)

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		moving = false
		velocity = Vector3.ZERO
		return
	var prefix := "cat%d_" % player_index
	var stick := Input.get_vector(prefix+"left",prefix+"right",prefix+"up",prefix+"down")
	var direction := Vector3(stick.x,0,stick.y).rotated(Vector3.UP,camera_yaw)
	moving = not stick.is_zero_approx()
	velocity.x = direction.x*speed
	velocity.z = direction.z*speed
	if not is_on_floor():
		velocity.y -= 12.0*delta
	else:
		velocity.y = -0.1
	if Input.is_action_just_pressed(prefix+"jump") and is_on_floor():
		velocity.y = 5.8
		moving = true
	move_and_slide()
	if moving:
		gait_time += delta
	if direction.length_squared()>0.001:
		model.rotation.y = lerp_angle(model.rotation.y,atan2(-direction.x,-direction.z),1-exp(-12*delta))
	elif interaction!="" and is_instance_valid(partner):
		var toward := partner.global_position-global_position
		model.rotation.y = lerp_angle(model.rotation.y,atan2(-toward.x,-toward.z),1-exp(-6*delta))

func wants_interaction() -> bool:
	return controls_enabled and Input.is_action_pressed("cat%d_interact" % player_index)

func hitboxes() -> Array:
	var shapes := []
	for box in HITBOXES:
		shapes.append([model.global_transform*box[0],model.global_transform*box[1],box[2]])
	return shapes
