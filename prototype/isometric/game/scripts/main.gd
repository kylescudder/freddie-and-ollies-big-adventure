extends Node

const Bindings = preload("res://game/scripts/input_bindings.gd")
const GOALS := ["Stand on both paw switches together.", "Pick up the golden key by the cabinet.", "Bring both cats to the green door.", "A little teamwork. A big adventure."]
const HINTS := ["One cat on each gold switch. Both switches must be pressed at the same time.", "The key is in front of the cabinet on the back wall. Move close and press E, / or your controller's A button.", "Meet near the green door at the back right. With both cats close, press either cat's interact button.", "You did it! Restart to explore again."]
@onready var world: AdventureWorld = $World
var ui: Control
var objective: Label
var steps: Label
var friendship: Label
var hint: Label
var pause_button: Button
var overlay: Control
var overlay_title: Label
var overlay_text: Label
var overlay_primary: Button
var hint_visible: bool = false
var overlay_kind: String = ""
var player_labels: Array[Label] = []
var font: SystemFont
var title_font: SystemFont

func _enter_tree() -> void:
	Bindings.install()

func _ready() -> void:
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Helvetica Neue", "DejaVu Sans", "Arial"])
	title_font = SystemFont.new()
	title_font.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "Times New Roman"])
	var background := CanvasLayer.new()
	background.layer = -1
	add_child(background)
	var background_root := Control.new()
	background.add_child(background_root)
	panel(background_root,Rect2(64,226,1152,614),"edf0e7",14,"dbe1d3")
	panel(background_root,Rect2(65,760,1150,79),"fbfcf6",0,"dde4d6")
	for index in range(2):
		panel(background_root,Rect2(64+index*590,858,562,67),"fafbf6",9,"e1e5d9")
	var canvas := CanvasLayer.new()
	canvas.layer = 1
	add_child(canvas)
	ui = Control.new()
	ui.name = "Interface"
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	label(ui,Rect2(67,30,330,35),"freddie & ollie",28,"3d4c40",true)
	label(ui,Rect2(69,68,330,20),"the big adventure",11,"71816c")
	label(ui,Rect2(939,45,140,25),"●  Local co-op",13,"71816c")
	button(ui,Rect2(1090,37,126,37),"How to play",show_help)
	label(ui,Rect2(66,112,800,24),"Two cats. One very curious afternoon.",12,"7b8973")
	label(ui,Rect2(64,143,1040,52),"Small paws. Big adventure.",38,"3d4c40",true)
	label(ui,Rect2(67,197,850,24),"A cozy puzzle for two. Make yourselves at home.",14,"87917e")
	label(ui,Rect2(972,169,235,25),world.room.title,14,"56664e")
	label(ui,Rect2(972,195,235,20),"Sample house · Chapter 1",11,"87917e")
	label(ui,Rect2(88,244,700,26),"●  A little room to explore",12,"85917c")
	pause_button = button(ui,Rect2(1025,240,86,34),"Pause",toggle_pause)
	button(ui,Rect2(1121,240,72,34),"Restart",restart)
	friendship = label(ui,Rect2(270,718,740,29),"",14,"9d7277")
	friendship.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label(ui,Rect2(88,776,220,20),"A little teamwork",11,"8a947e")
	objective = label(ui,Rect2(88,801,820,27),GOALS[0],16,"3d4c40")
	steps = label(ui,Rect2(870,785,150,30),"1  /  3",17,"718364")
	button(ui,Rect2(1022,779,171,40),"Need a nudge?  [H]",toggle_hint)
	hint = label(ui,Rect2(90,676,1090,35),"",13,"4f6548")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for index in range(2):
		var x := 84+index*590
		label(ui,Rect2(x,869,120,24),"Freddie" if index==0 else "Ollie",17,"53654b")
		label(ui,Rect2(x,898,260,20),"White coat · blue eyes" if index==0 else "Black coat · green eyes",11,"8d9784")
		var controls := "W A S D   move       E   interact" if index==0 else "Arrows   move       /   interact"
		player_labels.append(label(ui,Rect2(x+200,876,340,40),controls,13,"718364"))
	label(ui,Rect2(67,936,1100,22),"♡  Leave them close together. Friendship happens in the quiet moments.",12,"919b87")
	button(ui,Rect2(1028,930,188,27),"About your real house",show_house)
	build_overlay()
	world.stage_changed.connect(on_stage_changed)
	Input.joy_connection_changed.connect(func(_device: int,_connected: bool) -> void: update_controllers())
	update_controllers()
	get_window().focus_exited.connect(func() -> void:
		if overlay_kind=="" and world.stage<3:
			set_overlay("pause"))

func panel(parent: Node, rect: Rect2, color: String, radius: int, border: String = "") -> Panel:
	var control := Panel.new()
	control.position = rect.position
	control.size = rect.size
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	if border!="":
		style.border_color = Color(border)
		style.set_border_width_all(1)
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
	parent.add_child(control)
	return control

func button(parent: Node, rect: Rect2, text: String, action: Callable) -> Button:
	var control := Button.new()
	control.position = rect.position
	control.size = rect.size
	control.text = text
	control.focus_mode = Control.FOCUS_NONE
	control.add_theme_font_override("font",font)
	control.add_theme_font_size_override("font_size",12)
	for state_color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		control.add_theme_color_override(state_color,Color("5c7052"))
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("e1e8d7" if state=="hover" or state=="pressed" else "f5f7ee")
		style.border_color = Color("829a6f" if state=="focus" else "d6dfcb")
		style.set_border_width_all(1)
		style.set_corner_radius_all(7)
		control.add_theme_stylebox_override(state,style)
	control.pressed.connect(action)
	parent.add_child(control)
	return control

func build_overlay() -> void:
	overlay = Control.new()
	overlay.name = "PauseAndHelp"
	overlay.size = Vector2(1280,960)
	overlay.visible = false
	ui.add_child(overlay)
	var shade := ColorRect.new()
	shade.size = Vector2(1280,960)
	shade.color = Color("edf0e7ed")
	overlay.add_child(shade)
	panel(overlay,Rect2(300,260,680,420),"fafbf5",18,"dbe1d3")
	overlay_title = label(overlay,Rect2(340,300,600,60),"A little catnap.",34,"3d4c40",true)
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_text = label(overlay,Rect2(350,383,580,165),"",16,"7b8870")
	overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_primary = button(overlay,Rect2(510,558,260,47),"Keep exploring",close_overlay)
	overlay_primary.focus_mode = Control.FOCUS_ALL
	var restart_button := button(overlay,Rect2(550,619,180,33),"Restart room  [R]",restart)
	restart_button.focus_mode = Control.FOCUS_ALL

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		if overlay_kind!="":
			close_overlay()
		elif world.stage<3:
			set_overlay("pause")
	if Input.is_action_just_pressed("restart_room"):
		restart()
	if Input.is_action_just_pressed("show_help"):
		show_help()
	if Input.is_action_just_pressed("show_hint"):
		toggle_hint()
	friendship.text = "A little nose boop.  ♡" if world.interaction=="booping" else ("You missed a spot.  ♡" if world.interaction=="grooming" else "")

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
			overlay_title.text = "A small adventure, together."
			overlay_text.text = "Freddie: W A S D to move, E to interact.\nOllie: arrow keys to move, / to interact.\nControllers: left stick or D-pad, A to interact.\n\nStand on both switches, find the key, then meet at the door. Leave the cats nearby for five seconds to boop and groom. H shows a hint."
		"house":
			overlay_title.text = "Every house has a story."
			overlay_text.text = "This is an illustrated sample living room.\n\nAttach house photos or a walkthrough in chat, or add them to game/references/, for the next level-building pass. iCloud Photos is not connected. Photos are not automatically converted into levels."
		"win":
			overlay_title.text = "Better together."
			overlay_text.text = "Two clever cats, one open door.\n\nYour first little adventure is complete."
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

func show_house() -> void:
	if world.stage<3:
		set_overlay("house")

func restart() -> void:
	world.restart()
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
	steps.text = "%d  /  3" % mini(stage+1,3) if stage<3 else "Complete  ♡"
	hint.text = HINTS[stage] if hint_visible else ""
	if stage==3:
		set_overlay("win")

func update_controllers() -> void:
	var devices := Input.get_connected_joypads()
	for index in range(player_labels.size()):
		if devices.has(index):
			player_labels[index].text = "Controller %d:  stick / D-pad + A" % (index+1)
		else:
			player_labels[index].text = "W A S D   move       E   interact" if index==0 else "Arrows   move       /   interact"
