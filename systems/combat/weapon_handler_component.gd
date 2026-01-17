class_name WeaponHandlerComponent
extends Node

@export var weapon_config: WeaponConfig
@export var projectile_scene: PackedScene 

var can_shoot: bool = true
var cooldown_timer: Timer

func _ready() -> void:
    cooldown_timer = Timer.new()
    cooldown_timer.one_shot = true
    cooldown_timer.timeout.connect(_on_cooldown_finished)
    add_child(cooldown_timer)

func shoot(origin: Vector2, direction: Vector2) -> void:
    if not can_shoot or not weapon_config or not projectile_scene:
        return
        
    _spawn_projectile(origin, direction)
    
    can_shoot = false
    cooldown_timer.start(weapon_config.fire_rate)

func _spawn_projectile(origin: Vector2, direction: Vector2) -> void:
    var projectile = projectile_scene.instantiate() as Projectile
    if not projectile:
        return
        
    projectile.position = origin
    projectile.direction = direction
    projectile.speed = weapon_config.projectile_speed
    
    # Configure damage if projectile has a HitboxComponent
    var hitbox = projectile.get_node_or_null("HitboxComponent")
    if hitbox:
         hitbox.damage = weapon_config.damage

    # Add to specific layer in the main scene (usually "Projectiles" node in World)
    # We need a reference to the world or add to root.
    # Using get_tree().current_scene might work but usually Level is better.
    get_tree().root.add_child(projectile)

func _on_cooldown_finished() -> void:
    can_shoot = true
