extends Node
const Bindings = preload("res://game/scripts/input_bindings.gd")
@onready var world: AdventureWorld3D = $World
var views: Array[SubViewport] = []
var rigs: Array[CatCameraRig] = []

func _enter_tree() -> void:
	Bindings.install()

func _ready() -> void:
	var root_ui := Control.new()
	add_child(root_ui)
	for index in range(2):
		var container := SubViewportContainer.new()
		container.position = Vector2(index*640,0)
		container.size = Vector2(640,800)
		container.stretch = true
		root_ui.add_child(container)
		var view := SubViewport.new()
		view.size = Vector2i(640,800)
		view.msaa_3d = Viewport.MSAA_4X
		view.world_3d = world.get_world_3d()
		container.add_child(view)
		views.append(view)
		var rig := CatCameraRig.new()
		rig.target = world.cats[index]
		view.add_child(rig)
		rigs.append(rig)

	build_hud()

const GOALS := ["Stand on both paw switches together.","Find the treats on the big bed upstairs.","Meet at the feeder for breakfast, together.","Home is better together."]
const HINTS := ["One cat on each golden paw switch, at the same time. One is in the kitchen; the other is upstairs in the office.","The treats are on the tartan bed in the bedroom upstairs. Jump up beside them and press E, / or controller A.","Bring both cats to the automatic feeder by the living room window, then press either cat's interact button.","Your first adventure is complete. Play again to explore."]
var ui: Control
var objective: Label
var steps: Label
var friendship: Label
var hint: Label
var prompts: Array[Label] = []
var pause_button: Button
var overlay: Control
var overlay_title: Label
var overlay_text: Label
var overlay_primary: Button
var overlay_kind: String = ""
var hint_visible: bool = false
var font: SystemFont
var title_font: SystemFont

func build_hud() -> void:
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Helvetica Neue","DejaVu Sans","Arial"])
	title_font = SystemFont.new()
	title_font.font_names = PackedStringArray(["Georgia","DejaVu Serif","Times New Roman"])
	var canvas := CanvasLayer.new()
	canvas.layer = 3
	add_child(canvas)
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	var divide := ColorRect.new()
	divide.position = Vector2(638,0)
	divide.size = Vector2(4,800)
	divide.color = Color("25392ce6")
	divide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(divide)
	panel(ui,Rect2(22,20,282,70),"263c33dc",12)
	label(ui,Rect2(40,29,256,31),"freddie & ollie",25,"f8f1df",true)
	label(ui,Rect2(42,65,254,18),"Our house · Two floors to explore",11,"c0cebc")
	panel(ui,Rect2(352,20,576,70),"263c33e8",12)
	steps = label(ui,Rect2(371,29,530,20),"A little teamwork · 1 of 3",11,"b9cfaf")
	objective = label(ui,Rect2(371,53,535,27),GOALS[0],17,"fff7e4")
	pause_button = button(ui,Rect2(1060,24,94,35),"Pause",toggle_pause)
	button(ui,Rect2(1162,24,95,35),"Help  F1",show_help)
	friendship = label(ui,Rect2(350,112,580,30),"",17,"fff5da",true)
	friendship.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint = label(ui,Rect2(190,595,900,52),"",16,"fff6dd")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for index in range(2):
		var x := 22+index*640
		panel(ui,Rect2(x,678,596,100),"263c33dc",12)
		label(ui,Rect2(x+18,688,220,30),"Freddie" if index==0 else "Ollie",24,"d9ebf5" if index==0 else "c9e3ad",true)
		label(ui,Rect2(x+18,723,560,19),"W A S D   move     E   interact     Space   jump" if index==0 else "Arrows   move     /   interact     Enter   jump",12,"ececda")
		label(ui,Rect2(x+18,749,560,19),"Q / C or right-drag   camera" if index==0 else ", / .   camera     ·     Controllers: right stick",11,"bdcdb6")
		var prompt := label(ui,Rect2(x+12,638,574,29),"",14,"fff3ce")
		prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prompts.append(prompt)
	button(ui,Rect2(1070,63,187,28),"Need a nudge?  H",toggle_hint)
	build_overlay()
	world.stage_changed.connect(on_stage_changed)
	get_window().focus_exited.connect(func() -> void:
		if overlay_kind=="" and world.stage<3:
			set_overlay("pause"))

func panel(parent: Node, rect: Rect2, color: String, radius: int) -> Panel:
	var control := Panel.new()
	control.position = rect.position
	control.size = rect.size
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	control.add_theme_stylebox_override("panel",style)
	parent.add_child(control)
	return control

func label(parent: Node, rect: Rect2, text: String, size: int, color: String, display: bool = false) -> Label:
	var control := Label.new()
	control.position = rect.position
	control.size = rect.size
	control.text = text
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_font_override("font",title_font if display else font)
	control.add_theme_font_size_override("font_size",size)
	control.add_theme_color_override("font_color",Color(color))
	control.add_theme_color_override("font_shadow_color",Color("14201999"))
	control.add_theme_constant_override("shadow_offset_y",1)
	parent.add_child(control)
	return control

func button(parent: Node, rect: Rect2, text: String, action: Callable) -> Button:
	var control := Button.new()
	control.position = rect.position
	control.size = rect.size
	control.text = text
	control.focus_mode = Control.FOCUS_NONE
	control.add_theme_font_override("font",font)
	control.add_theme_font_size_override("font_size",13)
	for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		control.add_theme_color_override(state,Color("f9f1dc"))
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("4b6652f0" if state in ["hover","pressed"] else "2b4538ed")
		style.set_corner_radius_all(8)
		style.border_color = Color("c9d9a5" if state=="focus" else "8ca18077")
		style.set_border_width_all(1)
		control.add_theme_stylebox_override(state,style)
	control.pressed.connect(action)
	parent.add_child(control)
	return control

func build_overlay() -> void:
	overlay = Control.new()
	overlay.size = Vector2(1280,800)
	overlay.visible = false
	ui.add_child(overlay)
	var shade := ColorRect.new()
	shade.size = Vector2(1280,800)
	shade.color = Color("192c25cc")
	overlay.add_child(shade)
	panel(overlay,Rect2(280,180,720,440),"243c32fa",18)
	overlay_title = label(overlay,Rect2(320,219,640,52),"A little catnap.",34,"f8eed8",true)
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_text = label(overlay,Rect2(330,300,620,174),"",17,"d0dbc4")
	overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_primary = button(overlay,Rect2(510,500,260,45),"Keep exploring",close_overlay)
	overlay_primary.focus_mode = Control.FOCUS_ALL
	var reset := button(overlay,Rect2(550,565,180,32),"Restart room  R",restart)
	reset.focus_mode = Control.FOCUS_ALL

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not world.is_paused and event.button_mask&MOUSE_BUTTON_MASK_RIGHT:
		rigs[0].yaw -= event.relative.x*0.005
		rigs[0].pitch = clampf(rigs[0].pitch-event.relative.y*0.005,-0.65,0.05)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		toggle_pause()
	if Input.is_action_just_pressed("restart_room"):
		restart()
	if Input.is_action_just_pressed("show_help"):
		show_help()
	if Input.is_action_just_pressed("show_hint"):
		toggle_hint()
	friendship.text = "A little nose boop.  ♡" if world.interaction=="booping" else ("You missed a spot.  ♡" if world.interaction=="grooming" else "")
	for index in range(prompts.size()):
		var cat := world.cats[index]
		var interact := "E" if index==0 else "/"
		match world.stage:
			0: prompts[index].text = "Stay here — your friend needs the other switch." if range(world.switches.size()).any(func(switch: int) -> bool: return world.on_switch(cat,switch)) else "Find a golden paw switch."
			1: prompts[index].text = "%s / controller A   Grab the treats" % interact if cat.position.distance_to(world.room.treats_position)<world.TREAT_REACH else "Treats are hidden on the bed upstairs."
			2: prompts[index].text = "%s / controller A   Breakfast time" % interact if cat.position.distance_to(world.room.feeder_position)<world.FEEDER_REACH else "Meet your friend at the feeder."
			3: prompts[index].text = ""

func toggle_pause() -> void:
	if overlay_kind!="":
		close_overlay()
	elif world.stage<3:
		set_overlay("pause")

func set_overlay(kind: String) -> void:
	overlay_kind = kind
	world.set_paused(true)
	overlay.visible = true
	pause_button.text = "Resume"
	match kind:
		"pause":
			overlay_title.text = "A little catnap."
			overlay_text.text = "Your adventure can wait a moment.\n\nEscape or controller Start to continue.\nR to start the room again."
		"help":
			overlay_title.text = "Two cats. Two little perspectives."
			overlay_text.text = "Freddie: W A S D, E to interact, Space to jump.\nOllie: arrows, / to interact, Enter to jump.\nCamera: Q/C or right-drag; comma/period for Ollie.\nControllers: left stick move, right stick look, A interact, B jump.\n\nFind both paw switches, grab the treats from the bed, then meet at the feeder. Leave the cats nearby for five seconds to boop and groom."
		"win":
			overlay_title.text = "Better together."
			overlay_text.text = "Two curious cats, one full breakfast bowl.\n\nYour first little adventure is complete."
	overlay_primary.text = "Play again" if kind=="win" else "Keep exploring"
	overlay_primary.grab_focus()

func close_overlay() -> void:
	if world.stage==3:
		restart()
		return
	overlay_kind = ""
	overlay.visible = false
	world.set_paused(false)
	pause_button.text = "Pause"

func show_help() -> void:
	if world.stage<3:
		set_overlay("help")

func restart() -> void:
	world.restart()
	for rig in rigs:
		rig.reset()
	hint_visible = false
	hint.text = ""
	overlay_kind = ""
	overlay.visible = false
	pause_button.text = "Pause"

func toggle_hint() -> void:
	hint_visible = not hint_visible
	hint.text = HINTS[world.stage] if hint_visible else ""

func on_stage_changed(stage: int) -> void:
	objective.text = GOALS[stage]
	steps.text = "A little teamwork · %d of 3" % mini(stage+1,3) if stage<3 else "Room complete  ♡"
	hint.text = HINTS[stage] if hint_visible else ""
	if stage==3:
		set_overlay("win")
