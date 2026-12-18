extends Sprite2D
## A hanging banner that answers to Raka: the air he drags along swings it the way he goes,
## and it settles on its own. The wind sway is in banner_cloth.gdshader.

const REACH := 40.0
const PULL := 22.0
const DAMP := 2.6

var _bend := 0.0
var _speed := 0.0
var _last_x := 0.0
var _player: Node2D


## A gust from something other than Raka.
func gust(force: float) -> void:
	_speed += force


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
		if _player:
			_last_x = _player.global_position.x
		return
	var walk := (_player.global_position.x - _last_x) / delta
	_last_x = _player.global_position.x
	var near := clampf(1.0 - absf(_last_x - global_position.x - texture.get_width() * 0.5) / REACH, 0.0, 1.0)
	var want := clampf(walk * 0.09, -9.0, 9.0) * near
	_speed += (PULL * (want - _bend) - DAMP * _speed) * delta
	_bend = clampf(_bend + _speed * delta, -12.0, 12.0)
	(material as ShaderMaterial).set_shader_parameter(&"push", _bend)
