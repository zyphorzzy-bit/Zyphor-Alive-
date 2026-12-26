extends Node
class_name PlayerInventory
signal inventory_changed(items: Dictionary, used_slots: int, max_slots: int)
signal item_added(item_id: String, amount: int)
signal item_removed(item_id: String, amount: int)
@export_range(1, 200) var max_slots := 24
@export var default_stack_limit := 10
var items: Dictionary = {}
var item_stack_limits: Dictionary = {}

func _ready() -> void:
    _publish()

func register_item(item_id: String, stack_limit: int) -> void:
    var key := item_id.strip_edges().to_lower()
    if not key.is_empty():
        item_stack_limits[key] = maxi(1, stack_limit)

func add_item(item_id: String, amount: int = 1) -> int:
    var key := item_id.strip_edges().to_lower()
    if key.is_empty() or amount <= 0:
        return amount
    var limit: int = int(item_stack_limits.get(key, default_stack_limit))
    var remaining := amount
    var current: int = int(items.get(key, 0))
    var remainder := current % limit
    if remainder > 0:
        var accepted := mini(remaining, limit - remainder)
        items[key] = current + accepted
        remaining -= accepted
    while remaining > 0 and _used_slots() < max_slots:
        var stack := mini(remaining, limit)
        items[key] = int(items.get(key, 0)) + stack
        remaining -= stack
    var added := amount - remaining
    if added > 0:
        item_added.emit(key, added)
        _publish()
    return remaining

func remove_item(item_id: String, amount: int = 1) -> bool:
    var key := item_id.strip_edges().to_lower()
    if amount <= 0 or int(items.get(key, 0)) < amount:
        return false
    var left: int = int(items[key]) - amount
    if left == 0:
        items.erase(key)
    else:
        items[key] = left
    item_removed.emit(key, amount)
    _publish()
    return true

func has_item(item_id: String, amount: int = 1) -> bool:
    return int(items.get(item_id.strip_edges().to_lower(), 0)) >= amount

func get_amount(item_id: String) -> int:
    return int(items.get(item_id.strip_edges().to_lower(), 0))

func _used_slots() -> int:
    var total := 0
    for key in items:
        var limit: int = int(item_stack_limits.get(key, default_stack_limit))
        total += int(ceil(float(items[key]) / float(limit)))
    return total

func _publish() -> void:
    inventory_changed.emit(items.duplicate(true), _used_slots(), max_slots)
