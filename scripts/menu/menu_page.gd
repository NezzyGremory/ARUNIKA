extends CanvasLayer
## A page over the menu's landscape: a dark framed card with a heading, faded in and out.
## Settings and Credits extend it.

signal closed

const CARD := Rect2(98, 42, 230, 162)
const GOLD := Color(0.93, 0.8, 0.55)
const CREAM := Color("f6ead0")
const FADE := 0.35

var _open := false
var _root: Control
var _fade: Tween


func _ready() -> void:
	layer = 6
	_root = Control.new()
	_root.name = "Root"
	_root.size = Vector2(426, 240)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.visible = false
	_root.modulate.a = 0.0
	_root.draw.connect(_draw_page)
	add_child(_root)
	_build()


func is_open() -> bool:
	return _open


func open() -> void:
	_open = true
	_root.visible = true
	_to(1.0)


func close() -> void:
	if not _open:
		return
	_open = false
	_to(0.0)
	closed.emit()


func _to(alpha: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_root, "modulate:a", alpha, FADE).set_trans(Tween.TRANS_SINE)
	if alpha == 0.0:
		_fade.tween_callback(func() -> void: _root.visible = false)


func _process(_delta: float) -> void:
	if _root.visible:
		_root.queue_redraw()


func _build() -> void:
	pass


func _draw_page() -> void:
	_root.draw_rect(CARD, Color(0.09, 0.06, 0.13, 0.82))
	_root.draw_rect(CARD.grow(-3), Color(GOLD, 0.55), false, 1.0)
	_root.draw_rect(CARD, Color(GOLD, 0.25), false, 1.0)
	for corner: Vector2 in [CARD.position + Vector2(3, 3), Vector2(CARD.end.x - 3, CARD.position.y + 3),
			Vector2(CARD.position.x + 3, CARD.end.y - 3), CARD.end - Vector2(3, 3)]:
		_diamond(corner, 3, GOLD)
	var line := CARD.position.y + 28
	_root.draw_rect(Rect2(CARD.position.x + 24, line, CARD.size.x - 48, 1), Color(GOLD, 0.5))
	_diamond(Vector2(213, line), 3, GOLD)


func _diamond(at: Vector2, radius: int, colour: Color) -> void:
	for d in range(-radius, radius + 1):
		_root.draw_rect(Rect2(at.x - (radius - absi(d)), at.y + d, (radius - absi(d)) * 2 + 1, 1), colour)


func _label(text: String, rect: Rect2, colour: Color = CREAM, centred: bool = false) -> Label:
	var label := PixelStyle.text(Label.new(), colour)
	label.text = text
	label.position = rect.position
	label.size = rect.size
	if centred:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(label)
	return label
