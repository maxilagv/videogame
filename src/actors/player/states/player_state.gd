class_name PlayerState
extends State

var player: PlayerController

func enter() -> void:
    player = owner as PlayerController

# Helper to check movement input
func get_movement_input() -> Vector2:
    return Input.get_vector("move_left", "move_right", "move_up", "move_down")
