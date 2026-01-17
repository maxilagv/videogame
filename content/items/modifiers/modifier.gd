class_name WeaponModifier
extends Resource

# This class implements the Strategy pattern for synergies.
# It hooks into weapon events.

@export var modifier_name: String
@export var description: String

func apply_on_fire(projectile: Projectile) -> void:
    # Example: Change color, add trail, change path
    pass

func apply_on_hit(target: Node, damage: int) -> void:
    # Example: Apply status effect
    pass
