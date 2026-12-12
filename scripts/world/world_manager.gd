extends Node2D
## Keeps the player and UI alive while areas are swapped under them.

signal area_changed(area: Area)

const FADE_TIME := 0.25

@export var first_area: PackedScene
## The opening cinematic. Tests and tools turn it off.
@export var play_intro := true

var area: Area
var is_transitioning := false
var _flags: Dictionary = {}

@onready var _player: Player = $Player
@onready var _interactor: Interactor = $Player/InteractionArea
@onready var _ui: CanvasLayer = $InteractionUI
@onready var _tutorial: CanvasLayer = $TutorialUI
@onready var _hud: CanvasLayer = $HUD
@onready var _fade: ColorRect = $Fade/Black


func _ready() -> void:
	_interactor.target_changed.connect(_ui.set_target)
	_interactor.message_opened.connect(func(text: String) -> void:
		_ui.show_message(_interactor.speaker(), text, _portrait_of(_interactor.reading()))
		_hud.set_reading(true))
	_interactor.message_closed.connect(func() -> void:
		_ui.hide_message()
		_hud.set_reading(false))
	_tutorial.setup(self, _player, _interactor)
	area_changed.connect(func(entered: Area) -> void:
		var events := entered.get_node_or_null("Events")
		if events:
			events.connect(&"announced", _hud.notice)
		if has_flag(&"station_arunika_done"):
			for step: StringName in _tutorial.STEPS:
				_tutorial.complete(step))
	_add_extras()
	_enter(first_area, &"Start")
	if play_intro:
		var intro := (load("res://scenes/cinematic/intro.tscn") as PackedScene).instantiate()
		intro.name = "Intro"
		add_child(intro)
		_fade.color.a = 0.0
		intro.call("play", self)
	else:
		_fade_to(0.0)


## The bag and the footsteps, which live as long as the player does.
func _add_extras() -> void:
	var inventory := CanvasLayer.new()
	inventory.name = "Inventory"
	inventory.set_script(load("res://scripts/ui/inventory_ui.gd"))
	add_child(inventory)
	inventory.call("setup", _player, _interactor, _hud)
	var footsteps := Node.new()
	footsteps.name = "Footsteps"
	footsteps.set_script(load("res://scripts/player/footsteps.gd"))
	_player.add_child(footsteps)
	footsteps.call("setup", _player)
	# Some things answer being talked to, such as the cat.
	_interactor.message_opened.connect(func(_text: String) -> void:
		var target := _interactor.reading()
		if target and target.has_meta("tells"):
			target.get_node(target.get_meta("tells") as NodePath).call("interacted"))


func has_flag(flag: StringName) -> bool:
	return _flags.has(flag)


func set_flag(flag: StringName) -> void:
	_flags[flag] = true


## The face of whoever owns the interactable, if it is a person.
func _portrait_of(point: Interactable) -> Texture2D:
	if point == null:
		return null
	var sprite := point.get_parent().get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite == null:
		return null
	var frame := sprite.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	return PixelStyle.portrait(frame, Rect2(12, 11, 24, 24))


## Fades out, replaces the current area and fades back in.
func change_area(scene_path: String, spawn_name: StringName) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	await _fade_to(1.0)
	remove_child(area)
	area.queue_free()
	_enter(load(scene_path) as PackedScene, spawn_name)
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	await _fade_to(0.0)
	is_transitioning = false


func _enter(scene: PackedScene, spawn_name: StringName) -> void:
	area = scene.instantiate() as Area
	area.name = "Area"
	add_child(area)
	move_child(area, 0)
	_player.position = area.spawn_position(spawn_name)
	_player.velocity = Vector2.ZERO
	_player.set_camera_limits(area.bounds)
	(_player.get_node("Camera2D") as Camera2D).reset_smoothing()
	for exit in area.find_children("*", "Area2D", true, false):
		if exit is ExitPoint:
			exit.exit_reached.connect(_on_exit_reached)
	area_changed.emit(area)


func _on_exit_reached(exit: ExitPoint) -> void:
	if exit.done_flag:
		set_flag(exit.done_flag)
	change_area.call_deferred(exit.target_scene, exit.target_spawn)


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
