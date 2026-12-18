extends Node
## Home from school, in time for lunch: Ibu has laid the table, they wash up, sit down and
## talk about nothing in particular. Runs once, when the ride home has brought them in.
## Put it under the ground floor; paths are relative to the Area.

const READY := &"home_for_lunch"
const DONE := &"lunch_done"
const TALKS := "res://resources/dialogue/pulang/"
const UNIFORM := preload("res://resources/characters/anak_adikpagi_frames.tres")
const NOON := 12

@export var mother: NodePath
@export var sister: NodePath
## The table as it stands every day, and the one that is laid with lunch.
@export var plain_table: NodePath
@export var laid_table: NodePath
## Where each of them stands at the table.
@export var raka_at: float = 428.0
@export var sister_at: float = 508.0
@export var mother_at: float = 536.0

var running := false
var finished := false
var told := PackedStringArray()

var _started := false
var _frames: SpriteFrames
var _home_x := 0.0


func _process(_delta: float) -> void:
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
	var area := get_parent()
	var ibu := area.get_node(mother) as Node2D
	var adik := area.get_node(sister) as Node2D
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var clock := world.get_node("WorldTime")
	var dialogue := area.get_node("Dialogue")
	dialogue.set("speakers", {"ibu": {"name": "Ibu", "node": ibu, "head": 19},
			"adik": {"name": "Adik", "node": adik, "head": 19}})
	world.call("hold", true)
	_freeze(ibu)
	_freeze(adik)
	var adik_sprite := adik.get_node("Sprite") as AnimatedSprite2D
	_frames = adik_sprite.sprite_frames
	_home_x = adik.position.x
	adik_sprite.sprite_frames = UNIFORM
	clock.call("set_time", NOON, 0)
	world.call("notice", "Jam dua belas siang.")
	# They come in together; she is already out of the door ahead of him.
	adik.position.x = player.position.x + 26.0
	_look(ibu, false)
	_look(adik, false)
	(area.get_node(plain_table) as CanvasItem).visible = false
	(area.get_node(laid_table) as CanvasItem).visible = true
	await _say(dialogue, "tiba")
	_go(adik, sister_at, 5.4)
	await world.call("walk_player", raka_at, 60.0)
	_look(adik, true)
	_look(ibu, true)
	world.call("face_player", ibu.position.x)
	_go(ibu, mother_at - 6.0, 0.4)
	adik_sprite.play(&"sit")
	await get_tree().create_timer(0.8, false).timeout
	await _say(dialogue, "makan")
	await _say(dialogue, "selesai")
	# Ibu clears away, and Adik goes off to change.
	(area.get_node(laid_table) as CanvasItem).visible = false
	(area.get_node(plain_table) as CanvasItem).visible = true
	adik_sprite.sprite_frames = _frames
	adik.position.x = _home_x
	_release(ibu)
	_release(adik)
	clock.call("set_time", 13, 0)
	world.call("set_flag", DONE)
	world.call("clear_flag", READY)
	world.call("mission", "Ke kamar", "Datanya menunggu di meja belajar, di lantai atas.")
	world.call("hold", false)
	running = false
	finished = true


func _say(dialogue: Node, talk: String) -> void:
	await dialogue.call("play", load(TALKS + talk + ".tres"))
	told.append(talk)


func _freeze(person: Node2D) -> void:
	person.set_physics_process(false)
	(person.get_node("Sprite") as AnimatedSprite2D).play(&"idle")
	var point := person.get_node_or_null("Talk") as Interactable
	if point:
		point.enabled = false


func _release(person: Node2D) -> void:
	person.set_physics_process(true)
	var point := person.get_node_or_null("Talk") as Interactable
	if point:
		point.enabled = true


func _look(person: Node2D, left: bool) -> void:
	(person.get_node("Sprite") as AnimatedSprite2D).flip_h = left
	(person.get_node("Sprite") as AnimatedSprite2D).play(&"idle")


## Walks on the spot of the area, at the pace that covers the way in this long.
func _go(person: Node2D, x: float, seconds: float) -> void:
	var sprite := person.get_node("Sprite") as AnimatedSprite2D
	sprite.flip_h = x < person.position.x
	sprite.play(&"walk")
	var walk := create_tween()
	walk.tween_property(person, "position:x", x, seconds)
	walk.tween_callback(func() -> void: sprite.play(&"idle"))
