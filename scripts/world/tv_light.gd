extends PointLight2D
## The set's own light on the things around it, jumping with the picture.

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	var cut := absf(fmod(sin(floorf(_time * 5.0) * 12.9898) * 43758.5453, 1.0))
	energy = 0.18 + 0.08 * sin(_time * 7.3) * sin(_time * 2.9) + 0.12 * cut
	color = Color(0.5, 0.72, 1.0).lerp(Color(0.6, 1.0, 0.7), 0.5 + 0.5 * sin(_time * 0.9))
