extends Node2D
## Small talk on the platform: one short exchange at a time, in one bubble. Ambient only.

const LINE_TIME := 3.0
## Height of the bubble's foot above the floor.
const HEAD := 56.0
const FLOOR := 192.0
## How far from the middle of the screen a speaker may be.
const NEAR := 170.0
const WRAP := 96.0
## Two people closer than this are having a chat.
const TOGETHER := 32.0

## Each talk is lines said in turn by two people.
const PAIRS := [
	["Panas pol ya hari ini.", "Iya, enaknya minum es."],
	["Udah makan belum?", "Belum, pengin soto tauto."],
	["Keretanya telat lagi?", "Nggak, pas kok. Tumben."],
	["Mudik kapan, Mas?", "Nunggu gajian dulu, hehe."],
	["Anakmu kelas berapa sekarang?", "Sudah SMA. Cepet banget, ya."],
	["Harga cabai naik lagi.", "Walah, sambelnya dikurangi dong."],
	["Nanti mampir ke rumah, ya.", "Siap. Sediain teh anget!"],
]
const ALONE := [
	"Aduh, sandalku mana tadi...",
	"Hmm, bau rotinya enak.",
	"Jangan lupa beli oleh-oleh.",
	"Sinyalnya hilang lagi.",
]
const HAGGLE := [
	"Kok mahal, Bu? Kurangi dikit.",
	"Waduh, sudah harga pas, Jeng.",
	"Beli tiga, lima belas ribu ya?",
	"Ya sudah, buat langganan.",
]

## Who takes part in the current talk.
var speakers: Array[Node2D] = []
var _lines: Array = []
var _index: int = 0
var _left: float = 0.0
var _wait: float = 6.0
var _bubble: Node2D
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()


func is_talking() -> bool:
	return not _lines.is_empty()


## The buyer haggles with the bread seller. Interrupts other small talk.
func haggle() -> void:
	var buyer := get_node_or_null("../NPCs/Buyer") as Node2D
	var seller := get_node_or_null("../NPCs/Vendor") as Node2D
	if buyer and seller:
		_say([buyer, seller], HAGGLE)


## People standing together near the middle of the screen start talking, if nobody
## already is. With no pair in sight, someone mutters to themselves.
func start_random() -> void:
	if is_talking():
		return
	var camera := get_viewport().get_camera_2d()
	var centre := camera.get_screen_center_position().x if camera else 213.0
	var near: Array[Node2D] = []
	for person: Node2D in get_node("../NPCs").get_children():
		# People with their own conversation keep quiet, so bubbles never hide a prompt.
		if absf(person.global_position.x - centre) < NEAR and not person.has_node("Talk"):
			near.append(person)
	var pairs: Array = []
	for first in near:
		for other in near:
			var gap := other.position.x - first.position.x
			if gap > 0.0 and gap <= TOGETHER:
				pairs.append([first, other])
	if not pairs.is_empty():
		_say(pairs[_random.randi() % pairs.size()], PAIRS[_random.randi() % PAIRS.size()])
	elif not near.is_empty():
		_say([near[_random.randi() % near.size()]], [ALONE[_random.randi() % ALONE.size()]])


func hush() -> void:
	_clear()


## A single line above one person, or above a spot on the platform.
func remark(speaker: Node2D, line: String) -> void:
	_say([speaker], [line])


func _process(delta: float) -> void:
	if not is_talking():
		_wait -= delta
		if _wait <= 0.0:
			_wait = _random.randf_range(9.0, 16.0)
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
	var interactor := get_tree().root.find_child("InteractionArea", true, false) as Interactor
	_bubble.visible = interactor == null or not interactor.is_reading()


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
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", PixelStyle.box("bubble", 4, Vector4(5, 2, 5, 3)))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text := PixelStyle.text(Label.new(), PixelStyle.INK, false)
	text.name = "Text"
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
