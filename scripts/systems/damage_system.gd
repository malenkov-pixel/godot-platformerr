# DamageSystem - Система урона
extends Node

class_name DamageSystem

static func apply_damage(target: Node, damage: float, source: Node = null) -> void:
	if target.has_method("take_damage"):
		target.take_damage(damage)
	elif target.has_node("HealthSystem"):
		var health_system = target.get_node("HealthSystem") as HealthSystem
		if health_system:
			health_system.take_damage(damage)

static func is_valid_target(node: Node, source_team: String) -> bool:
	# Проверка того, может ли source атаковать node
	# Основано на командах: "player", "enemy", "neutral"
	if not node.has_meta("team"):
		return false
	
	var target_team = node.get_meta("team")
	
	if source_team == "player":
		return target_team == "enemy"
	elif source_team == "enemy":
		return target_team == "player"
	
	return false
