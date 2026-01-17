class_name SkeletonEnemy
extends CharacterBody2D

@onready var state_machine: StateMachine = $StateMachine
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var health_component: HealthComponent = $HealthComponent

# AI Blackboard
var target: Node2D

func _ready() -> void:
    # Auto-acquire player as target (simple implementation)
    # In a real game, this would be done by an AggroArea or PerceptionComponent
    var players = get_tree().get_nodes_in_group("player")
    if players.size() > 0:
        target = players[0]
        
    if health_component:
        health_component.died.connect(_on_death)

func _on_death() -> void:
    queue_free()
