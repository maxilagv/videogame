class_name HurtboxComponent
extends Area2D

@export var health_component: HealthComponent

func _ready() -> void:
	# Hurtbox monitors being entered by Hitboxes
	if not health_component:
		push_warning("Hurtbox has no HealthComponent assigned!")
	
	connect("area_entered", _on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HitboxComponent:
		var hitbox = area as HitboxComponent
		if health_component:
			health_component.damage(hitbox.damage, hitbox.owner)
			# Handle knockback here if needed, or emit signal
