class_name BlindJailerBoss
extends CharacterBody2D

signal phase_changed(new_phase: int)

@export var max_health: int = 1000
var current_health: int

enum Phase { PHASE_1, PHASE_2 }
var current_phase: Phase = Phase.PHASE_1

@onready var state_machine: StateMachine = $StateMachine

func _ready() -> void:
    current_health = max_health
    # Connect signals from HealthComponent if present
    var health_comp = get_node_or_null("HealthComponent")
    if health_comp:
        health_comp.health_changed.connect(_on_health_changed)

func _on_health_changed(hp: int, max_hp: int) -> void:
    current_health = hp
    if current_phase == Phase.PHASE_1 and current_health < max_health * 0.5:
        _transition_to_phase_2()

func _transition_to_phase_2() -> void:
    current_phase = Phase.PHASE_2
    phase_changed.emit(2)
    print("Blind Jailer enters Phase 2!")
    # Logic to change state, e.g., trigger "Stunned" then "Smash"
    # state_machine.transition_to("Stunned")
