class_name AdventureWorld3D
extends Node3D

signal stage_changed(stage: int)
signal friendship_changed(interaction: String)
const CAT_SCENE = preload("res://game/scenes/cat.tscn")
const TREAT_REACH := 0.75
const FEEDER_REACH := 1.8
## Paw pad radius plus the cat's capsule radius, and how far above the pad a cat can stand.
const SWITCH_REACH := 0.5
const SWITCH_HEIGHT := 0.5
@export var room: HouseRoom = preload("res://game/resources/our_house.tres")
var house: House3D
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
	house = House3D.new()
	house.name = "House"
	add_child(house)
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

	var props := PuzzleProps3D.new()
	props.name = "PuzzleProps"
	add_child(props)

func _physics_process(delta: float) -> void:
	if is_paused or stage==3:
		return
	elapsed += delta
	if stage==0 and switch_active(0) and switch_active(1):
		set_stage(1)
	if stage==1:
		for cat in cats:
			if cat.position.distance_to(room.treats_position)<TREAT_REACH and cat.wants_interaction():
				set_stage(2)
	if stage==2 and cats.all(func(cat: AdventureCat3D) -> bool: return cat.position.distance_to(room.feeder_position)<FEEDER_REACH):
		if cats.any(func(cat: AdventureCat3D) -> bool: return cat.wants_interaction()):
			set_stage(3)
			set_paused(true)
	separate_cats()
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

## Keeps the cats' bodies from passing through each other. A moving cat is stopped by an idle one;
## otherwise both give way. Pushes respect walls and furniture, so a pinned cat passes the push on.
func separate_cats() -> void:
	for attempt in range(3):
		var push := hitbox_push()
		if push.is_zero_approx():
			return
		var share := 0.5
		if cats[0].moving!=cats[1].moving:
			share = 1.0 if cats[0].moving else 0.0
		var blocked := shove(cats[0],push*share)
		shove(cats[1],-push*(1-share)-blocked)

func shove(cat: AdventureCat3D, motion: Vector3) -> Vector3:
	if motion.is_zero_approx():
		return Vector3.ZERO
	var collision := cat.move_and_collide(motion)
	return collision.get_remainder() if collision else Vector3.ZERO

## Horizontal push that would move Freddie clear of Ollie's deepest overlapping hitbox.
func hitbox_push() -> Vector3:
	var deepest := Vector3.ZERO
	for a in cats[0].hitboxes():
		for b in cats[1].hitboxes():
			var points := Geometry3D.get_closest_points_between_segments(a[0],a[1],b[0],b[1])
			var gap: Vector3 = points[0]-points[1]
			var reach: float = a[2]+b[2]
			if gap.length()>=reach:
				continue
			var flat := Vector3(gap.x,0,gap.z)
			if flat.length()<0.001:
				flat = cats[0].global_position-cats[1].global_position
				flat.y = 0
				if flat.length()<0.001:
					flat = Vector3.RIGHT
			var needed := sqrt(reach*reach-gap.y*gap.y)-Vector3(gap.x,0,gap.z).length()+0.002
			if needed>deepest.length():
				deepest = flat.normalized()*needed
	return deepest

func can_socialize() -> bool:
	var first := cats[0].global_position
	var second := cats[1].global_position
	if first.distance_to(second)>=1.4 or absf(first.y-second.y)>0.2:
		return false
	var ray := PhysicsRayQueryParameters3D.create(first+Vector3(0,0.5,0),second+Vector3(0,0.5,0),1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func switch_active(index: int) -> bool:
	return cats.any(func(cat: AdventureCat3D) -> bool: return on_switch(cat,index))

## Area overlaps lag a couple of physics steps after a cat is moved directly (as on restart), so a
## reported overlap only counts while the cat is actually standing on the pad.
func on_switch(cat: AdventureCat3D, index: int) -> bool:
	var area := switches[index]
	var offset := cat.position-area.position
	return area.overlaps_body(cat) and Vector2(offset.x,offset.z).length()<SWITCH_REACH and absf(offset.y)<SWITCH_HEIGHT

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
