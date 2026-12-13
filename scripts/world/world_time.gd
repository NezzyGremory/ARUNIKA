extends Node
## The clock of the world. It belongs to the game, not to an area, so time goes on across
## every change of scene. It only keeps time; others listen and decide what it means.

signal minute_changed(hour: int, minute: int)
signal period_changed(period: StringName)

const DAY := 1440.0
## [first hour, period], in order.
const PERIODS := [[0, &"night"], [5, &"morning"], [10, &"afternoon"], [15, &"golden"], [18, &"night"]]

## Minutes since midnight. May be set directly; it wraps around.
@export var minutes: float = 972.0:
	set(value):
		minutes = fposmod(value, DAY)
		_tell()
## World minutes per real second.
@export_range(0.0, 240.0) var speed: float = 0.5
@export var running: bool = true

var _minute: int = -1
var _period: StringName


func _ready() -> void:
	_tell()


func _process(delta: float) -> void:
	if running:
		minutes += speed * delta


func set_time(at_hour: int, at_minute: int = 0) -> void:
	minutes = at_hour * 60.0 + at_minute


func pause() -> void:
	running = false


func resume() -> void:
	running = true


func hour() -> int:
	return floori(minutes / 60.0)


func minute() -> int:
	return int(minutes) % 60


func period() -> StringName:
	var now := &"night"
	for spec: Array in PERIODS:
		if hour() >= spec[0]:
			now = spec[1]
	return now


func _tell() -> void:
	if int(minutes) == _minute:
		return
	_minute = int(minutes)
	minute_changed.emit(hour(), minute())
	if period() != _period:
		_period = period()
		period_changed.emit(_period)
