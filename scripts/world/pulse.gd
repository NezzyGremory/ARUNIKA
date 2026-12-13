extends CanvasItem
## The halo around a lamp: breathes a little so it does not look painted on, and grows with
## the night.

## Lamp level at which the halo has its authored strength.
const AUTHORED := 0.4

@export var amount: float = 0.12
@export var speed: float = 1.3

var _base: float
var _time: float = 0.0
var _level: float = 1.0


func _ready() -> void:
	add_to_group(&"night_light")
	_base = modulate.a
	_time = float(get_index()) * 1.9


func set_level(lamps: float) -> void:
	_level = minf(lamps / AUTHORED, 2.0)
	visible = _level > 0.02


func _process(delta: float) -> void:
	_time += delta
	modulate.a = _base * _level * (1.0 + sin(_time * speed) * amount)
