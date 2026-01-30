class_name HurtboxComponent
extends Area2D

signal hit_received(hitbox: HitboxComponent)

func _ready() -> void:
    # Monitorable is false (usually), Monitoring is true to detect Hitboxes
    monitorable = false
    monitoring = true
    collision_layer = 0
    collision_mask = 0 # To be set by logic or editor
    
    area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
    if area is HitboxComponent:
        var hitbox = area as HitboxComponent
        hit_received.emit(hitbox)
