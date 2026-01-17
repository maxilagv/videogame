class_name VelocityComponent
extends Node

@export var max_speed: float = 200.0
@export var acceleration: float = 1000.0
@export var friction: float = 800.0

var velocity: Vector2 = Vector2.ZERO
var character_body: CharacterBody2D

func _ready() -> void:
	# Expects the parent to be the CharacterBody2D to move
	character_body = get_parent() as CharacterBody2D
	if not character_body:
		push_error("VelocityComponent must be a child of CharacterBody2D")

func accelerate_to_velocity(direction: Vector2, delta: float) -> void:
	var target_velocity = direction * max_speed
	velocity = velocity.move_toward(target_velocity, acceleration * delta)
	move(delta)

func decelerate(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move(delta)

func move(delta: float) -> void:
	if character_body:
		character_body.velocity = velocity
		character_body.move_and_slide()
		velocity = character_body.velocity

func apply_knockback(force: Vector2) -> void:
	velocity += force
