extends CPUParticles2D
## Smoke from a pan or a grill: rises, spreads, thins out, and leans with the wind. Start from
## scenes/objects/food_smoke.tscn. Keep its parent behind the player.

## How much it smokes; 0 puts it out.
@export_range(0.0, 1.0) var rate: float = 1.0:
	set(value):
		rate = value
		emitting = rate > 0.0
		self_modulate.a = rate
## Pixels per second squared towards the right on a breezy evening.
@export var drift: float = 2.5

var _time: float = 0.0
var _wind: Node


func _ready() -> void:
	_time = global_position.x
	_wind = get_tree().get_first_node_in_group(&"weather")


func _process(delta: float) -> void:
	_time += delta
	var strength: float = _wind.get("wind") if _wind else 1.0
	gravity.x = drift * strength * (0.6 + 0.8 * sin(_time * 0.5))
