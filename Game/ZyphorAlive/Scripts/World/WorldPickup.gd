extends Area3D
class_name WorldPickup
@export var item_id := "bandage"
@export_range(1, 99) var amount := 1
@export var display_name := "Item"

func interact(player: Node) -> bool:
    if not is_instance_valid(player) or not player.has_node("Inventory"):
        return false
    var inventory = player.get_node("Inventory")
    var remaining: int = inventory.add_item(item_id, amount)
    if remaining >= amount:
        return false
    amount = remaining
    if amount <= 0:
        queue_free()
    return true
