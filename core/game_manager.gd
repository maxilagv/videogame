extends Node

# Global Game State Management
enum GameState { MENUS, PLAYING, PAUSED, GAME_OVER }

var current_state: GameState = GameState.MENUS
var is_paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # This node must run even when paused

func change_state(new_state: GameState) -> void:
	current_state = new_state
	match current_state:
		GameState.MENUS:
			get_tree().paused = false
		GameState.PLAYING:
			get_tree().paused = false
		GameState.PAUSED:
			get_tree().paused = true
		GameState.GAME_OVER:
			get_tree().paused = true # Stop world, keep UI active
			EventBus.game_over.emit()

func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)
		EventBus.game_paused.emit(true)
	elif current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)
		EventBus.game_paused.emit(false)

func trigger_game_over() -> void:
	if current_state != GameState.GAME_OVER:
		change_state(GameState.GAME_OVER)
