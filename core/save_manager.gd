extends Node

const SAVE_PATH = "user://savegame.tres"

func save_game(player: Node) -> void:
    var save_data = PlayerSaveData.new()
    
    # Extract data from player
    var health = player.get_node_or_null("HealthComponent")
    if health:
        save_data.current_health = health.current_health
        save_data.max_health = health.max_health
        
    save_data.position = player.global_position
    
    # Extract inventory
    var inventory = player.get_node_or_null("InventoryComponent")
    if inventory:
        save_data.inventory_items = inventory.items.duplicate() # Shallow copy of resources
        
    # Save to disk
    var error = ResourceSaver.save(save_data, SAVE_PATH)
    if error != OK:
        push_error("Failed to save game: %s" % error)

func load_game(player: Node) -> bool:
    if not ResourceLoader.exists(SAVE_PATH):
        return false
        
    var save_data = ResourceLoader.load(SAVE_PATH) as PlayerSaveData
    if not save_data:
        return false
        
    # Apply data to player
    player.global_position = save_data.position
    
    var health = player.get_node_or_null("HealthComponent")
    if health:
        health.max_health = save_data.max_health
        health.current_health = save_data.current_health
        # Emit change signal manually if needed, or rely on setters
        health.health_changed.emit(health.current_health, health.max_health)
        
    var inventory = player.get_node_or_null("InventoryComponent")
    if inventory:
        inventory.items = save_data.inventory_items.duplicate()
        # TODO: Re-apply modifiers from items
        
    return true
