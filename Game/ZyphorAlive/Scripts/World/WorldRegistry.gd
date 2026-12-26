extends Node
class_name WorldRegistry

const CITIES_PATH := "res://Data/World/cities.json"

var cities: Array[Dictionary] = []

func _ready() -> void:
    load_cities()

func load_cities() -> bool:
    if not FileAccess.file_exists(CITIES_PATH):
        push_error("World registry not found: " + CITIES_PATH)
        return false

    var file := FileAccess.open(CITIES_PATH, FileAccess.READ)
    if file == null:
        push_error("Could not open world registry.")
        return false

    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("cities"):
        push_error("World registry has an invalid format.")
        return false

    cities.clear()
    for item in parsed["cities"]:
        if typeof(item) == TYPE_DICTIONARY and item.has("id") and item.has("name"):
            cities.append(item)

    return true

func get_city(city_id: String) -> Dictionary:
    for city in cities:
        if str(city.get("id", "")) == city_id:
            return city
    return {}
