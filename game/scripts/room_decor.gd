class_name RoomDecor3D
extends Node3D
## Real 3D meshes and light. The sample can be replaced once house photos arrive.
var world: AdventureWorld3D
var pad_meshes: Array[MeshInstance3D] = []
var key_model: Node3D
var door_hinge: Node3D
var light_material: StandardMaterial3D
var gold: StandardMaterial3D
var green: StandardMaterial3D

func _ready() -> void:
	world = get_parent()
	gold = CozyMeshes.material("cfad62",0.4)
	green = CozyMeshes.material("9ab77d",0.65)
	lighting()
	architecture()
	furnishings()
	puzzle()

func lighting() -> void:
	var atmosphere := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("bdcdd0")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("e5e8db")
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	atmosphere.environment = environment
	add_child(atmosphere)
	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonSun"
	sun.rotation_degrees = Vector3(-48,-52,0)
	sun.light_color = Color("ffe2ae")
	sun.light_energy = 1.8
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 28
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0,2.7,0.8)
	fill.light_color = Color("ffe8cc")
	fill.light_energy = 0.4
	fill.omni_range = 10
	add_child(fill)

func architecture() -> void:
	var wood := CozyMeshes.material("c5a17c")
	var wall := CozyMeshes.material("e6dfd0")
	var sage := CozyMeshes.material("c2cdb8")
	var trim := CozyMeshes.material("f4eddf")
	CozyMeshes.box(self,Vector3(0,-0.11,0),Vector3(10,0.2,9),wood,"FloorBase")
	var rng := RandomNumberGenerator.new()
	rng.seed = 128
	for column in range(20):
		for row in range(6):
			var z := -4.5+row*1.5+0.75
			var color := Color("c3a080").lightened(rng.randf_range(-0.07,0.12))
			var board := CozyMeshes.box(self,Vector3(-4.75+column*0.5,-0.007,z),Vector3(0.493,0.02,1.493),CozyMeshes.material(color.to_html()),"OakPlank")
			board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Full-height walls surround the player. The window opening is modelled in pieces.
	CozyMeshes.box(self,Vector3(-1.25,1.6,-4.6),Vector3(7.5,3.2,0.2),wall,"BackWallLeft")
	CozyMeshes.box(self,Vector3(4.6,1.6,-4.6),Vector3(0.8,3.2,0.2),wall,"BackWallRight")
	CozyMeshes.box(self,Vector3(3.35,2.75,-4.6),Vector3(1.7,0.9,0.2),wall,"DoorLintel")
	CozyMeshes.box(self,Vector3(3.35,-0.06,-5.7),Vector3(1.7,0.12,2.4),wood,"HallFloor")
	CozyMeshes.box(self,Vector3(2.45,1.6,-5.8),Vector3(0.15,3.2,2.6),wall,"HallLeft")
	CozyMeshes.box(self,Vector3(4.3,1.6,-5.8),Vector3(0.15,3.2,2.6),wall,"HallRight")
	CozyMeshes.box(self,Vector3(3.35,1.6,-7.1),Vector3(1.9,3.2,0.15),sage,"HallEnd")
	CozyMeshes.box(self,Vector3(5.1,1.6,0),Vector3(0.2,3.2,9),wall,"RightWall")
	CozyMeshes.box(self,Vector3(0,1.6,4.6),Vector3(10.3,3.2,0.2),sage,"FrontWall")
	CozyMeshes.box(self,Vector3(-5.1,1.6,-3.8),Vector3(0.2,3.2,1.4),sage)
	CozyMeshes.box(self,Vector3(-5.1,1.6,2.2),Vector3(0.2,3.2,4.6),sage)
	CozyMeshes.box(self,Vector3(-5.1,0.45,-1.6),Vector3(0.2,0.9,3),sage)
	CozyMeshes.box(self,Vector3(-5.1,2.9,-1.6),Vector3(0.2,0.6,3),sage)
	for x in [-4.98,4.98]:
		CozyMeshes.box(self,Vector3(x,0.095,0),Vector3(0.06,0.19,9),trim,"Skirting")
		CozyMeshes.box(self,Vector3(x,3.05,0),Vector3(0.09,0.12,9),trim,"Coving")
	for z in [-4.47,4.47]:
		CozyMeshes.box(self,Vector3(0,0.095,z),Vector3(10,0.19,0.06),trim,"Skirting")
		CozyMeshes.box(self,Vector3(0,3.05,z),Vector3(10,0.12,0.09),trim,"Coving")
	# Window, sill and soft linen curtains.
	for z in [-3.1,-1.6,-0.1]:
		CozyMeshes.box(self,Vector3(-4.99,1.75,z),Vector3(0.12,1.8,0.065),trim,"WindowFrame")
	for y in [0.92,1.72,2.58]:
		CozyMeshes.box(self,Vector3(-4.99,y,-1.6),Vector3(0.12,0.07,3.1),trim)
	CozyMeshes.box(self,Vector3(-4.82,0.91,-1.6),Vector3(0.48,0.08,3.3),trim,"WindowSill")
	for z in [-3.1,-0.12]:
		for fold in range(5):
			CozyMeshes.cylinder(self,Vector3(-4.83,1.6,z+(fold-2)*0.075),0.065,2.0,CozyMeshes.material("e6d7ba"),"CurtainFold")
	CozyMeshes.rod(self,Vector3(-4.78,2.68,-3.4),Vector3(-4.78,2.68,0.15),0.035,wood)
	# A garden beyond the window, with simple foliage to give the room depth.
	CozyMeshes.box(self,Vector3(-8,-0.08,-1.5),Vector3(6,0.15,10),CozyMeshes.material("8f9c72"),"Garden")
	for index in range(5):
		CozyMeshes.sphere(self,Vector3(-7.5,0.6,-4+index*1.8),Vector3(0.8,0.8,1),CozyMeshes.material("78916b"),"GardenBush")
	# Door on the far wall; it opens when the key is collected.
	var door_mat := CozyMeshes.material("5f7e6b")
	for x in [2.6,4.2]:
		CozyMeshes.box(self,Vector3(x,1.12,-4.43),Vector3(0.12,2.24,0.16),trim,"DoorFrame")
	CozyMeshes.box(self,Vector3(3.4,2.24,-4.43),Vector3(1.72,0.12,0.16),trim)
	door_hinge = Node3D.new()
	door_hinge.position = Vector3(2.68,0,-4.36)
	add_child(door_hinge)
	CozyMeshes.box(door_hinge,Vector3(0.72,1.08,0),Vector3(1.44,2.16,0.085),door_mat,"GreenDoor")
	for y in [0.55,1.55]:
		CozyMeshes.box(door_hinge,Vector3(0.72,y,0.05),Vector3(1.1,0.7,0.03),CozyMeshes.material("718d76"),"DoorPanel")
	CozyMeshes.sphere(door_hinge,Vector3(1.27,0.95,0.11),Vector3.ONE*0.045,gold,"DoorKnob")
	CozyMeshes.box(self,Vector3(0,3.25,0),Vector3(10.3,0.18,9.3),CozyMeshes.material("ece5d6"),"Ceiling")

func furnishings() -> void:
	var oak := CozyMeshes.material("a67d55")
	var dark_wood := CozyMeshes.material("735b43")
	var fabric := CozyMeshes.material("8c9e80")
	var cushion := CozyMeshes.material("a6b596")
	# Sofa against the left wall, with soft cushions, a throw and timber feet.
	for x in [-4.22,-2.28]:
		for z in [-2.58,-1.62]:
			CozyMeshes.box(self,Vector3(x,0.13,z),Vector3(0.12,0.26,0.12),dark_wood)
	CozyMeshes.box(self,Vector3(-3.25,0.37,-2.1),Vector3(2.5,0.34,1.35),fabric,"SofaBase")
	CozyMeshes.sphere(self,Vector3(-3.25,0.88,-2.65),Vector3(1.24,0.40,0.20),fabric,"SofaBack")
	for x in [-4.4,-2.1]:
		CozyMeshes.sphere(self,Vector3(x,0.64,-2.05),Vector3(0.19,0.31,0.67),fabric,"SofaArm")
	for x in [-3.8,-2.72]:
		CozyMeshes.sphere(self,Vector3(x,0.57,-2.03),Vector3(0.52,0.17,0.52),cushion,"SeatCushion")
	var pillow := CozyMeshes.sphere(self,Vector3(-3.9,0.86,-2.4),Vector3(0.3,0.31,0.14),CozyMeshes.material("d7bd7e"),"MustardPillow")
	pillow.rotation.z = 0.17
	CozyMeshes.box(self,Vector3(-2.45,0.72,-2.15),Vector3(0.45,0.025,0.94),CozyMeshes.material("e1d6bd"),"ThrowBlanket")
	# Woven rug, coffee table and the book somebody left open.
	CozyMeshes.box(self,Vector3(0,0.012,0.05),Vector3(4.9,0.025,3.15),CozyMeshes.material("8daba3"),"WovenRug")
	for side in [-1,1]:
		CozyMeshes.box(self,Vector3(side*2.32,0.027,0.05),Vector3(0.055,0.006,2.98),CozyMeshes.material("d0d6bd"))
	for row in range(48):
		CozyMeshes.box(self,Vector3(0,0.027,-1.48+row*0.064),Vector3(4.65,0.004,0.012),CozyMeshes.material("a0b6a8"))
	for x in [-0.68,0.68]:
		for z in [-0.95,-0.15]:
			CozyMeshes.box(self,Vector3(x,0.28,z),Vector3(0.07,0.56,0.07),dark_wood,"TableLeg")
	CozyMeshes.box(self,Vector3(0,0.58,-0.55),Vector3(1.7,0.12,1.1),oak,"CoffeeTable")
	CozyMeshes.box(self,Vector3(-0.25,0.66,-0.52),Vector3(0.50,0.045,0.38),CozyMeshes.material("eae0c6"),"BookPages")
	CozyMeshes.box(self,Vector3(-0.25,0.686,-0.52),Vector3(0.5,0.012,0.38),CozyMeshes.material("738b80"),"BookCover")
	CozyMeshes.cylinder(self,Vector3(0.43,0.72,-0.7),0.085,0.16,CozyMeshes.material("f8efdc"),"TeaCup")
	CozyMeshes.cylinder(self,Vector3(0.43,0.806,-0.7),0.068,0.005,CozyMeshes.material("755a3c"),"Tea")
	# Sideboard: puzzle key sits on the floor in front of this cabinet.
	CozyMeshes.box(self,Vector3(0,0.49,-3.95),Vector3(2.2,0.94,0.7),oak,"Sideboard")
	for x in [-0.55,0.55]:
		CozyMeshes.box(self,Vector3(x,0.51,-3.585),Vector3(1.02,0.79,0.035),CozyMeshes.material("bb966e"),"CabinetDoor")
		CozyMeshes.sphere(self,Vector3(x+0.29,0.55,-3.54),Vector3.ONE*0.025,gold,"CabinetHandle")
	# Wall pictures are genuine 3D frames, with simple relief landscapes inside.
	for x in [-0.8,0.8]:
		CozyMeshes.box(self,Vector3(x,1.95,-4.45),Vector3(1.03,0.82,0.07),dark_wood,"PictureFrame")
		CozyMeshes.box(self,Vector3(x,1.95,-4.398),Vector3(0.9,0.68,0.015),CozyMeshes.material("e7e7d4"))
		CozyMeshes.sphere(self,Vector3(x-0.19,2.07,-4.37),Vector3(0.09,0.09,0.01),CozyMeshes.material("d7bd7e"))
		CozyMeshes.sphere(self,Vector3(x+0.09,1.77,-4.36),Vector3(0.39,0.23,0.015),CozyMeshes.material("91a188"))
	# Low cat bed, bench and bookshelf.
	CozyMeshes.box(self,Vector3(-3.6,0.12,3.05),Vector3(1.3,0.24,0.95),CozyMeshes.material("bd9b75"),"CatBasket")
	CozyMeshes.sphere(self,Vector3(-3.6,0.26,3.05),Vector3(0.57,0.1,0.4),CozyMeshes.material("dfcdb1"),"CatBed")
	CozyMeshes.box(self,Vector3(3.5,0.29,3.1),Vector3(1.6,0.58,0.6),oak,"Bench")
	CozyMeshes.sphere(self,Vector3(3.5,0.61,3.1),Vector3(0.77,0.08,0.27),CozyMeshes.material("c6c8a5"))
	for z in [-2.9,-1.3]:
		CozyMeshes.box(self,Vector3(4.62,1,z),Vector3(0.56,2.0,0.07),oak,"BookshelfSide")
	for y in [0.12,0.72,1.32,1.98]:
		CozyMeshes.box(self,Vector3(4.62,y,-2.1),Vector3(0.56,0.065,1.67),oak,"Bookshelf")
	for shelf in range(3):
		for index in range(10):
			var book := CozyMeshes.box(self,Vector3(4.55,0.36+shelf*0.61,-2.76+index*0.14),Vector3(0.35,0.38+0.04*(index%3),0.10),CozyMeshes.material(["708879","d7bd7e","c79c87","b1bbb0"][index%4]),"Book")
			book.rotation.x = 0.06 if index%3==0 else 0
	plant(Vector3(-4.25,0,-3.8),1.0)
	plant(Vector3(4.12,0,1.13),1.15)
	# A ball and a trail of twine, just at cat height.
	CozyMeshes.sphere(self,Vector3(-2.4,0.09,2.1),Vector3.ONE*0.095,CozyMeshes.material("d4ae72"),"YarnBall")
	for index in range(16):
		var z := 2.1+index*0.035
		CozyMeshes.rod(self,Vector3(-2.4+sin(index*0.3)*0.13,0.025,z),Vector3(-2.4+sin((index+1)*0.3)*0.13,0.025,z+0.035),0.006,CozyMeshes.material("d4ae72"))

func plant(at: Vector3, factor: float) -> void:
	var root := Node3D.new()
	root.position = at
	root.scale = Vector3.ONE*factor
	add_child(root)
	CozyMeshes.cylinder(root,Vector3(0,0.22,0),0.23,0.44,CozyMeshes.material("b47e60"),"TerracottaPot")
	CozyMeshes.cylinder(root,Vector3(0,0.44,0),0.21,0.02,CozyMeshes.material("6a6249"),"Soil")
	for index in range(9):
		var a := index*2.4
		var end := Vector3(cos(a)*0.27,0.7+index*0.055,sin(a)*0.27)
		CozyMeshes.rod(root,Vector3(0,0.4,0),end,0.012,CozyMeshes.material("66815b"))
		var leaf := CozyMeshes.sphere(root,end,Vector3(0.12,0.26,0.045),CozyMeshes.material("819865"),"Leaf")
		leaf.rotation = Vector3(0.25,a,0.45)

func puzzle() -> void:
	for index in range(world.room.switches.size()):
		var at := world.room.switches[index]
		CozyMeshes.cylinder(self,at,0.38,0.045,CozyMeshes.material("8f7959"),"SwitchBase")
		var pad := CozyMeshes.cylinder(self,at+Vector3(0,0.03,0),0.32,0.035,gold,"PawSwitch")
		pad_meshes.append(pad)
		# Raised paw print on the switch, visible from a cat's-eye camera.
		var print_mat := CozyMeshes.material("f5e7be")
		CozyMeshes.sphere(self,at+Vector3(0,0.058,0.035),Vector3(0.11,0.008,0.09),print_mat)
		for toe in range(3):
			CozyMeshes.sphere(self,at+Vector3((toe-1)*0.09,0.06,-0.1),Vector3(0.038,0.009,0.044),print_mat)
	key_model = Node3D.new()
	key_model.name = "GoldenKey"
	key_model.position = world.room.key_position
	add_child(key_model)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.075
	torus.outer_radius = 0.11
	torus.rings = 20
	torus.ring_segments = 12
	var ring := CozyMeshes.part(key_model,torus,Vector3(0,0.07,0),gold)
	ring.rotation.x = PI/2
	CozyMeshes.box(key_model,Vector3(0,-0.11,0),Vector3(0.04,0.22,0.04),gold)
	CozyMeshes.box(key_model,Vector3(0.035,-0.17,0),Vector3(0.10,0.035,0.04),gold)
	CozyMeshes.box(key_model,Vector3(0.035,-0.10,0),Vector3(0.10,0.035,0.04),gold)
	var lantern := OmniLight3D.new()
	lantern.position.y = 0.3
	lantern.light_color = Color("ffcf79")
	lantern.light_energy = 0.45
	lantern.omni_range = 1.2
	key_model.add_child(lantern)

func _process(delta: float) -> void:
	if not is_instance_valid(world):
		return
	for index in range(pad_meshes.size()):
		pad_meshes[index].material_override = green if world.switch_active(index) or world.stage>0 else gold
	key_model.visible = world.stage==1
	if not world.is_paused:
		key_model.rotation.y += delta
		key_model.position.y = world.room.key_position.y+0.12+sin(world.elapsed*2.5)*0.04
		door_hinge.rotation.y = lerp_angle(door_hinge.rotation.y,1.15 if world.stage>=2 else 0.0,1-exp(-3*delta))
	if world.stage==0:
		door_hinge.rotation.y = 0
