extends Node

# Global Signal Bus
# Decouples systems by allowing them to emit/connect without knowing about each other.

# --- Game Flow ---
signal game_paused(is_paused: bool)
signal game_over

# --- Player ---
signal player_health_changed(current_hp: int, max_hp: int)
signal player_died
signal player_level_up(new_level: int)

# --- Combat ---
signal enemy_died(enemy_type: String, position: Vector2)
signal boss_spawned(boss_name: String)
signal boss_defeated(boss_name: String)

# --- Inventory & Items ---
signal item_picked_up(item_data: Resource)
signal inventory_updated # Simplified signal for UI update

# --- World & Level ---
signal level_completed(level_index: int)
signal room_entered(room_type: String)
