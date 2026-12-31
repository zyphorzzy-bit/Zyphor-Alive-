extends Node
class_name ZyphorServerGuard

## Server-side sanity checks. This node must run on the authoritative server.
## It never bans a player automatically; it records suspicious events for review.

signal suspicion_detected(peer_id: int, reason: String, strike_count: int)

@export_range(1, 20) var review_threshold := 3

var _last_positions: Dictionary = {}
var _strikes: Dictionary = {}
var _action_times: Dictionary = {}

func register_player(peer_id: int, spawn_position: Vector3) -> void:
	if not _is_authoritative_server() or peer_id <= 0:
		return
	_last_positions[peer_id] = spawn_position
	_strikes[peer_id] = 0
	_action_times[peer_id] = {}

func unregister_player(peer_id: int) -> void:
	_last_positions.erase(peer_id)
	_strikes.erase(peer_id)
	_action_times.erase(peer_id)

## Call with a movement request received from a client.
## max_speed and tolerance must come from server-owned game configuration.
func validate_movement(
	peer_id: int,
	requested_position: Vector3,
	delta_seconds: float,
	max_speed: float,
	tolerance: float = 1.5
) -> bool:
	if not _is_authoritative_server():
		return false
	if not _last_positions.has(peer_id):
		_record_suspicion(peer_id, "movement_without_registration")
		return false
	if delta_seconds <= 0.0 or delta_seconds > 1.0:
		_record_suspicion(peer_id, "invalid_movement_interval")
		return false
	if max_speed <= 0.0 or tolerance < 0.0:
		return false
	if not _is_finite_vector(requested_position):
		_record_suspicion(peer_id, "non_finite_position")
		return false

	var previous: Vector3 = _last_positions[peer_id]
	var allowed_distance := max_speed * delta_seconds + tolerance
	if previous.distance_to(requested_position) > allowed_distance:
		_record_suspicion(peer_id, "movement_outside_server_limit")
		return false

	_last_positions[peer_id] = requested_position
	return true

## Rate-limits a named gameplay action on the server.
## Returns false when the action arrives sooner than min_interval_ms.
func validate_action_rate(peer_id: int, action_name: String, min_interval_ms: int) -> bool:
	if not _is_authoritative_server():
		return false
	if peer_id <= 0 or action_name.is_empty() or min_interval_ms < 0:
		return false
	if not _action_times.has(peer_id):
		_record_suspicion(peer_id, "action_without_registration")
		return false

	var now := Time.get_ticks_msec()
	var player_actions: Dictionary = _action_times[peer_id]
	var last_time := int(player_actions.get(action_name, -1))
	if last_time >= 0 and now - last_time < min_interval_ms:
		_record_suspicion(peer_id, "action_rate_exceeded:" + action_name)
		return false

	player_actions[action_name] = now
	_action_times[peer_id] = player_actions
	return true

## Use after a server-approved teleport, respawn, or scene transition.
func reset_position(peer_id: int, authoritative_position: Vector3) -> void:
	if not _is_authoritative_server() or not _last_positions.has(peer_id):
		return
	if _is_finite_vector(authoritative_position):
		_last_positions[peer_id] = authoritative_position

func get_strike_count(peer_id: int) -> int:
	return int(_strikes.get(peer_id, 0))

func _record_suspicion(peer_id: int, reason: String) -> void:
	if peer_id <= 0:
		return
	var count := int(_strikes.get(peer_id, 0)) + 1
	_strikes[peer_id] = count
	push_warning("ZYPhor Anti-Cheat: peer %d: %s (strikes: %d)" % [peer_id, reason, count])
	suspicion_detected.emit(peer_id, reason, count)

func _is_authoritative_server() -> bool:
	return multiplayer.has_multiplayer_peer() and multiplayer.is_server()

func _is_finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)
