extends Node2D
## Controls the main menu: which page is up, what Esc does, and how the game is started. The
## landscape and its life are the sibling scenes; this script does not touch them.

const GAME := "res://scenes/world/game.tscn"
const SETTINGS := preload("res://scripts/systems/game_settings.gd")
const MUSIC := "res://assets/audio/desa_pendek/music_syahdu.wav"
const SPLASH := preload("res://scripts/menu/studio_splash.gd")

## The studio logos are shown once a run, not every time the menu comes back.
static var _splashed := false

## What Quit does. Tests replace it.
var quitter: Callable = func() -> void: get_tree().quit()

var _leaving := false
var _music: AudioStreamPlayer
var _black: ColorRect

@onready var _ui: CanvasLayer = $UI
@onready var _settings: CanvasLayer = $SettingsPanel
@onready var _credits: CanvasLayer = $CreditsPanel


func _ready() -> void:
	SETTINGS.load_settings()
	SETTINGS.apply()
	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	var stream := (load(MUSIC) as AudioStreamWAV).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	_music.stream = stream
	_music.bus = &"Music"
	_music.volume_db = -40.0
	add_child(_music)
	_music.play()
	create_tween().tween_property(_music, "volume_db", -10.0, 2.5)
	var over := CanvasLayer.new()
	over.layer = 50
	add_child(over)
	_black = ColorRect.new()
	_black.size = Vector2(426, 240)
	_black.color = Color.BLACK
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.add_child(_black)
	create_tween().tween_property(_black, "color:a", 0.0, 1.2)
	# Added last, so it covers the menu and takes the input first. Headless runs have no one watching.
	if not _splashed and DisplayServer.get_name() != "headless":
		_splashed = true
		add_child(SPLASH.new())
	_ui.connect(&"chosen", _on_chosen)
	for page: CanvasLayer in [_settings, _credits]:
		page.connect(&"closed", func() -> void: _ui.call("set_shown", true))


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if _leaving or not (event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
	for page: CanvasLayer in [_settings, _credits]:
		if page.call("is_open"):
			page.call("close")
			return
	var show_it := not bool(_ui.call("is_shown"))
	_ui.call("set_shown", show_it)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if show_it else Input.MOUSE_MODE_HIDDEN


func _on_chosen(id: StringName) -> void:
	if _leaving:
		return
	match id:
		&"play":
			_start()
		&"settings":
			_ui.call("set_shown", false)
			_settings.call("open")
		&"credits":
			_ui.call("set_shown", false)
			_credits.call("open")
		&"quit":
			quitter.call()


func _start() -> void:
	_leaving = true
	_ui.call("set_shown", false)
	var out := create_tween().set_parallel()
	out.tween_property(_black, "color:a", 1.0, 1.1)
	out.tween_property(_music, "volume_db", -50.0, 1.1)
	await out.finished
	get_tree().change_scene_to_file(GAME)
