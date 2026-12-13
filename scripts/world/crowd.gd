extends Node2D
## The one person who comes just to pet the cat: in from beyond the edge of the screen along
## the front lane, a while at the crate, and back the way they came. No physics.

signal petting_started

## Lane for walking past people, and the line where they stand among them.
const LANE := 204.0
const FLOOR := 190.0
const SHADOW := "res://assets/effects/ambience/shadow.png"
## Where they stand to reach the cat on the crate.
const CAT_SPOT := 430.0
const PACE := 27.0
const PETTING := 7.0
## The last steps, crossing from the lane to the crate.
const STEP_IN := 20.0
## Half the screen and half a person: from here on nobody can see them.
const OUT_OF_SIGHT := 243.0

@export var look: SpriteFrames


## False if they are already here.
func pet_the_cat() -> bool:
	if get_child_count() > 0:
		return false
	var camera := get_viewport().get_camera_2d()
	var view := camera.get_screen_center_position().x if camera else 213.0
	var from := minf(view - OUT_OF_SIGHT, CAT_SPOT - OUT_OF_SIGHT / 2.0)
	var node := Node2D.new()
	node.position = Vector2(from, LANE)
	node.z_index = 1
	var shadow := Sprite2D.new()
	shadow.texture = load(SHADOW) as Texture2D
	node.add_child(shadow)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = look
	sprite.position = Vector2(0, -31)
	node.add_child(sprite)
	add_child(node)
	sprite.play(&"walk")

	var visit := node.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	visit.tween_property(node, "position:x", CAT_SPOT - STEP_IN, (CAT_SPOT - STEP_IN - from) / PACE)
	visit.tween_property(node, "position", Vector2(CAT_SPOT, FLOOR), STEP_IN / PACE)
	visit.tween_callback(func() -> void:
		node.z_index = -2
		sprite.play(&"act")
		petting_started.emit())
	visit.tween_interval(PETTING)
	visit.tween_callback(func() -> void:
		node.z_index = 1
		sprite.flip_h = true
		sprite.play(&"walk"))
	visit.tween_property(node, "position", Vector2(CAT_SPOT - STEP_IN, LANE), STEP_IN / PACE)
	visit.tween_property(node, "position:x", -OUT_OF_SIGHT / 8.0, (CAT_SPOT - STEP_IN + OUT_OF_SIGHT / 8.0) / PACE)
	visit.tween_callback(node.queue_free)
	return true
