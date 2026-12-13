extends Interactable
## Raka's wardrobe: into house clothes and back into his jacket, behind a short fade.

signal used

const OUT := "res://resources/characters/raka_frames.tres"
const HOME := "res://resources/characters/raka_santai_frames.tres"


func _ready() -> void:
	opened.connect(_change)


func _change(visitor: Node2D) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or visitor == null:
		return
	var sprite := visitor.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var to := HOME if sprite.sprite_frames.resource_path == OUT else OUT
	world.call("blink", func() -> void:
		var playing := sprite.animation
		sprite.sprite_frames = load(to) as SpriteFrames
		sprite.play(playing)
		used.emit())
