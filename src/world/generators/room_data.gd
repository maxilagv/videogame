class_name RoomData
extends Resource

enum RoomType { NORMAL, START, BOSS, TREASURE, SHOP }

@export var type: RoomType = RoomType.NORMAL
@export var rect: Rect2i
@export var connections: Array[int] = [] # Indices of connected rooms

# Helper to get center for Delaunay
func get_center() -> Vector2:
	return Vector2(rect.position + rect.size / 2)
