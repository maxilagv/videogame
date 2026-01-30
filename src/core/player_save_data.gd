class_name PlayerSaveData
extends Resource

@export var current_health: int
@export var max_health: int
@export var position: Vector2
@export var level_index: int = 1
@export var inventory_items: Array[Resource] = [] # Array of ItemData resources
# Note: For complex save systems, we might save Item IDs instead of Resources if they are static.
# But Godot Resources can be saved directly if "resource_local_to_scene" is handled or if they are unique instances.
