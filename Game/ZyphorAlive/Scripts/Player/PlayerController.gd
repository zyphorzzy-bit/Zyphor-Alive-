extends CharacterBody3D
@export var walk_speed := 5.0
@export var sprint_speed := 7.2
@export var acceleration := 18.0
@export var gravity := 18.0
@export var mouse_sensitivity := 0.003
@export var turn_speed := 10.0
@export var footstep_interval := 0.55
@onready var camera_pivot: Node3D = $CameraPivot
var camera_pitch := -0.18
var footstep_clock := 0.0
var melee_clock := 1.0

func _ready() -> void:
    for pair in [["move_left", KEY_A], ["move_right", KEY_D], ["move_forward", KEY_W], ["move_back", KEY_S], ["sprint", KEY_SHIFT], ["melee", KEY_F], ["interact", KEY_E]]:
        _add_key_action(pair[0], pair[1])
    camera_pivot.rotation.x = camera_pitch
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _add_key_action(action_name: String, key: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.physical_keycode = key
    if not InputMap.action_has_event(action_name, event):
        InputMap.action_add_event(action_name, event)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)
    elif event is InputEventScreenDrag:
        _rotate_camera(event.relative)
    elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_camera(relative_motion: Vector2) -> void:
    camera_pivot.rotation.y -= relative_motion.x * mouse_sensitivity
    camera_pitch = clampf(camera_pitch - relative_motion.y * mouse_sensitivity, -0.9, 0.45)
    camera_pivot.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    melee_clock += delta
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera_pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0.0
    right.y = 0.0
    var direction := (right.normalized() * input_vector.x + forward.normalized() * -input_vector.y).normalized()
    var sprinting := Input.is_action_pressed("sprint") and direction.length() > 0.1
    var speed := sprint_speed if sprinting else walk_speed
    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), turn_speed * delta)
        _emit_footsteps(delta, sprinting)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
        footstep_clock = 0.0
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    if Input.is_action_just_pressed("melee"):
        _melee()
    if Input.is_action_just_pressed("interact") and has_node("InteractionScanner"):
        get_node("InteractionScanner").interact()
    move_and_slide()

func _emit_footsteps(delta: float, sprinting: bool) -> void:
    if not is_on_floor():
        return
    footstep_clock += delta
    var interval := 0.34 if sprinting else footstep_interval
    if footstep_clock >= interval:
        footstep_clock = 0.0
        if has_node("/root/NoiseSystem"):
            get_node("/root/NoiseSystem").emit_noise(global_position, 15.0 if sprinting else 8.0, "sprint" if sprinting else "footstep")

func _melee() -> void:
    if melee_clock < 0.65:
        return
    melee_clock = 0.0
    if has_node("/root/NoiseSystem"):
        get_node("/root/NoiseSystem").emit_noise(global_position, 10.0, "melee")
    var sphere := SphereShape3D.new()
    sphere.radius = 1.8
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = sphere
    query.transform = Transform3D(Basis(), global_position - global_transform.basis.z * 0.8 + Vector3.UP * 0.8)
    query.exclude = [get_rid()]
    for hit in get_world_3d().direct_space_state.intersect_shape(query, 8):
        var target = hit.collider
        if target is Node and target.is_in_group("damageable") and target.has_method("take_damage"):
            target.take_damage(20.0, self)
            break
