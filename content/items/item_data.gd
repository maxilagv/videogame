class_name ItemData
extends Resource

@export var name: String = "Unknown Item"
@export_multiline var description: String = "..."
@export var icon: Texture2D
@export var stackable: bool = false
@export var max_stack: int = 1

# Optional behavior script or array of Modifiers
@export var modifiers: Array[WeaponModifier] = []

func on_pickup(entity: Node) -> void:
    pass

func on_use(entity: Node) -> void:
    pass
