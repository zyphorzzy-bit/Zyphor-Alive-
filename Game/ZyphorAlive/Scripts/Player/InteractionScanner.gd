extends Node
class_name InteractionScanner
signal target_changed(target: Node3D)
signal interaction_completed(target: Node3D)
@export var scan_distance := 3.0
@export var scan_interval := 0.15
@export var collision_mask := 2
var current_target: Node3D
var scan_clock := 0.0
var camera: Camera3D

func _ready() -> void:
    camera = get_viewport().get_camera_3d()

func _process(delta: float) -> void:
    scan_clock += delta
    if scan_clock >= scan_interval:
        scan_clock = 0.0
        _scan()

func _scan() -> void:
    if not is_instance_valid(camera):
        camera = get_viewport().get_camera_3d()
    if not is_instance_valid(camera):
        _set_target(null)
        return
    var origin := camera.global_position
    var query := PhysicsRayQueryParameters3D.create(origin, origin - camera.global_transform.basis.z * scan_distance)
    query.collision_mask = collision_mask
    query.collide_with_areas = true
    query.exclude = [get_parent()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    var found: Node3D = null
    if not hit.is_empty():
        var collider = hit.get("collider")
        if collider is Node3D and collider.has_method("interact"):
            found = collider
    _set_target(found)

func interact() -> bool:
    if not is_instance_valid(current_target):
        return false
    var target := current_target
    var result = target.interact(get_parent())
    if result == true:
        interaction_completed.emit(target)
        return true
    return false

func _set_target(value: Node3D) -> void:
    if current_target == value:
        return
    current_target = value
    target_changed.emit(current_target)
