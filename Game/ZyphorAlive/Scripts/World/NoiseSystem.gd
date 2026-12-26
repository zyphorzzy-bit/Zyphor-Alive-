extends Node
## Centraliza ruídos do mundo para IA reagir sem depender de referências diretas.

signal noise_emitted(world_position: Vector3, hearing_radius: float, noise_kind: String)

func emit_noise(world_position: Vector3, hearing_radius: float, noise_kind: String = "generic") -> void:
    if hearing_radius <= 0.0:
        return
    noise_emitted.emit(world_position, hearing_radius, noise_kind)
