extends Node
## Breakfast time at home: the table is laid, the windows are light, and the family is
## getting ready. From six until ten. Put it under the Area; paths are relative to it.

const FROM := 6
const UNTIL := 10

## The windows show daylight from morning until the sun is going down, not only at breakfast.
const DAYLIGHT_UNTIL := 18

## Shown by day, from FROM until DAYLIGHT_UNTIL.
@export var day_windows: PackedStringArray = []
## Shown only in the morning, and hidden then.
@export var laid: PackedStringArray = []
@export var cleared: PackedStringArray = []
## One per person: {path, lines, greeting, frames (optional), stops (optional)}
@export var people: Array = []

var _morning := false
var _started := false
var _before := {}


func is_morning() -> bool:
	return _morning


func _process(_delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	_school(world, hour)
	var light := hour >= FROM and hour < DAYLIGHT_UNTIL
	for path in day_windows:
		(get_parent().get_node(path) as CanvasItem).visible = light
	var now := hour >= FROM and hour < UNTIL
	if _started and now == _morning:
		return
	_started = true
	_morning = now
	var area := get_parent()
	for path in laid:
		(area.get_node(path) as CanvasItem).visible = now
	for path in cleared:
		(area.get_node(path) as CanvasItem).visible = not now
	for entry: Dictionary in people:
		if now:
			_wake(area.get_node(entry["path"]), entry)
		elif _before.has(entry["path"]):
			_restore(area.get_node(entry["path"]), _before[entry["path"]])


## Whoever has gone to school is not at home until it is out.
func _school(world: Node, hour: int) -> void:
	for entry: Dictionary in people:
		if not entry.has("gone"):
			continue
		var person := get_parent().get_node(entry["path"]) as Node2D
		var away: bool = world.call("has_flag", entry["gone"]) and hour >= FROM and hour < 13 \
				and not world.call("has_flag", &"pickup_done")
		if away == person.has_meta(&"away"):
			continue
		if away:
			person.set_meta(&"away", true)
		else:
			person.remove_meta(&"away")
		person.visible = not away
		(person.get_node("Talk") as Interactable).enabled = not away


func _wake(person: Node2D, entry: Dictionary) -> void:
	var sprite := person.get_node("Sprite") as AnimatedSprite2D
	var talk := person.get_node("Talk") as Interactable
	_before[entry["path"]] = {"frames": sprite.sprite_frames, "stops": person.get("stops"), "message": talk.message,
			"extra": talk.extra_lines, "again": talk.again_lines, "greeting": person.get("greeting")}
	var lines: Array = entry["lines"]
	talk.message = lines[0]
	talk.extra_lines = PackedStringArray(lines.slice(1))
	talk.again_lines = PackedStringArray()
	person.set("greeting", entry["greeting"])
	if entry.has("frames"):
		_dress(sprite, entry["frames"])
	if entry.has("stops"):
		person.set("stops", entry["stops"])
		# Not yet on screen: they are already where the morning finds them.
		person.position.x = entry["stops"][0][0]


func _restore(person: Node2D, before: Dictionary) -> void:
	var talk := person.get_node("Talk") as Interactable
	talk.message = before["message"]
	talk.extra_lines = before["extra"]
	talk.again_lines = before["again"]
	person.set("greeting", before["greeting"])
	_dress(person.get_node("Sprite"), before["frames"])
	if before["stops"] != null:
		person.set("stops", before["stops"])


func _dress(sprite: AnimatedSprite2D, frames: SpriteFrames) -> void:
	var playing := sprite.animation
	sprite.sprite_frames = frames
	sprite.play(playing)
