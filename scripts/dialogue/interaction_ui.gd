extends CanvasLayer
## Shows the interaction prompt and the dialogue box. Holds no game logic.

## Characters revealed per second.
const TYPE_SPEED := 70.0
## Seconds of breath after a comma or the end of a sentence.
const BREATH := 0.22

var _target: Interactable
var _reading: bool = false
var _shown: float = 0.0
var _clock: float = 0.0
var _breath: float = 0.0

var _portrait: TextureRect
var _name_plate: PanelContainer
var _name: Label
var _arrow: TextureRect
## The large portrait beside the box, for those who have one.
var _bust: PanelContainer

@onready var _prompt: Label = $Prompt
@onready var _panel: Panel = $MessagePanel
@onready var _text: Label = $MessagePanel/Text


func _ready() -> void:
	_style_prompt()
	_build_box()


func _process(delta: float) -> void:
	if not _reading:
		return
	_clock += delta
	_breath -= delta
	if _breath <= 0.0:
		_reveal(delta * TYPE_SPEED)
	_text.visible_characters = int(_shown)
	_arrow.visible = int(_shown) >= _text.text.length()
	_arrow.position.y = 32.0 + float(int(_clock * 3.0) % 2)


## Shows some more letters, stopping for breath where a speaker would.
func _reveal(letters: float) -> void:
	var before := int(_shown)
	_shown += letters
	for i in range(before, mini(int(_shown), _text.text.length() - 1)):
		if _text.text[i] in ",.?!" and _text.text[i + 1] == " ":
			_shown = i + 1.0
			_breath = BREATH
			return


func set_target(target: Interactable) -> void:
	_target = target
	_refresh_prompt()


## With no speaker the line is Raka's own thought, and his face is shown.
func show_message(speaker: String, text: String, portrait: Texture2D = null) -> void:
	_reading = true
	_shown = 0.0
	_breath = 0.0
	_text.visible_characters = 0
	_text.text = text
	_name.text = speaker if speaker else "Raka"
	_portrait.texture = portrait if portrait else PixelStyle.raka_portrait()
	_name_plate.reset_size()
	_panel.show()
	_refresh_prompt()


func is_typing() -> bool:
	return _reading and int(_shown) < _text.text.length()


func finish_typing() -> void:
	_shown = _text.text.length()
	_breath = 0.0


## Stays up through a conversation, a little darker while somebody else is talking.
func show_bust(picture: Texture2D) -> void:
	if _bust == null:
		_bust = PanelContainer.new()
		_bust.name = "Bust"
		_bust.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(4, 4, 4, 4)))
		_bust.position = Vector2(342, 60)
		_bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art := PixelStyle.picture(null, Rect2(0, 0, 72, 72))
		art.name = "Art"
		art.custom_minimum_size = Vector2(72, 72)
		_bust.add_child(art)
		add_child(_bust)
	(_bust.get_node("Art") as TextureRect).texture = picture
	_bust.modulate = Color.WHITE
	_bust.show()


func dim_bust() -> void:
	if _bust:
		_bust.modulate = Color(0.62, 0.6, 0.7)


func hide_bust() -> void:
	if _bust:
		_bust.hide()


func hide_message() -> void:
	_reading = false
	_panel.hide()
	_refresh_prompt()


func _refresh_prompt() -> void:
	_prompt.visible = _target != null and not _reading
	if _prompt.visible:
		_prompt.text = "%s - %s" % [_interact_key(), _target.prompt_text]


func _interact_key() -> String:
	var event := InputMap.action_get_events("interact")[0] as InputEventKey
	return event.as_text_physical_keycode()


func _style_prompt() -> void:
	PixelStyle.text(_prompt)
	_prompt.add_theme_stylebox_override("normal", PixelStyle.box("panel", 5, Vector4(5, 1, 5, 2)))
	_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Grow from the middle so the frame hugs the words.
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.offset_left = 213.0
	_prompt.offset_right = 213.0


func _build_box() -> void:
	_panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5))
	var frame := PixelStyle.picture(load(PixelStyle.DIR + "portrait_frame.png") as Texture2D, Rect2(4, 5, 32, 32))
	_panel.add_child(frame)
	_portrait = PixelStyle.picture(null, Rect2(8, 9, 24, 24))
	_portrait.name = "Portrait"
	_panel.add_child(_portrait)

	_name_plate = PanelContainer.new()
	_name_plate.add_theme_stylebox_override("panel", PixelStyle.box("plate", 3, Vector4(4, 0, 4, 1)))
	_name_plate.position = Vector2(40, -6)
	_name_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_name_plate)
	_name = PixelStyle.text(Label.new(), PixelStyle.INK, false)
	_name.name = "Name"
	_name_plate.add_child(_name)

	PixelStyle.text(_text)
	_text.position = Vector2(41, 7)
	_text.size = Vector2(271, 34)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_arrow = PixelStyle.picture(null, Rect2(309, 32, 7, 7))
	var tip := AtlasTexture.new()
	tip.atlas = load(PixelStyle.DIR + "arrow.png") as Texture2D
	tip.region = Rect2(0, 0, 7, 7)
	_arrow.texture = tip
	_panel.add_child(_arrow)
