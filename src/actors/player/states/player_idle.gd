class_name PlayerIdle
extends PlayerState

func update(delta: float) -> void:
    # 1. Check for buffered actions (Attack/Dash)
    if player.input_buffer.is_action_buffered("attack"):
        player.input_buffer.consume_action("attack")
        transitioned.emit(self, "Attack")
        return
        
    if player.input_buffer.is_action_buffered("dash"):
        player.input_buffer.consume_action("dash")
        transitioned.emit(self, "Dash")
        return

    # 2. Check Movement
    var input = get_movement_input()
    if input != Vector2.ZERO:
        transitioned.emit(self, "Move")
        return
    
    # Decenerate if still moving
    player.velocity_component.decelerate(delta)
