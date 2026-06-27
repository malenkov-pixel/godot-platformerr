# LevelManager - Управление уровнями
extends Node

class LevelConfig:
	var id: int
	var name: String
	var biome: String
	var difficulty: int
	var enemies: Array = []
	var collectibles: int = 0
	var next_level: int

# Конфигурация уровней
var levels: Dictionary = {}

func _ready() -> void:
	load_level_configs()

func load_level_configs() -> void:
	# Временная конфигурация для первого уровня
	for i in range(1, 31):
		var config = LevelConfig.new()
		config.id = i
		config.name = "Level %d" % i
		config.biome = get_biome_for_level(i)
		config.difficulty = 1 + (i / 5)
		config.next_level = i + 1 if i < 30 else -1
		levels[i] = config

func get_biome_for_level(level: int) -> String:
	var biomes = [
		"forest", "ruins", "swamp", "cave", "ice_mountain",
		"snow_forest", "volcano", "lava_fortress", "sky_islands", "library",
		"desert", "factory", "clock_tower", "dark_castle", "final_citadel"
	]
	var biome_index = (level - 1) % biomes.size()
	return biomes[biome_index]

func get_level_config(level: int) -> LevelConfig:
	return levels.get(level)

func is_level_available(level: int) -> bool:
	return level in SaveSystem.progress.unlocked_levels
