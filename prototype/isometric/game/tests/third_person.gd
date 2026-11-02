extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var app: Node = load("res://game/scenes/main.tscn").instantiate()
	root.add_child(app)
	await physics_frame
	var world: Node = app.get_node("World")
	if not world is Node3D:
		printerr("FAIL: The playable world must be actual 3D, not an isometric drawing.")
		quit(1)
		return
	print("PASS: The playable world is native 3D.")
	quit(0)
