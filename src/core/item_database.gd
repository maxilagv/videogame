extends Node

# Dictionary: String (ID) -> ItemData
var _item_database: Dictionary = {}

func _ready() -> void:
    _load_all_items("res://src/items/")

func get_item(id: String) -> ItemData:
    if _item_database.has(id):
        return _item_database[id]
    push_error("Item ID not found in database: %s" % id)
    return null

func _load_all_items(path: String) -> void:
    var dir = DirAccess.open(path)
    if dir:
        dir.list_dir_begin()
        var file_name = dir.get_next()
        while file_name != "":
            if dir.current_is_dir():
                if file_name != "." and file_name != "..":
                    _load_all_items(path + "/" + file_name)
            else:
                if file_name.ends_with(".tres"):
                    var item = load(path + "/" + file_name) as ItemData
                    if item and item.id != "":
                        if _item_database.has(item.id):
                            push_error("Duplicate Item ID found: %s" % item.id)
                        else:
                            _item_database[item.id] = item
            file_name = dir.get_next()
