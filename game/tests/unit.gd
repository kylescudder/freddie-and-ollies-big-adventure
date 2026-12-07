extends "res://game/tests/suite.gd"
## Fast rule checks against the real game classes in a live physics world, without playing through the house.
const Bindings = preload("res://game/scripts/input_bindings.gd")
const PLAYER_ACTIONS := ["left","right","up","down","interact","jump","look_left","look_right"]
var world: AdventureWorld3D

func expected_scenarios() -> Array[String]:
	return [
		"Each player has their own controls",
		"Cats socialise only when close, level and in sight",
		"Overlapping cat bodies are pushed apart",
		"Paw switches and pause",
	]

func keys_for(player: int) -> Array[int]:
	var keys: Array[int] = []
	for suffix in PLAYER_ACTIONS:
		for event in InputMap.action_get_events("cat%d_%s" % [player,suffix]):
			if event is InputEventKey:
				keys.append(event.physical_keycode)
	return keys

func put(index: int, at: Vector3) -> void:
	world.cats[index].position = at
	world.cats[index].velocity = Vector3.ZERO

func run() -> void:
	scenario("Each player has their own controls")
	Bindings.install()
	for player in range(2):
		var missing := PLAYER_ACTIONS.filter(func(suffix: String) -> bool:
			return not InputMap.action_get_events("cat%d_%s" % [player,suffix]).any(func(event: InputEvent) -> bool: return event is InputEventKey))
		check(missing.is_empty(),"Player %d has a keyboard key for every move, jump, interact and camera action%s" % [player,"" if missing.is_empty() else " (missing %s)" % str(missing)])
		var foreign := []
		for suffix in PLAYER_ACTIONS+["look_up","look_down"]:
			for event in InputMap.action_get_events("cat%d_%s" % [player,suffix]):
				if (event is InputEventJoypadButton or event is InputEventJoypadMotion) and event.device!=player:
					foreign.append(suffix)
		check(foreign.is_empty(),"Player %d's controller bindings only listen to controller %d%s" % [player,player,"" if foreign.is_empty() else " (wrong device: %s)" % str(foreign)])
	var shared := keys_for(0).filter(func(key: int) -> bool: return keys_for(1).has(key))
	check(shared.is_empty(),"No keyboard key controls both cats" if shared.is_empty() else "No keyboard key controls both cats (shared: %s)" % str(shared))
	var starts := InputMap.action_get_events("pause_game").filter(func(event: InputEvent) -> bool: return event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START).map(func(event: InputEvent) -> int: return event.device)
	check(starts.has(0) and starts.has(1),"Either controller's Start button pauses")

	scenario("Cats socialise only when close, level and in sight")
	world = AdventureWorld3D.new()
	root.add_child(world)
	world.set_paused(true)
	await frames(4)
	put(0,Vector3(2.6,0.05,4.0))
	put(1,Vector3(3.9,0.05,4.0))
	await frames(2)
	check(world.can_socialize(),"Cats 1.3 apart on the same floor can socialise")
	put(1,Vector3(4.05,0.05,4.0))
	await frames(2)
	check(not world.can_socialize(),"Cats 1.45 apart are too far to socialise")
	put(1,Vector3(3.6,0.3,4.0))
	await frames(2)
	check(not world.can_socialize(),"A cat 0.25 higher than its partner cannot socialise")
	put(0,Vector3(1.2,0.05,0.0))
	put(1,Vector3(2.4,0.05,0.0))
	await frames(2)
	check(not world.can_socialize(),"A wall between close cats blocks socialising")

	scenario("Overlapping cat bodies are pushed apart")
	put(0,Vector3(2.9,0.05,4.0))
	put(1,Vector3(3.1,0.05,4.0))
	await frames(2)
	check(world.hitbox_push().length()>0.1,"Cats standing inside each other are detected as overlapping")
	world.separate_cats()
	check(world.hitbox_push().length()<0.01,"Separation moves overlapping cats fully apart")
	check(world.cats[0].position.x<2.9 and world.cats[1].position.x>3.1,"Two idle cats both give way when separated")

	scenario("Paw switches and pause")
	world.restart()
	world.set_paused(true)
	put(0,world.room.switches[0]+Vector3(0,0.02,0))
	put(1,world.room.switches[1]+Vector3(0,0.02,0))
	await frames(4)
	check(world.switch_active(0) and world.switch_active(1) and world.stage==0,"Pausing freezes puzzle progress even with both switches held")
	world.set_paused(false)
	await frames(2)
	check(world.stage==1,"Resuming with both switches held releases the treats")
	world.restart()
	check(world.stage==0 and not world.switch_active(0) and not world.switch_active(1),"Restart clears switch state immediately, before the physics overlap catches up")
	await frames(4)
	check(world.stage==0,"Restart from both switches stays on the first goal")
	finish()
