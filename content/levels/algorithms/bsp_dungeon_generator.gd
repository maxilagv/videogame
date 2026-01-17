class_name BSPDungeonGenerator
extends Node

@export var map_layer: TileMapLayer
@export var floor_source_id: int = 0
@export var wall_source_id: int = 0
@export var floor_atlas_coords: Vector2i = Vector2i(0, 0)
@export var wall_atlas_coords: Vector2i = Vector2i(1, 0)

@export var map_size: Vector2i = Vector2i(100, 100)
@export var min_room_size: int = 6
@export var split_iterations: int = 4

var _rooms: Array[Rect2i] = []

func generate() -> void:
    if not map_layer:
        push_error("TileMapLayer not assigned to generator")
        return
        
    map_layer.clear()
    _rooms.clear()
    
    var root_rect = Rect2i(0, 0, map_size.x, map_size.y)
    _split_rect(root_rect, split_iterations)
    
    _draw_rooms()
    _connect_rooms()
    _draw_walls()

func _split_rect(rect: Rect2i, iterations: int) -> void:
    if iterations == 0:
        _create_room(rect)
        return
        
    # Vertical or Horizontal split logic
    var split_vertically = randf() > 0.5
    if rect.size.x < min_room_size * 2:
        split_vertically = false
    elif rect.size.y < min_room_size * 2:
        split_vertically = true
        
    if split_vertically:
        var split_x = randi_range(min_room_size, rect.size.x - min_room_size)
        var rect1 = Rect2i(rect.position.x, rect.position.y, split_x, rect.size.y)
        var rect2 = Rect2i(rect.position.x + split_x, rect.position.y, rect.size.x - split_x, rect.size.y)
        _split_rect(rect1, iterations - 1)
        _split_rect(rect2, iterations - 1)
    else:
        var split_y = randi_range(min_room_size, rect.size.y - min_room_size)
        var rect1 = Rect2i(rect.position.x, rect.position.y, rect.size.x, split_y)
        var rect2 = Rect2i(rect.position.x, rect.position.y + split_y, rect.size.x, rect.size.y - split_y)
        _split_rect(rect1, iterations - 1)
        _split_rect(rect2, iterations - 1)

func _create_room(rect: Rect2i) -> void:
    # Create a room inside the partitioned space with some padding
    var width = randi_range(min_room_size - 2, rect.size.x - 2)
    var height = randi_range(min_room_size - 2, rect.size.y - 2)
    var x = rect.position.x + randi_range(1, rect.size.x - width - 1)
    var y = rect.position.y + randi_range(1, rect.size.y - height - 1)
    
    var room = Rect2i(x, y, width, height)
    _rooms.append(room)

func _draw_rooms() -> void:
    for room in _rooms:
        for x in range(room.position.x, room.end.x):
            for y in range(room.position.y, room.end.y):
                map_layer.set_cell(Vector2i(x, y), floor_source_id, floor_atlas_coords)

func _connect_rooms() -> void:
    # Simple strategy: Connect each room to the previous one in the list
    # A proper BSP connector would connect sibling nodes
    for i in range(_rooms.size() - 1):
        var room_a = _rooms[i]
        var room_b = _rooms[i + 1]
        _create_corridor(room_a.get_center(), room_b.get_center())

func _create_corridor(start: Vector2i, end: Vector2i) -> void:
    var current = start
    while current.x != end.x:
        map_layer.set_cell(current, floor_source_id, floor_atlas_coords)
        current.x += 1 if end.x > current.x else -1
        
    while current.y != end.y:
        map_layer.set_cell(current, floor_source_id, floor_atlas_coords)
        current.y += 1 if end.y > current.y else -1

func _draw_walls() -> void:
    # Iterate all used cells and place walls around them if empty
    var used_cells = map_layer.get_used_cells()
    var wall_positions = []
    
    for cell_pos in used_cells:
        for neighbor in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
            var check_pos = cell_pos + neighbor
            if map_layer.get_cell_source_id(check_pos) == -1: # Empty
                if not wall_positions.has(check_pos):
                    wall_positions.append(check_pos)
                    
    for wall_pos in wall_positions:
        map_layer.set_cell(wall_pos, wall_source_id, wall_atlas_coords)
