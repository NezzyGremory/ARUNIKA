extends Node2D
## Raka pedalling his sister to school. In the village it carries them off the east end; in
## the school street it brings them to the gate, where she hops off and goes in. The player
## goes along unseen, so the camera follows.

const SPEED := 95.0
const SHEET := preload("res://assets/environments/desa_pendek/exports/desa_warga.png")
## Raka on the bicycle, cut from his own sprite: with her in the jacket, with her at home
## clothes, then the same two on his own.
const BIKE := preload("res://assets/environments/desa_pendek/exports/bonceng.png")
const SISTER_ROW := 23
const PICK_UP := 110.0
const ROAD := 200.0

## Where the ride ends here.
@export var to_x: float = 0.0
## The next street; empty where the ride ends at the school.
@export_file("*.tscn") var next: String = ""
## The gate she walks to.
@export var gate_x: float = 0.0

var _riding := false
var _stage := 0
var _bike: AnimatedSprite2D
var _speed := 20.0
var _row := 0


func _ready() -> void:
	visible = false


func start(from_x: float = NAN) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	# Out on the road, not up on the kerb.
	position = Vector2(player.position.x if is_nan(from_x) else from_x, ROAD)
	var santai := (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames.resource_path.contains("santai")
	_bike = AnimatedSprite2D.new()
	_row = 1 if santai else 0
	_bike.sprite_frames = _bike_frames(_row)
	_bike.position = Vector2(0, -35)
	add_child(_bike)
	_bike.play(&"default")
	visible = true
	_riding = true
	_hold(player)


func _process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if _stage == 0 and next == "" and not _riding and world.call("has_flag", &"riding"):
		start(30.0)
		player.position.x = position.x
		(player.get_node("Camera2D") as Camera2D).reset_smoothing()
	if not _riding:
		if _stage == 1:
			_hold(player)
		return
	_hold(player)
	# Gathers speed, and eases off before stopping at the gate.
	var goal := SPEED if next != "" else clampf((to_x - position.x) * 2.0, 22.0, SPEED)
	_speed = move_toward(_speed, goal, PICK_UP * delta)
	_bike.speed_scale = _speed / SPEED
	position.x = move_toward(position.x, to_x, _speed * delta)
	player.position.x = position.x
	if position.x != to_x or bool(world.get("is_transitioning")):
		return
	_riding = false
	if next != "":
		world.call("change_area", next, &"Start")
	else:
		_stage = 1
		_drop_off(world)


func _hold(player: Node2D) -> void:
	player.visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED


## She gets down, says goodbye and walks in at the gate.
func _drop_off(world: Node) -> void:
	_bike.stop()
	_bike.sprite_frames = _bike_frames(_row + 2)
	var sister := AnimatedSprite2D.new()
	sister.sprite_frames = _frames(SISTER_ROW)
	sister.position = Vector2(-24, -32)
	add_child(sister)
	sister.play(&"act")
	var chatter := get_node_or_null("../Chatter")
	if chatter:
		chatter.call("remark", self, "Dadah, Mas! Ati-ati mulihe.")
	var walk := create_tween()
	walk.tween_interval(2.2)
	walk.tween_callback(func() -> void:
		sister.flip_h = gate_x < position.x - 18.0
		sister.play(&"walk"))
	walk.tween_property(sister, "position:x", gate_x - position.x, absf(gate_x - position.x + 18.0) / 34.0)
	walk.tween_property(sister, "modulate:a", 0.0, 0.5)
	walk.parallel().tween_property(sister, "position:y", -44.0, 0.5)
	walk.tween_callback(func() -> void:
		sister.queue_free()
		_stage = 2
		visible = false
		var player := get_tree().get_first_node_in_group(&"player") as Node2D
		player.visible = true
		player.process_mode = Node.PROCESS_MODE_INHERIT
		world.call("set_flag", &"took_sister")
		world.call("clear_flag", &"riding"))


func _bike_frames(row: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 12.0)
	for i in 8:
		var texture := AtlasTexture.new()
		texture.atlas = BIKE
		texture.region = Rect2(i * 80, row * 74, 80, 74)
		frames.add_frame(&"default", texture)
	return frames


func _frames(row: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var column := 0
	for spec: Array in [[&"idle", 2.6], [&"walk", 10.0], [&"sit", 1.6], [&"act", 4.0]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[1])
		for i in 4:
			var texture := AtlasTexture.new()
			texture.atlas = SHEET
			texture.region = Rect2(column * 48, row * 64, 48, 64)
			frames.add_frame(spec[0], texture)
			column += 1
	return frames
