extends CanvasLayer
## The makers, shown once on a black screen between the engine's splash and the main menu:
## Metriks Studio | Nezzy. Any key or click moves on.

signal finished

const METRIKS := preload("res://assets/ui/logos/metriks_studio.png")
const NEZZY := preload("res://assets/ui/logos/nezzy.png")
const SCREEN := Vector2(426, 240)

## Black before the logos, fading in, held, fading out, and the black lifting off the menu.
const WAIT := 0.5
const IN := 1.1
const HOLD := 4.0
const OUT := 0.7
const LIFT := 0.8

var _black: ColorRect
var _logos: Control
var _tween: Tween
var _leaving := false


func _ready() -> void:
	layer = 60
	_black = ColorRect.new()
	_black.size = SCREEN
	_black.color = Color.BLACK
	add_child(_black)
	_logos = Control.new()
	_logos.modulate.a = 0.0
	_black.add_child(_logos)
	var metriks := _logo(METRIKS, Rect2(52, 82, 138, 76))
	var nezzy := _logo(NEZZY, Rect2(232, 98, 148, 44))
	var bar := ColorRect.new()
	bar.color = Color(0.93, 0.94, 0.97, 0.75)
	bar.position = Vector2(210.5, 120)
	bar.size = Vector2(1, 0)
	_logos.add_child(bar)
	_tween = create_tween()
	_tween.tween_interval(WAIT)
	_tween.tween_property(_logos, "modulate:a", 1.0, IN)
	# The two names come together and the bar opens between them.
	for moving: Array in [[metriks, -10.0], [nezzy, 10.0]]:
		var logo: Control = moving[0]
		var home := logo.position.x
		logo.position.x += moving[1]
		_tween.parallel().tween_property(logo, "position:x", home, IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(bar, "size:y", 64.0, IN).set_trans(Tween.TRANS_CUBIC)
	_tween.parallel().tween_property(bar, "position:y", 88.0, IN).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_interval(HOLD)
	_tween.tween_callback(leave)


func leave() -> void:
	if _leaving:
		return
	_leaving = true
	_tween.kill()
	var out := create_tween()
	out.tween_property(_logos, "modulate:a", 0.0, OUT * _logos.modulate.a)
	out.tween_property(_black, "color:a", 0.0, LIFT)
	await out.finished
	finished.emit()
	queue_free()


## Nothing under the black screen may be pressed by accident.
func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
		if event.is_pressed() and not event.is_echo():
			leave()


func _logo(texture: Texture2D, rect: Rect2) -> TextureRect:
	var logo := TextureRect.new()
	logo.texture = texture
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Logos are not pixel art: smooth, at the window's own resolution.
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.position = rect.position
	logo.size = rect.size
	_logos.add_child(logo)
	return logo
