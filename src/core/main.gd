extends Node2D

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var dungeon_generator: DungeonGenerator = $DungeonGenerator

func _ready() -> void:
    # Set darkness
    if canvas_modulate:
        canvas_modulate.color = Color(0.1, 0.1, 0.1, 1.0) # Very dark
        
    # Start generation
    if dungeon_generator:
        dungeon_generator.generate_dungeon(randi())
