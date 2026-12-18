extends CanvasLayer
## Raka's card with the place and time, station announcements at the side, and the key
## shortcuts in the bottom right corner.

const NOTICE_TIME := 4.5
const SCREEN := Vector2(426, 240)
## A new task is shown in full this long, then only by its title.
const MISSION_FULL := 8.0
## The key shortcuts are shown plainly this long after the last key, then fade back.
const KEYS_AWAKE := 6.0
const KEYS_DIM := 0.4
## Width of the boxes at the right edge.
const SIDE_WIDTH := 108.0
const NOTICE_TOP := 78.0
## [caption, then pairs of key cap and the action that lights it].
const SHORTCUTS := [
	["Jalan", ["A", &"move_left"], ["D", &"move_right"]],
	["Lari", ["Shift", &"run"]],
	["Lompat", ["Spasi", &"jump"]],
	["Aksi", ["E", &"interact"]],
]

var _notice_left: float = 0.0
var _mission_left: float = 0.0
var _keys: PanelContainer
var _keys_awake: float = KEYS_AWAKE * 2.0

var _card: NinePatchRect
var _clock: Label
var _notice: PanelContainer
var _notice_text: Label
## Action name -> its key cap, lit while held.
var _caps := {}
var _mission: PanelContainer
var _money: PanelContainer
var _money_text: Label


func _ready() -> void:
	_build_card()
	_build_notice()
	_build_keys()


func _process(delta: float) -> void:
	var pressed := false
	for action: StringName in _caps:
		var down := Input.is_action_pressed(action)
		pressed = pressed or down
		(_caps[action] as Control).self_modulate = PixelStyle.GOLD if down else Color.WHITE
	_keys_awake = KEYS_AWAKE if pressed else maxf(0.0, _keys_awake - delta)
	if _keys:
		_keys.modulate.a = move_toward(_keys.modulate.a, 1.0 if _keys_awake > 0.0 else KEYS_DIM, delta * 1.5)
	if _mission and _mission_left > 0.0:
		_mission_left -= delta
		if _mission_left <= 0.0:
			# Only the title stays on the screen; the detail has been read.
			(_mission.get_child(0).get_child(1) as Control).visible = false
			_mission.reset_size()
	if _notice_left > 0.0:
		_notice_left -= delta
		_notice.modulate.a = minf(1.0, _notice_left * 2.0)
		if _notice_left <= 0.0:
			_notice.hide()


func show_time(hour: int, minute: int) -> void:
	_clock.text = "%02d:%02d" % [hour, minute]


func notice(text: String) -> void:
	_notice_text.text = text
	_notice_left = NOTICE_TIME
	_notice.modulate.a = 1.0
	_notice.show()


## What Raka is meant to be doing, under his card.
func mission(title: String, detail: String) -> void:
	if _mission:
		_mission.queue_free()
	_mission = PanelContainer.new()
	_mission.name = "Mission"
	_mission.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(5, 1, 5, 2)))
	_mission.position = Vector2(-120, 29)
	_mission.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mission_left = MISSION_FULL
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", -2)
	_mission.add_child(lines)
	for spec: Array in [[title, PixelStyle.GOLD], [detail, PixelStyle.CREAM]]:
		var label := PixelStyle.text(Label.new(), spec[1])
		label.text = spec[0]
		lines.add_child(label)
	add_child(_mission)
	# Slides in from the edge in whole pixels, so a new task is noticed.
	var slide := _mission.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide.tween_method(func(x: float) -> void: _mission.position.x = roundf(x), -90.0, 3.0, 0.35)


func clear_mission() -> void:
	if _mission:
		_mission.queue_free()
		_mission = null


## What is in Raka's wallet, top right, with the key that opens his bag.
func money(amount: String) -> void:
	if _money == null:
		_money = PanelContainer.new()
		_money.name = "Money"
		_money.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(5, 1, 5, 2)))
		_money.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_money.add_child(row)
		_money_text = PixelStyle.text(Label.new(), Color("a8e0a0"))
		row.add_child(_money_text)
		var key := PixelStyle.text(Label.new(), Color("9a93a8"))
		key.text = "I: Tas"
		row.add_child(key)
		add_child(_money)
		var tuck := func() -> void: _money.position = Vector2(SCREEN.x - _money.size.x - 3.0, 3.0)
		_money.resized.connect(tuck)
		tuck.call_deferred()
	_money_text.text = amount


## The card steps aside while a message is open.
func set_reading(reading: bool) -> void:
	_card.visible = not reading
	if _mission:
		_mission.visible = not reading
	if _money:
		_money.visible = not reading
	# The dialogue box needs the room.
	_notice.self_modulate.a = 0.0 if reading else 1.0
	_notice_text.visible = not reading


func _build_card() -> void:
	_card = NinePatchRect.new()
	_card.name = "Card"
	_card.texture = load(PixelStyle.DIR + "panel.png") as Texture2D
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_card.set_patch_margin(side, 5)
	_card.position = Vector2(3, 3)
	_card.size = Vector2(80, 24)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)

	# Just his face, cut tighter than in the dialogue box, drawn pixel for pixel.
	var face := PixelStyle.raka_portrait()
	face.region = Rect2(face.region.position + Vector2(3, 4), Vector2(18, 18))
	var portrait := PixelStyle.picture(face, Rect2(3, 3, 18, 18))
	portrait.name = "Portrait"
	_card.add_child(portrait)

	var name_label := PixelStyle.text(Label.new(), PixelStyle.GOLD)
	name_label.name = "Name"
	name_label.text = "RAKA"
	name_label.position = Vector2(24, 2)
	_card.add_child(name_label)
	var place := PixelStyle.text(Label.new())
	place.name = "Place"
	place.text = "Arunika"
	place.position = Vector2(24, 11)
	_card.add_child(place)
	_clock = PixelStyle.text(Label.new(), Color("a8e0e0"))
	_clock.name = "Clock"
	_clock.position = Vector2(52, 2)
	_card.add_child(_clock)


func _build_notice() -> void:
	_notice = PanelContainer.new()
	_notice.name = "Notice"
	_notice.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(15, 2, 4, 3)))
	_notice.position = Vector2(SCREEN.x - SIDE_WIDTH - 3.0, NOTICE_TOP)
	_notice.custom_minimum_size = Vector2(SIDE_WIDTH, 17)
	_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice.visible = false
	add_child(_notice)
	_notice_text = PixelStyle.text(Label.new())
	_notice_text.name = "Text"
	_notice_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_text.custom_minimum_size = Vector2(SIDE_WIDTH - 19.0, 0)
	_notice.add_child(_notice_text)
	var bell := Sprite2D.new()
	bell.texture = load(PixelStyle.DIR + "bell.png") as Texture2D
	bell.position = _notice.position + Vector2(8, 8)
	_notice.visibility_changed.connect(func() -> void: bell.visible = _notice.visible)
	bell.visible = false
	add_child(bell)


func _build_keys() -> void:
	var plate := PanelContainer.new()
	plate.name = "Keys"
	plate.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(2, 1, 2, 1)))
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 2)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for shortcut: Array in SHORTCUTS:
		var group := HBoxContainer.new()
		group.add_theme_constant_override("separation", 1)
		bar.add_child(group)
		for pair: Array in shortcut.slice(1):
			var cap := PanelContainer.new()
			cap.add_theme_stylebox_override("panel", PixelStyle.box("key", 3, Vector4(2, 0, 2, 1)))
			var letter := PixelStyle.text(Label.new(), PixelStyle.INK, false)
			letter.text = pair[0]
			letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			letter.custom_minimum_size.x = 5
			cap.add_child(letter)
			group.add_child(cap)
			_caps[pair[1]] = cap
		var caption := PixelStyle.text(Label.new())
		caption.text = shortcut[0]
		group.add_child(caption)
	plate.add_child(bar)
	add_child(plate)
	_keys = plate
	# Keep it tucked into the corner whatever the text measures.
	var tuck := func() -> void: plate.position = (SCREEN - plate.size - Vector2(2, 2)).floor()
	plate.resized.connect(tuck)
	tuck.call()
