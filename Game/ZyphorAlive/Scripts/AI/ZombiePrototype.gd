extends CharacterBody3D

@export var move_speed: float = 2.0
@export var detection_distance: float = 12.0
@export var gravity: float = 18.0

@onready var player: CharacterBody3D = get_parent().get_node("Player")

func _physics_process(delta: float) -> void:
    var to_player := player.global_position - global_position
    to_player.y = 0.0

    if to_player.length() <= detection_distance:
        var direction := to_player.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        if direction.length() > 0.01:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()
