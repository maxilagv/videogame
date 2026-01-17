class_name HealthComponent
extends Node

signal health_changed(current_hp: int, max_hp: int)
signal received_damage(amount: int, source: Node)
signal died

@export var max_health: int = 100
var current_health: int

func _ready() -> void:
	current_health = max_health
	# Defer emission to ensure listeners are ready
	call_deferred("emit_signal", "health_changed", current_health, max_health)

func damage(amount: int, source: Node = null) -> void:
	if current_health <= 0:
		return
	
	current_health = max(0, current_health - amount)
	health_changed.emit(current_health, max_health)
	received_damage.emit(amount, source)
	
	if current_health == 0:
		died.emit()

func heal(amount: int) -> void:
	if current_health <= 0 and amount > 0:
		return # Cannot heal dead entities usually, can be changed
		
	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)
