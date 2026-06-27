# CameraHelper - Система камеры с параллаксом
extends Camera2D

class_name CameraHelper

var target: Node2D
var parallax_layers: Dictionary = {}  # name -> parallax_value (0.0 to 1.0)
var camera_speed: float = 8.0
var use_lerp: bool = true
var limits: Dictionary = {"left": 0, "top": 0, "right": 1280, "bottom": 720}

func _ready() -> void:
	global_position = limit_camera_position(global_position)

func _process(delta: float) -> void:
	if target:
		var target_pos = target.global_position
		if use_lerp:
			global_position = global_position.lerp(target_pos, camera_speed * delta)
		else:
			global_position = target_pos
		
		global_position = limit_camera_position(global_position)

func set_target(new_target: Node2D) -> void:
	target = new_target

func add_parallax_layer(layer_name: String, parallax_value: float) -> void:
	parallax_layers[layer_name] = clamp(parallax_value, 0.0, 1.0)

func get_parallax_offset(layer_name: String) -> Vector2:
	if layer_name not in parallax_layers:
		return Vector2.ZERO
	
	var parallax_value = parallax_layers[layer_name]
	return global_position * (1.0 - parallax_value)

func set_limits(left: int, top: int, right: int, bottom: int) -> void:
	limits = {"left": left, "top": top, "right": right, "bottom": bottom}

func limit_camera_position(pos: Vector2) -> Vector2:
	var viewport_size = get_viewport_rect().size / zoom
	var half_width = viewport_size.x / 2
	var half_height = viewport_size.y / 2
	
	pos.x = clamp(pos.x, limits["left"] + half_width, limits["right"] - half_width)
	pos.y = clamp(pos.y, limits["top"] + half_height, limits["bottom"] - half_height)
	
	return pos
