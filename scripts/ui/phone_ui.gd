extends Control
## Raka's phone: a home screen, the WA chat list and one conversation at a time.
## Each view is rebuilt when shown; the bag decides when the phone is out.

enum View { HOME, LIST, CHAT }

const CHATS := "res://resources/dialogue/chats/"
const WALLPAPER := "res://assets/ui/phone/wallpaper.png"
const ORDER: Array[String] = ["ibu", "adik", "grup_angkatan", "kelompok", "statistika", "jarkom", "bagas", "dimas"]
const GRUMBLE := "Duh, gini amat hidup gua. Kaga ada cewe. WA isinya grup kuliah sama kelompok doang."
const SCREEN := Vector2(142, 204)
const ROW := 23.0
const WA := Color("2f7d5b")
const PAPER := Color("e9e2d4")
const INK := Color("1b1424")

var _view: View = View.HOME
var _picked: int = 0
var _grumbled := false
var _say: Control
var _screen: ColorRect


func setup(say: Control) -> void:
	_say = say
	name = "Phone"
	position = Vector2(140, 14)
	size = Vector2(150, 212)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_block(self, Rect2(Vector2.ZERO, size), INK)
	_block(self, Rect2(1, 1, 148, 210), Color("4a4a5e"))
	_screen = _block(self, Rect2(Vector2(4, 4), SCREEN), INK)
	_screen.clip_contents = true


func open() -> void:
	visible = true
	_show(View.HOME)


func close() -> void:
	visible = false
	_say.visible = false


## One frame of input. False once Raka puts the phone away.
func handle_input() -> bool:
	if _say.visible:
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("cancel"):
			_say.visible = false
		return true
	if Input.is_action_just_pressed("cancel"):
		if _view == View.HOME:
			return false
		_show(View.HOME if _view == View.LIST else View.LIST)
	elif Input.is_action_just_pressed("interact"):
		if _view == View.HOME:
			_show(View.LIST)
			if not _grumbled:
				_grumbled = true
				_say.visible = true
		elif _view == View.LIST:
			_show(View.CHAT)
	elif _view == View.LIST:
		var down := Input.is_action_just_pressed("menu_down") or Input.is_action_just_pressed("move_right")
		var up := Input.is_action_just_pressed("menu_up") or Input.is_action_just_pressed("move_left")
		if down or up:
			_picked = posmod(_picked + (1 if down else -1), ORDER.size())
			_show(View.LIST)
	return true


func _show(view: View) -> void:
	_view = view
	for child in _screen.get_children():
		_screen.remove_child(child)
		child.queue_free()
	match view:
		View.HOME:
			_home()
		View.LIST:
			_list()
		View.CHAT:
			_chat()


func _home() -> void:
	_screen.add_child(PixelStyle.picture(load(WALLPAPER) as Texture2D, Rect2(Vector2.ZERO, SCREEN)))
	_label("16:30", Rect2(0, 8, 142, 12), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_label("Minggu sore", Rect2(0, 20, 142, 12), Color("f0e4ff"), HORIZONTAL_ALIGNMENT_CENTER)
	# The dock, over the bottom of the picture.
	_block(_screen, Rect2(0, 172, 142, 32), Color(0.1, 0.06, 0.16, 0.72))
	_block(_screen, Rect2(9, 175, 26, 26), PixelStyle.GOLD)
	_block(_screen, Rect2(11, 177, 22, 22), WA)
	_label("WA", Rect2(9, 182, 26, 12), PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	_label("E buka", Rect2(42, 182, 90, 12), Color.WHITE)


func _header(title: String) -> void:
	_block(_screen, Rect2(Vector2.ZERO, SCREEN), PAPER)
	_block(_screen, Rect2(0, 0, 142, 17), WA)
	_label(title, Rect2(5, 3, 132, 12), PAPER)


func _list() -> void:
	_header("WA")
	for i in ORDER.size():
		var chat := load(CHATS + ORDER[i] + ".tres")
		var top := 18.0 + i * ROW
		if i == _picked:
			_block(_screen, Rect2(0, top, 142, ROW - 1), Color("cfe8d0"))
		_block(_screen, Rect2(3, top + 3, 15, 15), Color.from_hsv(i / float(ORDER.size()), 0.45, 0.75))
		var title: String = chat.get("title")
		_label(title.left(1), Rect2(3, top + 4, 15, 12), INK, HORIZONTAL_ALIGNMENT_CENTER)
		_label(title, Rect2(22, top, 118, 11), INK)
		var messages: PackedStringArray = chat.get("messages")
		_label(messages[messages.size() - 1], Rect2(22, top + 10, 118, 11), Color("6d6a78"))


func _chat() -> void:
	var chat := load(CHATS + ORDER[_picked] + ".tres")
	_header(chat.get("title"))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	column.position = Vector2(4, 21)
	column.size = Vector2(134, 180)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(column)
	for message: String in chat.get("messages"):
		var mine := message.begins_with("Raka: ")
		var bubble := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("cfe8b8") if mine else Color.WHITE
		style.set_content_margin_all(3)
		style.set_corner_radius_all(2)
		style.anti_aliasing = false
		bubble.add_theme_stylebox_override("panel", style)
		bubble.size_flags_horizontal = Control.SIZE_SHRINK_END if mine else Control.SIZE_SHRINK_BEGIN
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var text := PixelStyle.text(Label.new(), INK, false)
		text.text = message.trim_prefix("Raka: ")
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 108
		bubble.add_child(text)
		column.add_child(bubble)


func _block(parent: Control, rect: Rect2, colour: Color) -> ColorRect:
	var block := ColorRect.new()
	block.position = rect.position
	block.size = rect.size
	block.color = colour
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(block)
	return block


func _label(text: String, rect: Rect2, colour: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var label := PixelStyle.text(Label.new(), colour, false)
	label.text = text
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.horizontal_alignment = align
	label.position = rect.position
	label.size = rect.size
	_screen.add_child(label)
