# HealthSystem - Система здоровья для сущностей
extends Node

class_name HealthSystem

var max_health: float = 100.0
var current_health: float = 100.0
var is_alive: bool = true
var invulnerable: bool = false
var invuln_time: float = 0.2
var invuln_timer: float = 0.0

var parent: Node

signal health_changed(current: float, max: float)
signal died
signal took_damage(damage: float)
signal healed(amount: float)

func _init(p_max_health: float = 100.0) -> void:
	max_health = p_max_health
	current_health = p_max_health

func _process(delta: float) -> void:
	if invulnerable:
		invuln_timer -= delta
		if invuln_timer <= 0:
			invulnerable = false

func take_damage(damage: float) -> void:
	if not is_alive or invulnerable:
		return
	
	current_health -= damage
	invulnerable = true
	invuln_timer = invuln_time
	took_damage.emit(damage)
	health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		die()

func heal(amount: float) -> void:
	if not is_alive:
		return
	
	current_health = min(current_health + amount, max_health)
	healed.emit(amount)
	health_changed.emit(current_health, max_health)

func restore_full_health() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)

func die() -> void:
	if is_alive:
		is_alive = false
		died.emit()

func get_health_percent() -> float:
	return current_health / max_health
