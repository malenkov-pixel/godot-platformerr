# SaveSystem - Система сохранений
extends Node

const SAVE_DIR = "user://saves/"
const PROGRESS_FILE = "progress.json"
const CHECKPOINT_FILE = "checkpoint.json"

class ProgressData:
	var last_level: int = 1
	var unlocked_levels: Array = [1]
	var biomes_discovered: Array = ["forest"]
	var total_playtime: float = 0.0
	
	func to_dict() -> Dictionary:
		return {
			"last_level": last_level,
			"unlocked_levels": unlocked_levels,
			"biomes_discovered": biomes_discovered,
			"total_playtime": total_playtime
		}
	
	func from_dict(data: Dictionary) -> void:
		last_level = data.get("last_level", 1)
		unlocked_levels = data.get("unlocked_levels", [1])
		biomes_discovered = data.get("biomes_discovered", ["forest"])
		total_playtime = data.get("total_playtime", 0.0)

var progress: ProgressData
var playtime_start: float = 0.0

func _ready() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_absolute(SAVE_DIR)
	load_progress()
	playtime_start = Time.get_ticks_msec() / 1000.0

func _exit_tree() -> void:
	save_progress()

func load_progress() -> void:
	var file_path = SAVE_DIR + PROGRESS_FILE
	if ResourceLoader.exists(file_path):
		var json = JSON.new()
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var error = json.parse(file.get_as_text())
			if error == OK:
				progress = ProgressData.new()
				progress.from_dict(json.data)
				print("Progress loaded")
			return
	progress = ProgressData.new()
	print("New game created")

func save_progress() -> void:
	var playtime_delta = (Time.get_ticks_msec() / 1000.0) - playtime_start
	progress.total_playtime += playtime_delta
	
	var json_string = JSON.stringify(progress.to_dict())
	var file_path = SAVE_DIR + PROGRESS_FILE
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		print("Progress saved")

func save_checkpoint(level: int, player_pos: Vector2, player_stats: Dictionary) -> void:
	var checkpoint_data = {
		"level": level,
		"player_position": {"x": player_pos.x, "y": player_pos.y},
		"player_stats": player_stats,
		"timestamp": Time.get_ticks_msec()
	}
	
	var json_string = JSON.stringify(checkpoint_data)
	var file_path = SAVE_DIR + CHECKPOINT_FILE
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(json_string)

func load_checkpoint() -> Dictionary:
	var file_path = SAVE_DIR + CHECKPOINT_FILE
	if ResourceLoader.exists(file_path):
		var json = JSON.new()
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var error = json.parse(file.get_as_text())
			if error == OK:
				return json.data
	return {}

func unlock_level(level: int) -> void:
	if not level in progress.unlocked_levels:
		progress.unlocked_levels.append(level)
		progress.unlocked_levels.sort()

func discover_biome(biome: String) -> void:
	if not biome in progress.biomes_discovered:
		progress.biomes_discovered.append(biome)
