class_name BulletSpawner
extends Node2D

@export var object_pool: ObjectPool

func fire_pattern_spiral(start_angle: float, count: int, speed: float, angular_speed: float) -> void:
    for i in range(count):
        var bullet = object_pool.get_next_available() as Projectile
        if not bullet: continue
        
        var angle = start_angle + (i * angular_speed)
        var direction = Vector2(cos(angle), sin(angle))
        
        bullet.global_position = global_position
        bullet.direction = direction
        bullet.speed = speed
        bullet.lifetime = 5.0 # Reset lifetime logic if needed

func fire_shotgun(target_dir: Vector2, count: int, spread_deg: float, speed: float) -> void:
    var start_angle = target_dir.angle() - deg_to_rad(spread_deg / 2)
    var step = deg_to_rad(spread_deg) / (count - 1) if count > 1 else 0
    
    for i in range(count):
        var bullet = object_pool.get_next_available() as Projectile
        if not bullet: continue
        
        var angle = start_angle + (i * step)
        var direction = Vector2(cos(angle), sin(angle))
        
        bullet.global_position = global_position
        bullet.direction = direction
        bullet.speed = speed
