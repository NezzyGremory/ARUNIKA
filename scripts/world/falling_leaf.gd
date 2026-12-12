extends AnimatedSprite2D
## A leaf that falls on the breeze and starts again from above.

const GROUND := 190.0

@export var velocity: Vector2 = Vector2(-12, 8)
@export var area_width: float = 426.0

var _time: float = 0.0


func _ready() -> void:
	_time = position.x
	play()


func _physics_process(delta: float) -> void:
	_time += delta
	position += Vector2(velocity.x + sin(_time * 2.1) * 9.0, velocity.y) * delta
	if position.y > GROUND or position.x < 0.0:
		position = Vector2(fposmod(position.x + 540.0, area_width), 30.0)
