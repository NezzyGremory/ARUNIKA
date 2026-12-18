extends Node2D
## Raka pedalling his sister to school. In the village it carries them off the east end; in
## the school street it stops short of the gate, and they walk the rest. The player
## goes along unseen, so the camera follows.

const SPEED := 95.0
## Raka on the bicycle, cut from his own sprite: with her in the jacket, with her at home
## clothes, then the same two on his own.
const BIKE := preload("res://assets/environments/desa_pendek/exports/bonceng.png")
const PICK_UP := 110.0
const ROAD := 200.0

## The lane they ride in, and how far from the end they draw in to the kerb.
@export var lane: float = ROAD
const DRAWS_IN := 100.0

## Where the ride ends here.
@export var to_x: float = 0.0
## The next street; empty where the ride ends at the school.
@export_file("*.tscn") var next: String = ""
## The bicycle standing where they got off, and its shade.
@export var parked: Array[NodePath] = []
## The flag that sends them off by itself, and where they set out from.
@export var flag: StringName = &"riding"
@export var from_x: float = 30.0
## Where they arrive in the next street.
@export var next_spawn: StringName = &"Start"
## The ride home from school: it ends at the door, which is entered at once.
@export_file("*.tscn") var home_scene: String = ""

var _checked := false
var _riding := false
var _stage := 0
var _bike: AnimatedSprite2D
var _speed := 20.0
var _row := 0
var _start_x := 0.0


func _ready() -> void:
	visible = false


func start(from_x: float = NAN) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	# Out on the road, not up on the kerb.
	position = Vector2(player.position.x if is_nan(from_x) else from_x, lane)
	var santai := (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames.resource_path.contains("santai")
	_start_x = position.x
	_bike = AnimatedSprite2D.new()
	_row = 1 if santai else 0
	_bike.sprite_frames = _bike_frames(_row)
	_bike.position = Vector2(0, -35)
	_bike.flip_h = to_x < position.x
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
	if not _checked:
		_checked = true
		_show_parked(world)
	if _stage == 0 and next == "" and not _riding and world.call("has_flag", flag):
		start(from_x)
		player.position.x = position.x
		(player.get_node("Camera2D") as Camera2D).reset_smoothing()
	if not _riding:
		if _stage == 1:
			_hold(player)
		return
	_hold(player)
	# Gathers speed, and eases off before stopping at the gate.
	var goal := SPEED if next != "" else clampf((to_x - position.x) * 2.0, 22.0, SPEED)
	if lane != ROAD and to_x > position.x and to_x - position.x < DRAWS_IN + 30.0 and _someone_at_kerb():
		goal = 0.0
	_speed = move_toward(_speed, goal, PICK_UP * delta)
	_bike.speed_scale = _speed / SPEED
	position.x = move_toward(position.x, to_x, _speed * delta)
	if lane != ROAD:
		if to_x > _start_x:
			position.y = lerpf(ROAD, lane, smoothstep(0.0, DRAWS_IN, to_x - position.x))
		else:
			# Pulling out from the kerb.
			position.y = lerpf(lane, ROAD, smoothstep(0.0, DRAWS_IN, _start_x - position.x))
	player.position.x = position.x
	if position.x != to_x or bool(world.get("is_transitioning")):
		return
	_riding = false
	if next != "":
		world.call("change_area", next, next_spawn)
	elif home_scene != "":
		_stage = 2
		_get_home(world)
	else:
		_stage = 1
		_get_off(world)


## Nobody is ridden into: they wait in their lane until the children have passed.
func _someone_at_kerb() -> bool:
	return get_tree().get_nodes_in_group(&"street").any(func(who: Node2D) -> bool:
		return who.visible and who.position.y > 197.0 and who.position.y < 214.0 \
				and who.position.x > position.x - 44.0 and who.position.x < to_x + 44.0)


func _hold(player: Node2D) -> void:
	player.visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED


## They lean the bicycle there and go on by foot; school_escort.gd takes over.
func _get_off(world: Node) -> void:
	_bike.stop()
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	await get_tree().create_timer(0.35, false).timeout
	_stage = 2
	visible = false
	player.visible = true
	player.process_mode = Node.PROCESS_MODE_INHERIT
	world.call("clear_flag", &"riding")
	world.call("set_flag", &"bike_at_school")
	_show_parked(world)
	get_node("../Escort").call("begin", player.position.x)


## Off the bicycle at the door, and in.
func _get_home(world: Node) -> void:
	_bike.stop()
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	await get_tree().create_timer(0.35, false).timeout
	visible = false
	player.visible = true
	player.process_mode = Node.PROCESS_MODE_INHERIT
	world.call("clear_flag", flag)
	world.call("set_flag", &"home_for_lunch")
	world.call("change_area", home_scene, &"Start")


func _show_parked(world: Node) -> void:
	for path in parked:
		(get_node(path) as CanvasItem).visible = world.call("has_flag", &"bike_at_school")


func _bike_frames(row: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 12.0)
	for i in 8:
		var texture := AtlasTexture.new()
		texture.atlas = BIKE
		texture.region = Rect2(i * 80, row * 74, 80, 74)
		frames.add_frame(&"default", texture)
	return frames
