# PlayerController - Управление игроком
extends CharacterBody2D

var stats: PlayerStats
var health_system: HealthSystem
var velocity: Vector2 = Vector2.ZERO
var is_on_ground: bool = false
var is_jumping: bool = false

var gravity: float = 980.0
var wall_slide_speed: float = 50.0
var can_wall_jump: bool = false

func _ready() -> void:
	stats = PlayerStats.new()
	add_child(stats)
	
	health_system = HealthSystem.new(stats.max_health)
	add_child(health_system)
	
	health_system.died.connect(_on_died)
	
	set_meta("team", "player")

func _physics_process(delta: float) -> void:
	if not health_system.is_alive:
		return
	
	# Движение
	var movement_input = InputManager.get_movement_input()
	velocity = PhysicsHelper.apply_acceleration(
		velocity, stats.acceleration, movement_input, stats.move_speed, delta
	)
	
	if movement_input == 0:
		velocity = PhysicsHelper.apply_friction(velocity, stats.friction, delta)
	
	# Гравитация
	velocity.y += gravity * delta
	
	# Прыжок
	if InputManager.is_jump_pressed():
		if is_on_ground:
			velocity.y = PhysicsHelper.calculate_jump_velocity(stats.jump_power, gravity)
			is_jumping = true
			stats.current_jumps = 1
			AudioManager.play_sfx("res://assets/sounds/sfx/jump.ogg")
		elif stats.use_jump():
			# Двойной прыжок
			velocity.y = PhysicsHelper.calculate_jump_velocity(stats.jump_power * 0.8, gravity)
			AudioManager.play_sfx("res://assets/sounds/sfx/jump.ogg")
	
	if InputManager.is_jump_held() and is_jumping and velocity.y < 0:
		velocity.y *= 0.8  # Продление прыжка при удержании
	else:
		is_jumping = false
	
	# Движение
	velocity = move_and_slide(velocity)
	
	# Определение положения на земле
	var was_on_ground = is_on_ground
	is_on_ground = is_on_floor()
	
	if is_on_ground and not was_on_ground:
		stats.reset_jumps()
	
	# Атака
	if InputManager.is_attack_pressed():
		_perform_attack()

func _perform_attack() -> void:
	# Простая атака прямолинейная
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 30.0
	query.shape = shape
	query.transform = Transform2D.IDENTITY
	query.transform.origin = global_position + Vector2(30 if velocity.x >= 0 else -30, 0)
	
	var result = space_state.intersect_shape(query)
	for collision in result:
		var collider = collision.collider
		if DamageSystem.is_valid_target(collider, "player"):
			DamageSystem.apply_damage(collider, stats.attack_damage, self)
			AudioManager.play_sfx("res://assets/sounds/sfx/hit.ogg")

func _on_died() -> void:
	print("Player died")
	GameManager.player_died.emit()
	await get_tree().create_timer(1.0).timeout
	GameManager.restart_level()
