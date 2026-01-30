class_name ItemData
extends Resource

@export var id: String = "" # Unique ID (e.g., "weapon_sword_iron")
@export var name: String = "Unknown Item"
@export_multiline var description: String = "..."
@export var icon: Texture2D
@export var stackable: bool = false
@export var max_stack: int = 1

# Modifiers
@export var modifiers: Array[Resource] = [] # Typed as Resource, usually WeaponModifier

func _validate_property(property: Dictionary):
    if property.name == "id" and id == "":
        # Ideally warn in editor, but runtime validation is ok
        pass
