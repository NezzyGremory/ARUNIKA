extends Node2D
## The one person who walks: they come to pet the cat, then go back the way they came,
## along a stretch with nobody and nothing to pass through. No physics.

const FLOOR := 190.0
const SHADOW := "res://assets/effects/ambience/shadow.png"
## Where they appear and leave, and where they stand to reach the cat on the crate.
const FROM := 372.0
const CAT_SPOT := 430.0
const PACE := 18.0
const PETTING := 7.0
const FADE := 0.6

@export var look: SpriteFrames


## False if they are already here.
func pet_the_cat() -> bool:
	if get_child_count() > 0:
		return false
	var node := Node2D.new()
	node.position = Vector2(FROM, FLOOR)
	node.z_index = -2
	node.modulate.a = 0.0
	var shadow := Sprite2D.new()
	shadow.texture = load(SHADOW) as Texture2D
	node.add_child(shadow)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = look
	sprite.position = Vector2(0, -31)
	node.add_child(sprite)
	add_child(node)
	sprite.play(&"walk")

	var walk := (CAT_SPOT - FROM) / PACE
	var visit := node.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	visit.tween_property(node, "position:x", CAT_SPOT, walk)
	visit.parallel().tween_property(node, "modulate:a", 1.0, FADE)
	visit.tween_callback(sprite.play.bind(&"act"))
	visit.tween_interval(PETTING)
	visit.tween_callback(func() -> void:
		sprite.flip_h = true
		sprite.play(&"walk"))
	visit.tween_property(node, "position:x", FROM, walk)
	visit.parallel().tween_property(node, "modulate:a", 0.0, FADE).set_delay(walk - FADE)
	visit.tween_callback(node.queue_free)
	return true
