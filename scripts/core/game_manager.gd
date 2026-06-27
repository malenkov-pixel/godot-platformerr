# GameManager - Глобальный менеджер игры
extends Node

const SAVE_PATH = "user://saves/"
const CONFIG_PATH = "res://data/"

var current_level: int = 1
var current_biome: String = "forest"
var player_stats: Dictionary = {}
var game_paused: bool = false

signal level_changed(level: int)
signal game_paused_changed(paused: bool)
signal player_died

func _ready() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_PATH):
		DirAccess.make_absolute(SAVE_PATH)
	print("GameManager initialized")

func load_level(level_id: int) -> void:
	current_level = level_id
	var level_scene = "res://scenes/levels/level_%d.tscn" % level_id
	if ResourceLoader.exists(level_scene):
		get_tree().change_scene_to_file(level_scene)
		level_changed.emit(level_id)
	else:
		push_error("Level %d not found: %s" % [level_id, level_scene])

func next_level() -> void:
	load_level(current_level + 1)

func restart_level() -> void:
	load_level(current_level)

func pause_game() -> void:
	game_paused = true
	get_tree().paused = true
	game_paused_changed.emit(true)

func unpause_game() -> void:
	game_paused = false
	get_tree().paused = false
	game_paused_changed.emit(false)

func toggle_pause() -> void:
	if game_paused:
		unpause_game()
	else:
		pause_game()

func go_to_main_menu() -> void:
	unpause_game()
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
