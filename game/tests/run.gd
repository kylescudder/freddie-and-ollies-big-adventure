extends "res://game/tests/suite.gd"
## Native 3D acceptance tests: the real main scene, real input events, physics, HUD and rendered cameras.
const MAIN_SCENE := "res://game/scenes/main.tscn"
const KITCHEN_SWITCH := Vector3(2.0,0.05,-7.6)
const OFFICE_SWITCH := Vector3(-0.4,5.45,-1.2)
var app: Node
var world: AdventureWorld3D

func expected_scenarios() -> Array[String]:
	var names: Array[String] = [
		"Start: two cats in one native 3D house",
		"Shared keyboard moves both cats",
		"Each player's input stays with their own cat",
		"Cameras orbit independently and steer movement",
		"Jumping and landing",
		"Furniture blocks and supports cats",
		"Walls block cats and cameras",
		"Cats' bodies never overlap",
		"Paw switches only count when held together",
		"Co-op puzzle through the whole house",
		"Idle cats boop and take turns grooming",
		"HUD buttons pause, help and hint",
		"Hotkeys and controller Start pause, help, hint and restart",
		"Losing window focus pauses play",
		"Controllers move both cats",
	]
	if OS.get_cmdline_user_args().has("--capture"):
		names.append("Small window capture")
	return names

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

## Holds a physical key for a number of physics frames, as a player would.
func hold_key(code: Key, count: int) -> void:
	key_event(code,true)
	await frames(count)
	key_event(code,false)
	await frames(2)

func tap_key(code: Key) -> void:
	await hold_key(code,2)

func joy_button(device: int, button: JoyButton, count: int) -> void:
	for pressed in [true,false]:
		var event := InputEventJoypadButton.new()
		event.device = device
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await frames(count if pressed else 2)

func joy_axis(device: int, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)

func hold_axis(device: int, axis: JoyAxis, value: float, count: int) -> void:
	joy_axis(device,axis,value)
	await frames(count)
	joy_axis(device,axis,0)
	await frames(2)

## Left-clicks the centre of a HUD control through the viewport's GUI input.
func click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = pressed
		Input.parse_input_event(event)
		await frames(2)

func right_drag(relative: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.relative = relative
	motion.button_mask = MOUSE_BUTTON_MASK_RIGHT
	Input.parse_input_event(motion)
	await frames(3)

func hud_button(prefix: String) -> Button:
	for node in app.ui.find_children("*","Button",true,false):
		if (node as Button).text.begins_with(prefix):
			return node
	return null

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

## Horizontal distance a cat has travelled from its start spot.
func moved(index: int) -> float:
	var start: Vector3 = world.room.cat_starts[index]
	var at := world.cats[index].position
	return Vector2(at.x-start.x,at.z-start.z).length()

func grounded(index: int) -> bool:
	return world.cats[index].is_on_floor() and absf(world.cats[index].position.y)<0.05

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
	scenario("Start: two cats in one native 3D house")
	check(ProjectSettings.get_setting("application/run/main_scene")==MAIN_SCENE,"The suite plays the project's configured main scene")
	# Headless windows start at 64×64; use the project's window size so HUD clicks land where players click.
	root.size = Vector2i(ProjectSettings.get_setting("display/window/size/viewport_width"),ProjectSettings.get_setting("display/window/size/viewport_height"))
	app = load(MAIN_SCENE).instantiate()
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
	check(world.stage==0 and app.objective.text==app.GOALS[0] and app.steps.text.ends_with("1 of 3"),"A fresh launch shows the first goal, step 1 of 3")
	check(app.prompts[0].text=="Find a golden paw switch." and app.prompts[1].text=="Find a golden paw switch.","Each player is prompted to find a paw switch")
	await capture("01-third-person-start")
	check(house_room(0)=="Hallway" and house_room(1)=="Hallway","Both cats start in the front hallway")

	scenario("Shared keyboard moves both cats")
	var starts := [world.cats[0].position,world.cats[1].position]
	key_event(KEY_D,true)
	key_event(KEY_RIGHT,true)
	await frames(12)
	key_event(KEY_D,false)
	key_event(KEY_RIGHT,false)
	check(world.cats[0].position.x>starts[0].x+0.2 and world.cats[1].position.x>starts[1].x+0.2,"Both cats move simultaneously using shared-keyboard mappings")

	scenario("Each player's input stays with their own cat")
	await reset()
	await hold_key(KEY_W,12)
	check(moved(0)>0.2 and moved(1)<0.01,"Freddie's W key moves only Freddie")
	await reset()
	await hold_key(KEY_UP,12)
	check(moved(1)>0.2 and moved(0)<0.01,"Ollie's arrow key moves only Ollie")
	await reset()
	await hold_axis(0,JOY_AXIS_LEFT_Y,-1,12)
	check(moved(0)>0.2 and moved(1)<0.01,"Controller 0's stick moves only Freddie")
	await reset()
	await hold_axis(1,JOY_AXIS_LEFT_Y,-1,12)
	check(moved(1)>0.2 and moved(0)<0.01,"Controller 1's stick moves only Ollie")
	await reset()
	await hold_key(KEY_SPACE,5)
	check(world.cats[0].position.y>0.15 and grounded(1),"Space makes only Freddie jump")
	await frames(65)
	await hold_key(KEY_ENTER,5)
	check(world.cats[1].position.y>0.15 and grounded(0),"Enter makes only Ollie jump")
	await frames(65)
	await joy_button(1,JOY_BUTTON_B,5)
	check(world.cats[1].position.y>0.15 and grounded(0),"Controller 1's B button makes only Ollie jump")
	await frames(65)
	await reset()
	await hold_key(KEY_C,30)
	check(app.rigs[0].yaw< -0.3 and is_zero_approx(app.rigs[1].yaw),"Freddie's C key orbits only Freddie's camera")
	await reset()
	await hold_key(KEY_PERIOD,30)
	check(app.rigs[1].yaw< -0.3 and is_zero_approx(app.rigs[0].yaw),"Ollie's period key orbits only Ollie's camera")
	await reset()
	await hold_axis(1,JOY_AXIS_RIGHT_X,1,30)
	check(app.rigs[1].yaw< -0.3 and is_zero_approx(app.rigs[0].yaw),"Controller 1's right stick orbits only Ollie's camera")

	scenario("Cameras orbit independently and steer movement")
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
	await right_drag(Vector2(90,-20))
	check(absf(app.rigs[0].yaw)>0.3 and is_zero_approx(app.rigs[1].yaw),"Right-drag mouse look controls Freddie's camera only")

	scenario("Jumping and landing")
	await reset()
	await press("cat0_jump",5)
	check(world.cats[0].position.y>0.15,"Freddie can jump in 3D")
	await frames(65)
	check(world.cats[0].is_on_floor() and absf(world.cats[0].position.y)<0.05,"Freddie lands on the floor after jumping")
	await press("cat1_jump",5)
	check(world.cats[1].position.y>0.15,"Ollie has independent jump controls")
	await frames(65)

	scenario("Furniture blocks and supports cats")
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

	scenario("Walls block cats and cameras")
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

	scenario("Cats' bodies never overlap")
	await reset()
	await press("cat0_right",60)
	check(world.hitbox_push().length()<0.01 and world.cats[0].position.x<world.cats[1].position.x-0.3,"Walking sideways into the other cat is blocked by its body")
	check(moved(1)<0.01,"An idle cat is not shoved by its partner")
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

	scenario("Paw switches only count when held together")
	await reset()
	await place(0,KITCHEN_SWITCH)
	check(world.switch_active(0) and world.stage==0 and app.prompts[0].text.contains("friend needs the other switch"),"Freddie alone on the kitchen switch is told to wait for a friend")
	await hold_key(KEY_D,20)
	check(not world.switch_active(0),"Freddie steps off the kitchen switch")
	await place(1,OFFICE_SWITCH)
	check(world.switch_active(1) and world.stage==0,"Switches pressed one after the other do not release the treats")
	await place(0,KITCHEN_SWITCH)
	check(world.stage==1 and app.objective.text==app.GOALS[1] and app.steps.text.ends_with("2 of 3"),"Holding both switches together releases the treats and moves the HUD to step 2")
	await hold_key(KEY_D,20)
	await hold_key(KEY_DOWN,20)
	check(not world.switch_active(0) and not world.switch_active(1) and world.stage==1,"Leaving the switches afterwards keeps the treats released")

	scenario("Co-op puzzle through the whole house")
	await reset()
	await hold_key(KEY_E,3)
	check(world.stage==0,"Interaction cannot skip the cooperative switch puzzle")
	await walk(0,[Vector2(2.5,5.2),Vector2(2.5,-1.0),Vector2(2.5,-7.6),Vector2(2.0,-7.6)])
	check(house_room(0)=="Kitchen" and world.switch_active(0) and world.stage==0,"One cat on the kitchen switch cannot release the treats")
	await walk(1,[Vector2(4.0,5.2),Vector2(4.0,1.0),Vector2(4.0,-3.3)])
	check(world.cats[1].position.y>5.3 and house_room(1)=="Landing","Ollie climbs the stairs to the landing")
	await walk(1,[Vector2(2.5,-3.3),Vector2(2.5,0.75),Vector2(-0.4,0.75),Vector2(-0.4,-1.2)])
	check(house_room(1)=="Office","Ollie walks through the doorway into the office")
	check(world.stage==1,"Two cats on switches on different floors release the treats")
	check(app.objective.text==app.GOALS[1] and app.steps.text.ends_with("2 of 3"),"The HUD shows the treats goal, step 2 of 3")
	await capture("04-cooperative-switches")
	await joy_button(0,JOY_BUTTON_A,3)
	check(world.stage==1,"Distant controller interaction cannot pick up the treats")
	await walk(1,[Vector2(-0.4,0.75),Vector2(2.5,0.75),Vector2(2.5,4.4),Vector2(0.2,4.4)])
	check(house_room(1)=="Bedroom","Ollie crosses the landing into the bedroom")
	await hop(1,"left",20)
	await walk(1,[Vector2(-1.8,4.4),Vector2(-1.8,4.8)])
	check(world.cats[1].position.y>6.4,"Ollie jumps up onto the bed")
	check(app.prompts[1].text.contains("Grab the treats"),"Ollie is prompted to grab the treats")
	await hold_key(KEY_SLASH,3)
	check(world.stage==2,"Ollie's / key beside the treats on the bed grabs them")
	check(app.objective.text==app.GOALS[2] and app.steps.text.ends_with("3 of 3"),"The HUD shows the breakfast goal, step 3 of 3")
	await walk(1,[Vector2(-1.8,4.4),Vector2(2.5,4.4),Vector2(2.5,-3.3),Vector2(4.0,-3.3),Vector2(4.0,1.0),Vector2(4.0,5.0)])
	check(world.cats[1].position.y<0.1 and house_room(1)=="Hallway","Ollie walks back down the stairs")
	await walk(1,[Vector2(2.5,5.0),Vector2(2.5,2.0),Vector2(-2.8,2.0),Vector2(-2.8,6.6),Vector2(-3.7,6.6)])
	check(house_room(1)=="Living room","Ollie reaches the feeder in the living room")
	check(app.prompts[1].text.contains("Breakfast time"),"Ollie is prompted that it is breakfast time")
	await joy_button(1,JOY_BUTTON_A,3)
	check(world.stage==2,"One cat alone cannot start breakfast")
	await walk(0,[Vector2(2.5,-7.6),Vector2(2.5,2.0),Vector2(-2.8,2.0),Vector2(-2.8,4.8),Vector2(-3.2,4.8)])
	await hold_key(KEY_E,3)
	check(world.stage==3 and app.overlay_kind=="win","Both cats at the feeder complete the house puzzle")
	check(app.overlay.visible and app.overlay_title.text=="Better together." and app.steps.text.begins_with("Room complete"),"The completion screen and HUD celebrate the finished room")
	check(focused_button_is_readable(app.overlay_primary),"Focused completion button retains readable text")
	await capture("05-room-complete")
	await tap_key(KEY_F1)
	app.get_window().focus_exited.emit()
	await frames(2)
	check(app.overlay_kind=="win" and app.overlay_title.text=="Better together.","Help and focus loss leave the completion screen in place")
	await click(app.overlay_primary)
	await frames(20)
	check(world.stage==0 and not app.overlay.visible and app.objective.text==app.GOALS[0],"Clicking Play again resets the puzzle, HUD and cats")
	check(moved(0)<0.1 and moved(1)<0.1 and is_zero_approx(app.rigs[0].yaw),"Play again returns both cats and cameras to the start")

	scenario("Idle cats boop and take turns grooming")
	await frames(310)
	check(world.interaction=="booping","Nearby idle cats automatically boop after five seconds")
	check(app.friendship.text.contains("boop"),"The HUD announces the boop")
	await capture("06-idle-boop")
	await frames(230)
	check(world.interaction=="grooming" and world.groomer==0,"Freddie takes the first grooming turn")
	await capture("07-idle-groom")
	await frames(480)
	check(world.interaction=="grooming" and world.groomer==1,"Ollie takes the next grooming turn")
	await press("cat0_left",35)
	check(world.interaction=="" and app.friendship.text.is_empty(),"Movement interrupts the 3D social animation")
	await frames(310)
	check(world.interaction=="","Cats too far apart do not interact while idle")

	scenario("HUD buttons pause, help and hint")
	await reset()
	await click(app.pause_button)
	check(app.overlay_kind=="pause" and app.pause_button.text=="Resume","Clicking Pause opens the catnap overlay")
	var position_before := world.cats[0].position
	var time_before := world.idle_seconds
	await press("cat0_right",30)
	check(world.cats[0].position==position_before and world.idle_seconds==time_before,"Pause freezes 3D movement and the friendship timer")
	await click(app.overlay_primary)
	await press("cat0_right",10)
	check(world.cats[0].position.x>position_before.x,"Clicking Keep exploring restores movement")
	await click(hud_button("Help"))
	check(world.is_paused and app.overlay_kind=="help" and app.overlay_text.text.contains("right stick"),"The Help button pauses the game and describes the third-person controls")
	await capture("08-third-person-help")
	await click(app.overlay_primary)
	await click(hud_button("Need a nudge"))
	check(not world.is_paused and app.hint.text==app.HINTS[0],"The hint button shows the hint for the current goal")
	await click(hud_button("Need a nudge"))
	check(app.hint.text.is_empty(),"The hint button hides the hint again")

	scenario("Hotkeys and controller Start pause, help, hint and restart")
	await reset()
	await tap_key(KEY_ESCAPE)
	check(app.overlay.visible and app.overlay_kind=="pause" and world.is_paused,"Escape pauses with the catnap overlay")
	var held := world.cats[0].position
	await hold_key(KEY_D,20)
	await hold_key(KEY_C,20)
	await right_drag(Vector2(90,0))
	check(world.cats[0].position==held and is_zero_approx(app.rigs[0].yaw),"Movement, camera keys and mouse look are ignored while paused")
	await tap_key(KEY_ESCAPE)
	check(not app.overlay.visible and not world.is_paused and app.pause_button.text=="Pause","Escape resumes play")
	await joy_button(1,JOY_BUTTON_START,2)
	check(app.overlay_kind=="pause" and world.is_paused,"Ollie's controller Start pauses")
	await joy_button(0,JOY_BUTTON_START,2)
	check(not app.overlay.visible and not world.is_paused,"Freddie's controller Start resumes")
	await tap_key(KEY_F1)
	check(app.overlay_kind=="help" and world.is_paused,"F1 opens help and pauses")
	await tap_key(KEY_ESCAPE)
	check(not app.overlay.visible and not world.is_paused,"Escape closes help")
	await tap_key(KEY_H)
	check(app.hint.text==app.HINTS[0],"H shows the hint for the current goal")
	await place(0,KITCHEN_SWITCH)
	await place(1,OFFICE_SWITCH)
	check(world.stage==1 and app.hint.text==app.HINTS[1],"The open hint follows the puzzle to the next goal")
	await hold_key(KEY_C,20)
	await tap_key(KEY_R)
	check(world.stage==0 and app.objective.text==app.GOALS[0] and app.hint.text.is_empty(),"R restarts mid-puzzle: goal and hint reset")
	check(moved(0)<0.1 and moved(1)<0.1 and is_zero_approx(app.rigs[0].yaw),"R returns both cats and cameras to the start")

	scenario("Losing window focus pauses play")
	await reset()
	app.get_window().focus_exited.emit()
	await frames(2)
	check(app.overlay_kind=="pause" and world.is_paused,"Losing window focus pauses the game")
	await click(app.overlay_primary)
	check(not app.overlay.visible and not world.is_paused,"Keep exploring resumes after a focus pause")

	scenario("Controllers move both cats")
	await reset()
	for device in range(2):
		joy_axis(device,JOY_AXIS_LEFT_X,1)
	await frames(12)
	check(world.cats[0].position.x>world.room.cat_starts[0].x+0.2 and world.cats[1].position.x>world.room.cat_starts[1].x+0.2,"Independent controller device mappings move both cats in 3D")
	for device in range(2):
		joy_axis(device,JOY_AXIS_LEFT_X,0)

	if OS.get_cmdline_user_args().has("--capture"):
		scenario("Small window capture")
		await reset()
		root.size = Vector2i(800,500)
		await frames(8)
		await capture("10-small-window")
	finish()
