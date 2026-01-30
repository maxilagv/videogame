class_name StatusEffectManager
extends Node

# Dictionary to store active effects: { "poison": duration_left }
var active_effects: Dictionary = {}

func apply_effect(effect_name: String, duration: float) -> void:
    active_effects[effect_name] = duration
    # Logic to apply effect immediately if needed (e.g. speed down)

func _process(delta: float) -> void:
    var keys_to_remove = []
    
    for effect in active_effects.keys():
        active_effects[effect] -= delta
        if active_effects[effect] <= 0:
            keys_to_remove.append(effect)
            
    for k in keys_to_remove:
        remove_effect(k)

func remove_effect(effect_name: String) -> void:
    if active_effects.has(effect_name):
        active_effects.erase(effect_name)
        # Logic to revert effect (e.g. restore speed)

func has_effect(effect_name: String) -> bool:
    return active_effects.has(effect_name)
