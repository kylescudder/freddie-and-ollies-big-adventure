extends Node2D
## Isometric artwork rendered by Godot's CanvasItem API, driven by native physics.
var world: AdventureWorld
var font: Font = ThemeDB.fallback_font
var reduced_motion: bool = false

func _ready() -> void:
	world = get_node("../World")
	position = Vector2(220, 250)
	scale = Vector2.ONE * 0.8

func _process(_delta: float) -> void:
	queue_redraw()

func p(x: float, y: float, z: float = 0) -> Vector2:
	return Vector2(500 + (x - y) * 0.64, 183 + (x + y) * 0.32 - z)

func polygon(points: Array, color: String) -> void:
	draw_colored_polygon(PackedVector2Array(points), Color(color))

func plane(x: float, y: float, w: float, h: float, z: float, color: String) -> void:
	polygon([p(x,y,z),p(x+w,y,z),p(x+w,y+h,z),p(x,y+h,z)],color)

func box(x: float, y: float, w: float, h: float, z: float, top: String, side: String) -> void:
	polygon([p(x,y+h),p(x+w,y+h),p(x+w,y+h,z),p(x,y+h,z)],side)
	polygon([p(x+w,y),p(x+w,y+h),p(x+w,y+h,z),p(x+w,y,z)],Color(side).darkened(.06).to_html())
	plane(x,y,w,h,z,top)

func ellipse(center: Vector2, radius: Vector2, color: Color, angle: float = 0) -> void:
	# Use full-size geometry: scaling a unit antialiased circle also scales its feather.
	var points := PackedVector2Array()
	for index in range(48):
		var t := index * TAU / 48.0
		points.append(center + (Vector2(cos(t),sin(t))*radius).rotated(angle))
	draw_colored_polygon(points,color)
	points.append(points[0])
	draw_polyline(points,color,.6,true)

func stroke(points: Array, color: String, width: float = 2) -> void:
	draw_polyline(PackedVector2Array(points),Color(color),width,true)

func text_at(at: Vector2, text: String, size: int, color: String) -> void:
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,at-Vector2(width*.5,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color))

func _draw() -> void:
	if not is_instance_valid(world):
		return
	for index in range(12,0,-1):
		ellipse(Vector2(530,578),Vector2(315+index*4,31+index*3),Color(0.35,0.42,0.29,.008))
	plane(0,0,700,600,0,"ddc29e")
	for index in range(21):
		stroke([p(index*35,0),p(index*35,600)],"c5a681",1)
		for joint in range(5):
			var y := joint * 140 + (index%2)*60
			if y < 600:
				stroke([p(index*35,y),p(mini((index+1)*35,700),y)],"c5a681",.7)
	polygon([p(0,0,160),p(700,0,160),p(700,0),p(0,0)],"e9e1d0")
	polygon([p(0,0,160),p(0,600,160),p(0,600),p(0,0)],"d2dac8")
	stroke([p(0,600,7),p(0,0,7),p(700,0,7)],"f7efdc",8)
	stroke([p(0,600,160),p(0,0,160),p(700,0,160)],"fbf4e5",8)
	polygon([p(0,255,132),p(0,435,132),p(0,435,41),p(0,255,41)],"e9f0d9")
	stroke([p(0,255,132),p(0,435,132),p(0,435,41),p(0,255,41),p(0,255,132)],"faf5e8",7)
	stroke([p(0,345,132),p(0,345,41)],"faf5e8",5)
	stroke([p(0,255,85),p(0,435,85)],"faf5e8",5)
	polygon([p(10,265),p(10,420),p(260,540),p(260,385)],"fff0c23d")
	polygon([p(575,0,120),p(680,0,120),p(680,0),p(575,0)],"809879" if world.stage>=2 else "657d66")
	stroke([p(575,0,120),p(680,0,120),p(680,0),p(575,0)],"b8bfa3",6)
	stroke([p(590,0,102),p(663,0,102),p(663,0,20),p(590,0,20),p(590,0,102)],"9eae91",2)
	draw_circle(p(659,0,51),4,Color("e7c77d"),true,-1,true)
	var art := p(335,0,100)
	draw_rect(Rect2(art-Vector2(31,34),Vector2(62,58)),Color("ae896a"))
	draw_rect(Rect2(art-Vector2(26,29),Vector2(52,48)),Color("f4efde"))
	polygon([art+Vector2(-21,12),art+Vector2(-7,-12),art+Vector2(1,0),art+Vector2(15,-19),art+Vector2(23,12)],"a1ad90")
	draw_circle(art+Vector2(-14,-18),5,Color("d7bb7b"),true,-1,true)
	plane(210,200,340,240,0,"b7bba1")
	stroke([p(222,212),p(538,212),p(538,428),p(222,428),p(222,212)],"dedcc2",2)
	for index in range(25):
		var x := 220 + index*13
		stroke([p(x,214),p(x,426)],"c6c8b1",.6)
	for index in range(18):
		stroke([p(224,214+index*12),p(536,214+index*12)],"c6c8b1",.6)
	for index in range(world.room.switches.size()):
		var at := p(world.room.switches[index].x,world.room.switches[index].y)
		var active := world.switch_active(index) or world.stage>0
		ellipse(at,Vector2(31,17),Color("91aa7c" if active else "c6b789"))
		ellipse(at,Vector2(24,12),Color("a9be91" if active else "e2cf9f"))
		text_at(at+Vector2(0,6),"✦",22,"fff6dc")
		if world.switch_active(index):
			text_at(at-Vector2(0,23),"click!",12,"5c754e")
	# Sort all free-standing objects with the cats, so furniture occludes correctly.
	var objects: Array = [
		{"kind":"plant","at":Vector2(38,44),"depth":82.0},
		{"kind":"sofa","depth":415.0},
		{"kind":"cabinet","depth":510.0},
		{"kind":"table","depth":755.0},
		{"kind":"bed","depth":725.0},
		{"kind":"bench","depth":1155.0},
		{"kind":"plant","at":Vector2(676,230),"depth":906.0}]
	for cat in world.cats:
		objects.append({"kind":"cat","cat":cat,"depth":cat.position.x+cat.position.y})
	objects.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.depth<b.depth)
	for object in objects:
		match object.kind:
			"plant": plant(object.at)
			"sofa": sofa()
			"cabinet": cabinet()
			"table": coffee_table()
			"bed": cat_bed()
			"bench": box(480,470,140,65,43,"bd9874","a58262");plane(492,480,116,45,44,"dfcfad")
			"cat": cat_sprite(object.cat)
	if world.stage>=2 and world.stage<3:
		text_at(p(625,70,42),"both cats this way",14,"466346")
	stroke([p(0,600),p(700,600),p(700,0)],"b99571",8)

func sofa() -> void:
	box(62,70,162,119,24,"8d9c81","71836c")
	box(62,70,162,27,79,"acb79a","8e9f82")
	box(62,72,22,117,49,"9eae90","809275")
	box(202,72,22,117,49,"a1af91","809275")
	box(89,105,52,71,35,"b0bb9f","91a184")
	box(146,105,51,71,35,"b4bea3","91a184")
	box(98,104,34,25,55,"e5d5ad","c9bc99")

func cabinet() -> void:
	box(300,30,120,60,39,"c5a27a","ad895f")
	for x in [320,380]:
		stroke([p(x,91,33),p(x,91,10)],"96744f",1)
		draw_circle(p(x+15,91,23),2,Color("d8bf82"),true,-1,true)
	if world.stage<2:
		var at := p(355,115,25)
		if world.stage==1 and not reduced_motion:
			at.y += sin(world.elapsed*3)*3
		var color := Color("dab055" if world.stage==1 else "bba777")
		draw_arc(at-Vector2(6,8),6,0,TAU,24,color,4,true)
		stroke([at+Vector2(0,-8),at+Vector2(19,-8),at+Vector2(19,-2)],color.to_html(),4)
		stroke([at+Vector2(12,-8),at+Vector2(12,-2)],color.to_html(),3)
		text_at(at+Vector2(4,-26),"key" if world.stage==1 else "locked",12,"79694b")

func coffee_table() -> void:
	box(307,240,9,80,30,"917250","917250")
	box(408,240,9,80,30,"917250","917250")
	box(295,230,125,100,42,"d4ad7e","b48e60")
	plane(316,248,49,39,43,"e4dfc9")
	plane(322,251,36,31,44,"a1ab90")
	var cup := p(386,279,44)
	ellipse(cup,Vector2(11,5),Color("eee7d6"))
	draw_rect(Rect2(cup-Vector2(8,14),Vector2(16,13)),Color("f6f0e4"))
	ellipse(cup-Vector2(0,14),Vector2(8,3),Color("a27e59"))
	draw_arc(cup+Vector2(8,-7),5,-PI*.6,PI*.6,16,Color("f6f0e4"),3,true)

func cat_bed() -> void:
	box(70,470,115,65,27,"b69a7b","a48665")
	plane(78,478,99,49,28,"ddccb1")
	ellipse(p(125,502,29),Vector2(25,12),Color("c5ae8d"))
	ellipse(p(125,502,30),Vector2(18,8),Color("a59072"))

func plant(at: Vector2) -> void:
	var origin := p(at.x,at.y)
	ellipse(origin+Vector2(0,4),Vector2(24,9),Color("313f2d22"))
	polygon([origin+Vector2(-17,-29),origin+Vector2(-12,0),origin+Vector2(0,5),origin+Vector2(12,0),origin+Vector2(17,-29)],"bc8060")
	ellipse(origin-Vector2(0,29),Vector2(17,6),Color("d39974"))
	stroke([origin-Vector2(0,28),origin+Vector2(-2,-65),origin+Vector2(4,-101)],"5b7050",3)
	for leaf in [Vector3(-14,-69,-.5),Vector3(14,-83,.5),Vector3(-9,-91,-.4),Vector3(25,-65,.7),Vector3(-21,-51,-.7),Vector3(7,-107,.1)]:
		ellipse(origin+Vector2(leaf.x,leaf.y),Vector2(10,22),Color("7d9066"),leaf.z)

func cat_sprite(cat: AdventureCat) -> void:
	var at := p(cat.position.x,cat.position.y)
	var white := cat.player_index==0
	var fur := Color("fffaf0" if white else "303837")
	var shade := Color("dfded4" if white else "202926")
	var eye := Color("78b7e8" if white else "9fce7d")
	var gait := sin(cat.gait_time*20)*2 if cat.moving and not reduced_motion else 0.0
	ellipse(at+Vector2(0,3),Vector2(23,9),Color("373f352b"))
	var tail := PackedVector2Array()
	for step in range(21):
		var t := step/20.0
		tail.append(at+Vector2(cat.facing*(14+24*sin(t*PI*.8)), -5-38*t+sin(world.elapsed*3+t*4)*2))
	draw_polyline(tail,shade,8,true)
	ellipse(at+Vector2(0,-12),Vector2(19,23),shade)
	ellipse(at+Vector2(0,-15),Vector2(17,21),fur)
	ellipse(at+Vector2(-11,gait),Vector2(7,5),fur)
	ellipse(at+Vector2(11,-gait),Vector2(7,5),fur)
	var head := at+Vector2(0,-35+gait)
	var cuddle := world.interaction!=""
	var nuzzle := 0.0
	if cuddle:
		var other := world.cats[1-cat.player_index]
		var toward := (p(other.position.x,other.position.y)-at).normalized()
		nuzzle = (sin(world.idle_seconds*3)+1)*.5 if not reduced_motion else .5
		head += toward*nuzzle*10
	polygon([head+Vector2(-19,0),head+Vector2(-21,-25),head+Vector2(-5,-15),head+Vector2(6,-15),head+Vector2(22,-25),head+Vector2(19,0)],fur.to_html())
	polygon([head+Vector2(-17,-20),head+Vector2(-16,-11),head+Vector2(-9,-15)],"dba8a0")
	polygon([head+Vector2(18,-20),head+Vector2(17,-11),head+Vector2(11,-15)],"dba8a0")
	ellipse(head,Vector2(23,19),fur)
	for side in [-1,1]:
		var eye_at := head+Vector2(side*9,-2)
		ellipse(eye_at,Vector2(5.2,6),eye)
		stroke([eye_at-Vector2(0,3),eye_at+Vector2(0,2)],"273635",2.8)
		draw_circle(eye_at-Vector2(1,3),1.5,Color.WHITE,true,-1,true)
		stroke([head+Vector2(side*14,7),head+Vector2(side*29,4)],"95998b" if white else "9ca89c",1)
		stroke([head+Vector2(side*15,11),head+Vector2(side*30,11)],"95998b" if white else "9ca89c",1)
	polygon([head+Vector2(-3,6),head+Vector2(3,6),head+Vector2(0,9)],"d99d9d")
	stroke([head+Vector2(-5,11),head+Vector2(-3,13),head+Vector2(0,9),head+Vector2(3,13),head+Vector2(5,11)],"8e9284" if white else "b0b7a3",1)
	if world.interaction=="grooming" and world.groomer==cat.player_index:
		ellipse(head+Vector2(0,15+nuzzle*3),Vector2(3,5),Color("e4a0a4"))
	if cuddle:
		text_at(at-Vector2(0,75+nuzzle*3),"♥",23,"c68188")
	ellipse(at+Vector2(0,19),Vector2(10,8),Color("e1edf3" if white else "e1e9d7"))
	text_at(at+Vector2(0,23),str(cat.player_index+1),10,"4d6154")
