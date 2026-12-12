extends AnimatedSprite2D
## Wanders through a fixed routine: sleep, sit up, wash, stretch and sleep again.

## [animation, seconds]
const ROUTINE := [[&"sleep", 7.0], [&"sit", 5.0], [&"lick", 4.0], [&"sit", 3.0], [&"stretch", 2.4]]

var _step: int = 0
var _left: float = 0.0


func _ready() -> void:
	_start(0)


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_start((_step + 1) % ROUTINE.size())


func _start(step: int) -> void:
	_step = step
	_left = ROUTINE[step][1]
	play(ROUTINE[step][0])
