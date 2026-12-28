extends CanvasLayer
## HUD inicial do ZYPhor Alive. Exibe sobrevivência e cria controles touch em dispositivos móveis.

@export var show_mobile_controls := true

var player: Node3D
var stats: SurvivalStats
var health_bar: ProgressBar
var hunger_bar: ProgressBar
var thirst_bar: ProgressBar
var status_label: Label
var inventory_label: Label

func _ready() -> void:
    player = get_tree().current_scene.get_node_or_null("Player")
    if player == null:
        return
    stats = player.get_node_or_null("SurvivalStats") as SurvivalStats
    _build_status_hud()
    if stats != null:
        stats.stats_changed.connect(_update_stats)
        _update_stats(stats.health, stats.hunger, stats.thirst)
        stats.player_depleted.connect(_on_player_depleted)
    var inventory := player.get_node_or_null("Inventory") as PlayerInventory
    if inventory != null:
        inventory.inventory_changed.connect(_update_inventory)
        _update_inventory(inventory.items, inventory._used_slots(), inventory.max_slots)
    if show_mobile_controls and OS.has_feature("mobile"):
        _build_mobile_controls()

func _build_status_hud() -> void:
    var panel := PanelContainer.new()
    panel.name = "SurvivalPanel"
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(250, 0)
    add_child(panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 5)
    panel.add_child(column)

    var title := Label.new()
    title.text = "ZYPhor Alive  |  SOBREVIVÊNCIA"
    title.add_theme_font_size_override("font_size", 15)
    column.add_child(title)

    health_bar = _add_stat_row(column, "VIDA")
    hunger_bar = _add_stat_row(column, "FOME")
    thirst_bar = _add_stat_row(column, "SEDE")

    status_label = Label.new()
    status_label.text = "Exploração"
    status_label.add_theme_font_size_override("font_size", 12)
    column.add_child(status_label)

    inventory_label = Label.new()
    inventory_label.text = "MOCHILA  0/24"
    inventory_label.add_theme_font_size_override("font_size", 12)
    column.add_child(inventory_label)

func _add_stat_row(parent: VBoxContainer, caption: String) -> ProgressBar:
    var label := Label.new()
    label.text = caption
    label.add_theme_font_size_override("font_size", 11)
    parent.add_child(label)

    var bar := ProgressBar.new()
    bar.custom_minimum_size = Vector2(220, 14)
    bar.show_percentage = true
    parent.add_child(bar)
    return bar

func _update_stats(health: float, hunger: float, thirst: float) -> void:
    if health_bar != null:
        health_bar.max_value = stats.max_health
        health_bar.value = health
    if hunger_bar != null:
        hunger_bar.max_value = stats.max_hunger
        hunger_bar.value = hunger
    if thirst_bar != null:
        thirst_bar.max_value = stats.max_thirst
        thirst_bar.value = thirst

func _update_inventory(items: Dictionary, used_slots: int, max_slots: int) -> void:
    if inventory_label == null:
        return
    var lines := PackedStringArray()
    lines.append("MOCHILA  %d/%d" % [used_slots, max_slots])
    for item_id in items.keys():
        lines.append("%s  x%d" % [str(item_id).replace("_", " ").capitalize(), int(items[item_id])])
    inventory_label.text = "\\n".join(lines)

func _on_player_depleted(stat_name: String) -> void:
    if status_label != null:
        status_label.text = "Personagem incapacitado: " + stat_name

func _build_mobile_controls() -> void:
    _add_action_button("▲", "move_forward", Vector2(104, -178), Vector2(58, 58), true)
    _add_action_button("▼", "move_back", Vector2(104, -54), Vector2(58, 58), true)
    _add_action_button("◀", "move_left", Vector2(42, -116), Vector2(58, 58), true)
    _add_action_button("▶", "move_right", Vector2(166, -116), Vector2(58, 58), true)
    _add_action_button("CORRER", "sprint", Vector2(238, -72), Vector2(104, 52), true)
    _add_action_button("INTERAGIR", "interact", Vector2(-142, -82), Vector2(124, 54), false)

func _add_action_button(caption: String, action: String, offset: Vector2, size: Vector2, bottom_left: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = size
    button.size = size
    if bottom_left:
        button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
        button.position = offset
    else:
        button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
        button.position = offset
    button.button_down.connect(_press_action.bind(action))
    button.button_up.connect(_release_action.bind(action))
    add_child(button)

func _press_action(action: String) -> void:
    if InputMap.has_action(action):
        Input.action_press(action)

func _release_action(action: String) -> void:
    if InputMap.has_action(action):
        Input.action_release(action)
