class_name HealthComponent
extends Node

signal health_changed(current_hp: int, max_hp: int)
signal damage_received(amount: int, source: Node)
signal died

@export var max_health: int = 100
@export var has_invulnerability: bool = true
@export var invulnerability_time: float = 0.5

var current_health: int
var _is_invulnerable: bool = false
var _invulnerability_timer: Timer

func _ready() -> void:
    current_health = max_health
    
    if has_invulnerability:
        _invulnerability_timer = Timer.new()
        _invulnerability_timer.one_shot = true
        _invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
        add_child(_invulnerability_timer)
    
    # Defer initial signal to ensure UI is ready
    call_deferred("emit_signal", "health_changed", current_health, max_health)

func damage(amount: int, source: Node = null) -> void:
    if current_health <= 0 or _is_invulnerable:
        return
        
    current_health = max(0, current_health - amount)
    health_changed.emit(current_health, max_health)
    damage_received.emit(amount, source)
    
    if current_health == 0:
        died.emit()
    elif has_invulnerability:
        start_invulnerability()

func heal(amount: int) -> void:
    if current_health <= 0: # Dead things stay dead usually
        return
        
    current_health = min(max_health, current_health + amount)
    health_changed.emit(current_health, max_health)

func start_invulnerability() -> void:
    if not has_invulnerability: return
    _is_invulnerable = true
    _invulnerability_timer.start(invulnerability_time)

func _on_invulnerability_timeout() -> void:
    _is_invulnerable = false
