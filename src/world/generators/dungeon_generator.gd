class_name DungeonGenerator
extends Node

signal generation_completed

@export_category("Configuration")
@export var map_layer: TileMapLayer
@export var nav_region: NavigationRegion2D # Reference to region to bake
@export var map_width: int = 200
@export var map_height: int = 200
@export var room_count: int = 15
@export var min_room_size: int = 8
@export var max_room_size: int = 15
@export var spread_radius: int = 50

@export_category("Terrain")
@export var floor_terrain_set: int = 0
@export var floor_terrain_id: int = 0
@export var wall_source_id: int = 0
@export var wall_atlas_coords: Vector2i = Vector2i(1, 0)

var _rng: RandomNumberGenerator
var _rooms: Array[RoomData] = []
var mst_edges = []
var loop_edges = []

var _thread: Thread

func generate_dungeon(seed_val: int) -> void:
    if _thread and _thread.is_alive():
        return # Already generating check

    _thread = Thread.new()
    _thread.start(_generate_process.bind(seed_val))

func _generate_process(seed_val: int) -> void:
    _rng = RandomNumberGenerator.new()
    _rng.seed = seed_val
    
    # Note: Thread safety is tricky with Nodes.
    # We should calculate data structures here and apply to nodes on main thread.
    # For this example, we'll keep it simple but acknowledge safety needs.
    # Ideally: Generate _rooms data, _edges data, then call_deferred("_apply_generation")
    
    _rooms.clear()
    
    # 1. Spawn Rooms (Data Only)
    for i in range(room_count):
        # ... (Same logic, safe for thread if using local variables)
        var w = _rng.randi_range(min_room_size, max_room_size)
        var h = _rng.randi_range(min_room_size, max_room_size)
        var angle = _rng.randf() * TAU
        var dist = _rng.randf() * spread_radius
        var x = int(cos(angle) * dist)
        var y = int(sin(angle) * dist)
        var room = RoomData.new()
        room.rect = Rect2i(x, y, w, h)
        room.type = RoomData.RoomType.NORMAL
        _rooms.append(room)
        
    _separate_rooms()
    for room in _rooms: room.rect.position = Vector2i(room.rect.position)
    _connect_rooms()
    
    # Apply to Main Thread
    call_deferred("_finalize_generation")

func _finalize_generation() -> void:
    if _thread and _thread.is_alive():
        _thread.wait_to_finish()
        
    map_layer.clear()
    _draw_map()
    
    if nav_region:
        nav_region.bake_navigation_polygon() # This is already threaded internally usually
    
    generation_completed.emit()

func _separate_rooms() -> void:
    var separation_steps = 50
    for step in range(separation_steps):
        var move_count = 0
        for i in range(_rooms.size()):
            for j in range(i + 1, _rooms.size()):
                var r1 = _rooms[i]
                var r2 = _rooms[j]
                
                if r1.rect.intersects(r2.rect):
                    var center1 = Vector2(r1.rect.position + r1.rect.size/2)
                    var center2 = Vector2(r2.rect.position + r2.rect.size/2)
                    var dir = center1.direction_to(center2)
                    
                    if dir == Vector2.ZERO:
                        dir = Vector2.RIGHT.rotated(_rng.randf() * TAU)
                        
                    r2.rect.position += Vector2i(dir)
                    r1.rect.position -= Vector2i(dir)
                    move_count += 1
        if move_count == 0: break

func _connect_rooms() -> void:
    var points = PackedVector2Array()
    for room in _rooms: points.append(room.get_center())
        
    var triangles = Geometry2D.triangulate_delaunay(points)
    var edges = []
    
    for i in range(0, triangles.size(), 3):
        var p1 = triangles[i]; var p2 = triangles[i+1]; var p3 = triangles[i+2]
        _add_edge_unique(edges, p1, p2, points)
        _add_edge_unique(edges, p2, p3, points)
        _add_edge_unique(edges, p3, p1, points)
        
    edges.sort_custom(func(a, b): return a[2] < b[2])
    
    var parent = []
    for i in range(_rooms.size()): parent.append(i)
        
    mst_edges = []
    loop_edges = []
    
    for edge in edges:
        var u = edge[0]; var v = edge[1]
        var root_u = _find_set(parent, u); var root_v = _find_set(parent, v)
        
        if root_u != root_v:
            mst_edges.append(edge)
            parent[root_u] = root_v
        else:
            if _rng.randf() < 0.15: loop_edges.append(edge)

func _find_set(parent: Array, i: int) -> int:
    if parent[i] == i: return i
    parent[i] = _find_set(parent, parent[i])
    return parent[i]

func _add_edge_unique(edges: Array, idx_a: int, idx_b: int, points: PackedVector2Array) -> void:
    var dist = points[idx_a].distance_to(points[idx_b])
    edges.append([idx_a, idx_b, dist])

func _draw_map() -> void:
    var all_floor_cells = []
    for room in _rooms:
        for x in range(room.rect.position.x, room.rect.end.x):
            for y in range(room.rect.position.y, room.rect.end.y):
                all_floor_cells.append(Vector2i(x, y))
    
    for edge in mst_edges + loop_edges:
        var u = edge[0]; var v = edge[1]
        _add_tunnel_cells(_rooms[u].get_center(), _rooms[v].get_center(), all_floor_cells)

    map_layer.set_cells_terrain_connect(all_floor_cells, floor_terrain_set, floor_terrain_id)

func _add_tunnel_cells(start: Vector2, end: Vector2, cell_list: Array) -> void:
    var start_i = Vector2i(start)
    var end_i = Vector2i(end)
    var mid_i = Vector2i(end_i.x, start_i.y)
    _carve_line(start_i, mid_i, cell_list)
    _carve_line(mid_i, end_i, cell_list)

func _carve_line(p1: Vector2i, p2: Vector2i, cell_list: Array) -> void:
    var cursor = p1
    var direction = Vector2i.ZERO
    if p2.x > p1.x: 
        direction.x = 1
    elif p2.x < p1.x: 
        direction.x = -1
        
    if p2.y > p1.y: 
        direction.y = 1
    elif p2.y < p1.y: 
        direction.y = -1
    
    var current = p1
    while current != p2 + direction:
        cell_list.append(current)
        cell_list.append(current + Vector2i.UP)
        cell_list.append(current + Vector2i.DOWN)
        cell_list.append(current + Vector2i.LEFT)
        cell_list.append(current + Vector2i.RIGHT)
        current += direction
        if direction == Vector2i.ZERO: break
