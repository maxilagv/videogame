class_name PlayerDash
extends PlayerState

@export var dash_speed: float = 800.0
@export var dash_duration: float = 0.2

var _timer: float = 0.0
var _dash_vector: Vector2

func enter() -> void:
    super.enter()
    _timer = dash_duration
    
    # Dash towards movement input or mouse if no input
    var input = get_movement_input()
    if input != Vector2.ZERO:
        _dash_vector = input.normalized()
    else:
        # Dash forward (mouse direction)
        _dash_vector = Vector2.RIGHT.rotated(player.rotation)
        
    if player.has_node("HealthComponent"):
        player.health_component.start_invulnerability()

func physics_update(delta: float) -> void:
    _timer -= delta
    
    player.velocity = _dash_vector * dash_speed
    player.move_and_slide()
    
    if _timer <= 0:
        transitioned.emit(self, "Idle") # Return to idle, let Idle decide if we should Move
