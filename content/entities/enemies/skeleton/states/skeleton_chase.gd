extends State

@export var chase_speed_multiplier: float = 1.0
var enemy: SkeletonEnemy

func enter() -> void:
    enemy = owner as SkeletonEnemy

func physics_update(delta: float) -> void:
    if not enemy.target:
        transitioned.emit(self, "Idle")
        return
        
    var direction = (enemy.target.global_position - enemy.global_position).normalized()
    var distance = enemy.global_position.distance_to(enemy.target.global_position)
    
    if distance < 40.0: # Attack range
        transitioned.emit(self, "Attack")
        return
        
    if enemy.velocity_component:
        enemy.velocity_component.accelerate_to_velocity(direction, delta) # Modifiers needed for speed
