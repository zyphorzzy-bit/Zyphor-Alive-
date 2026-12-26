extends Node
class_name PlayerInventory

signal inventory_changed(items: Dictionary, used_slots: int, max_slots: int)
signal item_added(item_id: String, amount: int)
signal item_removed(item_id: String, amount: int)

@export_range(1, 200) var max_slots: int = 24
## Cada unidade ocupa um espaço nesta primeira versão; pilhas têm limite por item.
@export var default_stack_limit: int = 10

var items: Dictionary = {}
var item_stack_limits: Dictionary = {}

func _ready() -> void:
    _publish()

func register_item(item_id: String, stack_limit: int) -> void:
    var clean_id := item_id.strip_edges().to_lower()
    if clean_id.is_empty():
        return
    item_stack_limits[clean_id] = maxi(1, stack_limit)

func add_item(item_id: String, amount: int = 1) -> int:
    var clean_id := item_id.strip_edges().to_lower()
    if clean_id.is_empty() or amount <= 0:
        return amount
    var remaining := amount
    var limit: int = int(item_stack_limits.get(clean_id, default_stack_limit))
    var current: int = int(items.get(clean_id, 0))
    var capacity := max_slots - _used_slots()
    var can_add := mini(remaining, capacity)
    if can_add <= 0:
        return remaining
    var accepted := mini(can_add, limit - (current % limit))
    if accepted > 0:
        items[clean_id] = current + accepted
        remaining -= accepted
    while remaining > 0 and _used_slots() < max_slots:
        var stack_amount := mini(remaining, limit)
        items[clean_id] = int(items.get(clean_id, 0)) + stack_amount
        remaining -= stack_amount
    item_added.emit(clean_id, amount - remaining)
    _publish()
    return remaining

func remove_item(item_id: String, amount: int = 1) -> bool:
    var clean_id := item_id.strip_edges().to_lower()
    if amount <= 0 or int(items.get(clean_id, 0)) < amount:
        return false
    var left: int = int(items[clean_id]) - amount
    if left == 0:
        items.erase(clean_id)
    else:
        items[clean_id] = left
    item_removed.emit(clean_id, amount)
    _publish()
    return true

func has_item(item_id: String, amount: int = 1) -> bool:
    return int(items.get(item_id.strip_edges().to_lower(), 0)) >= amount

func get_amount(item_id: String) -> int:
    return int(items.get(item_id.strip_edges().to_lower(), 0))

func _used_slots() -> int:
    var total := 0
    for item_id in items:
        var limit: int = int(item_stack_limits.get(item_id, default_stack_limit))
        total += int(ceil(float(items[item_id]) / float(limit)))
    return total

func _publish() -> void:
    inventory_changed.emit(items.duplicate(true), _used_slots(), max_slots)
