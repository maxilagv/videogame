extends State

var enemy: SkeletonEnemy
var attack_timer: float = 0.0

func enter() -> void:
    enemy = owner as SkeletonEnemy
    attack_timer = 0.5 # Pre-attack delay

func physics_update(delta: float) -> void:
    attack_timer -= delta
    if attack_timer <= 0:
        _perform_attack()
        transitioned.emit(self, "Chase") # Go back to chase after attack

func _perform_attack() -> void:
    # Logic to deal damage via Hitbox enable/disable or direct call
    print("Skeleton attacks!")
    # Ideally: Access HitboxComponent and enable it briefly
