extends CanvasLayer
## Shows the interaction prompt and the message box. Holds no game logic.

var _target: Interactable
var _reading: bool = false

@onready var _prompt: Label = $Prompt
@onready var _panel: PanelContainer = $MessagePanel
@onready var _text: Label = $MessagePanel/Text


func set_target(target: Interactable) -> void:
	_target = target
	_refresh_prompt()


func show_message(speaker: String, text: String) -> void:
	_reading = true
	_text.text = "%s: %s" % [speaker, text] if speaker else text
	_panel.show()
	_refresh_prompt()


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
