class_name InventoryComponent
extends Node

signal inventory_changed

@export var capacity: int = 20
var items: Array[ItemData] = []
var active_modifiers: Array[WeaponModifier] = []

func add_item(item: ItemData) -> bool:
    if items.size() >= capacity:
        return false
        
    items.append(item)
    
    # Apply modifiers if present
    for mod in item.modifiers:
        active_modifiers.append(mod)
        
    item.on_pickup(get_parent())
    inventory_changed.emit()
    return true

func remove_item(item_index: int) -> void:
    if item_index < 0 or item_index >= items.size():
        return
        
    var item = items[item_index]
    
    # Remove modifiers
    for mod in item.modifiers:
        active_modifiers.erase(mod)
        
    items.remove_at(item_index)
    inventory_changed.emit()

func get_active_modifiers() -> Array[WeaponModifier]:
    return active_modifiers
