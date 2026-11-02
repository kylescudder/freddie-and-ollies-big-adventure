class_name House3D
extends Node3D
## The family house, rebuilt from the walkthrough photos and videos.
## Authored in real-world metres — x: left to right from the front door, z: back (-) to
## front (+), y: up — then scaled by S so the cats see everything from cat height.
## Solid pieces add their own collision, so what you see is what you bump into.

const S := 2.0
const STOREY := 2.7
const U := STOREY
const CEILING := 2.5
const SKIN := 0.06
## Twelve carpeted risers climb from the front hall toward the back of the house.
const STAIR_X := Vector2(1.6,2.4)
const STAIR_FRONT := 1.6
const RISER := 0.225
const GOING := 0.26
const STAIR_HOLE := Rect2(1.6,-1.26,0.8,2.16)

var body: StaticBody3D
var rooms: Array[Dictionary] = []
var openings: Array[Dictionary] = []
var trim: StandardMaterial3D
var pine: StandardMaterial3D
var glow: StandardMaterial3D

func _ready() -> void:
	body = StaticBody3D.new()
	body.name = "HouseCollision"
	add_child(body)
	trim = paint("f3f1ea",0.6)
	pine = HouseTextures.boards("b98149",0.9)
	glow = StandardMaterial3D.new()
	glow.albedo_color = Color("fff1d6")
	glow.emission_enabled = true
	glow.emission = Color("ffd9a0")
	glow.emission_energy_multiplier = 2.0
	layout()
	for room in rooms:
		build_room(room)
	for gap in openings:
		build_opening(gap)
	stairs()
	hallway()
	living_room()
	kitchen()
	landing()
	office()
	bedroom()
	bathroom()
	outdoors()
	lighting()

func layout() -> void:
	# Doorways and windows: wall line, span along it, floor, bottom and top (real metres).
	opening("x",0.9,0.6,1.4,0,0.0,2.0,"door")          # hall ↔ living room
	opening("z",-2.0,0.95,1.55,0,0.0,2.0,"door")       # hall ↔ kitchen
	opening("z",-2.0,0.95,1.55,0,2.06,2.42,"window")   # glazed transom over the kitchen door
	opening("z",4.0,-1.9,-0.4,0,0.75,2.15,"window")    # living room front window
	opening("z",-2.0,-2.0,-0.8,0,0.85,2.1,"window")    # dining window over the yard
	opening("x",-0.4,-4.4,-3.4,0,1.0,2.1,"window")     # kitchen window over the sink
	opening("x",-0.4,-3.05,-2.25,0,1.0,1.95,"window")  # glass in the back door
	opening("z",1.2,0.95,1.55,1,0.0,2.0,"door")        # landing ↔ bedroom
	opening("x",0.9,0.0,0.75,1,0.0,2.0,"door")         # landing ↔ office
	opening("z",-2.0,1.0,1.6,1,0.0,2.0,"door")         # landing ↔ bathroom
	opening("z",4.0,-0.6,0.8,1,0.8,2.15,"window")      # bedroom front window
	opening("z",-2.0,-2.0,-0.9,1,0.9,2.1,"window")     # office window to the back
	opening("x",-0.4,-4.2,-3.4,1,1.1,2.0,"frosted")    # bathroom window

	var oak := HouseTextures.boards("b5844f")
	var carpet := HouseTextures.carpet("6c6d70")
	var brick := HouseTextures.tiles("9c4a37","cfc6b8",48,20,1.6,true,0.95,0.08)
	var paving := HouseTextures.tiles("a19c92","8a857c",96,96,3.0,false,0.95,0.05)
	room("Hallway",Rect2(0.9,-2.0,1.5,6.0),0,oak,"c6c8cc",{"ceiling_hole":STAIR_HOLE})
	room("Living room",Rect2(-2.4,-2.0,3.3,6.0),0,HouseTextures.boards("a8784a"),"ebe7df",{"feature":{"right":"a43d3a"}})
	room("Kitchen",Rect2(-0.4,-5.6,2.8,3.6),0,HouseTextures.boards("c09262"),"d7dad8")
	room("Landing",Rect2(0.9,-2.0,1.5,3.2),1,carpet,"d3d5de",{"floor_hole":STAIR_HOLE,"ceiling":HouseTextures.tiles("f5f4f0","e2e0da",32,32,0.9,false,0.95,0.01)})
	room("Office",Rect2(-2.4,-2.0,3.3,3.2),1,carpet,"a2aa92")
	room("Bedroom",Rect2(-2.4,1.2,4.8,2.8),1,HouseTextures.carpet("7a7b7d"),"e9e7e2",{"feature":{"back":"2b474c"}})
	room("Bathroom",Rect2(-0.4,-4.8,2.8,2.8),1,HouseTextures.tiles("4a4e51","3a3d40",64,64,1.2,false,0.4,0.05),"eeeeec")
	room("Yard",Rect2(-2.4,-5.6,2.0,3.6),0,paving,"",{"outdoor":true,"wall_mat":brick,"low":{"left":1.8,"back":1.8}})
	room("Street",Rect2(-2.4,4.0,4.8,2.2),0,paving,"",{"outdoor":true,"wall_mat":brick,"skip":["left","right","front"]})

# ---------------------------------------------------------------- building blocks

func opening(axis: String, at: float, from: float, to: float, level: int, bottom: float, top: float, kind: String) -> void:
	openings.append({"along_z":axis=="x","at":at,"from":from,"to":to,"y0":level*STOREY+bottom,"y1":level*STOREY+top,"kind":kind})

func room(room_name: String, rect: Rect2, level: int, floor_mat: Material, wall_hex: String, options: Dictionary = {}) -> void:
	var entry := options.duplicate()
	entry.merge({"name":room_name,"rect":rect,"level":level,"floor":floor_mat,"paint":wall_hex})
	rooms.append(entry)

func paint(hex: String, roughness: float = 0.85) -> StandardMaterial3D:
	return CozyMeshes.material(hex,roughness)

func glass(hex: String, alpha: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(hex,alpha)
	result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	result.roughness = 0.08
	return result

## A visible, collidable box from a real-metre corner and size.
func solid(from: Vector3, size: Vector3, mat: Material, node_name: String = "Solid", visible_mesh: bool = true) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size*S
	shape.shape = box
	shape.position = (from+size*0.5)*S
	body.add_child(shape)
	if visible_mesh:
		deco(from,size,mat,node_name)

## A visual-only box from a real-metre corner and size.
func deco(from: Vector3, size: Vector3, mat: Material, node_name: String = "Decor") -> MeshInstance3D:
	return CozyMeshes.box(self,(from+size*0.5)*S,size*S,mat,node_name)

func ball(center: Vector3, radii: Vector3, mat: Material) -> MeshInstance3D:
	return CozyMeshes.sphere(self,center*S,radii*S,mat)

func post(center: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	return CozyMeshes.cylinder(self,center*S,radius*S,height*S,mat)

func bar(start: Vector3, end: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	return CozyMeshes.rod(self,start*S,end*S,radius*S,mat)

static func subtract(rect: Rect2, hole: Rect2) -> Array[Rect2]:
	if hole.size==Vector2.ZERO or not rect.intersects(hole):
		return [rect]
	var cut := rect.intersection(hole)
	var pieces: Array[Rect2] = []
	if cut.position.y>rect.position.y:
		pieces.append(Rect2(rect.position.x,rect.position.y,rect.size.x,cut.position.y-rect.position.y))
	if cut.end.y<rect.end.y:
		pieces.append(Rect2(rect.position.x,cut.end.y,rect.size.x,rect.end.y-cut.end.y))
	if cut.position.x>rect.position.x:
		pieces.append(Rect2(rect.position.x,cut.position.y,cut.position.x-rect.position.x,cut.size.y))
	if cut.end.x<rect.end.x:
		pieces.append(Rect2(cut.end.x,cut.position.y,rect.end.x-cut.end.x,cut.size.y))
	return pieces

func build_room(entry: Dictionary) -> void:
	var rect: Rect2 = entry.rect
	var base: float = entry.level*STOREY
	var outdoor: bool = entry.get("outdoor",false)
	var label: String = String(entry.name).replace(" ","")
	for piece in subtract(rect,entry.get("floor_hole",Rect2())):
		solid(Vector3(piece.position.x,base-0.15,piece.position.y),Vector3(piece.size.x,0.15,piece.size.y),entry.floor,label+"Floor")
	if not outdoor:
		for piece in subtract(rect,entry.get("ceiling_hole",Rect2())):
			solid(Vector3(piece.position.x,base+CEILING,piece.position.y),Vector3(piece.size.x,0.05,piece.size.y),entry.get("ceiling",paint("f2f1ed",0.95)),label+"Ceiling")
	for side in ["left","right","back","front"]:
		if side in entry.get("skip",[]):
			continue
		var mat: Material = entry.wall_mat if entry.has("wall_mat") else paint(entry.get("feature",{}).get(side,entry.paint))
		var height: float = entry.get("low",{}).get(side,STOREY*2 if outdoor else STOREY)
		wall(rect,side,base,base+height,mat,not outdoor,label)

## Each room paints its own half of every wall, cut around shared doorways and windows.
func wall(rect: Rect2, side: String, bottom: float, top: float, mat: Material, skirting: bool, label: String) -> void:
	var along_z := side in ["left","right"]
	var at: float = rect.position.x if side=="left" else (rect.end.x if side=="right" else (rect.position.y if side=="back" else rect.end.y))
	var lo: float = rect.position.y if along_z else rect.position.x
	var hi: float = rect.end.y if along_z else rect.end.x
	var inward := 1.0 if side in ["left","back"] else -1.0
	var holes: Array[Dictionary] = []
	for gap in openings:
		if gap.along_z==along_z and is_equal_approx(gap.at,at) and gap.to>lo and gap.from<hi and gap.y1>bottom and gap.y0<top:
			holes.append(gap)
	var cuts: Array[float] = [lo,hi]
	for gap in holes:
		cuts.append(clampf(gap.from,lo,hi))
		cuts.append(clampf(gap.to,lo,hi))
	cuts.sort()
	var across := at if inward>0 else at-SKIN
	var face := at+SKIN*inward
	for index in range(cuts.size()-1):
		var a := cuts[index]
		var b := cuts[index+1]
		if b-a<0.001:
			continue
		var spans: Array[Vector2] = [Vector2(bottom,top)]
		for gap in holes:
			if gap.from<=a+0.0001 and gap.to>=b-0.0001:
				spans = cut_span(spans,gap.y0,gap.y1)
		for span in spans:
			if along_z:
				solid(Vector3(across,span.x,a),Vector3(SKIN,span.y-span.x,b-a),mat,label+"Wall")
			else:
				solid(Vector3(a,span.x,across),Vector3(b-a,span.y-span.x,SKIN),mat,label+"Wall")
			if skirting and is_equal_approx(span.x,bottom):
				var board := face if inward>0 else face-0.015
				if along_z:
					deco(Vector3(board,bottom,a),Vector3(0.015,0.1,b-a),trim,"Skirting")
				else:
					deco(Vector3(a,bottom,board),Vector3(b-a,0.1,0.015),trim,"Skirting")

static func cut_span(spans: Array[Vector2], y0: float, y1: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for span in spans:
		if y1<=span.x or y0>=span.y:
			result.append(span)
			continue
		if y0>span.x:
			result.append(Vector2(span.x,y0))
		if y1<span.y:
			result.append(Vector2(y1,span.y))
	return result

## Box centred on an opening's wall line: `along` and `width` follow the wall, `depth` crosses it.
func across_wall(gap: Dictionary, along: float, width: float, y: float, height: float, depth: float, mat: Material, collide: bool = false) -> void:
	var from: Vector3
	var size: Vector3
	if gap.along_z:
		from = Vector3(gap.at-depth*0.5,y,along)
		size = Vector3(depth,height,width)
	else:
		from = Vector3(along,y,gap.at-depth*0.5)
		size = Vector3(width,height,depth)
	if collide:
		solid(from,size,mat,"Glass")
	else:
		deco(from,size,mat,"Frame")

func build_opening(gap: Dictionary) -> void:
	var from: float = gap.from
	var to: float = gap.to
	var y0: float = gap.y0
	var y1: float = gap.y1
	if gap.kind=="door":
		across_wall(gap,from-0.06,0.06,y0,y1-y0+0.06,0.17,trim)
		across_wall(gap,to,0.06,y0,y1-y0+0.06,0.17,trim)
		across_wall(gap,from-0.06,to-from+0.12,y1,0.06,0.17,trim)
		return
	var pane := glass("e9f4f6",0.86) if gap.kind=="frosted" else glass("cfe6ee",0.18)
	across_wall(gap,from,to-from,y0,y1-y0,0.02,pane,true)
	var frame := paint("f7f7f4",0.4)
	across_wall(gap,from,0.05,y0,y1-y0,0.1,frame)
	across_wall(gap,to-0.05,0.05,y0,y1-y0,0.1,frame)
	across_wall(gap,from,to-from,y1-0.05,0.05,0.1,frame)
	across_wall(gap,from,to-from,y0,0.05,0.1,frame)
	if to-from>0.9:
		across_wall(gap,(from+to)*0.5-0.025,0.05,y0,y1-y0,0.1,frame)
	if y1-y0>0.9:
		across_wall(gap,from,to-from,y1-0.38,0.04,0.1,frame)
	if y0-floor(y0/STOREY)*STOREY>0.3:
		across_wall(gap,from-0.05,to-from+0.1,y0-0.04,0.04,0.3,frame)

func door_leaf(hinge: Vector3, angle: float, width: float, glazed: bool = false, mat: Material = null) -> void:
	var pivot := Node3D.new()
	pivot.name = "DoorLeaf"
	pivot.position = hinge*S
	pivot.rotation.y = angle
	add_child(pivot)
	var leaf: Material = mat if mat else pine
	CozyMeshes.box(pivot,Vector3(width*0.5,1.0,0)*S,Vector3(width,2.0,0.04)*S,leaf,"Door")
	var inset := glass("d7ecf0",0.35) if glazed else paint("a8733f",0.7)
	for column in [0.27,0.73]:
		for row in ([0.4,1.05,1.6] if glazed else [0.5,1.4]):
			var panel_mat: Material = inset if (not glazed or row>0.5) else paint("a8733f",0.7)
			var height := 0.5 if glazed else 0.75
			CozyMeshes.box(pivot,Vector3(width*column,row,0)*S,Vector3(width*0.36,height,0.05)*S,panel_mat,"DoorPanel")
	for side in [-1.0,1.0]:
		CozyMeshes.sphere(pivot,Vector3(width-0.07,1.0,0.035*side)*S,Vector3.ONE*0.025*S,paint("c9a85c",0.3),"DoorKnob")

func picture(center: Vector3, along_z: bool, normal: float, width: float, height: float, frame_hex: String, art_hex: String, accent_hex: String = "") -> void:
	var depth := 0.025
	var back := 0.0 if normal>0 else -depth
	var front := depth if normal>0 else -depth-0.004
	if along_z:
		deco(Vector3(center.x+back,center.y-height*0.5,center.z-width*0.5),Vector3(depth,height,width),paint(frame_hex),"PictureFrame")
		deco(Vector3(center.x+front,center.y-height*0.5+0.035,center.z-width*0.5+0.035),Vector3(0.004,height-0.07,width-0.07),paint(art_hex),"Picture")
		if accent_hex!="":
			ball(Vector3(center.x+front*1.4,center.y-height*0.08,center.z),Vector3(0.006,height*0.22,width*0.2),paint(accent_hex))
	else:
		deco(Vector3(center.x-width*0.5,center.y-height*0.5,center.z+back),Vector3(width,height,depth),paint(frame_hex),"PictureFrame")
		deco(Vector3(center.x-width*0.5+0.035,center.y-height*0.5+0.035,center.z+front),Vector3(width-0.07,height-0.07,0.004),paint(art_hex),"Picture")
		if accent_hex!="":
			ball(Vector3(center.x,center.y-height*0.08,center.z+front*1.4),Vector3(width*0.2,height*0.22,0.006),paint(accent_hex))

func curtain(start: Vector3, length: float, along_z: bool, height: float, hex: String) -> void:
	var folds := maxi(3,int(length/0.07))
	for index in range(folds):
		var offset := (index+0.5)*length/folds
		var at := start+(Vector3(0,0,offset) if along_z else Vector3(offset,0,0))
		post(at+Vector3(0,-height*0.5,0),0.045,height,paint(hex,0.95))

func radiator(from: Vector3, size: Vector3) -> void:
	solid(from,size,paint("f4f4f2",0.5),"Radiator")
	var columns := int(maxf(size.x,size.z)/0.06)
	for index in range(columns):
		var along := (index+0.5)*maxf(size.x,size.z)/columns
		var at := from+(Vector3(along,0,0) if size.x>size.z else Vector3(0,0,along))
		var out := Vector3(0,0,size.z) if size.x>size.z else Vector3(size.x,0,0)
		deco(at+out*0.5-Vector3(0.012,0,0.012)+Vector3(0,0.03,0),Vector3(0.024,size.y-0.06,0.024)+out*0.6,paint("e7e7e4",0.5),"RadiatorFin")

func ceiling_light(at: Vector3, drop: float) -> void:
	bar(at,at-Vector3(0,drop,0),0.006,paint("2d2d2d"))
	ball(at-Vector3(0,drop+0.04,0),Vector3(0.045,0.06,0.045),glow)

func shelf_row(from: Vector3, size: Vector3, items: Array, seed_value: int) -> void:
	solid(from,Vector3(size.x,0.035,size.z),paint("a77b4b"),"Shelf")
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var along_z := size.z>size.x
	var span := size.z if along_z else size.x
	var cursor := 0.03
	while cursor<span-0.08:
		var width := rng.randf_range(0.025,0.05)
		var height := rng.randf_range(0.16,0.28)
		var hex: String = items[rng.randi()%items.size()]
		var depth := (size.x if along_z else size.z)*0.75
		if along_z:
			deco(Vector3(from.x+0.02,from.y+0.035,from.z+cursor),Vector3(depth,height,width),paint(hex),"Book")
		else:
			deco(Vector3(from.x+cursor,from.y+0.035,from.z+0.02),Vector3(width,height,depth),paint(hex),"Book")
		cursor += width+0.004
		if rng.randf()<0.12:
			cursor += 0.12

# ---------------------------------------------------------------- stairs and landing

func stairs() -> void:
	var carpet := HouseTextures.carpet("85878a",0.12)
	var width := STAIR_X.y-STAIR_X.x
	for index in range(11):
		var front := STAIR_FRONT-index*GOING
		deco(Vector3(STAIR_X.x,0,front-GOING),Vector3(width,(index+1)*RISER,GOING),carpet,"StairStep")
		deco(Vector3(STAIR_X.x,0,front-GOING),Vector3(0.04,(index+1)*RISER,GOING),trim,"StairSide")
	deco(Vector3(STAIR_X.x,11*RISER,STAIR_FRONT-11*GOING-0.03),Vector3(width,RISER,0.03),carpet,"TopRiser")
	# Walking surface: a smooth ramp through the steps, meeting the floor and the landing exactly.
	var start := Vector3(0,0,STAIR_FRONT+0.13)
	var finish := Vector3(0,STOREY,STAIR_FRONT-11*GOING)
	var direction := (finish-start).normalized()
	var normal := Vector3(0,-direction.z,direction.y)
	var ramp := CollisionShape3D.new()
	ramp.name = "StairRamp"
	var shape := BoxShape3D.new()
	shape.size = Vector3(width,0.2,start.distance_to(finish))*S
	ramp.shape = shape
	var center := (start+finish)*0.5-normal*0.1+Vector3(STAIR_X.x+width*0.5,0,0)
	ramp.transform = Transform3D(Basis(Vector3.RIGHT,normal,-direction),center*S)
	body.add_child(ramp)
	# The hall side of the stairs: white panel, spindles and a handrail; solid to the ceiling.
	solid(Vector3(STAIR_X.x-0.03,0,-2.0),Vector3(0.06,STOREY,STAIR_FRONT+2.0),trim,"StairPartition",false)
	var rail := func(z: float) -> float: return 0.9+RISER+(STAIR_FRONT-z)*RISER/GOING
	for index in range(11):
		for half: float in [0.3,0.75]:
			var z := STAIR_FRONT-(index+half)*GOING
			bar(Vector3(STAIR_X.x+0.02,(index+1)*RISER,z),Vector3(STAIR_X.x+0.02,rail.call(z),z),0.016,trim)
	bar(Vector3(STAIR_X.x+0.02,rail.call(STAIR_FRONT+0.05),STAIR_FRONT+0.05),Vector3(STAIR_X.x+0.02,rail.call(STAIR_HOLE.position.y),STAIR_HOLE.position.y),0.035,trim)
	deco(Vector3(STAIR_X.x-0.05,0,STAIR_FRONT-0.05),Vector3(0.11,1.25,0.11),trim,"NewelPost")
	# Landing balustrade around the stairwell, with the grey sheet from the photo draped over it.
	solid(Vector3(STAIR_X.x-0.025,U,STAIR_HOLE.position.y),Vector3(0.05,0.9,STAIR_HOLE.size.y+0.025),trim,"Balustrade",false)
	solid(Vector3(STAIR_X.x,U,STAIR_HOLE.end.y-0.025),Vector3(width,0.9,0.05),trim,"Balustrade",false)
	deco(Vector3(STAIR_X.x-0.035,U+0.86,STAIR_HOLE.position.y),Vector3(0.07,0.05,STAIR_HOLE.size.y+0.04),trim,"Handrail")
	deco(Vector3(STAIR_X.x,U+0.86,STAIR_HOLE.end.y-0.035),Vector3(width,0.05,0.07),trim,"Handrail")
	deco(Vector3(STAIR_X.x-0.025,U,STAIR_HOLE.position.y),Vector3(0.05,0.06,STAIR_HOLE.size.y),trim)
	var spindles := int(STAIR_HOLE.size.y/0.12)
	for index in range(spindles):
		var z := STAIR_HOLE.position.y+(index+0.5)*STAIR_HOLE.size.y/spindles
		bar(Vector3(STAIR_X.x,U,z),Vector3(STAIR_X.x,U+0.86,z),0.016,trim)
	for index in range(6):
		var x := STAIR_X.x+(index+0.5)*width/6
		bar(Vector3(x,U,STAIR_HOLE.end.y),Vector3(x,U+0.86,STAIR_HOLE.end.y),0.016,trim)
	deco(Vector3(STAIR_X.x+0.12,U+0.3,STAIR_HOLE.end.y-0.06),Vector3(0.62,0.62,0.12),paint("b9bab6",0.95),"DrapedSheet")
	deco(Vector3(STAIR_X.x-0.06,U+0.25,-0.6),Vector3(0.12,0.68,0.95),paint("4f6a5c",0.95),"DrapedBlanket")

# ---------------------------------------------------------------- rooms

func hallway() -> void:
	door_leaf(Vector3(1.22,0,3.93),0.0,0.86,false,paint("ece9e2",0.5))
	deco(Vector3(1.15,0,3.45),Vector3(0.85,0.012,0.45),paint("8b6b42",1.0),"Doormat")
	radiator(Vector3(2.28,0.12,2.35),Vector3(0.08,0.62,0.45))
	deco(Vector3(2.2,0.35,2.4),Vector3(0.1,0.42,0.18),paint("26324a",0.95),"ShirtOnRadiator")
	deco(Vector3(2.21,0.2,2.6),Vector3(0.1,0.58,0.16),paint("c7c9d1",0.95),"CheckShirt")
	ceiling_light(Vector3(1.65,CEILING,2.6),0.32)
	ceiling_light(Vector3(1.25,CEILING,-1.4),0.18)
	deco(Vector3(0.96,1.42,-0.4),Vector3(0.02,0.09,0.09),paint("1d1d1f",0.4),"Thermostat")
	door_leaf(Vector3(0.84,0,1.4),PI,0.8)
	door_leaf(Vector3(0.97,0,-2.07),PI,0.6,true)

func living_room() -> void:
	var sofa := paint("6c6f72",0.95)
	var cushion := paint("777a7d",0.95)
	# Grey corner sofa along the red wall, turning toward the front window.
	solid(Vector3(0.0,0,1.7),Vector3(0.84,0.42,2.3),sofa,"Sofa")
	solid(Vector3(-0.3,0,3.1),Vector3(0.3,0.42,0.84),sofa,"SofaChaise")
	solid(Vector3(0.62,0,1.7),Vector3(0.22,0.85,2.3),sofa,"SofaBack")
	solid(Vector3(-0.3,0,3.72),Vector3(0.92,0.85,0.22),sofa,"SofaBack")
	solid(Vector3(0.0,0,1.7),Vector3(0.62,0.6,0.18),sofa,"SofaArm")
	for z in [2.2,2.85,3.45]:
		ball(Vector3(0.3,0.46,z),Vector3(0.3,0.06,0.3),cushion)
	ball(Vector3(-0.05,0.46,3.42),Vector3(0.22,0.06,0.26),cushion)
	for z in [2.0,2.4]:
		ball(Vector3(0.55,0.62,z),Vector3(0.07,0.17,0.15),paint("e2b3a5",0.95))
	ball(Vector3(0.4,0.62,3.55),Vector3(0.16,0.17,0.07),paint("e2b3a5",0.95))
	ball(Vector3(0.35,0.5,2.65),Vector3(0.24,0.08,0.32),paint("6d7457",0.95))
	# Gallery wall over the sofa.
	var frames := [[2.0,1.75,0.34,0.44,"2b2b2b","d9c7a2","7e8f6a"],[2.45,1.95,0.4,0.3,"c9a35a","86a4b8",""],[2.45,1.47,0.3,0.4,"3b3b3b","e2d7c1","b3a07a"],[2.95,1.72,0.5,0.6,"8b6a3f","c7a25c","6f5a8c"],[3.45,1.97,0.3,0.25,"2b2b2b","b8c9b0",""],[3.45,1.5,0.3,0.42,"d0b06a","e9e1cf","4f5d70"],[1.95,1.25,0.25,0.25,"c9a35a","d8cfe0",""],[3.85,1.75,0.22,0.3,"2b2b2b","efe4cf","9d4c3a"]]
	for item in frames:
		picture(Vector3(0.9-SKIN,item[1],item[0]),true,-1.0,item[2],item[3],item[4],item[5],item[6])
	# Coffee table with the bowl of little pumpkins.
	solid(Vector3(-1.1,0,1.6),Vector3(0.7,0.45,1.3),paint("4a3a2d",0.7),"CoffeeTable")
	post(Vector3(-0.75,0.48,2.25),0.19,0.06,paint("8b6a45",0.7))
	for index in range(7):
		var a := index*0.9
		ball(Vector3(-0.75+cos(a)*0.1,0.53,2.25+sin(a)*0.1),Vector3(0.055,0.04,0.055),paint("e1b391" if index%3==2 else "df7b32",0.7))
	for z in [1.8,2.65]:
		post(Vector3(-0.85,0.455,z),0.045,0.008,paint("e9e1d0"))
	# Chimney breast with the TV and low cabinet; record shelves and the cat corner either side.
	solid(Vector3(-2.4,0,0.6),Vector3(0.4,STOREY,1.6),paint("ebe7df"),"ChimneyBreast")
	solid(Vector3(-2.0,0,0.75),Vector3(0.32,0.4,1.3),paint("1f2022",0.5),"TVCabinet")
	deco(Vector3(-2.0,1.0,0.8),Vector3(0.04,0.66,1.18),paint("111214",0.3),"Television")
	deco(Vector3(-1.965,1.03,0.83),Vector3(0.006,0.6,1.12),paint("1a2530",0.2),"Screen")
	deco(Vector3(-1.98,0.4,0.95),Vector3(0.1,0.08,0.9),paint("1a1a1c",0.5),"Soundbar")
	for y in [0.95,1.35,1.75]:
		shelf_row(Vector3(-2.4,y,2.25),Vector3(0.28,0,1.7),["2d2d2d","a43d3a","e3c35c","5b7a8c","e9e4d8","3c5a46"],int(y*100))
	for y in [1.0,1.4,1.8]:
		solid(Vector3(-2.4,y,-1.0),Vector3(0.28,0.035,1.55),paint("a77b4b"),"Shelf")
		for index in range(9):
			var at := Vector3(-2.26,y+0.035+0.07,-0.9+index*0.16)
			post(at,0.03,0.14,glass("dfe8e6",0.45) if index%3!=1 else paint("3b5a3a",0.3))
	# Automatic feeder (the puzzle's breakfast spot), scratching post and wicker cat basket.
	solid(Vector3(-2.36,0,2.8),Vector3(0.27,0.38,0.3),paint("232426",0.4),"CatFeeder")
	deco(Vector3(-2.33,0.38,2.83),Vector3(0.21,0.02,0.24),paint("3a3c3f",0.3),"FeederLid")
	post(Vector3(-2.04,0.03,2.95),0.07,0.05,paint("d7d2c6",0.4))
	solid(Vector3(-2.38,0,3.5),Vector3(0.3,0.04,0.3),paint("d7c39a"),"ScratchBase")
	post(Vector3(-2.23,0.32,3.65),0.055,0.6,paint("cdb48a",1.0))
	solid(Vector3(-2.285,0,3.595),Vector3(0.11,0.62,0.11),paint("cdb48a"),"ScratchPost",false)
	solid(Vector3(-2.36,0,-0.6),Vector3(0.42,0.32,0.36),paint("a7834f",1.0),"WickerBasket")
	ball(Vector3(-2.15,0.3,-0.42),Vector3(0.17,0.05,0.14),paint("c9d2cf",1.0))
	# Green velvet curtains at both windows.
	bar(Vector3(-2.15,2.3,3.9),Vector3(-0.15,2.3,3.9),0.015,paint("2b2b2b"))
	curtain(Vector3(-2.15,2.28,3.86),0.35,false,2.2,"1f4a3c")
	curtain(Vector3(-0.55,2.28,3.86),0.24,false,2.2,"1f4a3c")
	bar(Vector3(-2.3,2.3,-1.9),Vector3(-0.5,2.3,-1.9),0.015,paint("2b2b2b"))
	curtain(Vector3(-2.3,2.28,-1.86),0.28,false,2.2,"1f4a3c")
	curtain(Vector3(-0.8,2.28,-1.86),0.28,false,2.2,"1f4a3c")
	# Small black dining table under the back window, candles and the pink velvet chair.
	solid(Vector3(-1.85,0.71,-1.94),Vector3(0.9,0.04,0.6),paint("1e1f21",0.5),"DiningTable")
	for corner in [Vector2(-1.82,-1.91),Vector2(-1.0,-1.91),Vector2(-1.82,-1.39),Vector2(-1.0,-1.39)]:
		bar(Vector3(corner.x,0,corner.y),Vector3(corner.x,0.71,corner.y),0.018,paint("1e1f21",0.5))
	post(Vector3(-1.4,0.755,-1.6),0.12,0.01,paint("d9a0a0"))
	for index in range(3):
		post(Vector3(-1.46+index*0.06,0.86,-1.62),0.012,0.2,paint(["e98a8a","f1ebe0","e98a8a"][index]))
	solid(Vector3(-1.64,0,-1.2),Vector3(0.46,0.46,0.42),paint("d79b8c",0.95),"PinkChair")
	solid(Vector3(-1.64,0.46,-0.86),Vector3(0.46,0.4,0.08),paint("d79b8c",0.95),"PinkChairBack")
	ball(Vector3(-1.41,0.47,-1.0),Vector3(0.22,0.05,0.2),paint("dfa79a",0.95))
	solid(Vector3(0.45,0,-1.93),Vector3(0.27,0.52,0.22),paint("f1f1ef",0.5),"Dehumidifier")
	picture(Vector3(0.1,1.5,-2.0+SKIN),false,1.0,0.4,0.55,"f2efe8","e6b7c0","c25b74")
	post(Vector3(-0.75,2.2,1.0),0.24,0.22,paint("cfd8c9",0.9))
	ceiling_light(Vector3(-0.75,CEILING,1.0),0.2)

func kitchen() -> void:
	var cream := paint("ece5d2",0.45)
	var worktop := HouseTextures.boards("b57a43",0.9)
	var metro := HouseTextures.tiles("f4f4f0","d0d0ca",64,32,0.7,true,0.2,0.02)
	var steel := paint("b9bcbe",0.25)
	# Base units with butcher-block worktops on three sides.
	for run in [Rect2(-0.4,-5.6,2.8,0.6),Rect2(1.8,-5.0,0.6,2.25),Rect2(-0.4,-5.0,0.6,1.8)]:
		solid(Vector3(run.position.x,0,run.position.y),Vector3(run.size.x,0.87,run.size.y),cream,"KitchenUnits")
		solid(Vector3(run.position.x,0.87,run.position.y),Vector3(run.size.x,0.04,run.size.y),worktop,"Worktop")
	deco(Vector3(-0.41,0.75,-5.01),Vector3(2.82,0.025,0.03),paint("9b968a"),"HandleRail")
	# White metro tiles, wall cupboards, extractor and hob.
	deco(Vector3(-0.34,0.91,-5.545),Vector3(2.68,0.6,0.01),metro,"MetroTiles")
	deco(Vector3(2.335,0.91,-5.54),Vector3(0.01,0.75,2.8),metro,"MetroTiles")
	deco(Vector3(-0.345,0.91,-5.54),Vector3(0.01,0.6,1.1),metro,"MetroTiles")
	for wall_unit in [Rect2(2.05,-5.0,0.3,0.75),Rect2(2.05,-3.55,0.3,0.8)]:
		deco(Vector3(wall_unit.position.x,1.5,wall_unit.position.y),Vector3(wall_unit.size.x,0.75,wall_unit.size.y),cream,"WallCupboard")
	deco(Vector3(1.95,1.5,-4.25),Vector3(0.4,0.07,0.7),steel,"Extractor")
	deco(Vector3(2.17,1.57,-4.05),Vector3(0.17,0.93,0.3),steel,"ExtractorChimney")
	deco(Vector3(1.86,0.912,-4.2),Vector3(0.5,0.012,0.56),paint("2a2b2d",0.3),"Hob")
	for burner in [Vector2(1.98,-4.07),Vector2(2.22,-4.07),Vector2(1.98,-3.78),Vector2(2.22,-3.78)]:
		post(Vector3(burner.x,0.93,burner.y),0.06,0.02,paint("3c3d3f",0.4))
	deco(Vector3(1.785,0.12,-4.17),Vector3(0.02,0.65,0.54),paint("1d1e20",0.25),"Oven")
	deco(Vector3(1.775,0.45,-3.95),Vector3(0.02,0.35,0.16),paint("d6dbe0",0.95),"TeaTowel")
	# Fridge-freezer by the hall door; boiler, microwave and coffee machine on the back run.
	solid(Vector3(1.75,0,-2.72),Vector3(0.62,1.85,0.66),paint("202224",0.35),"FridgeFreezer")
	deco(Vector3(1.73,1.05,-2.68),Vector3(0.02,0.6,0.03),steel,"FridgeHandle")
	deco(Vector3(1.73,0.25,-2.68),Vector3(0.02,0.55,0.03),steel,"FreezerHandle")
	deco(Vector3(0.0,1.5,-5.54),Vector3(0.42,0.72,0.3),paint("f6f6f4",0.4),"Boiler")
	for x in [0.08,0.18,0.3]:
		bar(Vector3(x,1.5,-5.45),Vector3(x,0.91,-5.45),0.012,paint("c8a46a",0.3))
	deco(Vector3(0.55,0.91,-5.52),Vector3(0.48,0.28,0.36),paint("1f2022",0.4),"Microwave")
	deco(Vector3(1.15,0.91,-5.5),Vector3(0.3,0.4,0.34),steel,"CoffeeMachine")
	deco(Vector3(1.6,0.91,-5.46),Vector3(0.24,0.2,0.2),paint("2b2c2e",0.4),"Toaster")
	post(Vector3(2.05,1.0,-5.35),0.08,0.18,paint("2b2c2e",0.4))
	# Sink under the window and the half-glazed back door to the yard.
	deco(Vector3(-0.36,0.895,-4.25),Vector3(0.48,0.02,0.75),steel,"Sink")
	deco(Vector3(-0.3,0.86,-4.15),Vector3(0.36,0.04,0.55),paint("8d9194",0.25),"SinkBowl")
	bar(Vector3(-0.32,0.91,-3.88),Vector3(-0.32,1.15,-3.88),0.014,steel)
	bar(Vector3(-0.32,1.15,-3.88),Vector3(-0.18,1.15,-3.88),0.012,steel)
	for face in [-0.335,-0.485]:
		deco(Vector3(face,0,-3.1),Vector3(0.02,1.0,0.9),paint("f4f4f2",0.4),"BackDoor")
	ball(Vector3(-0.31,1.0,-2.35),Vector3.ONE*0.025,steel)
	radiator(Vector3(-0.35,0.15,-2.14),Vector3(0.6,0.55,0.08))
	picture(Vector3(0.0,1.45,-2.0-SKIN),false,-1.0,0.32,0.42,"2b2b2b","efe3e6","b5626b")
	ceiling_light(Vector3(1.0,CEILING,-3.8),0.15)
	ceiling_light(Vector3(0.7,CEILING,-3.3),0.15)

func landing() -> void:
	bar(Vector3(1.25,U+CEILING-0.02,-0.4),Vector3(1.25,U+CEILING-0.02,0.4),0.02,paint("2d2d2d"))
	for z in [-0.3,0.0,0.3]:
		ceiling_light(Vector3(1.25,U+CEILING,z),0.12)
	post(Vector3(1.25,U+CEILING-0.03,0.8),0.07,0.04,paint("f1f1ee"))

func office() -> void:
	var dark := paint("2a2a2c",0.5)
	# Chimney breast with the cast-iron fireplace and the Spirited Away poster.
	solid(Vector3(-2.4,U,-1.4),Vector3(0.35,STOREY,1.0),paint("a2aa92"),"ChimneyBreast")
	deco(Vector3(-2.07,U,-1.25),Vector3(0.03,0.95,0.7),paint("1b1b1d",0.4),"Fireplace")
	deco(Vector3(-2.06,U+0.08,-1.08),Vector3(0.03,0.5,0.36),paint("0f0f10",0.6),"Grate")
	deco(Vector3(-2.06,U,-1.35),Vector3(0.28,0.02,0.9),paint("3a3a3c",0.6),"Hearth")
	for index in range(6):
		post(Vector3(-2.1,U+1.0,-1.25+index*0.13),0.02,0.06+0.03*(index%2),paint(["7bb661","e9e9e9","d84b3e"][index%3]))
	picture(Vector3(-2.05,U+1.62,-0.9),true,1.0,0.72,0.95,"1b1b1d","e9d1b5","c9473f")
	# Alcove shelves with books and LEGO cars.
	for y in [0.9,1.25,1.6,1.95]:
		shelf_row(Vector3(-2.4,U+y,-0.3),Vector3(0.3,0,0.72),["c33b30","2d3c55","e4d3a8","2c2c2c","6c8a5b","e0a03c"],int(y*77))
	deco(Vector3(-2.35,U+1.99,-0.22),Vector3(0.18,0.08,0.38),paint("e46e2a",0.4),"LegoCar")
	deco(Vector3(-2.35,U+1.29,-0.12),Vector3(0.18,0.08,0.38),paint("1f1f22",0.4),"LegoCar")
	# Desk against the bedroom wall with two monitors and the grey gaming chair.
	solid(Vector3(-1.7,U+0.72,0.5),Vector3(1.8,0.04,0.66),dark,"Desk")
	for corner in [Vector2(-1.65,0.55),Vector2(0.05,0.55),Vector2(-1.65,1.1),Vector2(0.05,1.1)]:
		bar(Vector3(corner.x,U,corner.y),Vector3(corner.x,U+0.72,corner.y),0.02,dark)
	for x in [-1.25,-0.55]:
		deco(Vector3(x-0.3,U+0.92,1.03),Vector3(0.6,0.36,0.03),paint("161618",0.3),"Monitor")
	for x in [-1.25,-0.55]:
		deco(Vector3(x-0.28,U+0.94,1.026),Vector3(0.56,0.32,0.004),paint("27445a",0.2),"Screen")
		bar(Vector3(x,U+0.76,1.0),Vector3(x,U+0.94,1.0),0.015,dark)
	deco(Vector3(-1.1,U+0.76,0.65),Vector3(0.45,0.02,0.15),paint("1d1d1f",0.4),"Keyboard")
	deco(Vector3(-0.15,U,0.7),Vector3(0.22,0.45,0.45),paint("1d1d1f",0.4),"PC")
	solid(Vector3(-1.15,U,-0.25),Vector3(0.55,0.5,0.55),paint("44464a",0.9),"GamingChair")
	deco(Vector3(-1.15,U+0.5,-0.35),Vector3(0.55,0.85,0.1),paint("44464a",0.9),"GamingChairBack")
	deco(Vector3(-1.02,U+1.25,-0.37),Vector3(0.29,0.18,0.12),paint("2e3033",0.9),"Headrest")
	# Leather armchair under the back window; 3D printer on its stand in the corner by the door.
	solid(Vector3(-1.95,U,-1.8),Vector3(0.9,0.42,0.78),paint("3f4144",0.6),"Armchair")
	solid(Vector3(-1.95,U,-1.97),Vector3(0.9,0.85,0.17),paint("3f4144",0.6),"ArmchairBack")
	for x in [-1.95,-1.2]:
		solid(Vector3(x,U,-1.95),Vector3(0.15,0.62,0.9),paint("3f4144",0.6),"ArmchairArm")
	solid(Vector3(0.3,U,-1.94),Vector3(0.55,0.55,0.6),paint("e9e9e7",0.5),"PrinterStand")
	deco(Vector3(0.33,U+0.55,-1.89),Vector3(0.5,0.5,0.45),glass("dfe3e4",0.55),"Printer3D")
	deco(Vector3(0.33,U+0.55,-1.89),Vector3(0.5,0.05,0.45),paint("2b2b2d"),"PrinterBase")
	post(Vector3(0.55,U+0.75,-1.65),0.07,0.06,paint("e8782a",0.5))
	deco(Vector3(0.4,U,-1.2),Vector3(0.35,0.3,0.3),paint("232426",0.5),"PrinterParts")
	picture(Vector3(0.9-SKIN,U+1.55,-0.8),true,-1.0,0.6,0.85,"1b1b1d","efe6d6","c33b30")
	picture(Vector3(0.9-SKIN,U+1.45,-1.6),true,-1.0,0.35,0.5,"1b1b1d","d13c32","2b5aa8")
	picture(Vector3(-0.3,U+1.5,-2.0+SKIN),false,1.0,0.32,0.45,"1b1b1d","c9302c","2b4f9e")
	door_leaf(Vector3(0.84,U,0.75),PI,0.75)
	ceiling_light(Vector3(-0.75,U+CEILING,-0.4),0.25)

func bedroom() -> void:
	var white := paint("efede8",0.6)
	var rustic := paint("8b6a45",0.75)
	radiator(Vector3(-0.45,U+0.15,3.85),Vector3(1.1,0.5,0.08))
	# Double bed against the teal wall: white slatted headboard and the red tartan duvet.
	solid(Vector3(-1.6,U,1.27),Vector3(1.4,0.3,2.0),white,"BedFrame")
	solid(Vector3(-1.57,U+0.3,1.3),Vector3(1.34,0.25,1.94),paint("f6f4ef",0.95),"Mattress")
	deco(Vector3(-1.63,U+0.33,1.67),Vector3(1.46,0.255,1.62),HouseTextures.tartan(),"Duvet")
	solid(Vector3(-1.63,U,1.2),Vector3(1.46,1.05,0.07),white,"Headboard")
	for index in range(9):
		deco(Vector3(-1.55+index*0.16,U+0.62,1.25),Vector3(0.05,0.36,0.03),white,"Slat")
	for x in [-1.25,-0.55]:
		ball(Vector3(x,U+0.64,1.45),Vector3(0.28,0.08,0.16),paint("6e7176",0.95))
	# Bedside tables and lamps.
	for x in [-0.15,-2.05]:
		solid(Vector3(x,U,1.25),Vector3(0.42,0.55,0.42),rustic,"BedsideTable")
		post(Vector3(x+0.21,U+0.62,1.46),0.04,0.14,paint("e8b8a4",0.5))
		post(Vector3(x+0.21,U+0.76,1.46),0.1,0.14,glow)
	var lamp := OmniLight3D.new()
	lamp.name = "BedsideLamp"
	lamp.position = Vector3(0.06,U+0.8,1.46)*S
	lamp.light_color = Color("ffc98f")
	lamp.light_energy = 0.7
	lamp.omni_range = 3.0
	add_child(lamp)
	# Fireplace and poster, the chest of drawers, wardrobe and arched mirror.
	solid(Vector3(-2.4,U,2.0),Vector3(0.35,STOREY,1.2),paint("e9e7e2"),"ChimneyBreast")
	deco(Vector3(-2.07,U,2.25),Vector3(0.03,0.95,0.7),paint("1b1b1d",0.4),"Fireplace")
	deco(Vector3(-2.06,U+0.08,2.42),Vector3(0.03,0.5,0.36),paint("0f0f10",0.6),"Grate")
	picture(Vector3(-2.05,U+1.6,2.6),true,1.0,0.6,0.75,"f3efe6","eadfcd","b5442f")
	for index in range(5):
		ball(Vector3(-2.12,U+1.03,2.3+index*0.15),Vector3(0.04,0.05,0.04),paint(["e9d3b0","d26d5b","8fb3c9"][index%3]))
	solid(Vector3(-2.4,U,3.2),Vector3(0.4,0.95,0.78),rustic,"ChestOfDrawers")
	solid(Vector3(1.86,U,2.9),Vector3(0.54,1.9,1.0),rustic,"Wardrobe")
	deco(Vector3(1.85,U+0.05,3.4),Vector3(0.01,1.8,0.01),paint("5a432b"),"WardrobeGap")
	deco(Vector3(1.91,U+1.9,3.0),Vector3(0.45,0.25,0.5),paint("6d6f73",0.6),"StorageBox")
	solid(Vector3(2.0,U,1.9),Vector3(0.4,0.8,0.8),rustic,"DrawerUnit")
	for y in [0.2,0.45,0.68]:
		deco(Vector3(1.99,U+y,1.94),Vector3(0.01,0.02,0.72),paint("5a432b"),"DrawerLine")
	deco(Vector3(1.0,U,3.94),Vector3(0.46,1.4,0.03),paint("1b1b1d",0.4),"MirrorFrame")
	deco(Vector3(1.03,U+0.03,3.931),Vector3(0.4,1.34,0.004),paint("cfd8dc",0.05),"Mirror")
	ball(Vector3(1.23,U+1.4,3.955),Vector3(0.23,0.2,0.015),paint("1b1b1d",0.4))
	ball(Vector3(1.23,U+1.4,3.931),Vector3(0.2,0.17,0.006),paint("cfd8dc",0.05))
	deco(Vector3(-0.65,U+1.25,3.91),Vector3(1.5,0.85,0.02),paint("2e3337",0.9),"Blind")
	door_leaf(Vector3(0.97,U,1.27),PI,0.6)
	ceiling_light(Vector3(0.0,U+CEILING,2.6),0.2)

func bathroom() -> void:
	var green := HouseTextures.tiles("2f6b4f","cfd8d2",64,32,0.6,true,0.15,0.06)
	var black := paint("1d1e20",0.35)
	var chrome := paint("c9cdd0",0.2)
	# Walk-in shower: green metro tiles, glass screen, rain head and a niche of bottles.
	solid(Vector3(1.3,U,-4.74),Vector3(1.04,0.06,0.84),paint("f4f4f2",0.3),"ShowerTray")
	deco(Vector3(2.33,U,-4.74),Vector3(0.01,2.1,0.86),green,"ShowerTiles")
	deco(Vector3(1.3,U,-4.75),Vector3(1.04,2.1,0.01),green,"ShowerTiles")
	solid(Vector3(1.3,U,-3.91),Vector3(0.55,2.0,0.02),glass("d5e8e6",0.25),"ShowerScreen")
	bar(Vector3(1.85,U+2.0,-3.9),Vector3(1.85,U+2.0,-4.74),0.012,chrome)
	bar(Vector3(2.32,U+2.05,-4.3),Vector3(2.1,U+2.05,-4.3),0.012,chrome)
	post(Vector3(2.1,U+2.02,-4.3),0.11,0.02,chrome)
	deco(Vector3(2.3,U+1.1,-4.6),Vector3(0.03,0.25,0.5),paint("d9e2dd",0.3),"Niche")
	for index in range(5):
		post(Vector3(2.29,U+1.18,-4.53+index*0.09),0.022,0.14,paint(["e9e5da","d55d4b","7fb169"][index%3],0.4))
	# Toilet, black vanity with vessel basin and mirror, towel rail, shelves and laundry basket.
	solid(Vector3(-0.34,U,-3.0),Vector3(0.2,0.8,0.42),paint("f7f7f5",0.2),"Cistern")
	solid(Vector3(-0.14,U,-2.98),Vector3(0.42,0.4,0.38),paint("f7f7f5",0.2),"Toilet")
	ball(Vector3(0.07,U+0.42,-2.79),Vector3(0.21,0.03,0.18),paint("f7f7f5",0.2))
	solid(Vector3(-0.25,U,-4.74),Vector3(0.85,0.82,0.46),black,"Vanity")
	deco(Vector3(-0.27,U+0.82,-4.76),Vector3(0.9,0.04,0.5),paint("f6f6f4",0.3),"VanityTop")
	post(Vector3(0.17,U+0.93,-4.5),0.19,0.14,black)
	bar(Vector3(0.17,U+0.86,-4.72),Vector3(0.17,U+1.12,-4.72),0.014,black)
	deco(Vector3(-0.08,U+1.2,-4.735),Vector3(0.5,0.7,0.02),paint("dfe4e6",0.3),"MirrorFrame")
	deco(Vector3(-0.05,U+1.23,-4.712),Vector3(0.44,0.64,0.004),paint("c3cdd2",0.05),"Mirror")
	deco(Vector3(-0.25,U+0.86,-4.7),Vector3(0.14,0.12,0.1),paint("d4b48c",0.8),"SoapBox")
	for z in [-2.1,-2.08]:
		for x in [1.82,2.28]:
			bar(Vector3(x,U+0.3,z),Vector3(x,U+1.4,z),0.012,paint("6e7175",0.3))
	for index in range(7):
		bar(Vector3(1.82,U+0.35+index*0.16,-2.09),Vector3(2.28,U+0.35+index*0.16,-2.09),0.008,paint("6e7175",0.3))
	deco(Vector3(1.88,U+0.8,-2.16),Vector3(0.34,0.55,0.05),paint("6c6467",0.95),"Towel")
	for y in [1.15,1.5,1.85]:
		solid(Vector3(0.35,U+y,-2.3),Vector3(0.55,0.03,0.24),paint("b9925d"),"BathShelf")
		deco(Vector3(0.4,U+y+0.03,-2.26),Vector3(0.4,0.12,0.18),paint(["e8e2d6","4d4f55","b8b1a6"][int(y*2)%3],0.95),"FoldedTowels")
	solid(Vector3(0.4,U,-2.42),Vector3(0.4,0.6,0.36),paint("5f6062",0.9),"LaundryBasket")
	door_leaf(Vector3(1.02,U,-2.07),PI/2,0.6)
	ceiling_light(Vector3(0.9,U+CEILING,-3.4),0.1)

func outdoors() -> void:
	var brick := HouseTextures.tiles("9c4a37","cfc6b8",48,20,1.6,true,0.95,0.08)
	deco(Vector3(-30,-0.21,-30),Vector3(60,0.04,60),paint("8e8a82"),"Ground")
	deco(Vector3(-30,-0.19,7.0),Vector3(60,0.02,6.0),paint("3f4144",0.9),"Road")
	deco(Vector3(-30,-0.19,13.0),Vector3(60,0.04,1.8),paint("a19c92"),"Pavement")
	deco(Vector3(-25,-0.2,15.0),Vector3(50,7.5,6.0),brick,"HousesOpposite")
	deco(Vector3(-25,7.3,15.0),Vector3(50,0.6,6.0),paint("4a4d52"),"RoofsOpposite")
	for index in range(14):
		var x := -22.0+index*3.4
		for y in [1.0,4.2]:
			deco(Vector3(x,y,14.94),Vector3(1.3,1.5,0.08),paint("f4f4f2",0.4),"WindowOpposite")
			deco(Vector3(x+0.08,y+0.08,14.92),Vector3(1.14,1.34,0.04),paint("3b4650",0.2))
	deco(Vector3(-4.5,0,8.0),Vector3(4.2,0.75,1.8),paint("e9eaec",0.3),"Car")
	deco(Vector3(-3.6,0.75,8.1),Vector3(2.3,0.55,1.6),paint("41505b",0.2))
	deco(Vector3(3.0,0,10.6),Vector3(4.0,0.75,1.8),paint("a6352f",0.3),"Car")
	deco(Vector3(3.8,0.75,10.7),Vector3(2.2,0.55,1.6),paint("41505b",0.2))
	# Neighbours either side, the gardens and houses behind, and the kitchen's flat roof.
	deco(Vector3(-12,0,-5.6),Vector3(9.55,STOREY*2,9.6),brick,"NeighbourLeft")
	deco(Vector3(2.45,0,-5.6),Vector3(9.55,STOREY*2,9.6),brick,"NeighbourRight")
	deco(Vector3(-0.45,CEILING+0.06,-5.65),Vector3(2.9,0.1,0.86),paint("3b3d40",0.9),"FlatRoof")
	deco(Vector3(-30,-0.18,-20),Vector3(60,0.03,14.3),paint("7d9466",1.0),"Gardens")
	deco(Vector3(-25,0,-28),Vector3(50,7.5,6.0),brick,"HousesBehind")
	for index in range(14):
		deco(Vector3(-22.0+index*3.4,4.2,-22.04),Vector3(1.2,1.4,0.08),paint("f4f4f2",0.4),"WindowBehind")
	for index in range(8):
		ball(Vector3(-10.0+index*2.8,1.2,-12.0),Vector3(1.2,1.4,1.2),paint("6c8a57",1.0))
	# Bistro table and chairs in the yard.
	post(Vector3(-1.4,0.72,-3.8),0.3,0.03,paint("4a4d50",0.4))
	bar(Vector3(-1.4,0,-3.8),Vector3(-1.4,0.72,-3.8),0.03,paint("4a4d50",0.4))
	for z in [-4.35,-3.25]:
		deco(Vector3(-1.62,0.42,z-0.2),Vector3(0.44,0.04,0.4),paint("4a4d50",0.4),"BistroChair")
		deco(Vector3(-1.62,0.42,z+(0.18 if z>-3.8 else -0.22)),Vector3(0.44,0.45,0.04),paint("4a4d50",0.4))
	for x in [-2.2,-0.65]:
		post(Vector3(x,0.18,-5.35),0.16,0.36,paint("b47e60"))
		ball(Vector3(x,0.5,-5.35),Vector3(0.22,0.25,0.22),paint("6f8f58",1.0))

func lighting() -> void:
	var atmosphere := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("c8d6df")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("f1ece4")
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	atmosphere.environment = environment
	add_child(atmosphere)
	var sun := DirectionalLight3D.new()
	sun.name = "Daylight"
	sun.rotation_degrees = Vector3(-52,28,0)
	sun.light_color = Color("fff0d8")
	sun.light_energy = 0.55
	add_child(sun)
	var tones := {"Living room":"ffd9b0","Bedroom":"ffd9b0","Kitchen":"f4f1ea","Bathroom":"eef3f5"}
	for entry in rooms:
		if entry.get("outdoor",false):
			continue
		var rect: Rect2 = entry.rect
		var lamp := OmniLight3D.new()
		lamp.name = String(entry.name).replace(" ","")+"Light"
		lamp.position = Vector3(rect.get_center().x,entry.level*STOREY+CEILING-0.45,rect.get_center().y)*S
		lamp.light_color = Color(tones.get(entry.name,"fbefe0"))
		lamp.light_energy = 0.75
		lamp.omni_range = maxf(rect.size.x,rect.size.y)*S*0.95+1.5
		lamp.omni_attenuation = 0.8
		add_child(lamp)

## The room a game-space point is in, for the HUD.
func room_at(point: Vector3) -> String:
	var spot := Vector2(point.x,point.z)/S
	if Rect2(STAIR_X.x,STAIR_HOLE.position.y,STAIR_X.y-STAIR_X.x,STAIR_FRONT+0.13-STAIR_HOLE.position.y).has_point(spot) and point.y>0.25*S and point.y<(STOREY-0.1)*S:
		return "Stairs"
	var level := 1 if point.y>(STOREY-0.3)*S else 0
	for entry in rooms:
		if not entry.get("outdoor",false) and entry.level==level and Rect2(entry.rect).has_point(spot):
			return entry.name
	return "Landing" if level==1 else "Hallway"
