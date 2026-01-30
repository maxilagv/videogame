class_name InventoryController
extends Control

# View References
@export var grid_container: GridContainer

# Model Reference (Injected or fetched)
var inventory_component: InventoryComponent

func initialize(inventory: InventoryComponent) -> void:
    inventory_component = inventory
    inventory_component.inventory_changed.connect(_on_inventory_changed)
    _refresh_view()

func _on_inventory_changed() -> void:
    _refresh_view()

func _refresh_view() -> void:
    # Clear current
    for child in grid_container.get_children():
        child.queue_free()
        
    # Rebuild from Model
    for item in inventory_component.items:
        var slot = Button.new() # Placeholder for Slot UI
        slot.text = item.name
        slot.icon = item.icon
        grid_container.add_child(slot)
