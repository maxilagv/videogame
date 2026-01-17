class_name WeaponConfig
extends Resource

@export var weapon_name: String = "Basic Wand"
@export var damage: int = 10
@export var fire_rate: float = 0.5 # Seconds between shots
@export var projectile_speed: float = 600.0
@export var projectile_count: int = 1
@export var spread_degrees: float = 0.0
@export var range_modifier: float = 1.0

# Could store a PackedScene reference here or handle it in the handler
# @export var projectile_scene: PackedScene 
