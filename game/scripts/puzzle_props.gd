class_name PuzzleProps3D
extends Node3D
## Golden paw switches, the treat pouch on the bed and the feeder's breakfast glow.
var world: AdventureWorld3D
var pad_meshes: Array[MeshInstance3D] = []
var treats: Node3D
var feeder_glow: OmniLight3D
var kibble: Node3D
var gold: StandardMaterial3D
var green: StandardMaterial3D

func _ready() -> void:
	world = get_parent()
	gold = CozyMeshes.material("cfad62",0.4)
	green = CozyMeshes.material("9ab77d",0.65)
	for at in world.room.switches:
		CozyMeshes.cylinder(self,at,0.38,0.045,CozyMeshes.material("8f7959"),"SwitchBase")
		pad_meshes.append(CozyMeshes.cylinder(self,at+Vector3(0,0.03,0),0.32,0.035,gold,"PawSwitch"))
		# Raised paw print, visible from a cat's-eye camera.
		var print_mat := CozyMeshes.material("f5e7be")
		CozyMeshes.sphere(self,at+Vector3(0,0.058,0.035),Vector3(0.11,0.008,0.09),print_mat)
		for toe in range(3):
			CozyMeshes.sphere(self,at+Vector3((toe-1)*0.09,0.06,-0.1),Vector3(0.038,0.009,0.044),print_mat)
	treats = Node3D.new()
	treats.name = "TreatPouch"
	treats.position = world.room.treats_position
	add_child(treats)
	CozyMeshes.box(treats,Vector3(0,0.16,0),Vector3(0.26,0.3,0.1),CozyMeshes.material("e0874a",0.5),"Pouch")
	CozyMeshes.box(treats,Vector3(0,0.33,0),Vector3(0.27,0.04,0.11),CozyMeshes.material("b95f2c",0.5),"PouchSeal")
	CozyMeshes.sphere(treats,Vector3(0,0.17,0.055),Vector3(0.07,0.06,0.01),CozyMeshes.material("fbe7c8"),"FishLabel")
	var lantern := OmniLight3D.new()
	lantern.position.y = 0.4
	lantern.light_color = Color("ffcf79")
	lantern.light_energy = 0.6
	lantern.omni_range = 1.6
	treats.add_child(lantern)
	var feeder := world.room.feeder_position
	feeder_glow = OmniLight3D.new()
	feeder_glow.name = "FeederGlow"
	feeder_glow.position = feeder+Vector3(0.6,0.7,0)
	feeder_glow.light_color = Color("ffd38a")
	feeder_glow.light_energy = 0.9
	feeder_glow.omni_range = 2.2
	add_child(feeder_glow)
	kibble = Node3D.new()
	kibble.name = "Breakfast"
	kibble.position = feeder+Vector3(0.68,0.08,0.1)
	add_child(kibble)
	for index in range(9):
		var a := index*2.1
		CozyMeshes.sphere(kibble,Vector3(cos(a)*0.06,0.01*(index%3),sin(a)*0.06),Vector3.ONE*0.025,CozyMeshes.material("a8683a"),"Kibble")

func _process(delta: float) -> void:
	if not is_instance_valid(world):
		return
	for index in range(pad_meshes.size()):
		pad_meshes[index].material_override = green if world.switch_active(index) or world.stage>0 else gold
	treats.visible = world.stage==1
	feeder_glow.visible = world.stage>=2
	kibble.visible = world.stage==3
	if not world.is_paused:
		treats.rotation.y += delta
		treats.position.y = world.room.treats_position.y+0.1+sin(world.elapsed*2.5)*0.04
