extends CanvasItem
## Breathes the opacity of a light so it does not look painted on.

@export var amount: float = 0.12
@export var speed: float = 1.3

var _base: float
var _time: float = 0.0


func _ready() -> void:
	_base = modulate.a
	_time = float(get_index()) * 1.9


func _process(delta: float) -> void:
	_time += delta
	modulate.a = _base * (1.0 + sin(_time * speed) * amount)
