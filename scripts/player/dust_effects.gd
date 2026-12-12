extends Node2D
## Puffs of dust at the player's feet. Presentation only: it never touches movement.

const SHEET: Texture2D = preload("res://assets/effects/dust/dust_sheet.png")
const CELL := Vector2i(32, 12)
const FRAME_TIME := 0.07
const FOOTFALL_FRAMES: Array[int] = [0, 3]

var _frames := SpriteFrames.new()
var _state: Player.State = Player.State.IDLE

@onready var _player: Player = get_parent()
@onready var _sprite: AnimatedSprite2D = get_node("../AnimatedSprite2D")


func _ready() -> void:
	_frames.add_animation(&"puff")
	_frames.set_animation_loop(&"puff", false)
	_frames.set_animation_speed(&"puff", 1.0 / FRAME_TIME)
	for i in floori(SHEET.get_width() / float(CELL.x)):
		var texture := AtlasTexture.new()
		texture.atlas = SHEET
		texture.region = Rect2(Vector2(i * CELL.x, 0), CELL)
		_frames.add_frame(&"puff", texture)


func _on_player_state_changed(state: Player.State) -> void:
	var was_airborne := _state == Player.State.JUMP or _state == Player.State.FALL
	_state = state
	if state == Player.State.JUMP and not was_airborne:
		_puff(0.0, 1.0)
	elif was_airborne and state != Player.State.JUMP and state != Player.State.FALL:
		_puff(0.0, 1.0)


func _on_sprite_frame_changed() -> void:
	if _sprite.animation == &"run" and _sprite.frame in FOOTFALL_FRAMES:
		_puff(-8.0 * _player.facing, 0.6)


func _puff(offset_x: float, size: float) -> void:
	var puff := AnimatedSprite2D.new()
	puff.sprite_frames = _frames
	# The node is top level, so the puff stays where it was kicked up.
	puff.position = _player.global_position + Vector2(offset_x, -CELL.y * size / 2.0)
	puff.scale = Vector2(size, size)
	puff.flip_h = _player.facing < 0
	puff.animation_finished.connect(puff.queue_free)
	add_child(puff)
	puff.play(&"puff")
