class_name ObjectPool
extends Node

@export var scene_to_pool: PackedScene
@export var pool_size: int = 100

var _pool: Array[Node] = []
var _index: int = 0

func _ready() -> void:
    if not scene_to_pool:
        push_error("ObjectPool: No scene assigned.")
        return
        
    for i in range(pool_size):
        var instance = scene_to_pool.instantiate()
        instance.visible = false
        instance.process_mode = Node.PROCESS_MODE_DISABLED
        _pool.append(instance)
        add_child(instance) # Add to scene tree, usually as child of pool

func get_next_available() -> Node:
    # Round-robin Strategy (Simplest)
    # A true "available" check might loop fully, but for projectiles RR is usually fast enough 
    # and acceptable if pool is large enough.
    var obj = _pool[_index]
    
    # Optional: Check if it's actually free? 
    # If we overwrite a live bullet, it just teleports. In bullet hell, that's better than lag.
    
    _index = (_index + 1) % pool_size
    
    obj.visible = true
    obj.process_mode = Node.PROCESS_MODE_INHERIT
    return obj
