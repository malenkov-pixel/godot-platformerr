# EnemyBase - Базовый класс для врага
extends CharacterBody2D

class_name EnemyBase

var stats: Dictionary = {
	"max_health": 30.0,
	"attack_damage": 5.0,
	"move_speed": 100.0,
	"acceleration": 1000.0,
	"detect_range": 300.0,
	"attack_range": 50.0
}

var health_system: HealthSystem
var velocity: Vector2 = Vector2.ZERO
var gravity: float = 980.0
var player: Node2D = null
var is_attacking: bool = false
var attack_cooldown: float = 0.0
var attack_cooldown_max: float = 1.0

signal died

func _ready() -> void:
	set_meta("team", "enemy")
	health_system = HealthSystem.new(stats.max_health)
	add_child(health_system)
	health_system.died.connect(_on_died)
	
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not health_system.is_alive:
		return
	
	# Гравитация
	velocity.y += gravity * delta
	
	# Обновляем cooldown атаки
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	# Поведение
	if player and is_player_in_range():
		_chase_player(delta)
		if is_player_in_attack_range():
			_attack_player()
	else:
		_patrol(delta)
	
	velocity = move_and_slide(velocity)

func is_player_in_range() -> bool:
	if not player:
		return false
	return global_position.distance_to(player.global_position) <= stats.detect_range

func is_player_in_attack_range() -> bool:
	if not player:
		return false
	return global_position.distance_to(player.global_position) <= stats.attack_range

func _chase_player(delta: float) -> void:
	if player:
		var direction = sign(player.global_position.x - global_position.x)
		velocity.x = direction * stats.move_speed

func _patrol(delta: float) -> void:
	# По умолчанию стоим на месте - переопределить в потомках
	velocity.x = 0

func _attack_player() -> void:
	if attack_cooldown <= 0 and player:
		DamageSystem.apply_damage(player, stats.attack_damage, self)
		attack_cooldown = attack_cooldown_max
		AudioManager.play_sfx("res://assets/sounds/sfx/enemy_attack.ogg")

func _on_died() -> void:
	print("Enemy died: %s" % name)
	died.emit()
	queue_free()
