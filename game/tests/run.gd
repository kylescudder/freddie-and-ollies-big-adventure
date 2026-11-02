extends SceneTree
## Native 3D acceptance tests: actual input, physics, shared world and rendered cameras.
var app: Node
var world: AdventureWorld3D
var passed: int = 0
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for index in range(count):
		await physics_frame
	await process_frame

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("PASS: ",message)
	else:
		failures.append(message)
		printerr("FAIL: ",message)

func press(action: String, count: int) -> void:
	Input.action_press(action)
	await frames(count)
	Input.action_release(action)
	await frames(2)

func reset() -> void:
	app.restart()
	await frames(20)

func key_event(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func move_to(index: int, target: Vector2) -> void:
	var cat := world.cats[index]
	for axis in range(2):
		var ticks := 0
		var component := 0 if axis==0 else 2
		while absf(cat.position[component]-target[axis])>0.07 and ticks<260:
			var positive := cat.position[component]<target[axis]
			var action := "cat%d_%s" % [index,("right" if positive else "left") if axis==0 else ("down" if positive else "up")]
			Input.action_press(action)
			await frames(1)
			Input.action_release(action)
			ticks += 1
		check(ticks<260,"Cat %d reaches %s axis %d through 3D movement" % [index,str(target),axis])
	await frames(4)

## Walks a route of floor waypoints, one axis at a time, like a player steering.
func walk(index: int, route: Array[Vector2]) -> void:
	for point in route:
		await move_to(index,point)

func place(index: int, at: Vector3) -> void:
	world.cats[index].position = at
	world.cats[index].velocity = Vector3.ZERO
	await frames(6)

func hop(index: int, direction: String, count: int) -> void:
	Input.action_press("cat%d_jump" % index)
	Input.action_press("cat%d_%s" % [index,direction])
	await frames(count)
	Input.action_release("cat%d_jump" % index)
	Input.action_release("cat%d_%s" % [index,direction])
	await frames(40)

func capture(file_name: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"):
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(ProjectSettings.globalize_path("res://.artifacts/third-person/"+file_name+".png"))
	check(result==OK,"Save real 3D game viewport: "+file_name)

func house_room(index: int) -> String:
	return world.house.room_at(world.cats[index].global_position)

func focused_button_is_readable(control: Button) -> bool:
	var fg := control.get_theme_color("font_focus_color").srgb_to_linear().get_luminance()
	var bg: Color = control.get_theme_stylebox("focus").get("bg_color")
	var luminance := bg.srgb_to_linear().get_luminance()
	return (maxf(fg,luminance)+0.05)/(minf(fg,luminance)+0.05)>=4.5

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.artifacts/third-person"))
	app = load("res://game/scenes/main.tscn").instantiate()
	root.add_child(app)
	world = app.get_node("World")
	await frames(20)
	check(world is Node3D and world.cats.size()==2,"The playable world is native 3D with two cats")
	check(world.cats[0] is CharacterBody3D,"Cat motion uses native 3D bodies")
	check(world.switches[0] is Area3D,"Paw switches detect cats in 3D")
	check(world.cats.all(func(cat: AdventureCat3D) -> bool: return cat.is_on_floor() and absf(cat.position.y)<0.05),"Both cats settle onto a physical floor under gravity")
	check(app.views.size()==2 and app.views[0].world_3d==app.views[1].world_3d,"Independent split-screen viewports share one 3D world")
	check(app.rigs[0].camera.projection==Camera3D.PROJECTION_PERSPECTIVE,"Third-person cameras use perspective, not isometric projection")
	check(app.rigs[0].camera.global_position.z>world.cats[0].global_position.z+1.0,"Freddie's camera sits behind and follows the cat")
	await capture("01-third-person-start")
	check(house_room(0)=="Hallway" and house_room(1)=="Hallway","Both cats start in the front hallway")
	var starts := [world.cats[0].position,world.cats[1].position]
	key_event(KEY_D,true)
	key_event(KEY_RIGHT,true)
	await frames(12)
	key_event(KEY_D,false)
	key_event(KEY_RIGHT,false)
	check(world.cats[0].position.x>starts[0].x+0.2 and world.cats[1].position.x>starts[1].x+0.2,"Both cats move simultaneously using shared-keyboard mappings")
	await reset()
	Input.action_press("cat0_look_right")
	Input.action_press("cat1_look_left")
	await frames(85)
	Input.action_release("cat0_look_right")
	Input.action_release("cat1_look_left")
	check(app.rigs[0].yaw< -2 and app.rigs[1].yaw>2,"Each player independently orbits their own camera")
	await capture("02-orbit-and-eye-colours")
	await reset()
	await press("cat0_look_right",30)
	var before := world.cats[0].position
	await press("cat0_up",12)
	check(world.cats[0].position.x>before.x+0.2 and world.cats[0].position.z<before.z,"Movement is relative to the player's camera orientation")
	check(is_zero_approx(app.rigs[1].yaw),"Freddie's camera input leaves Ollie's camera alone")
	await reset()
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(90,-20)
	motion.button_mask = MOUSE_BUTTON_MASK_RIGHT
	Input.parse_input_event(motion)
	await frames(3)
	check(absf(app.rigs[0].yaw)>0.3 and is_zero_approx(app.rigs[1].yaw),"Right-drag mouse look controls Freddie's camera only")
	await reset()
	await press("cat0_jump",5)
	check(world.cats[0].position.y>0.15,"Freddie can jump in 3D")
	await frames(65)
	check(world.cats[0].is_on_floor() and absf(world.cats[0].position.y)<0.05,"Freddie lands on the floor after jumping")
	await press("cat1_jump",5)
	check(world.cats[1].position.y>0.15,"Ollie has independent jump controls")
	await frames(65)
	await reset()
	await place(0,Vector3(-1.5,0.05,2.4))
	await press("cat0_down",60)
	check(world.cats[0].position.z>2.9 and world.cats[0].position.z<3.1,"Solid 3D coffee table blocks walking through it")
	await hop(0,"down",30)
	check(world.cats[0].position.y>0.85 and world.cats[0].is_on_floor(),"The cat can jump onto the living room coffee table")
	await capture("03-jumping-on-furniture")
	await place(1,Vector3(-1.5,0.05,2.6))
	await frames(310)
	check(world.interaction=="","Cats on different furniture heights cannot groom through the tabletop")
	await reset()
	await place(0,Vector3(1.2,0.05,0.0))
	await place(1,Vector3(2.4,0.05,0.0))
	await frames(310)
	check(house_room(0)=="Living room" and house_room(1)=="Hallway" and world.interaction=="","Nearby cats separated by a solid wall do not boop through it")
	await reset()
	await press("cat0_left",200)
	check(world.cats[0].position.x>=2.05 and world.cats[0].position.x<2.2,"3D walls keep cats inside the hallway")
	app.rigs[0].yaw = -PI/2
	await frames(10)
	check(app.rigs[0].arm.get_hit_length()<0.5,"Spring-arm collision retracts the camera in front of a wall")
	await capture("09-camera-wall-clearance")
	await reset()
	await press("cat0_right",60)
	check(world.hitbox_push().length()<0.01 and world.cats[0].position.x<world.cats[1].position.x-0.3,"Walking sideways into the other cat is blocked by its body")
	check(Vector2(world.cats[1].position.x-world.room.cat_starts[1].x,world.cats[1].position.z-world.room.cat_starts[1].z).length()<0.01,"An idle cat is not shoved by its partner")
	await reset()
	Input.action_press("cat0_right")
	Input.action_press("cat1_left")
	await frames(50)
	Input.action_release("cat0_right")
	Input.action_release("cat1_left")
	await frames(2)
	check(world.hitbox_push().length()<0.01 and world.cats[0].position.x<world.cats[1].position.x,"Cats walking into each other meet and stop instead of passing through")
	check(world.cats[0].global_position.distance_to(world.cats[1].global_position)>0.75,"Head-on cats stop about nose to nose")
	await frames(310)
	check(world.interaction=="booping" and world.hitbox_push().length()<0.01,"Cats touching nose to nose can still boop without overlapping")
	await capture("11-nose-to-nose-hitboxes")
	await reset()
	world.cats[1].position = Vector3(world.cats[0].position.x,0,0.6)
	await frames(4)
	await press("cat0_up",120)
	check(world.hitbox_push().length()<0.01 and world.cats[0].position.z>world.cats[1].position.z+0.8 and world.cats[0].position.z<world.cats[1].position.z+1.2 and absf(world.cats[1].position.z-0.6)<0.01,"A cat walking up behind its partner stops at its tail")
	await frames(310)
	check(world.interaction!="" and world.hitbox_push().length()<0.01,"Turning to face each other for affection never overlaps the bodies")
	Input.action_press("cat0_jump")
	Input.action_press("cat0_up")
	await frames(30)
	Input.action_release("cat0_jump")
	Input.action_release("cat0_up")
	await frames(60)
	check(world.cats[0].is_on_floor() and absf(world.cats[0].position.y)<0.05 and world.hitbox_push().length()<0.01,"A cat jumping at its partner lands clear instead of inside it")
	await reset()
	await press("cat0_interact",3)
	check(world.stage==0,"Interaction cannot skip the cooperative switch puzzle")
	await walk(0,[Vector2(2.5,5.2),Vector2(2.5,-1.0),Vector2(2.5,-7.6),Vector2(2.0,-7.6)])
	check(house_room(0)=="Kitchen" and world.switch_active(0) and world.stage==0,"One cat on the kitchen switch cannot release the treats")
	await walk(1,[Vector2(4.0,5.2),Vector2(4.0,1.0),Vector2(4.0,-3.3)])
	check(world.cats[1].position.y>5.3 and house_room(1)=="Landing","Ollie climbs the stairs to the landing")
	await walk(1,[Vector2(2.5,-3.3),Vector2(2.5,0.75),Vector2(-0.4,0.75),Vector2(-0.4,-1.2)])
	check(house_room(1)=="Office","Ollie walks through the doorway into the office")
	check(world.stage==1,"Two cats on switches on different floors release the treats")
	await capture("04-cooperative-switches")
	await press("cat0_interact",3)
	check(world.stage==1,"Distant interaction cannot pick up the treats")
	await walk(1,[Vector2(-0.4,0.75),Vector2(2.5,0.75),Vector2(2.5,4.4),Vector2(0.2,4.4)])
	check(house_room(1)=="Bedroom","Ollie crosses the landing into the bedroom")
	await hop(1,"left",20)
	await walk(1,[Vector2(-1.8,4.4),Vector2(-1.8,4.8)])
	check(world.cats[1].position.y>6.4,"Ollie jumps up onto the bed")
	await press("cat1_interact",3)
	check(world.stage==2,"A cat beside the treats on the bed grabs them through interact")
	await walk(1,[Vector2(-1.8,4.4),Vector2(2.5,4.4),Vector2(2.5,-3.3),Vector2(4.0,-3.3),Vector2(4.0,1.0),Vector2(4.0,5.0)])
	check(world.cats[1].position.y<0.1 and house_room(1)=="Hallway","Ollie walks back down the stairs")
	await walk(1,[Vector2(2.5,5.0),Vector2(2.5,2.0),Vector2(-2.8,2.0),Vector2(-2.8,6.6),Vector2(-3.7,6.6)])
	check(house_room(1)=="Living room","Ollie reaches the feeder in the living room")
	await press("cat1_interact",3)
	check(world.stage==2,"One cat alone cannot start breakfast")
	await walk(0,[Vector2(2.5,-7.6),Vector2(2.5,2.0),Vector2(-2.8,2.0),Vector2(-2.8,4.8),Vector2(-3.2,4.8)])
	await press("cat0_interact",3)
	check(world.stage==3 and app.overlay_kind=="win","Both cats at the feeder complete the house puzzle")
	check(focused_button_is_readable(app.overlay_primary),"Focused completion button retains readable text")
	await capture("05-room-complete")
	app.overlay_primary.pressed.emit()
	await frames(20)
	check(world.stage==0 and not app.overlay.visible,"Play again resets puzzle, cameras and 3D cat positions")
	await frames(310)
	check(world.interaction=="booping","Nearby idle cats automatically boop after five seconds")
	await capture("06-idle-boop")
	await frames(230)
	check(world.interaction=="grooming" and world.groomer==0,"Freddie takes the first grooming turn")
	await capture("07-idle-groom")
	await frames(480)
	check(world.interaction=="grooming" and world.groomer==1,"Ollie takes the next grooming turn")
	await press("cat0_left",35)
	check(world.interaction=="","Movement interrupts the 3D social animation")
	await frames(310)
	check(world.interaction=="","Cats too far apart do not interact while idle")
	await reset()
	app.pause_button.pressed.emit()
	var position_before := world.cats[0].position
	var time_before := world.idle_seconds
	await press("cat0_right",30)
	check(world.cats[0].position==position_before and world.idle_seconds==time_before,"Pause freezes 3D movement and the friendship timer")
	app.overlay_primary.pressed.emit()
	await press("cat0_right",10)
	check(world.cats[0].position.x>position_before.x,"Native resume button restores movement")
	app.show_help()
	check(world.is_paused and app.overlay_text.text.contains("right stick"),"Help pauses the game and describes the third-person controls")
	await capture("08-third-person-help")
	app.close_overlay()
	app.toggle_hint()
	check(not app.hint.text.is_empty(),"Puzzle hint can be opened")
	await reset()
	for device in range(2):
		var stick := InputEventJoypadMotion.new()
		stick.device = device
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = 1
		Input.parse_input_event(stick)
	await frames(12)
	check(world.cats[0].position.x>world.room.cat_starts[0].x+0.2 and world.cats[1].position.x>world.room.cat_starts[1].x+0.2,"Independent controller device mappings move both cats in 3D")
	for device in range(2):
		var stick := InputEventJoypadMotion.new()
		stick.device = device
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = 0
		Input.parse_input_event(stick)
	if OS.get_cmdline_user_args().has("--capture"):
		await reset()
		root.size = Vector2i(800,500)
		await frames(8)
		await capture("10-small-window")
	var result := {"passed":passed,"failed":failures.size(),"failures":failures,"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method()}
	var report := FileAccess.open("res://.artifacts/third-person/results.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(result,"\t"))
	report.close()
	print("3D TEST RESULT: ",passed," passed, ",failures.size()," failed")
	quit(0 if failures.is_empty() else 1)
