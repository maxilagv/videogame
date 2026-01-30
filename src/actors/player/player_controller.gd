class_name PlayerController
extends CharacterBody2D

@export_category("Components")
@export var health_component: HealthComponent
@export var velocity_component: VelocityComponent
@export var hurtbox_component: HurtboxComponent
@export var weapon_handler: WeaponHandlerComponent
@export var status_manager: StatusEffectManager
@export var input_buffer: InputBuffer
@export var state_machine: StateMachine

func _ready() -> void:
    _initialize_components()
    _setup_state_machine()

func _initialize_components() -> void:
    if not health_component: health_component = get_node_or_null("HealthComponent")
    if not velocity_component: velocity_component = get_node_or_null("VelocityComponent")
    if not hurtbox_component: hurtbox_component = get_node_or_null("HurtboxComponent")
    if not weapon_handler: weapon_handler = get_node_or_null("WeaponHandlerComponent")
    if not status_manager: status_manager = get_node_or_null("StatusEffectManager")
    if not input_buffer: input_buffer = get_node_or_null("InputBuffer")
    if not state_machine: state_machine = get_node_or_null("StateMachine")

    # Wire Signals
    if hurtbox_component and health_component:
        hurtbox_component.hit_received.connect(_on_hurtbox_hit)
        
    if health_component:
        health_component.died.connect(_on_death)

func _setup_state_machine() -> void:
    if not state_machine:
        push_warning("StateMachine not found on Player! Creating default.")
        state_machine = StateMachine.new()
        state_machine.name = "StateMachine"
        add_child(state_machine)
        
        # Add States dynamically if missing
        var idle = PlayerIdle.new(); idle.name = "Idle"; state_machine.add_child(idle)
        var move = PlayerMove.new(); move.name = "Move"; state_machine.add_child(move)
        var dash = PlayerDash.new(); dash.name = "Dash"; state_machine.add_child(dash)
        var attack = PlayerAttack.new(); attack.name = "Attack"; state_machine.add_child(attack)
        
        state_machine.initial_state = idle

func _physics_process(delta: float) -> void:
    # Logic is now handled by StateMachine's _physics_process (via states)
    # But checking for inputs to populate buffer happens here if buffer is on Node
    pass

func _on_hurtbox_hit(hitbox: HitboxComponent) -> void:
    if health_component:
        health_component.damage(hitbox.damage, hitbox.owner)
        if velocity_component and hitbox.knockback_force > 0:
            var dir = (global_position - hitbox.global_position).normalized()
            velocity_component.apply_knockback(dir * hitbox.knockback_force)

func _on_death() -> void:
    set_physics_process(false)
    state_machine.set_process(false)
    state_machine.set_physics_process(false)
    GameManager.trigger_game_over()
