class_name SkeletonEnemy
extends CharacterBody2D

@export_category("Components")
@export var health_component: HealthComponent
@export var velocity_component: VelocityComponent
@export var hurtbox_component: HurtboxComponent
@export var status_manager: StatusEffectManager
@export var state_machine: StateMachine

# AI Components
@export var nav_agent: NavigationAgent2D

# AI Blackboard
var target: Node2D

func _ready() -> void:
    _initialize_components()
    _find_target()

func _initialize_components() -> void:
    if not health_component: health_component = get_node_or_null("HealthComponent")
    if not velocity_component: velocity_component = get_node_or_null("VelocityComponent")
    if not hurtbox_component: hurtbox_component = get_node_or_null("HurtboxComponent")
    if not status_manager: status_manager = get_node_or_null("StatusEffectManager")
    if not state_machine: state_machine = get_node_or_null("StateMachine")
    if not nav_agent: nav_agent = get_node_or_null("NavigationAgent2D")
    
    # Optimization: Visibility Enabler
    if not has_node("VisibilityEnabler2D"):
        var vis = VisibilityEnabler2D.new()
        vis.process_parent = true
        vis.physics_process_parent = true
        vis.name = "VisibilityEnabler2D"
        add_child(vis)
    
    # Navigation Agent Setup
    if not nav_agent:
        nav_agent = NavigationAgent2D.new()
        nav_agent.path_desired_distance = 10.0
        nav_agent.target_desired_distance = 10.0
        nav_agent.avoidance_enabled = true
        add_child(nav_agent)
        
    nav_agent.velocity_computed.connect(_on_nav_velocity_computed)

    # Wire Signals
    if hurtbox_component and health_component:
        hurtbox_component.hit_received.connect(_on_hurtbox_hit)
        
    if health_component:
        health_component.died.connect(_on_death)

func _find_target() -> void:
    var players = get_tree().get_nodes_in_group("player")
    if players.size() > 0:
        target = players[0]

func _on_hurtbox_hit(hitbox: HitboxComponent) -> void:
    if health_component:
        health_component.damage(hitbox.damage, hitbox.owner)
        if velocity_component and hitbox.knockback_force > 0:
            var dir = (global_position - hitbox.global_position).normalized()
            velocity_component.apply_knockback(dir * hitbox.knockback_force)

func _on_nav_velocity_computed(safe_velocity: Vector2) -> void:
    # Callback from NavigationAgent2D when avoidance is calculated
    # We pass this to our VelocityComponent to actually move
    # Note: accelerate_to_velocity typically takes a direction. We might need to adjust logic.
    # Safe velocity is the actual VELOCITY vector desired.
    # Our component accelerates TOWARDS a target velocity.
    
    # Simple hack: use direction of safe_velocity
    if safe_velocity != Vector2.ZERO:
        velocity_component.accelerate_to_velocity(safe_velocity.normalized(), 1.0/60.0) # Delta approximation or pass strictly
    else:
        velocity_component.decelerate(1.0/60.0)

func _on_death() -> void:
    set_physics_process(false)
    collision_layer = 0
    queue_free()
