extends RefCounted

static func install() -> void:
	var layout := [[KEY_A, KEY_D, KEY_W, KEY_S, KEY_E], [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SLASH]]
	var suffixes := ["left", "right", "up", "down", "interact"]
	for player in range(2):
		for index in range(5):
			var action := "cat%d_%s" % [player, suffixes[index]]
			if InputMap.has_action(action):
				continue
			InputMap.add_action(action, 0.2)
			var keyboard := InputEventKey.new()
			keyboard.physical_keycode = layout[player][index]
			InputMap.action_add_event(action, keyboard)
			var button := InputEventJoypadButton.new()
			button.device = player
			button.button_index = [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A][index]
			InputMap.action_add_event(action, button)
			if index < 4:
				var stick := InputEventJoypadMotion.new()
				stick.device = player
				stick.axis = JOY_AXIS_LEFT_X if index < 2 else JOY_AXIS_LEFT_Y
				stick.axis_value = -1.0 if index % 2 == 0 else 1.0
				InputMap.action_add_event(action, stick)
	for action in ["pause_game", "restart_room", "show_help", "show_hint"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var hotkeys := {"pause_game": KEY_ESCAPE, "restart_room": KEY_R, "show_help": KEY_F1, "show_hint": KEY_H}
	for action in hotkeys:
		var event := InputEventKey.new()
		event.physical_keycode = hotkeys[action]
		InputMap.action_add_event(action, event)
	for device in range(2):
		var start := InputEventJoypadButton.new()
		start.device = device
		start.button_index = JOY_BUTTON_START
		InputMap.action_add_event("pause_game", start)
