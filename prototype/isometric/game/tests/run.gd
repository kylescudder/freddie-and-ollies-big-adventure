extends SceneTree
## Engine integration tests. Uses real InputMap, CharacterBody2D and Area2D updates.
var app: Node
var world: AdventureWorld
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

func focused_button_is_readable(control: Button) -> bool:
	var foreground := control.get_theme_color("font_focus_color").srgb_to_linear().get_luminance()
	var background: Color = control.get_theme_stylebox("focus").get("bg_color")
	var luminance := background.srgb_to_linear().get_luminance()
	var contrast := (maxf(foreground,luminance)+0.05)/(minf(foreground,luminance)+0.05)
	return contrast>=4.5

func press(action: String, count: int) -> void:
	Input.action_press(action)
	await frames(count)
	Input.action_release(action)
	await frames(2)

func key_event(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func move_to(index: int, target: Vector2) -> void:
	var cat := world.cats[index]
	for axis in range(2):
		var ticks := 0
		while absf(cat.position[axis]-target[axis])>3.0 and ticks<400:
			var positive := cat.position[axis]<target[axis]
			var action := "cat%d_%s" % [index, ("right" if positive else "left") if axis==0 else ("down" if positive else "up")]
			Input.action_press(action)
			await frames(1)
			Input.action_release(action)
			ticks += 1
		check(ticks<400,"Cat %d reaches axis %d of %s using native input" % [index,axis,str(target)])
	await frames(3)

func capture(file_name: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"):
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(ProjectSettings.globalize_path("res://.artifacts/godot/"+file_name+".png"))
	check(result==OK,"Save actual Godot viewport: "+file_name)

func run() -> void:
	app = load("res://game/scenes/main.tscn").instantiate()
	root.add_child(app)
	world = app.get_node("World")
	await frames(4)
	await capture("01-native-room")
	check(world.cats.size()==2,"Two native cat bodies spawn")
	check(world.cats[0] is CharacterBody2D,"Cats use Godot collision bodies")
	check(world.switches[0] is Area2D,"Paw switches use native area detection")
	# Physical keyboard mappings and simultaneous local input.
	key_event(KEY_D,true)
	key_event(KEY_RIGHT,true)
	await frames(12)
	key_event(KEY_D,false)
	key_event(KEY_RIGHT,false)
	check(world.cats[0].position.x>320 and world.cats[1].position.x>390,"Both players move simultaneously through physical keyboard mappings")
	app.restart()
	await frames(3)
	await press("cat0_interact",3)
	check(world.stage==0,"Interaction cannot skip the two-switch puzzle")
	await move_to(0,Vector2(165,350))
	check(world.switch_active(0) and not world.switch_active(1),"First switch detects only the nearby cat")
	check(world.stage==0,"One switch cannot unlock the key")
	await move_to(1,Vector2(515,350))
	check(world.stage==1,"Two cats on separate switches unlock the key")
	await press("cat0_interact",3)
	check(world.stage==1,"The key cannot be collected from a distance")
	await move_to(0,Vector2(475,350))
	await move_to(0,Vector2(475,115))
	await move_to(0,Vector2(355,115))
	await press("cat0_interact",3)
	check(world.stage==2,"A nearby cat picks up the key with interact")
	await move_to(0,Vector2(625,115))
	await move_to(0,Vector2(625,70))
	await press("cat0_interact",3)
	check(world.stage==2,"One cat at the exit cannot finish alone")
	await move_to(1,Vector2(625,350))
	await move_to(1,Vector2(625,70))
	await press("cat1_interact",3)
	check(world.stage==3,"Both cats at the exit complete the native room")
	check(app.overlay.visible and app.overlay_kind=="win","Completion opens the playable-again native overlay")
	check(focused_button_is_readable(app.overlay_primary),"Focused Play again button keeps readable text contrast")
	await capture("04-room-complete")
	# Native HUD button signals.
	app.overlay_primary.pressed.emit()
	await frames(3)
	check(world.stage==0 and not app.overlay.visible,"Play again button resets the puzzle")
	await press("cat0_up",90)
	check(world.cats[0].position.y>=345 and world.cats[0].position.y<350,"Native furniture physics blocks a walking cat")
	app.restart()
	await press("cat0_left",180)
	check(world.cats[0].position.x>=14.9 and world.cats[0].position.x<17,"Native room walls prevent escape")
	app.restart()
	await frames(310)
	check(world.interaction=="booping","Nearby cats automatically boop after five seconds idle")
	await capture("02-idle-boop")
	await frames(240)
	check(world.interaction=="grooming" and world.groomer==0,"Freddie grooms Ollie on the first grooming turn")
	await capture("03-idle-groom")
	await frames(480)
	check(world.interaction=="grooming" and world.groomer==1,"Ollie takes the next grooming turn")
	await press("cat0_left",75)
	check(world.interaction=="","Movement immediately interrupts affection")
	await frames(310)
	check(world.interaction=="","Cats too far apart do not boop or groom")
	app.restart()
	app.pause_button.pressed.emit()
	var before := world.cats[0].position
	var idle_before := world.idle_seconds
	await press("cat0_right",30)
	check(world.cats[0].position==before and world.idle_seconds==idle_before,"Pause button freezes movement and the friendship timer")
	app.overlay_primary.pressed.emit()
	await press("cat0_right",10)
	check(world.cats[0].position.x>before.x,"Keep exploring button resumes native controls")
	app.show_help()
	check(world.is_paused and app.overlay_kind=="help","Help pauses gameplay and shows native controls")
	await capture("05-help")
	app.close_overlay()
	app.toggle_hint()
	check(not app.hint.text.is_empty(),"Hint displays the current puzzle step")
	# Simulate a two-device joypad input event at the real InputMap boundary.
	app.restart()
	for device in range(2):
		var stick := InputEventJoypadMotion.new()
		stick.device = device
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = 1.0
		Input.parse_input_event(stick)
	await frames(15)
	check(world.cats[0].position.x>325 and world.cats[1].position.x>395,"Separate controller device mappings move both cats")
	for device in range(2):
		var stick := InputEventJoypadMotion.new()
		stick.device = device
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = 0.0
		Input.parse_input_event(stick)
	var result := {"passed":passed,"failed":failures.size(),"failures":failures,"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method()}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.artifacts/godot"))
	var report := FileAccess.open("res://.artifacts/godot/results.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(result,"\t"))
	report.close()
	print("GODOT TEST RESULT: ",passed," passed, ",failures.size()," failed")
	quit(0 if failures.is_empty() else 1)
