class_name HitboxComponent
extends Area2D

@export var damage: int = 10
@export var knockback_force: float = 0.0

func _ready() -> void:
	# Ensure it detects Hurtboxes
	collision_layer = 0 # Defined by inspector usually, but ensures clean state
	collision_mask = 0  # To be set in editor or by script
	monitorable = false # Hitboxes don't need to be monitored, they monitor Hurtboxes? 
	# Actually standard is: Hitbox enters Hurtbox.
	# Let's say Hitbox is an Area that detects Hurtbox Areas.
