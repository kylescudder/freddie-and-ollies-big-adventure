class_name CatModel3D
extends Node3D

var cat: AdventureCat3D
var head: Node3D
var legs: Array[Node3D] = []
var tail: Array[Node3D] = []
var tongue: MeshInstance3D
var hearts: Label3D
var eye_parts: Array[MeshInstance3D] = []

func _ready() -> void:
	cat = get_parent()
	var white := cat.player_index==0
	var fur := CozyMeshes.material("f6f2e8" if white else "29312f")
	var shade := CozyMeshes.material("dedbce" if white else "202623")
	var muzzle := CozyMeshes.material("fff9ec" if white else "454c43")
	var pink := CozyMeshes.material("d59399")
	var eyes := CozyMeshes.material("57a9e5" if white else "85c95e",0.3)
	var dark := CozyMeshes.material("121e20",0.25)
	CozyMeshes.sphere(self,Vector3(0,0.31,0.07),Vector3(0.185,0.21,0.37),fur,"Body")
	CozyMeshes.sphere(self,Vector3(0,0.33,-0.16),Vector3(0.18,0.21,0.19),fur,"Chest")
	for x in [-0.135,0.135]:
		for z in [-0.21,0.28]:
			var leg := Node3D.new()
			leg.position = Vector3(x,0.27,z)
			add_child(leg)
			CozyMeshes.sphere(leg,Vector3(0,-0.08,0),Vector3(0.065,0.14,0.07),shade)
			CozyMeshes.sphere(leg,Vector3(0,-0.22,-0.02),Vector3(0.077,0.049,0.095),fur,"Paw")
			legs.append(leg)
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0,0.49,-0.29)
	add_child(head)
	CozyMeshes.sphere(head,Vector3.ZERO,Vector3(0.235,0.205,0.205),fur,"Face")
	for side in [-1.0,1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(side*0.145,0.13,0)
		ear.rotation.z = -side*0.12
		head.add_child(ear)
		var a := Vector3(-0.10,0,-0.025)
		var b := Vector3(0.10,0,-0.025)
		var c := Vector3(0,0.24,0.02)
		var d := Vector3(0,0.02,0.12)
		CozyMeshes.triangle(ear,PackedVector3Array([a,c,b,a,d,c,b,c,d,a,b,d]),fur)
		CozyMeshes.triangle(ear,PackedVector3Array([Vector3(-0.066,0.035,-0.03),Vector3(0,0.185,0.0),Vector3(0.066,0.035,-0.03)]),pink)
		var eye_white := CozyMeshes.sphere(head,Vector3(side*0.098,0.037,-0.179),Vector3(0.072,0.084,0.036),CozyMeshes.material("e9eada",0.35),"EyeWhite")
		var iris := CozyMeshes.sphere(head,Vector3(side*0.098,0.037,-0.209),Vector3(0.052,0.064,0.018),eyes,"BlueIris" if white else "GreenIris")
		var pupil := CozyMeshes.sphere(head,Vector3(side*0.098,0.037,-0.226),Vector3(0.013,0.046,0.007),dark,"Pupil")
		eye_parts.append_array([eye_white,iris,pupil])
		CozyMeshes.sphere(head,Vector3(side*0.098-0.014,0.061,-0.231),Vector3(0.013,0.015,0.005),CozyMeshes.material("ffffff",0.1),"EyeGlint")
		CozyMeshes.sphere(head,Vector3(side*0.059,-0.07,-0.171),Vector3(0.072,0.055,0.06),muzzle,"Muzzle")
		for index in range(3):
			CozyMeshes.rod(head,Vector3(side*0.135,-0.054-index*0.018,-0.18),Vector3(side*0.33,-0.04-index*0.032,-0.15),0.002,CozyMeshes.material("a6a18e" if white else "a7b2a0"))
	CozyMeshes.sphere(head,Vector3(0,-0.048,-0.235),Vector3(0.031,0.022,0.016),pink,"Nose")
	CozyMeshes.rod(head,Vector3(0,-0.067,-0.224),Vector3(-0.033,-0.092,-0.208),0.003,shade)
	CozyMeshes.rod(head,Vector3(0,-0.067,-0.224),Vector3(0.033,-0.092,-0.208),0.003,shade)
	tongue = CozyMeshes.sphere(head,Vector3(0,-0.1,-0.226),Vector3(0.025,0.045,0.012),pink,"GroomingTongue")
	tongue.visible = false
	var anchor: Node3D = self
	for index in range(7):
		var joint := Node3D.new()
		joint.name = "TailJoint%d" % index
		joint.position = Vector3(0,0.38,0.36) if index==0 else Vector3(0,0.115,0)
		joint.rotation.x = 0.45 if index==0 else -0.12
		anchor.add_child(joint)
		CozyMeshes.sphere(joint,Vector3(0,0.055,0),Vector3(0.043,0.09,0.043),fur)
		tail.append(joint)
		anchor = joint
	hearts = Label3D.new()
	hearts.text = "♥"
	hearts.font_size = 74
	hearts.pixel_size = 0.004
	hearts.modulate = Color("df9aab")
	hearts.outline_size = 3
	hearts.outline_modulate = Color("713b5244")
	hearts.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hearts.position.y = 1.12
	hearts.visible = false
	add_child(hearts)
	# Each camera can hide its own cat if a wall squeezes it inside the model.
	for visual in find_children("*","VisualInstance3D",true,false):
		visual.layers = 1 << (cat.player_index+1)

func _process(_delta: float) -> void:
	if not is_instance_valid(cat):
		return
	var walk := cat.moving and cat.controls_enabled
	for index in range(legs.size()):
		legs[index].rotation.x = sin(cat.gait_time*15+(PI if index in [0,3] else 0.0))*0.48 if walk else 0.0
	for index in range(tail.size()):
		tail[index].rotation.z = sin(cat.gait_time*3+cat.social_time*0.7+index*0.4)*0.065
	var nuzzle := (sin(cat.social_time*4)+1)*0.5
	head.position = Vector3(0,0.49+(sin(cat.gait_time*30)*0.012 if walk else 0.0),-0.29)
	head.rotation = Vector3.ZERO
	if cat.interaction=="booping":
		head.position.z -= 0.05*nuzzle
		head.rotation.x = -0.08*nuzzle
	elif cat.interaction=="grooming":
		head.rotation.x = sin(cat.social_time*8)*0.14 if cat.is_groomer else -0.1
		head.position.z -= 0.03
	tongue.position.z = -0.26-nuzzle*0.03
	tongue.visible = cat.interaction=="grooming" and cat.is_groomer and nuzzle>0.3
	hearts.visible = cat.interaction!=""
	hearts.position.y = 1.08+nuzzle*0.08
