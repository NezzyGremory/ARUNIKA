extends CanvasLayer
## The boss screen, in iron and gold: Raka's mind and breath top left, Murkala's hold along
## the bottom under his name, the phase as gems, and the great cards that cross the middle.
## It only shows what it is told.

const ART := "res://assets/ui/boss/"
const COLOURS := {&"nalar": Color("e0902e"), &"napas": Color("7fb06a"), &"jurus": Color("e8c050"), &"pengaruh": Color("b01c38")}
const TRAIL := Color("f6ead0")
## Where each bar's inside is on screen.
const BARS := {&"nalar": Rect2(36, 12, 110, 7), &"napas": Rect2(36, 23, 86, 3), &"jurus": Rect2(36, 30, 86, 3), &"pengaruh": Rect2(63, 227, 300, 6)}

var _root: Control
var _bars := {}
var _phase: Label
var _state: Label
var _hint: Label
var _hint_fade: Tween
var _ready_key: Label
var _pips: Array[TextureRect] = []
var _card: Control


func _ready() -> void:
	layer = 6
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_picture("hud_raka", Vector2(6, 6))
	_picture("hud_boss", Vector2(45, 221))
	for which: StringName in BARS:
		_bar(which, BARS[which], COLOURS[which])
	var name_label := _label(Vector2(0, 209), 426, HORIZONTAL_ALIGNMENT_CENTER, Color("e6def0"))
	name_label.text = "M U R K A L A"
	_phase = _label(Vector2(262, 209), 80, HORIZONTAL_ALIGNMENT_RIGHT, PixelStyle.GOLD)
	for i in 3:
		_pips.append(_picture("gem_off", Vector2(346 + i * 9, 209)))
	_state = _label(Vector2(63, 209), 116, HORIZONTAL_ALIGNMENT_LEFT, Color("e8909c"))
	_hint = _label(Vector2(23, 44), 380, HORIZONTAL_ALIGNMENT_CENTER, PixelStyle.CREAM)
	_ready_key = _label(Vector2(128, 25), 40, HORIZONTAL_ALIGNMENT_LEFT, PixelStyle.GOLD)
	_ready_key.text = "Q"
	_ready_key.visible = false
	set_value(&"jurus", 0.0)
	_root.modulate.a = 0.0


## Every value is out of 100.
func set_value(which: StringName, value: float) -> void:
	var bar: Dictionary = _bars[which]
	var width: float = roundf(bar.width * clampf(value, 0.0, 100.0) / 100.0)
	var fill := bar.fill as ColorRect
	# Breath moves all the time, so it neither flashes nor leaves a trail.
	if which in [&"nalar", &"pengaruh"] and width < fill.size.x:
		var trail := bar.trail as ColorRect
		trail.size.x = maxf(trail.size.x, fill.size.x)
		trail.create_tween().tween_property(trail, "size:x", width, 0.5).set_delay(0.25)
		var flash := create_tween()
		flash.tween_property(fill, "modulate", Color(2.4, 2.4, 2.4), 0.04)
		flash.tween_property(fill, "modulate", Color.WHITE, 0.18)
	else:
		(bar.trail as ColorRect).size.x = width
	fill.size.x = width
	if which == &"jurus":
		# Full: it says which key, and beats until it is spent.
		_ready_key.visible = value >= 100.0
		fill.modulate = Color.WHITE.lerp(Color(1.8, 1.7, 1.4), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)) if value >= 100.0 else Color.WHITE


func set_phase(number: int, title: String) -> void:
	_phase.text = title
	for i in 3:
		_pips[i].texture = load(ART + ("gem_on.png" if i < number else "gem_off.png"))


func set_state(text: String) -> void:
	_state.text = text


func hint(text: String) -> void:
	if _hint.text == text:
		return
	_hint.text = text
	_hint.modulate.a = 0.0
	# Read, then out of the way.
	if _hint_fade:
		_hint_fade.kill()
	_hint_fade = _hint.create_tween()
	_hint_fade.tween_property(_hint, "modulate:a", 1.0, 0.25)
	_hint_fade.tween_interval(9.0)
	_hint_fade.tween_property(_hint, "modulate:a", 0.0, 1.0)


func show_bars(on: bool) -> void:
	create_tween().tween_property(_root, "modulate:a", 1.0 if on else 0.0, 0.5)


## A name across the middle of the screen: rules drawn outward, the words written in.
func title_card(title: String, under: String, seconds: float = 2.6, colour: Color = Color("c8203c")) -> void:
	if _card:
		_card.queue_free()
	var card := Control.new()
	_card = card
	add_child(card)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.0, 0.01, 0.8)
	shade.position = Vector2(0, 88)
	shade.size = Vector2(426, 60)
	card.add_child(shade)
	for y in [88.0, 147.0]:
		var line := ColorRect.new()
		line.color = colour
		line.position = Vector2(213, y)
		line.size = Vector2(0, 1)
		card.add_child(line)
		var draw := line.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		draw.tween_property(line, "position:x", 33.0, 0.9)
		draw.tween_property(line, "size:x", 360.0, 0.9)
	var big := _label(Vector2(0, 98), 213, HORIZONTAL_ALIGNMENT_CENTER, PixelStyle.CREAM, card)
	big.text = title
	big.scale = Vector2.ONE * 2.0
	big.add_theme_color_override("font_shadow_color", colour.darkened(0.2))
	big.visible_characters = 0
	big.create_tween().tween_property(big, "visible_characters", title.length(), 0.06 * title.length()).set_delay(0.3)
	var small := _label(Vector2(0, 128), 426, HORIZONTAL_ALIGNMENT_CENTER, PixelStyle.GOLD, card)
	small.text = under
	card.modulate.a = 0.0
	var tween := card.create_tween()
	tween.tween_property(card, "modulate:a", 1.0, 0.5)
	tween.tween_interval(seconds)
	tween.tween_property(card, "modulate:a", 0.0, 0.7)
	await tween.finished
	card.queue_free()
	if _card == card:
		_card = null


func _picture(art: String, at: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load(ART + art + ".png")
	picture.position = at
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(picture)
	return picture


func _bar(which: StringName, rect: Rect2, colour: Color) -> void:
	var parts := {"width": rect.size.x}
	for part: Array in [["trail", TRAIL], ["fill", colour]]:
		var block := ColorRect.new()
		block.color = part[1]
		block.position = rect.position
		block.size = rect.size
		block.clip_contents = true
		_root.add_child(block)
		parts[part[0]] = block
	# A lit top row and a dark bottom one give the fill its round.
	for edge: Array in [[0.0, colour.lightened(0.35)], [rect.size.y - 1.0, colour.darkened(0.45)]]:
		var line := ColorRect.new()
		line.color = edge[1]
		line.position.y = edge[0]
		line.size = Vector2(rect.size.x, 1)
		(parts.fill as ColorRect).add_child(line)
	_bars[which] = parts


func _label(at: Vector2, width: float, align: HorizontalAlignment, colour: Color, parent: Control = null) -> Label:
	var label := PixelStyle.text(Label.new(), colour)
	label.position = at
	label.size = Vector2(width, 12)
	label.horizontal_alignment = align
	(parent if parent else _root).add_child(label)
	return label
