extends Node
## After eleven an area goes quiet: people walk home, the pans go cold, strays have the street
## and the family sleeps. Nobody vanishes or turns up where the player can see it, except by
## walking to a door. Put it under the Area; every path is relative to the area.

const FROM := 23
const UNTIL := 6
## This far from the middle of the screen nothing can be seen.
const UNSEEN := 240.0
const PACE := 30.0

## [person, x of their door; NAN for the nearer end of the area]
@export var leavers: Array = []
## [sleeper, who goes to sleep there ("" for nobody drawn awake), what it covers ("")]
@export var sleepers: Array = []
## Only about late at night.
@export var strays: PackedStringArray = []
## Smoke that is put out and sounds that stop.
@export var smoke: PackedStringArray = []
@export var sounds: PackedStringArray = []
## [sprite with a window_glow material, share of windows still lit late at night]
@export var windows: Array = []

var _late := false
var _started := false
var _home := {}
var _rates := {}
var _lit := {}
var _walking := {}

@onready var _area: Node = get_parent()


static func late_at(hour: int) -> bool:
	return hour >= FROM or hour < UNTIL


func is_late() -> bool:
	return _late


func _ready() -> void:
	for leaver: Array in leavers:
		var person := _area.get_node(leaver[0]) as Node2D
		_home[leaver[0]] = person.position


# The clock is only right once the world has set it, so nothing is decided in _ready.
func _process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var late := late_at(int(world.get_node("WorldTime").call("hour")))
	var at_once := not _started
	if at_once or late != _late:
		_started = true
		_late = late
		_switch(late)
	for leaver: Array in leavers:
		if _late:
			_send_home(leaver, delta, at_once)
		else:
			_bring_back(leaver[0], at_once)
	for spec: Array in sleepers:
		_bed(spec)
	for path in strays:
		var stray := _area.get_node(path) as Node2D
		if stray.visible != _late and (at_once or _unseen(stray.position.x)):
			stray.visible = _late


# The materials belong to the scene file and outlive this visit, so they go back as they were.
func _exit_tree() -> void:
	for material: ShaderMaterial in _lit:
		material.set_shader_parameter(&"at_home", _lit[material])


## Things nobody would see change: smoke, sound, windows and whoever was chatting.
func _switch(late: bool) -> void:
	for path in smoke:
		var puff := _area.get_node(path)
		if not _rates.has(path):
			_rates[path] = puff.get("rate")
		puff.set("rate", 0.0 if late else _rates[path])
	for path in sounds:
		var sound := _area.get_node_or_null(path) as AudioStreamPlayer2D
		if sound and late:
			sound.stop()
		elif sound and not sound.playing:
			sound.play()
	for window: Array in windows:
		var material := (_area.get_node(window[0]) as CanvasItem).material as ShaderMaterial
		# Several houses may share one material.
		if not _lit.has(material):
			_lit[material] = material.get_shader_parameter(&"at_home")
		material.set_shader_parameter(&"at_home", window[1] if late else _lit[material])
	var chatter := _area.get_node_or_null("Chatter")
	if chatter:
		chatter.call("hush")


func _send_home(leaver: Array, delta: float, at_once: bool) -> void:
	var person := _area.get_node(leaver[0]) as Node2D
	if not person.visible:
		# Also stops those who were hidden before they ran a single frame.
		person.set_physics_process(false)
		return
	var talk := person.get_node_or_null("Talk") as Interactable
	var interactor := get_tree().get_first_node_in_group(&"interactor") as Interactor
	if talk and interactor and interactor.reading() == talk:
		return
	person.set_physics_process(false)
	if talk:
		talk.enabled = false
	var door: float = leaver[1]
	if is_nan(door):
		var width: float = (_area as Area).bounds.size.x
		door = -44.0 if person.position.x < width / 2.0 else width + 44.0
	if at_once or _unseen(person.position.x):
		person.visible = false
		return
	var sprite := person.get_node("Sprite") as AnimatedSprite2D
	if not _walking.has(leaver[0]):
		_walking[leaver[0]] = true
		sprite.speed_scale = 1.0
		sprite.play(&"walk")
	sprite.flip_h = door < person.position.x
	var pace: float = person.get("pace") if person.get("pace") != null else PACE
	person.position.x = move_toward(person.position.x, door, pace * delta)
	if person.position.x == door:
		person.visible = false


func _bring_back(path: String, at_once: bool) -> void:
	var person := _area.get_node(path) as Node2D
	if person.has_meta(&"away"):
		return
	if person.visible and not _walking.has(path):
		if at_once or person.is_physics_processing():
			return
	var home: Vector2 = _home[path]
	if not at_once and not (_unseen(home.x) and (not person.visible or _unseen(person.position.x))):
		return
	_walking.erase(path)
	person.position = home
	person.visible = true
	person.set_physics_process(true)
	var talk := person.get_node_or_null("Talk") as Interactable
	if talk:
		talk.enabled = true
	person.call("_carry_on")


func _bed(spec: Array) -> void:
	var sleeper := _area.get_node(spec[0]) as Node2D
	var asleep: bool = _late
	if spec[1] != "":
		asleep = not (_area.get_node(spec[1]) as Node2D).visible
	sleeper.visible = asleep
	var talk := sleeper.get_node_or_null("Talk") as Interactable
	if talk:
		talk.enabled = asleep
	if spec[2] != "":
		(_area.get_node(spec[2]) as Interactable).enabled = not asleep


func _unseen(x: float) -> bool:
	var camera := get_viewport().get_camera_2d()
	return camera != null and absf(x - camera.get_screen_center_position().x) >= UNSEEN
