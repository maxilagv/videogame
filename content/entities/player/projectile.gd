class_name Projectile
extends Node2D

@export var speed: float = 600.0
@export var lifetime: float = 5.0
@export var hitbox_component: HitboxComponent

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
    get_tree().create_timer(lifetime).timeout.connect(queue_free)
    
    if not hitbox_component:
        hitbox_component = get_node_or_null("HitboxComponent")
        
    if hitbox_component:
        # If the projectile hits something damageable (Hurtbox), it usually should destroy itself
        # unless it's piercing. 
        # HitboxComponent usually doesn't emit "hit", but we can connect to its area_entered if we want
        # logic here.
        hitbox_component.area_entered.connect(_on_hit)

func _physics_process(delta: float) -> void:
    position += direction * speed * delta

func _on_hit(area: Area2D) -> void:
    if area is HurtboxComponent:
        queue_free() # Destroy on impact
