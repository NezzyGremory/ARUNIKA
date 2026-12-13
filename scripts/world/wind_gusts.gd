extends Node2D
## The wind rises and drops: falling leaves are pushed harder and streaks of air cross the
## street in the gusts. Children are particle emitters; "Streaks" shows only in a gust.

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	var gust := clampf(0.55 + 0.45 * sin(_time * 0.7) + 0.25 * sin(_time * 1.9), 0.0, 1.0)
	for part: CPUParticles2D in get_children():
		if part.name == &"Streaks":
			part.emitting = gust > 0.62
			# The streaks cross wherever the player is looking.
			var camera := get_viewport().get_camera_2d()
			if camera:
				part.position.x = camera.get_screen_center_position().x - 240.0
		else:
			part.gravity = Vector2(6.0 + gust * 34.0, 9.0 - gust * 5.0)
