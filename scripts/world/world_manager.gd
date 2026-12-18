extends Node2D
## Keeps the player and UI alive while areas are swapped under them.

signal area_changed(area: Area)

const FADE_TIME := 0.35
## Frames kept black after an area has come in: the camera finds its place and the first
## pictures are drawn where nobody sees them.
const SETTLE_FRAMES := 4
## Seconds after arriving before a door can be used.
const SETTLE_TIME := 0.5
## Story-free wandering after the ending.
const FREE_ROAM := preload("res://scripts/world/free_roam.gd")
const HOME := "res://scenes/areas/desa_pendek/desa_pendek.tscn"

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
@onready var _time: Node = $WorldTime
@onready var _environment: CanvasModulate = $Environment


func _ready() -> void:
	# How the things inside an area find the lasting parts, without searching the tree.
	add_to_group(&"world")
	# Over the whole screen, whatever the editor was last left at.
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_player.add_to_group(&"player")
	_interactor.add_to_group(&"interactor")
	_interactor.target_changed.connect(_ui.set_target)
	_interactor.message_opened.connect(func(text: String) -> void:
		_ui.show_message(_interactor.speaker(), text, _portrait_of(_interactor.reading()) if _interactor.speaker() else null)
		_hud.set_reading(true)
		var who := _interactor.reading().get_parent() if _interactor.reading() else null
		if who and who.has_method(&"portrait") and _interactor.speaker():
			_ui.show_bust(who.call(&"portrait"))
		else:
			_ui.dim_bust())
	_interactor.message_closed.connect(func() -> void:
		_ui.hide_message()
		_ui.hide_bust()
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
	_time.connect(&"minute_changed", _hud.show_time)
	_hud.show_time(_time.call("hour"), _time.call("minute"))
	_environment.call("setup", _time, $Weather, $Atmosphere/Grade)
	_enter(first_area, &"Start")
	if play_intro:
		var intro := (load("res://scenes/cinematic/intro.tscn") as PackedScene).instantiate()
		intro.name = "Intro"
		add_child(intro)
		_fade.color.a = 0.0
		# The clock starts when Raka does.
		_time.call("pause")
		intro.connect(&"finished", func() -> void: _time.call("resume"))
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
	var settings := CanvasLayer.new()
	settings.name = "Settings"
	settings.set_script(load("res://scripts/ui/settings_menu.gd"))
	add_child(settings)
	settings.call("setup", self, _interactor, inventory)
	var footsteps := Node.new()
	footsteps.name = "Footsteps"
	footsteps.set_script(load("res://scripts/player/footsteps.gd"))
	_player.add_child(footsteps)
	footsteps.call("setup", _player)
	var expressions := Node.new()
	expressions.name = "Expressions"
	expressions.set_script(load("res://scripts/player/expressions.gd"))
	_player.add_child(expressions)
	expressions.call("setup", _player, _interactor)
	var shadow := Sprite2D.new()
	shadow.name = "GroundShadow"
	shadow.set_script(load("res://scripts/world/ground_shadow.gd"))
	_player.add_child(shadow)
	if OS.is_debug_build():
		var panel := CanvasLayer.new()
		panel.name = "VisualDebug"
		panel.set_script(load("res://scripts/dev/visual_debug.gd"))
		add_child(panel)
		panel.call("setup", _time, $Weather, _environment)


func has_flag(flag: StringName) -> bool:
	return _flags.has(flag)


func set_flag(flag: StringName) -> void:
	_flags[flag] = true


func clear_flag(flag: StringName) -> void:
	_flags.erase(flag)


func mission(title: String, detail: String) -> void:
	_hud.mission(title, detail)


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
	get_tree().call_group(&"area_audio", &"fade_out", FADE_TIME)
	# Read from disk while the screen darkens, so the picture does not stop half way.
	ResourceLoader.load_threaded_request(scene_path)
	await _fade_to(1.0)
	# A slow disk costs Raka no time.
	_time.process_mode = Node.PROCESS_MODE_DISABLED
	while ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	_time.process_mode = Node.PROCESS_MODE_INHERIT
	var next := ResourceLoader.load_threaded_get(scene_path) as PackedScene
	remove_child(area)
	area.queue_free()
	_enter(next, spawn_name)
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
	_interactor.settle(FADE_TIME + SETTLE_TIME)
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	await _fade_to(0.0)
	is_transitioning = false


func _enter(scene: PackedScene, spawn_name: StringName) -> void:
	area = scene.instantiate() as Area
	area.name = "Area"
	if has_flag(FREE_ROAM.FLAG):
		FREE_ROAM.clear_story(area)
	add_child(area)
	move_child(area, 0)
	_player.position = area.spawn_position(spawn_name)
	_player.velocity = Vector2.ZERO
	_player.set_camera_limits(area.bounds)
	var camera := _player.get_node("Camera2D") as Camera2D
	camera.zoom = Vector2.ONE * area.camera_zoom
	camera.reset_smoothing()
	_arrive()
	for exit in area.find_children("*", "Area2D", true, false):
		# A walk-in ExitPoint or a door_point.gd.
		if exit.has_signal(&"exit_reached"):
			exit.connect(&"exit_reached", _on_exit_reached)
	_environment.call("enter", area)
	area_changed.emit(area)


## The way here may take until evening, and may give Raka something new to do.
func _arrive() -> void:
	if has_flag(FREE_ROAM.FLAG):
		return
	var hour: float = float(_time.get("minutes")) / 60.0
	var told := StringName("told_" + area.scene_file_path)
	# Only the first time; the small hours belong to the night before.
	if not has_flag(told) and area.arrive_at >= 0.0 and hour >= 5.0 and hour < area.arrive_at:
		_time.set("minutes", area.arrive_at * 60.0)
	if area.mission.size() == 2 and not has_flag(told):
		set_flag(told)
		_hud.mission(area.mission[0], area.mission[1])


## The story is told: Raka is put back in the village, alone, with nothing he has to do.
func start_free_roam() -> void:
	if has_flag(FREE_ROAM.FLAG):
		return
	for flag: StringName in [FREE_ROAM.FLAG, &"station_arunika_done", &"took_sister", &"mbah_done"]:
		set_flag(flag)
	for flag: StringName in [&"riding", &"riding_home", &"bike_at_school"]:
		clear_flag(flag)
	_fade.color.a = 1.0
	var roam := FREE_ROAM.new()
	roam.name = "Jelajah"
	add_child(roam)
	roam.setup(self)
	_hud.clear_mission()
	_hud.visible = true
	_time.set("minutes", 390.0)
	_time.set("speed", FREE_ROAM.CLOCK)
	_time.call("resume")
	(_player.get_node("Camera2D") as Camera2D).offset = Vector2.ZERO
	hold(false)
	await change_area(HOME, &"FromHouse")
	notice("Bebas menjelajah.  M: peta")


## Fades out, does something that should not be watched, and fades back in. `wait` is how
## long it is watched first.
func blink(during: Callable, wait: float = 0.0) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	_player.velocity = Vector2.ZERO
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	if wait > 0.0:
		await get_tree().create_timer(wait).timeout
	await _fade_to(1.0)
	during.call()
	await _fade_to(0.0)
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	_interactor.settle(SETTLE_TIME)
	is_transitioning = false


## Takes the player's hands off Raka for a scene, and gives them back. He stands still and
## can be moved by whoever asked.
func hold(on: bool) -> void:
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(not on)
	_interactor.set_physics_process(not on)
	if on:
		_ui.set_target(null)
		if _player.state != Player.State.IDLE:
			_player.state = Player.State.IDLE
			_player.state_changed.emit(_player.state)
	else:
		_interactor.settle(SETTLE_TIME)


func face_player(x: float) -> void:
	_player._update_facing(signf(x - _player.position.x))


## Walks Raka to x while he is held, or runs him there.
func walk_player(x: float, pace: float) -> void:
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	face_player(x)
	sprite.play(&"run" if pace > 60.0 else &"walk")
	while _player.position.x != x:
		_player.position.x = move_toward(_player.position.x, x, pace * get_physics_process_delta_time())
		await get_tree().physics_frame
	sprite.play(&"idle")


func notice(text: String) -> void:
	_hud.notice(text)


func _on_exit_reached(exit: Area2D) -> void:
	var flag: StringName = exit.get("done_flag")
	if flag:
		set_flag(flag)
	change_area.call_deferred(exit.get("target_scene"), exit.get("target_spawn"))


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
