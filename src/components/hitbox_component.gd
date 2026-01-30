class_name HitboxComponent
extends Area2D

# The "Owner" is the node responsible for this hitbox (e.g. the Enemy node, or the Projectile node)
@export var damage: int = 10
@export var knockback_force: float = 200.0

func _ready() -> void:
    # Monitorable ensures others can detect this. Monitoring is false because Hitbox doesn't detect, it IS detected.
    monitorable = true 
    monitoring = false 
    collision_layer = 0 # To be set by logic or editor
    collision_mask = 0
