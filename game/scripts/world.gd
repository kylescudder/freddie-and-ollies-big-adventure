class_name AdventureWorld3D
extends Node3D

signal stage_changed(stage: int)
signal friendship_changed(interaction: String)
const CAT_SCENE = preload("res://game/scenes/cat.tscn")
@export var room: HouseRoom = preload("res://game/resources/living_room.tres")
var cats: Array[AdventureCat3D] = []
var switches: Array[Area3D] = []
var stage: int = 0
var idle_seconds: float = 0.0
var interaction: String = ""
var groomer: int = 0
var elapsed: float = 0.0
var is_paused: bool = false

func _ready() -> void:
	process_physics_priority = 10
	for index in range(2):
		var cat: AdventureCat3D = CAT_SCENE.instantiate()
		cat.name = "Freddie" if index==0 else "Ollie"
		cat.player_index = index
		cat.position = room.cat_starts[index]
		add_child(cat)
		cats.append(cat)
	cats[0].partner = cats[1]
	cats[1].partner = cats[0]
	for index in range(room.furniture.size()):
		obstacle(room.furniture[index],"Furniture%d" % index)
	obstacle(AABB(Vector3(-5,-0.2,-4.5),Vector3(10,0.2,9)),"Floor")
	obstacle(AABB(Vector3(-5.15,0,-4.65),Vector3(10.3,3.2,0.15)),"BackWall")
	obstacle(AABB(Vector3(-5.15,0,4.5),Vector3(10.3,3.2,0.15)),"FrontWall")
	obstacle(AABB(Vector3(-5.15,0,-4.5),Vector3(0.15,3.2,9)),"LeftWall")
	obstacle(AABB(Vector3(5,0,-4.5),Vector3(0.15,3.2,9)),"RightWall")
	for index in range(room.switches.size()):
		var area := Area3D.new()
		area.name = "PawSwitch%d" % index
		area.position = room.switches[index]
		area.collision_layer = 0
		area.collision_mask = 2
		var collision := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 0.32
		shape.height = 0.12
		collision.shape = shape
		collision.position.y = 0.04
		area.add_child(collision)
		add_child(area)
		switches.append(area)

	var decor := RoomDecor3D.new()
	decor.name = "RoomArtwork"
	add_child(decor)

func obstacle(bounds: AABB, node_name: String) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = bounds.get_center()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = bounds.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _physics_process(delta: float) -> void:
	if is_paused or stage==3:
		return
	elapsed += delta
	if stage==0 and switch_active(0) and switch_active(1):
		set_stage(1)
	if stage==1:
		for cat in cats:
			if cat.position.distance_to(room.key_position)<0.75 and cat.wants_interaction():
				set_stage(2)
	if stage==2 and cats.all(func(cat: AdventureCat3D) -> bool: return cat.position.distance_to(room.door_position)<0.8):
		if cats.any(func(cat: AdventureCat3D) -> bool: return cat.wants_interaction()):
			set_stage(3)
			set_paused(true)
	var active := cats.any(func(cat: AdventureCat3D) -> bool: return cat.moving or not cat.is_on_floor())
	idle_seconds = 0 if active else idle_seconds+delta
	var next := ""
	if idle_seconds>=5 and can_socialize() and stage<3:
		var cycle := int((idle_seconds-5)/4.0)
		next = "booping" if cycle%2==0 else "grooming"
		groomer = int(cycle/2.0)%2
	if next!=interaction:
		interaction = next
		friendship_changed.emit(interaction)
	for cat in cats:
		cat.interaction = interaction
		cat.is_groomer = groomer==cat.player_index
		cat.social_time = idle_seconds

func can_socialize() -> bool:
	var first := cats[0].global_position
	var second := cats[1].global_position
	if first.distance_to(second)>=1.4 or absf(first.y-second.y)>0.2:
		return false
	var ray := PhysicsRayQueryParameters3D.create(first+Vector3(0,0.5,0),second+Vector3(0,0.5,0),1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func switch_active(index: int) -> bool:
	return switches[index].has_overlapping_bodies()

func set_stage(value: int) -> void:
	stage = value
	stage_changed.emit(stage)

func set_paused(value: bool) -> void:
	is_paused = value
	for cat in cats:
		cat.controls_enabled = not value and stage<3
		cat.velocity = Vector3.ZERO
		cat.moving = false

func restart() -> void:
	stage = 0
	idle_seconds = 0
	interaction = ""
	elapsed = 0
	for index in range(cats.size()):
		var cat := cats[index]
		cat.position = room.cat_starts[index]
		cat.velocity = Vector3.ZERO
		cat.interaction = ""
		cat.model.rotation = Vector3.ZERO
	set_paused(false)
	stage_changed.emit(stage)
	friendship_changed.emit(interaction)
