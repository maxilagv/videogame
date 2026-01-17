class_name PlayerController
extends CharacterBody2D

@export var velocity_component: VelocityComponent
@export var health_component: HealthComponent
@export var weapon_handler: WeaponHandlerComponent

func _ready() -> void:
    # Auto-wire components if they exist as children
    if not velocity_component:
        velocity_component = get_node_or_null("VelocityComponent")
    if not health_component:
        health_component = get_node_or_null("HealthComponent")
    if not weapon_handler:
        weapon_handler = get_node_or_null("WeaponHandlerComponent")
        
    if health_component:
        health_component.died.connect(_on_death)

func _physics_process(delta: float) -> void:
    if not velocity_component:
        return
        
    var movement_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    
    if movement_vector != Vector2.ZERO:
        velocity_component.accelerate_to_velocity(movement_vector, delta)
    else:
        velocity_component.decelerate(delta)

    # Aiming (Rotation towards mouse)
    var mouse_pos = get_global_mouse_position()
    look_at(mouse_pos)
    
    # Shooting
    if Input.is_action_pressed("attack"):
        _attempt_shoot()

func _attempt_shoot() -> void:
    if weapon_handler:
        weapon_handler.shoot(global_position, Vector2.RIGHT.rotated(rotation))

func _on_death() -> void:
    GameManager.trigger_game_over()
