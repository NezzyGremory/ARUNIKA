extends AnimatedSprite2D
## Drifts across an area and starts again from the other side. Presentation only.

@export var velocity: Vector2 = Vector2(22, 0)
## Left and right edges of the stretch it crosses.
@export var from_x: float = 0.0
@export var to_x: float = 426.0
## Height of the gentle rise and fall.
@export var bob: float = 3.0

var _base_y: float
var _time: float = 0.0


func _ready() -> void:
	_base_y = position.y
	_time = position.x / 40.0
	play()


func _physics_process(delta: float) -> void:
	_time += delta
	position.x += velocity.x * delta
	_base_y += velocity.y * delta
	position.y = _base_y + sin(_time * 1.7) * bob
	if position.x > to_x:
		position.x = from_x
