extends CanvasLayer
## One small hint at a time. Each step is remembered in the session and never repeats.

const STEPS: Array[StringName] = [&"walk", &"run", &"interact", &"talk", &"schedule", &"exit"]
const HINTS := {
	&"walk": "Coba berjalan-jalan.",
	&"run": "Coba lari atau lompat.",
	&"interact": "Dekati sebuah benda, lalu tekan E",
	&"talk": "Tekan E di dekat orang untuk berbicara",
	&"schedule": "Periksa papan jadwal di ruang tunggu",
	&"exit": "Cari pintu keluar di ujung timur",
}
## Where the hint sits: at the right edge, under the sky.
const SIDE := Rect2(307, 42, 116, 0)
## Pixels walked before the first hint counts as learnt.
const WALK_DISTANCE := 48.0

var _world: Node
var _player: Player
var _interactor: Interactor
var _walked: float = 0.0

@onready var _panel: Control = $Panel
@onready var _text: Label = $Panel/Text


func setup(world: Node, player: Player, interactor: Interactor) -> void:
	_panel.add_theme_stylebox_override("panel", PixelStyle.box("panel", 5, Vector4(4, 2, 4, 3)))
	PixelStyle.text(_text)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = SIDE.size.x - 8.0
	_panel.position = SIDE.position
	_panel.size = SIDE.size
	_world = world
	_player = player
	_interactor = interactor
	player.state_changed.connect(_on_player_state_changed)
	interactor.message_opened.connect(_on_message_opened)
	interactor.message_closed.connect(_refresh)
	_refresh()


func current_step() -> StringName:
	for step in STEPS:
		if not _world.has_flag(&"tutorial_" + step):
			return step
	return &""


func complete(step: StringName) -> void:
	if _world.has_flag(&"tutorial_" + step):
		return
	_world.set_flag(&"tutorial_" + step)
	_refresh()


func _physics_process(delta: float) -> void:
	if _player == null or _walked >= WALK_DISTANCE:
		return
	if _player.state == Player.State.WALK or _player.state == Player.State.RUN:
		_walked += absf(_player.velocity.x) * delta
		if _walked >= WALK_DISTANCE:
			complete(&"walk")


func _on_player_state_changed(state: Player.State) -> void:
	if state == Player.State.RUN:
		complete(&"run")


func _on_message_opened(_line: String) -> void:
	complete(&"interact")
	if _interactor.speaker():
		complete(&"talk")
	var target := _interactor.reading()
	if target and target.name == &"ScheduleBoard":
		complete(&"schedule")
	_refresh()


func _refresh() -> void:
	var step := current_step()
	_panel.visible = step != &"" and not _interactor.is_reading()
	if step:
		_text.text = HINTS[step]
