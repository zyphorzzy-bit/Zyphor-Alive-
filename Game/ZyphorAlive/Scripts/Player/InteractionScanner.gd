extends Node
class_name InteractionScanner

signal target_changed(target: Node3D)
signal interaction_completed(target: Node3D)

@export var scan_distance: float = 3.0
@export var scan_interval: float = 0.15
@export var collision_mask: int = 1

var current_target: Node3D
var _scan_clock := 0.0
var _camera: Camera3D

func _ready() -> void:
    _camera = get_viewport().get_camera_3d()

func _process(delta: float) -> void:
    _scan_clock += delta
    if _scan_clock < scan_interval:
        return
    _scan_clock = 0.0
    _scan()

func _scan() -> void:
    if not is_instance_valid(_camera):
        _camera = get_viewport().get_camera_3d()
    if not is_instance_valid(_camera):
        _set_target(null)
        return
    var origin := _camera.global_position
    var query := PhysicsRayQueryParameters3D.create(origin, origin - _camera.global_transform.basis.z * scan_distance)
    query.collision_mask = collision_mask
    query.exclude = [get_parent()]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    var found: Node3D = null
    if not result.is_empty():
        var collider = result.get("collider")
        if collider is Node3D and collider.has_method("interact"):
            found = collider
    _set_target(found)

func interact() -> bool:
    if not is_instance_valid(current_target):
        return false
    var target := current_target
    var result = target.interact(get_parent())
    if result != false:
        interaction_completed.emit(target)
        return true
    return false

func _set_target(value: Node3D) -> void:
    if current_target == value:
        return
    current_target = value
    target_changed.emit(current_target)
