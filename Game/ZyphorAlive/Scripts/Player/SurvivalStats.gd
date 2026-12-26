extends Node
class_name SurvivalStats

signal stats_changed(health: float, hunger: float, thirst: float)
signal player_depleted(stat_name: String)

@export_range(1.0, 100.0) var max_health: float = 100.0
@export_range(1.0, 100.0) var max_hunger: float = 100.0
@export_range(1.0, 100.0) var max_thirst: float = 100.0
@export var hunger_loss_per_minute: float = 0.7
@export var thirst_loss_per_minute: float = 1.0

var health: float
var hunger: float
var thirst: float

func _ready() -> void:
    health = max_health
    hunger = max_hunger
    thirst = max_thirst
    _emit_stats()

func _process(delta: float) -> void:
    hunger = maxf(0.0, hunger - hunger_loss_per_minute * delta / 60.0)
    thirst = maxf(0.0, thirst - thirst_loss_per_minute * delta / 60.0)
    if hunger <= 0.0:
        _apply_health_loss(1.0 * delta)
    if thirst <= 0.0:
        _apply_health_loss(2.0 * delta)
    _emit_stats()

func consume_food(amount: float) -> void:
    hunger = clampf(hunger + amount, 0.0, max_hunger)
    _emit_stats()

func drink_water(amount: float) -> void:
    thirst = clampf(thirst + amount, 0.0, max_thirst)
    _emit_stats()

func heal(amount: float) -> void:
    health = clampf(health + amount, 0.0, max_health)
    _emit_stats()

func _apply_health_loss(amount: float) -> void:
    health = maxf(0.0, health - amount)
    if health <= 0.0:
        player_depleted.emit("health")

func _emit_stats() -> void:
    stats_changed.emit(health, hunger, thirst)
