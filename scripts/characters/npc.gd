extends Node2D
## A background person. Stands or sits in one place; has no physics, so it never blocks
## Raka. Busy people rest now and then, and those with nobody beside them look around;
## each keeps their own time. Talking is done by an optional Interactable child named Talk.

## Anything further than this from the camera centre is paused.
const ACTIVE_DISTANCE := 280.0
## Closer than this, two people are together and keep facing each other.
const TOGETHER := 40.0
## Seconds between small changes, and how long one lasts.
const CARRY_ON := Vector2(6.0, 14.0)
const PAUSE := Vector2(1.6, 3.5)
## Kept up while talking, since the hands do half of it.
const GESTURES: Array[StringName] = [&"proud"]
## How near Raka comes before someone calls out to him.
const GREETING_DISTANCE := 46.0
## Put away for the length of a pause. Anything else stays in the hands, held still.
const POCKETED: Array[StringName] = [&"smoke", &"phone", &"watch", &"haggle"]

@export_enum("standing", "sitting", "vendor", "officer") var kind: String = "standing"
## Turned to the left, towards whoever they are talking to.
@export var face_left: bool = false
## What a person is busy with, shown by their "act" animation. Empty means nothing.
@export var activity: StringName = &""
## Called out once as Raka passes, through the area's Chatter. Not by people he has already
## talked to.
@export var greeting: String = ""

var _left: float = 0.0
var _pausing := false
var _talking := false
var _alone := true
var _random := RandomNumberGenerator.new()

@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite")


func _ready() -> void:
	if _sprite == null:
		set_physics_process(false)
		return
	# Seeded by name: lively, yet the same on every run.
	_random.seed = hash(name)
	for other in get_parent().get_children():
		if other != self and other is Node2D and absf((other as Node2D).position.x - position.x) <= TOGETHER:
			_alone = false
	_carry_on()
	# So a crowd does not breathe in unison.
	_sprite.frame = int(position.x) % _sprite.sprite_frames.get_frame_count(_sprite.animation)
	var talk := get_node_or_null("Talk") as Interactable
	if talk:
		talk.opened.connect(_on_talk_opened)
		talk.closed.connect(_on_talk_closed)


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	var active := camera == null \
			or absf(global_position.x - camera.get_screen_center_position().x) < ACTIVE_DISTANCE
	_sprite.speed_scale = 1.0 if active else 0.0
	if not active or _talking:
		return
	_greet()
	_left -= delta
	if _left > 0.0:
		return
	if _pausing:
		_carry_on()
	else:
		_pause()


func _carry_on() -> void:
	_pausing = false
	_left = _random.randf_range(CARRY_ON.x, CARRY_ON.y)
	_sprite.flip_h = face_left
	_sprite.play(&"act" if activity != &"" else _resting())


func _pause() -> void:
	_pausing = true
	_left = _random.randf_range(PAUSE.x, PAUSE.y)
	if activity in POCKETED:
		_sprite.play(_resting())
	elif activity != &"":
		_sprite.pause()
	if _alone and kind in ["standing", "officer"] and _random.randf() < 0.6:
		_sprite.flip_h = not face_left


func _greet() -> void:
	if greeting == "":
		return
	var raka := get_tree().get_first_node_in_group(&"player") as Node2D
	if raka == null or absf(raka.global_position.x - global_position.x) > GREETING_DISTANCE:
		return
	var talk := get_node_or_null("Talk") as Interactable
	var interactor := get_tree().get_first_node_in_group(&"interactor") as Interactor
	var chatter := get_node_or_null("../../Chatter")
	if chatter == null or chatter.call("is_talking") or (interactor and interactor.is_reading()):
		return
	if talk == null or not talk.is_known():
		chatter.call("remark", self, greeting)
		if kind != "vendor":
			_sprite.flip_h = raka.global_position.x < global_position.x
	greeting = ""


func _resting() -> StringName:
	return &"sit" if kind == "sitting" else &"idle"


## Turns to whoever came to talk, and back to their own business afterwards.
func _on_talk_opened(visitor: Node2D) -> void:
	_talking = true
	if visitor and absf(visitor.global_position.x - global_position.x) > 2.0:
		_sprite.flip_h = visitor.global_position.x < global_position.x
	if activity in GESTURES:
		_sprite.play(&"act")


func _on_talk_closed() -> void:
	_talking = false
	_carry_on()
