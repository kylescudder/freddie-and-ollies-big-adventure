class_name AdventureWorld
extends Node2D

signal stage_changed(stage: int)
signal friendship_changed(interaction: String)

const CAT_SCENE = preload("res://game/scenes/cat.tscn")
@export var room: RoomDefinition = preload("res://game/resources/living_room.tres")
var cats: Array[AdventureCat] = []
var switches: Array[Area2D] = []
var stage: int = 0
var idle_seconds: float = 0.0
var interaction: String = ""
var groomer: int = 0
var elapsed: float = 0.0
var is_paused: bool = false

func _ready() -> void:
	process_physics_priority = 10
	for index in range(2):
		var cat: AdventureCat = CAT_SCENE.instantiate()
		cat.name = "Freddie" if index == 0 else "Ollie"
		cat.player_index = index
		cat.position = room.cat_starts[index]
		add_child(cat)
		cats.append(cat)
	for index in range(room.furniture.size()):
		add_obstacle(room.furniture[index], "Furniture%d" % index)
	add_obstacle(Rect2(-30, -30, room.size.x + 60, 30), "BackWall")
	add_obstacle(Rect2(-30, room.size.y, room.size.x + 60, 30), "FrontWall")
	add_obstacle(Rect2(-30, 0, 30, room.size.y), "LeftWall")
	add_obstacle(Rect2(room.size.x, 0, 30, room.size.y), "RightWall")
	for index in range(room.switches.size()):
		var area := Area2D.new()
		area.name = "PawSwitch%d" % index
		area.position = room.switches[index]
		area.collision_layer = 0
		area.collision_mask = 2
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 17
		shape.shape = circle
		area.add_child(shape)
		add_child(area)
		switches.append(area)

func add_obstacle(rect: Rect2, node_name: String) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)

func _physics_process(delta: float) -> void:
	if is_paused or stage == 3:
		return
	elapsed += delta
	if stage == 0 and switch_active(0) and switch_active(1):
		set_stage(1)
	if stage == 1:
		for cat in cats:
			if cat.position.distance_to(room.key_position) < 55 and cat.wants_interaction():
				set_stage(2)
	if stage == 2 and cats.all(func(cat: AdventureCat) -> bool: return cat.position.distance_to(room.door_position) < 73):
		if cats.any(func(cat: AdventureCat) -> bool: return cat.wants_interaction()):
			set_stage(3)
			for cat in cats:
				cat.controls_enabled = false
				cat.moving = false
				cat.velocity = Vector2.ZERO
	idle_seconds = 0 if cats.any(func(cat: AdventureCat) -> bool: return cat.moving) else idle_seconds + delta
	var next := ""
	if idle_seconds >= 5 and cats[0].position.distance_to(cats[1].position) < 115 and stage < 3:
		var cycle := int((idle_seconds - 5) / 4.0)
		next = "booping" if cycle % 2 == 0 else "grooming"
		groomer = int(cycle / 2.0) % 2
	if next != interaction:
		interaction = next
		friendship_changed.emit(interaction)

func switch_active(index: int) -> bool:
	return switches[index].has_overlapping_bodies()

func set_stage(value: int) -> void:
	stage = value
	stage_changed.emit(stage)

func set_paused(value: bool) -> void:
	is_paused = value
	for cat in cats:
		cat.controls_enabled = not value and stage < 3
		cat.velocity = Vector2.ZERO
		cat.moving = false

func restart() -> void:
	stage = 0
	idle_seconds = 0
	interaction = ""
	elapsed = 0
	for index in range(cats.size()):
		cats[index].position = room.cat_starts[index]
		cats[index].moving = false
		cats[index].velocity = Vector2.ZERO
	set_paused(false)
	stage_changed.emit(stage)
	friendship_changed.emit(interaction)
