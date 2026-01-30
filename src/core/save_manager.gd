extends Node

const SAVE_PATH = "user://savegame.json"
const PASS = "encryption_pass" # In real prod, obfuscate or use binary

func save_game(player: Node) -> void:
    var data = {
        "version": "1.0",
        "timestamp": Time.get_unix_time_from_system(),
        "player": {
             "position_x": player.global_position.x,
             "position_y": player.global_position.y,
             "health": 100,
             "max_health": 100,
             "inventory": []
        }
    }
    
    # Extract Component Data
    var health = player.get_node_or_null("HealthComponent")
    if health:
        data.player.health = health.current_health
        data.player.max_health = health.max_health
        
    var inventory = player.get_node_or_null("InventoryComponent")
    if inventory:
        for item in inventory.items:
            if item is ItemData:
                data.player.inventory.append(item.id) # Save ID only

    var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
    else:
        push_error("Failed to save game.")

func load_game(player: Node) -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
        
    var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
    var content = file.get_as_text()
    var data = JSON.parse_string(content)
    
    if data == null:
        push_error("Save file corrupted.")
        return false
        
    # Apply Data
    player.global_position = Vector2(data.player.position_x, data.player.position_y)
    
    var health = player.get_node_or_null("HealthComponent")
    if health:
        health.max_health = data.player.max_health
        health.current_health = data.player.health
        health.health_changed.emit(health.current_health, health.max_health)
        
    var inventory = player.get_node_or_null("InventoryComponent")
    if inventory:
        inventory.items.clear()
        for item_id in data.player.inventory:
            var item_res = ItemDatabase.get_item(item_id)
            if item_res:
                inventory.add_item(item_res)
                
    return true
