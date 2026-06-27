# InputManager - Управление вводом
extends Node

var input_map: Dictionary = {}
var gamepad_connected: bool = false
var current_device: int = -1  # -1 = keyboard, 0+ = gamepad

signal input_device_changed(device_type: String)

func _ready() -> void:
	setup_input_map()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

func setup_input_map() -> void:
	# Keyboard inputs
	if not InputMap.has_action("move_left"):
		InputMap.add_action("move_left")
		InputMap.action_add_event("move_left", InputEventKey.new_with_key_code(KEY_A))
		InputMap.action_add_event("move_left", InputEventKey.new_with_key_code(KEY_LEFT))
		InputMap.action_add_event("move_left", InputEventJoypadButton.new_with_button(0, JOY_BUTTON_DPAD_LEFT))
	
	if not InputMap.has_action("move_right"):
		InputMap.add_action("move_right")
		InputMap.action_add_event("move_right", InputEventKey.new_with_key_code(KEY_D))
		InputMap.action_add_event("move_right", InputEventKey.new_with_key_code(KEY_RIGHT))
		InputMap.action_add_event("move_right", InputEventJoypadButton.new_with_button(0, JOY_BUTTON_DPAD_RIGHT))
	
	if not InputMap.has_action("jump"):
		InputMap.add_action("jump")
		InputMap.action_add_event("jump", InputEventKey.new_with_key_code(KEY_SPACE))
		InputMap.action_add_event("jump", InputEventKey.new_with_key_code(KEY_W))
		InputMap.action_add_event("jump", InputEventJoypadButton.new_with_button(0, JOY_BUTTON_A))
	
	if not InputMap.has_action("attack"):
		InputMap.add_action("attack")
		InputMap.action_add_event("attack", InputEventKey.new_with_key_code(KEY_X))
		InputMap.action_add_event("attack", InputEventMouseButton.new_with_button_index(MOUSE_BUTTON_LEFT))
		InputMap.action_add_event("attack", InputEventJoypadButton.new_with_button(0, JOY_BUTTON_X))
	
	if not InputMap.has_action("pause"):
		InputMap.add_action("pause")
		InputMap.action_add_event("pause", InputEventKey.new_with_key_code(KEY_ESCAPE))
		InputMap.action_add_event("pause", InputEventKey.new_with_key_code(KEY_P))
		InputMap.action_add_event("pause", InputEventJoypadButton.new_with_button(0, JOY_BUTTON_START))

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		gamepad_connected = true
		current_device = device
		input_device_changed.emit("gamepad")
		print("Gamepad connected: %d" % device)
	else:
		gamepad_connected = false
		current_device = -1
		input_device_changed.emit("keyboard")
		print("Gamepad disconnected: %d" % device)

func get_movement_input() -> float:
	var input = 0.0
	if Input.is_action_pressed("move_right"):
		input += 1.0
	if Input.is_action_pressed("move_left"):
		input -= 1.0
	return input

func is_jump_pressed() -> bool:
	return Input.is_action_just_pressed("jump")

func is_jump_held() -> bool:
	return Input.is_action_pressed("jump")

func is_attack_pressed() -> bool:
	return Input.is_action_just_pressed("attack")

func is_pause_pressed() -> bool:
	return Input.is_action_just_pressed("pause")
