extends Sprite2D
## The train that brought Raka: it pulls in once as the game starts, opens its doors,
## closes up and backs out for good. It sits behind the platform and never collides.

signal phase_changed(phase: StringName)
## World x of each door, sent when the doors have opened.
signal passengers_alighted(doors: PackedFloat32Array)

const STOP_X := 176.0
const AWAY_X := -200.0
const PARTS := "res://assets/ui/pixel/"
const DURATIONS := {&"arriving": 9.0, &"open": 14.0, &"closing": 1.6, &"departing": 9.0}
const NEXT := {&"arriving": &"open", &"open": &"closing", &"closing": &"departing",
	&"departing": &"away"}
## Door centres and wheel centres, measured from the train's bottom centre.
const DOORS: Array[float] = [-111.0, 103.0]
const WHEELS: Array[float] = [-136.0, -102.0, 90.0, 124.0]
const SLIDE := 11.0

## Once this is remembered in the session the train has left for good.
@export var gone_flag: StringName = &"station_arunika_done"

var phase: StringName = &"arriving"

var _time: float = 0.0
var _open: float = 0.0
var _leaves: Array[Sprite2D] = []
var _wheels: Array[AnimatedSprite2D] = []
var _alighted := false

@onready var _examine: Area2D = get_node_or_null("../../Interactables/Train")


func _ready() -> void:
	_build_doors()
	_build_wheels()
	position.x = AWAY_X
	var world := get_tree().get_first_node_in_group(&"world")
	if world and world.call("has_flag", gone_flag):
		_enter(&"away")


## Already standing at the platform with its doors about to open, for when the game has
## shown the arrival another way.
func wait_at_platform() -> void:
	position.x = STOP_X
	_enter(&"open")


func _physics_process(delta: float) -> void:
	if phase == &"away":
		return
	_time += delta
	var progress := clampf(_time / DURATIONS[phase], 0.0, 1.0)
	var before := position.x
	match phase:
		&"arriving":
			# Brakes: fast at first, easing to a stop.
			position.x = lerpf(AWAY_X, STOP_X, 1.0 - pow(1.0 - progress, 2.0))
		&"departing":
			position.x = lerpf(STOP_X, AWAY_X, progress * progress)
		_:
			position.x = STOP_X
	var wanted := 1.0 if phase == &"open" else 0.0
	_open = move_toward(_open, wanted, delta * 1.4)
	for i in _leaves.size():
		var side := -1.0 if i % 2 == 0 else 1.0
		_leaves[i].position.x = side * (6.5 + SLIDE * _open)
	var turning := position.x - before
	for wheel in _wheels:
		wheel.speed_scale = absf(turning) / maxf(delta, 0.001) / 40.0
	if phase == &"open" and _open >= 1.0 and not _alighted:
		_alighted = true
		var doors := PackedFloat32Array()
		for x in DOORS:
			doors.append(global_position.x + x)
		passengers_alighted.emit(doors)
	if _time >= DURATIONS[phase]:
		_enter(NEXT[phase])


func _enter(next: StringName) -> void:
	phase = next
	_time = 0.0
	_alighted = false
	if _examine:
		_examine.monitorable = phase != &"away"
	visible = phase != &"away"
	phase_changed.emit(phase)


func _build_doors() -> void:
	var leaf := load(PARTS + "door_leaf.png") as Texture2D
	for i in DOORS.size():
		var door := Node2D.new()
		door.name = "DoorLeft" if i == 0 else "DoorRight"
		door.position = Vector2(DOORS[i], -39.0)
		add_child(door)
		# The warm light inside, seen when the leaves part.
		var inside := Polygon2D.new()
		inside.color = Color("4a2f36")
		inside.polygon = PackedVector2Array([Vector2(-13, -26), Vector2(13, -26), Vector2(13, 26), Vector2(-13, 26)])
		door.add_child(inside)
		var floor_light := Polygon2D.new()
		floor_light.color = Color("f2c96a", 0.55)
		floor_light.polygon = PackedVector2Array([Vector2(-12, 6), Vector2(12, 6), Vector2(12, 25), Vector2(-12, 25)])
		door.add_child(floor_light)
		for side in 2:
			var panel := Sprite2D.new()
			panel.name = "LeafA" if side == 0 else "LeafB"
			panel.texture = leaf
			panel.position.x = -6.5 if side == 0 else 6.5
			door.add_child(panel)
			_leaves.append(panel)


func _build_wheels() -> void:
	var sheet := load(PARTS + "wheel.png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 12.0)
	for i in 4:
		var cell := AtlasTexture.new()
		cell.atlas = sheet
		cell.region = Rect2(i * 17, 0, 17, 17)
		frames.add_frame(&"default", cell)
	for i in WHEELS.size():
		var wheel := AnimatedSprite2D.new()
		wheel.name = "Wheel%d" % (i + 1)
		wheel.sprite_frames = frames
		wheel.position = Vector2(WHEELS[i], -8.0)
		add_child(wheel)
		wheel.play()
		_wheels.append(wheel)
