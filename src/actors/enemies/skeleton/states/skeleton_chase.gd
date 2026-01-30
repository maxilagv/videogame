class_name SkeletonChase
extends State

@export var chase_speed: float = 100.0
var enemy: SkeletonEnemy
var _repath_timer: float = 0.0

func enter() -> void:
    enemy = owner as SkeletonEnemy

func physics_update(delta: float) -> void:
    if not enemy.target:
        transitioned.emit(self, "Idle")
        return
        
    var distance_to_target = enemy.global_position.distance_to(enemy.target.global_position)
    if distance_to_target < 40.0:
        transitioned.emit(self, "Attack")
        return

    # Pathfinding Logic
    if enemy.nav_agent:
        _repath_timer -= delta
        if _repath_timer <= 0:
            enemy.nav_agent.target_position = enemy.target.global_position
            _repath_timer = 0.2 # Repath every 0.2s
            
        var next_path_pos = enemy.nav_agent.get_next_path_position()
        var new_velocity = enemy.global_position.direction_to(next_path_pos) * chase_speed
        
        if enemy.nav_agent.avoidance_enabled:
            enemy.nav_agent.velocity = new_velocity
        else:
             # Direct movement if no avoidance
             enemy.velocity_component.accelerate_to_velocity(enemy.global_position.direction_to(next_path_pos), delta)
    else:
        # Fallback to direct line
        var dir = (enemy.target.global_position - enemy.global_position).normalized()
        enemy.velocity_component.accelerate_to_velocity(dir, delta)
