class_name PlayerMove
extends PlayerState

func update(delta: float) -> void:
    if player.input_buffer.is_action_buffered("attack"):
        player.input_buffer.consume_action("attack")
        transitioned.emit(self, "Attack")
        return
    
    if player.input_buffer.is_action_buffered("dash"):
        player.input_buffer.consume_action("dash")
        transitioned.emit(self, "Dash")
        return
    
    var input = get_movement_input()
    if input == Vector2.ZERO:
        transitioned.emit(self, "Idle")
        return
    
    player.velocity_component.accelerate_to_velocity(input, delta)
    player.move_and_slide() # Or rely on component's move() if it calls it, but we use component to calc velocity
    
    # Face mouse
    player.look_at(player.get_global_mouse_position())
