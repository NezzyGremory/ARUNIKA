extends CanvasLayer
## Raka's bag and money. Opened with the "inventory" action; he stands still while it is open.

signal phone_put_away

const ITEMS := "res://resources/items/"
const ICONS := "res://assets/ui/items/items.png"
const STARTING: Array[String] = ["laptop", "hp", "roti", "air", "charger", "dompet", "baju"]
const ShopPoint := preload("res://scripts/interaction/shop_point.gd")
const COLUMNS := 4
const SLOT := 23.0

var money: int = 500000
## Item file name -> how many, in the order they were picked up.
var _owned := {}
var _picked: int = 0

var _player: Player
var _interactor: Interactor
var _hud: CanvasLayer
var _panel: Panel
var _slots: Node2D
var _cursor: ReferenceRect
var _title: Label
var _about: Label
var _cash: Label
var _phone: Control
## Taken out by a scene, not from the bag: putting it away gives nothing back to the player.
var _lent := false
## What Raka last said about an item; cleared on picking another.
var _remark := ""


func setup(player: Player, interactor: Interactor, hud: CanvasLayer) -> void:
	_player = player
	_interactor = interactor
	_hud = hud
	# Added here, not in project.godot, which the open editor would overwrite.
	if not InputMap.has_action(&"inventory"):
		InputMap.add_action(&"inventory")
		for code: Key in [KEY_I, KEY_TAB]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(&"inventory", key)
	for action: StringName in [&"menu_up", &"menu_down"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for code: Key in ([KEY_W, KEY_UP] if action == &"menu_up" else [KEY_S, KEY_DOWN]):
				var key := InputEventKey.new()
				key.physical_keycode = code
				InputMap.action_add_event(action, key)
	layer = 3
	_build()
	for id in STARTING:
		add_item(id)
	interactor.message_opened.connect(_on_message_opened)
	_refresh()


func add_item(id: String) -> void:
	_owned[id] = _owned.get(id, 0) + 1
	_refresh()


func item_names() -> Array:
	return _owned.keys().map(func(id: String) -> String: return _item(id).get("title"))


func is_open() -> bool:
	return _panel.visible or _phone.visible


func _process(_delta: float) -> void:
	if _panel == null:
		return
	if not is_open():
		# Not while the opening is playing or a message is up.
		if Input.is_action_just_pressed("inventory") and _player.is_physics_processing() and not _interactor.is_reading():
			_set_open(true)
		return
	if _lent:
		if Input.is_action_just_pressed("inventory") or not _phone.call("handle_input"):
			_phone.call("close")
			_lent = false
			phone_put_away.emit()
		return
	if Input.is_action_just_pressed("inventory"):
		_set_open(false)
		return
	if _phone.visible:
		if not _phone.call("handle_input"):
			_phone.call("close")
			_panel.visible = true
		return
	if Input.is_action_just_pressed("cancel"):
		_set_open(false)
		return
	if Input.is_action_just_pressed("interact"):
		_use(_owned.keys()[_picked])
		return
	var step := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
	if step != 0:
		_picked = posmod(_picked + step, _owned.size())
		_remark = ""
		_refresh()


## Raka looks at his phone in the middle of a scene. Over once the player has put it away.
func show_phone() -> void:
	_lent = true
	_phone.call("open")
	await phone_put_away


func _use(id: String) -> void:
	if id == "hp":
		_panel.visible = false
		_phone.call("open")
		return
	_remark = _item(id).get("use_line")
	_refresh()


func _set_open(open: bool) -> void:
	_panel.visible = open
	_remark = ""
	if not open:
		_phone.call("close")
	(get_node("../InteractionUI") as CanvasLayer).visible = not open
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(not open)
	_interactor.set_physics_process(not open)
	if open:
		(_player.get_node("AnimatedSprite2D") as AnimatedSprite2D).play(&"idle")
		_refresh()


## A shop sells on the second press: the first line is the offer.
func _on_message_opened(_text: String) -> void:
	var shop := _interactor.reading() as ShopPoint
	if shop == null:
		return
	if _interactor.line_index() == 0 and money < shop.price:
		_interactor.continue_with(PackedStringArray([shop.refusal]))
	elif _interactor.line_index() == 1 and money >= shop.price:
		money -= shop.price
		add_item(shop.item)


func _item(id: String) -> Resource:
	return load(ITEMS + id + ".tres")


func _rupiah() -> String:
	var digits := str(money)
	var grouped := ""
	while digits.length() > 3:
		grouped = "." + digits.right(3) + grouped
		digits = digits.left(digits.length() - 3)
	return "Rp" + digits + grouped


func _build() -> void:
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5))
	_panel.position = Vector2(83, 56)
	_panel.size = Vector2(260, 108)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var heading := PixelStyle.text(Label.new(), PixelStyle.GOLD)
	heading.text = "TAS RAKA"
	heading.position = Vector2(9, 5)
	_panel.add_child(heading)
	_cash = PixelStyle.text(Label.new(), Color("a8e0a0"))
	_cash.position = Vector2(150, 5)
	_cash.size = Vector2(101, 12)
	_cash.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_panel.add_child(_cash)

	_slots = Node2D.new()
	_panel.add_child(_slots)
	_cursor = ReferenceRect.new()
	_cursor.editor_only = false
	_cursor.border_color = PixelStyle.GOLD
	_cursor.border_width = 1.0
	_cursor.size = Vector2(SLOT - 2, SLOT - 2)
	_panel.add_child(_cursor)

	_title = PixelStyle.text(Label.new(), PixelStyle.GOLD)
	_title.position = Vector2(120, 22)
	_panel.add_child(_title)
	_about = PixelStyle.text(Label.new())
	_about.position = Vector2(120, 36)
	_about.custom_minimum_size.x = 132
	_about.size = Vector2(132, 40)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_about)

	var hint := PixelStyle.text(Label.new(), Color("9a93a8"))
	hint.text = "A/D pilih   E pakai   I/Esc tutup"
	hint.position = Vector2(9, 91)
	_panel.add_child(hint)
	_build_phone()


## The phone, and the box beside it where Raka thinks aloud.
func _build_phone() -> void:
	var say := Panel.new()
	say.name = "Say"
	say.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5))
	say.position = Vector2(6, 92)
	say.size = Vector2(128, 90)
	say.visible = false
	say.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(say)
	say.add_child(PixelStyle.picture(PixelStyle.raka_portrait(), Rect2(6, 5, 24, 24)))
	var who := PixelStyle.text(Label.new(), PixelStyle.GOLD)
	who.text = "Raka"
	who.position = Vector2(34, 11)
	say.add_child(who)
	var line := PixelStyle.text(Label.new())
	line.name = "Line"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 114
	line.position = Vector2(7, 32)
	line.size = Vector2(114, 52)
	say.add_child(line)
	_phone = load("res://scripts/ui/phone_ui.gd").new()
	add_child(_phone)
	_phone.call("setup", say)


func _refresh() -> void:
	if _hud:
		_hud.call("money", _rupiah())
	if _panel == null or _owned.is_empty():
		return
	_cash.text = _rupiah()
	for child in _slots.get_children():
		_slots.remove_child(child)
		child.queue_free()
	var sheet := load(ICONS) as Texture2D
	var index := 0
	for id: String in _owned:
		var at := Vector2(9 + (index % COLUMNS) * SLOT, 21 + floorf(index / float(COLUMNS)) * SLOT)
		var back := ColorRect.new()
		back.position = at
		back.size = Vector2(SLOT - 2, SLOT - 2)
		back.color = Color(0, 0, 0, 0.35)
		_slots.add_child(back)
		var cell := AtlasTexture.new()
		cell.atlas = sheet
		cell.region = Rect2(int(_item(id).get("icon")) * 16, 0, 16, 16)
		_slots.add_child(PixelStyle.picture(cell, Rect2(at + Vector2(3, 3), Vector2(16, 16))))
		if _owned[id] > 1:
			var count := PixelStyle.text(Label.new())
			count.text = str(_owned[id])
			count.position = at + Vector2(14, 10)
			_slots.add_child(count)
		if index == _picked:
			_cursor.position = at
			_title.text = _item(id).get("title")
			_about.text = _item(id).get("description") if _remark.is_empty() else "Raka: " + _remark
		index += 1
