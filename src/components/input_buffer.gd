class_name InputBuffer
extends Node

# Stores the last action pressed and the time it was pressed
var _last_action: String = ""
var _timestamp: int = 0
@export var buffer_window_ms: int = 150

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("attack"):
        _buffer_action("attack")
    elif event.is_action_pressed("dash"): # Assuming dash action exists
        _buffer_action("dash")

func _buffer_action(action: String) -> void:
    _last_action = action
    _timestamp = Time.get_ticks_msec()

func is_action_buffered(action: String) -> bool:
    if _last_action == action:
        if Time.get_ticks_msec() - _timestamp <= buffer_window_ms:
            return true
    return false

func consume_action(action: String) -> void:
    if _last_action == action:
        _last_action = ""
