extends Node2D
## After the campus tour: the screen goes black, and when it lifts the camera is on Raka's
## sister, waiting in front of the school with a lollipop. He comes, they talk, and he takes
## the bicycle home with her on the back. Runs once, when the tour is over.

const READY := &"toured_uniru"
const DONE := &"pickup_done"
const RIDING := &"riding_home"
const TALK := "res://resources/dialogue/pulang/jemput.tres"
const SWEETS := preload("res://assets/environments/jalan/exports/benda.png")
## Sheet cells of the lollipop: whole, then bitten.
const WHOLE := Rect2(0, 0, 11, 20)
const BITTEN := Rect2(12, 0, 11, 20)
const STICK := Rect2(24, 0, 3, 12)
const FIST := Rect2(28, 0, 5, 4)
const MORNING_END := 10

## Where she waits, and where the bicycle leans.
@export var spot: float = 466.0
@export var bike_x: float = 412.0
## The bicycle drawn leaning there, which goes when they ride off.
@export var parked: Array[NodePath] = []
@export var ride: NodePath
@export var doors: Array[NodePath] = []

var running := false
var finished := false

var _started := false
var _sweet: Sprite2D
var _held: Node2D

@onready var _sister: Node2D = $Adik


func _ready() -> void:
	_sister.visible = false


func _process(_delta: float) -> void:
	_process_hold()
	if _started:
		return
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or bool(world.get("is_transitioning")):
		return
	if not world.call("has_flag", READY) or world.call("has_flag", DONE):
		return
	_started = true
	_play(world)


func _play(world: Node) -> void:
	running = true
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	world.call("hold", true)
	for path in doors:
		(get_node(path) as Interactable).enabled = false
	world.call("set_flag", &"bike_at_school")
	_set_parked(true)
	var cover := world.get_node_or_null("PickupCover") as CanvasLayer
	var setup := func() -> void:
		world.get_node("WorldTime").call("set_time", MORNING_END, 5)
		player.visible = false
		player.position.x = spot - 20.0
		(player.get_node("Camera2D") as Camera2D).reset_smoothing()
		_sister.position.x = spot
		_sister.visible = true
		_sister.call("direct", true)
		_sister.call("face", spot + 100.0)
		_sister.call("act", &"idle")
		_make_sweet()
	if cover != null:
		# The tour's black card is still up: set everything behind it, then let it go.
		setup.call()
		await get_tree().create_timer(0.7, false).timeout
		var lift := create_tween()
		lift.tween_property(cover.get_child(0), "modulate:a", 0.0, 1.1)
		await lift.finished
		if is_instance_valid(cover):
			cover.queue_free()
	else:
		await world.call("blink", setup, 0.4)
	await _eat()
	# He comes in from the street, and she turns round.
	player.position.x = spot + 190.0
	player.visible = true
	await world.call("walk_player", spot + 46.0, 45.0)
	world.call("face_player", _sister.position.x)
	_sister.call("face", player.position.x)
	_held.scale.x = -1.0 if _sprite().flip_h else 1.0
	_sweet.texture = _cell(STICK)
	var dialogue := get_node("../Dialogue")
	dialogue.set("speakers", {"adik": {"name": "Adik", "node": _sister, "head": 19}})
	await dialogue.call("play", load(TALK))
	# To the bicycle, her at his heels.
	_sister.call("go_to", bike_x + 40.0)
	await world.call("walk_player", bike_x + 70.0, 55.0)
	while _sister.call("is_moving"):
		await get_tree().process_frame
	# She hops on behind him: a short dark, and they are already on the road.
	await world.call("blink", func() -> void:
		_sister.visible = false
		_held.queue_free()
		_set_parked(false)
		world.call("clear_flag", &"bike_at_school")
		world.call("set_flag", DONE)
		world.call("set_flag", RIDING)
		world.call("mission", "Antar Adik pulang", "Pulang naik sepeda. Ibu pasti sudah masak.")
		get_node(ride).call("start", bike_x + 70.0))
	world.call("hold", false)
	world.call("notice", "Berangkat pulang!")
	running = false
	finished = true


## She licks it, now and then looking down the street for him. The stick is gripped in her
## fist at her side; it tips and lifts with her hand, and never leaves it.
func _eat() -> void:
	var bob := create_tween().set_loops()
	bob.tween_property(_held, "rotation", -0.2, 0.5)
	bob.parallel().tween_property(_held, "position:y", -16.0, 0.5)
	bob.tween_property(_held, "rotation", 0.08, 0.6)
	bob.parallel().tween_property(_held, "position:y", -14.0, 0.6)
	await get_tree().create_timer(2.6, false).timeout
	_sister.call("face", spot - 100.0)
	await get_tree().create_timer(1.6, false).timeout
	_sister.call("face", spot + 100.0)
	_sweet.texture = _cell(BITTEN)
	await get_tree().create_timer(2.4, false).timeout
	bob.kill()
	_held.rotation = 0.0
	_held.position.y = -14.0


## At the hand: her front hand is the pixel at (30, 50) of her frame, 6 right of her feet and
## 14 above them. The sweet is drawn first and the fist over its stick.
func _make_sweet() -> void:
	_held = Node2D.new()
	_held.position = Vector2(6.5, -14.0)
	_held.z_index = 1
	_sister.add_child(_held)
	_sweet = Sprite2D.new()
	_sweet.texture = _cell(WHOLE)
	_sweet.position = Vector2(0.0, -2.0)
	_held.add_child(_sweet)
	var fist := Sprite2D.new()
	fist.texture = _cell(FIST)
	fist.position = Vector2(0.0, 0.5)
	_held.add_child(fist)


func _process_hold() -> void:
	if _held != null and is_instance_valid(_held):
		_held.scale.x = -1.0 if _sprite().flip_h else 1.0


func _sprite() -> AnimatedSprite2D:
	return _sister.get_node("Sprite") as AnimatedSprite2D


func _cell(rect: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = SWEETS
	texture.region = rect
	return texture


func _set_parked(on: bool) -> void:
	for path in parked:
		(get_node(path) as CanvasItem).visible = on
