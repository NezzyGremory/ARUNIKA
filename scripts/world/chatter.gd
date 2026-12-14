extends Node2D
## Small talk on the platform: one short exchange at a time, in one bubble. Ambient only.

const LINE_TIME := 3.0
## Height of the bubble's foot above the floor.
const HEAD := 56.0
const FLOOR := 192.0
## How far from the middle of the screen a speaker may be.
const NEAR := 170.0
const WRAP := 96.0

## What people say here, set by the area. Each talk is lines said in turn by two people.
@export var pairs: Array = []
## Muttered by someone with nobody beside them.
@export var alone: Array = []
@export var haggling: Array = []
## Node name of the left one of a pair -> their own talks, in place of `pairs`.
@export var own_talks: Dictionary = {}
## Two people closer than this are having a chat.
@export var together: float = 32.0
## Seconds of quiet between one talk and the next, shortest and longest.
@export var every: Vector2 = Vector2(9.0, 16.0)

## Who takes part in the current talk.
var speakers: Array[Node2D] = []
var _lines: Array = []
var _index: int = 0
var _left: float = 0.0
var _wait: float = 6.0
var _bubble: Node2D
var _random := RandomNumberGenerator.new()
var _unshaded := CanvasItemMaterial.new()


func _ready() -> void:
	_random.randomize()
	# Speech is for the player to read, so the night does not darken it.
	_unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED


func is_talking() -> bool:
	return not _lines.is_empty()


## The buyer haggles with the bread seller. Interrupts other small talk.
func haggle() -> void:
	var buyer := get_node_or_null("../NPCs/Buyer") as Node2D
	var seller := get_node_or_null("../NPCs/Vendor") as Node2D
	if buyer and seller:
		_say([buyer, seller], haggling)


## People standing together near the middle of the screen start talking, if nobody
## already is. With no pair in sight, someone mutters to themselves.
func start_random() -> void:
	if is_talking():
		return
	var camera := get_viewport().get_camera_2d()
	var centre := camera.get_screen_center_position().x if camera else 213.0
	var near: Array[Node2D] = []
	var people := get_node_or_null("../NPCs")
	if people == null:
		return
	for person: Node2D in people.get_children():
		# People with their own conversation keep quiet, so bubbles never hide a prompt.
		if person.visible and absf(person.global_position.x - centre) < NEAR and not person.has_node("Talk"):
			near.append(person)
	var couples: Array = []
	for first in near:
		for other in near:
			var gap := other.position.x - first.position.x
			if gap > 0.0 and gap <= together:
				couples.append([first, other])
	if not couples.is_empty() and not pairs.is_empty():
		var couple: Array = couples[_random.randi() % couples.size()]
		var talks: Array = own_talks.get(str((couple[0] as Node).name), pairs)
		_say(couple, talks[_random.randi() % talks.size()])
	elif not near.is_empty() and not alone.is_empty():
		_say([near[_random.randi() % near.size()]], [alone[_random.randi() % alone.size()]])


func hush() -> void:
	_clear()


## A single line above one person, or above a spot on the platform.
func remark(speaker: Node2D, line: String) -> void:
	_say([speaker], [line])


## A short exchange between these people, in turn.
func talk(who: Array, lines: Array) -> void:
	_say(who, lines)


func _process(delta: float) -> void:
	if not is_talking():
		_wait -= delta
		if _wait <= 0.0:
			_wait = _random.randf_range(every.x, every.y)
			start_random()
		return
	_left -= delta
	if _left <= 0.0:
		_index += 1
		if _index >= _lines.size():
			_clear()
			return
		_show_line()
	var speaker := speakers[_index % speakers.size()]
	if not is_instance_valid(speaker):
		_clear()
		return
	_bubble.position.x = roundf(speaker.position.x)
	# Nothing competes with a real conversation.
	var interactor := get_tree().get_first_node_in_group(&"interactor") as Interactor
	var dialogue := get_node_or_null("../Dialogue")
	_bubble.visible = (interactor == null or not interactor.is_reading()) \
			and (dialogue == null or not dialogue.call("is_playing"))


func _say(who: Array, lines: Array) -> void:
	_clear()
	speakers.assign(who)
	_lines = lines
	_index = 0
	_show_line()


func _clear() -> void:
	_lines = []
	_drop_bubble()


func _drop_bubble() -> void:
	if _bubble:
		remove_child(_bubble)
		_bubble.queue_free()
		_bubble = null


func _show_line() -> void:
	_drop_bubble()
	_left = LINE_TIME
	_bubble = Node2D.new()
	_bubble.material = _unshaded
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", PixelStyle.box("bubble", 4, Vector4(5, 2, 5, 3)))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.use_parent_material = true
	var text := PixelStyle.text(Label.new(), PixelStyle.INK, false)
	text.name = "Text"
	text.use_parent_material = true
	text.text = _lines[_index]
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var width := text.get_theme_font("font").get_string_size(text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	if width > WRAP:
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = minf(width, WRAP)
	box.add_child(text)
	_bubble.add_child(box)
	_bubble.position = Vector2(speakers[_index % speakers.size()].position.x, FLOOR - HEAD)
	add_child(_bubble)
	# Sit the box on its foot, centred over the speaker, whenever its size settles.
	var place := func() -> void: box.position = Vector2(-roundf(box.size.x / 2.0), -box.size.y)
	box.resized.connect(place)
	place.call()
