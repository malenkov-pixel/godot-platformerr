# PlayerStats - Статистика и параметры игрока
extends Node

class_name PlayerStats

var max_health: float = 100.0
var attack_damage: float = 10.0
var move_speed: float = 200.0
var jump_power: float = 400.0
var acceleration: float = 1500.0
var friction: float = 1500.0
var max_jumps: int = 2
var current_jumps: int = 0

# Прогрессия
var level: int = 1
var experience: float = 0.0
var experience_to_level_up: float = 100.0
var collected_coins: int = 0
var collected_crystals: int = 0
var collected_artifacts: Array = []

# Способности
var abilities: Array = []
var active_ability_index: int = -1

signal stats_changed
signal level_up(new_level: int)
signal ability_acquired(ability_name: String)

func reset_jumps() -> void:
	current_jumps = 0

func use_jump() -> bool:
	if current_jumps < max_jumps:
		current_jumps += 1
		return true
	return false

func add_experience(amount: float) -> void:
	experience += amount
	if experience >= experience_to_level_up:
		level_up_player()

func level_up_player() -> void:
	experience -= experience_to_level_up
	level += 1
	max_health += 10
	attack_damage += 2
	experience_to_level_up *= 1.1
	level_up.emit(level)

func collect_coin(amount: int = 1) -> void:
	collected_coins += amount
	stats_changed.emit()

func collect_crystal(amount: int = 1) -> void:
	collected_crystals += amount
	stats_changed.emit()

func collect_artifact(artifact_name: String) -> void:
	if not artifact_name in collected_artifacts:
		collected_artifacts.append(artifact_name)
		stats_changed.emit()
