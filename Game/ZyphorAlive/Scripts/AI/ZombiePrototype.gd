extends CharacterBody3D
enum State { IDLE, INVESTIGATE, CHASE, SEARCH }
@export var move_speed := 2.0
@export var chase_speed := 3.4
@export var detection_distance := 13.0
@export var attack_distance := 1.55
@export var attack_damage := 8.0
@export var attack_cooldown := 1.4
@export var hearing_multiplier := 1.0
@export var max_health := 100.0
@export var gravity := 18.0
var health := 100.0
var state := State.IDLE
var player: CharacterBody3D
var noise_target := Vector3.ZERO
var has_noise_target := false
var attack_clock := 0.0
var search_clock := 0.0

func _ready() -> void:
    add_to_group("damageable")
    health = max_health
    player = get_parent().get_node_or_null("Player") as CharacterBody3D
    if has_node("/root/NoiseSystem"):
        get_node("/root/NoiseSystem").noise_emitted.connect(_on_noise)

func _physics_process(delta: float) -> void:
    attack_clock += delta
    if not is_instance_valid(player):
        _gravity(delta)
        move_and_slide()
        return
    var offset := player.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    var sees := distance <= detection_distance and _can_see_player()
    if sees:
        state = State.CHASE
        has_noise_target = false
    elif state == State.CHASE:
        state = State.SEARCH
        search_clock = 0.0
    match state:
        State.CHASE:
            if distance <= attack_distance:
                velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
                velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
                _face(player.global_position)
                _attack()
            else:
                _move_direction(offset, chase_speed, delta)
        State.INVESTIGATE:
            _move_to_noise(delta)
        State.SEARCH:
            search_clock += delta
            if has_noise_target:
                _move_to_noise(delta)
            if search_clock > 4.0:
                state = State.IDLE
        State.IDLE:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
            velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
    _gravity(delta)
    move_and_slide()

func _move_direction(offset: Vector3, speed: float, delta: float) -> void:
    var direction := offset.normalized()
    velocity.x = move_toward(velocity.x, direction.x * speed, 8.0 * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, 8.0 * delta)
    _face(global_position + direction)

func _move_to_noise(delta: float) -> void:
    var offset := noise_target - global_position
    offset.y = 0.0
    if offset.length() < 1.0:
        has_noise_target = false
        state = State.SEARCH
        search_clock = 0.0
    else:
        _move_direction(offset, move_speed, delta)

func _face(target: Vector3) -> void:
    var flat := Vector3(target.x, global_position.y, target.z)
    if global_position.distance_squared_to(flat) > 0.01:
        look_at(flat, Vector3.UP)

func _can_see_player() -> bool:
    var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP, player.global_position + Vector3.UP)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.is_empty() or hit.get("collider") == player

func _attack() -> void:
    if attack_clock < attack_cooldown:
        return
    attack_clock = 0.0
    if player.has_node("SurvivalStats"):
        player.get_node("SurvivalStats").take_damage(attack_damage, "zombie")

func _on_noise(position: Vector3, radius: float, _kind: String) -> void:
    if global_position.distance_to(position) <= radius * hearing_multiplier and state != State.CHASE:
        noise_target = position
        has_noise_target = true
        state = State.INVESTIGATE
        search_clock = 0.0

func take_damage(amount: float, _source: Node = null) -> void:
    if amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    if health <= 0.0:
        queue_free()

func _gravity(delta: float) -> void:
    velocity.y = velocity.y - gravity * delta if not is_on_floor() else 0.0
