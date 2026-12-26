extends Marker3D
class_name LootSpawnPoint
## Ponto físico do mundo. O servidor decide quando ativar e qual item gerar.
@export var pickup_scene: PackedScene
@export var loot_category := "general"
@export var spawn_on_ready := false
@export var loot_entries: Array[Dictionary] = [
    {"id": "bandage", "weight": 5, "min": 1, "max": 2},
    {"id": "canned_food", "weight": 4, "min": 1, "max": 2},
    {"id": "water", "weight": 4, "min": 1, "max": 2}
]
var spawned_pickup: Node3D

func _ready() -> void:
    if spawn_on_ready:
        spawn_loot()

func spawn_loot() -> Node3D:
    if not is_inside_tree() or not is_instance_valid(pickup_scene) or is_instance_valid(spawned_pickup):
        return null
    var entry := _choose_entry()
    if entry.is_empty():
        return null
    var pickup = pickup_scene.instantiate()
    if not pickup is WorldPickup:
        pickup.queue_free()
        return null
    pickup.item_id = str(entry.get("id", ""))
    pickup.amount = randi_range(int(entry.get("min", 1)), int(entry.get("max", 1)))
    get_tree().current_scene.add_child(pickup)
    pickup.global_position = global_position
    spawned_pickup = pickup
    pickup.tree_exited.connect(_on_pickup_removed)
    return pickup

func _choose_entry() -> Dictionary:
    var total_weight := 0
    for entry in loot_entries:
        total_weight += maxi(0, int(entry.get("weight", 0)))
    if total_weight <= 0:
        return {}
    var roll := randi_range(1, total_weight)
    for entry in loot_entries:
        roll -= maxi(0, int(entry.get("weight", 0)))
        if roll <= 0:
            return entry
    return {}

func _on_pickup_removed() -> void:
    spawned_pickup = null
