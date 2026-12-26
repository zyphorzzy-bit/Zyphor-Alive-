extends Node
class_name SurvivalStats
signal stats_changed(health: float, hunger: float, thirst: float)
signal player_depleted(stat_name: String)
signal damage_received(amount: float, source: String)
@export var max_health := 100.0
@export var max_hunger := 100.0
@export var max_thirst := 100.0
@export var hunger_loss_per_minute := 0.7
@export var thirst_loss_per_minute := 1.0
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var is_depleted := false

func _ready() -> void:
    health = max_health
    hunger = max_hunger
    thirst = max_thirst
    _emit_stats()

func _process(delta: float) -> void:
    if is_depleted:
        return
    hunger = maxf(0.0, hunger - hunger_loss_per_minute * delta / 60.0)
    thirst = maxf(0.0, thirst - thirst_loss_per_minute * delta / 60.0)
    if hunger <= 0.0:
        take_damage(delta, "hunger")
    if thirst <= 0.0:
        take_damage(delta * 2.0, "thirst")
    _emit_stats()

func consume_food(amount: float) -> void:
    if amount > 0.0 and not is_depleted:
        hunger = clampf(hunger + amount, 0.0, max_hunger)
        _emit_stats()

func drink_water(amount: float) -> void:
    if amount > 0.0 and not is_depleted:
        thirst = clampf(thirst + amount, 0.0, max_thirst)
        _emit_stats()

func heal(amount: float) -> void:
    if amount > 0.0 and not is_depleted:
        health = clampf(health + amount, 0.0, max_health)
        _emit_stats()

func take_damage(amount: float, source: String = "unknown") -> void:
    if amount <= 0.0 or is_depleted:
        return
    health = maxf(0.0, health - amount)
    damage_received.emit(amount, source)
    if health <= 0.0:
        is_depleted = true
        player_depleted.emit("health")
    _emit_stats()

func _emit_stats() -> void:
    stats_changed.emit(health, hunger, thirst)
