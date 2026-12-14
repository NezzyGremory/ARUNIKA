extends Node2D
## A stray at its breakfast. A loud noise makes it jump and look round; then it goes back to
## eating. Nobody touches it, and it goes after nobody.

const LOOKS := 2.6

@onready var _sprite: AnimatedSprite2D = $Sprite


func startle() -> void:
	_sprite.play(&"kaget")
	await _sprite.animation_finished
	_sprite.play(&"menoleh")
	await get_tree().create_timer(LOOKS, false).timeout
	_sprite.play(&"makan")


func is_eating() -> bool:
	return _sprite.animation == &"makan"
