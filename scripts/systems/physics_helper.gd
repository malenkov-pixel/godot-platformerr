# PhysicsHelper - Вспомогательные функции физики
extends Node

class_name PhysicsHelper

static func apply_friction(velocity: Vector2, friction: float, delta: float) -> Vector2:
	var friction_force = friction * delta
	if velocity.x > 0:
		velocity.x = max(0, velocity.x - friction_force)
	elif velocity.x < 0:
		velocity.x = min(0, velocity.x + friction_force)
	return velocity

static func apply_acceleration(velocity: Vector2, acceleration: float, direction: float, max_speed: float, delta: float) -> Vector2:
	var accel_force = acceleration * delta
	velocity.x += direction * accel_force
	velocity.x = clamp(velocity.x, -max_speed, max_speed)
	return velocity

static func calculate_jump_velocity(jump_power: float, gravity: float) -> float:
	# v = sqrt(2 * g * h)
	# where h is desired height and g is gravity
	return -sqrt(2 * gravity * jump_power)
