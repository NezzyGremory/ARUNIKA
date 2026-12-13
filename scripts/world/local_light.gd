extends PointLight2D
## A lamp: off by day, on at night, breathing a little. Use scenes/objects/local_light.tscn.
## While off it is disabled and costs nothing.

const LIGHT_FROM := 0.4

## Brightness at night.
@export var strength: float = 0.8
## Share of the brightness that comes and goes.
@export_range(0.0, 0.3) var variation: float = 0.04
## An old bulb that cuts out now and then. Keep it to one in a place.
@export var flickers: bool = false

var _level: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	add_to_group(&"night_light")
	_time = global_position.x * 0.13
	set_level(0.0)


func set_level(lamps: float) -> void:
	_level = clampf((lamps - LIGHT_FROM) / (1.0 - LIGHT_FROM), 0.0, 1.0)
	enabled = _level > 0.01
	set_process(enabled)
	energy = strength * _level


func _process(delta: float) -> void:
	_time += delta
	var now := 1.0 + sin(_time * 1.7) * variation
	# A short double blink every eleven seconds.
	if flickers and fmod(_time, 11.0) < 0.5 and int(fmod(_time, 11.0) * 12.0) % 3 == 0:
		now = 0.25
	energy = strength * _level * now
