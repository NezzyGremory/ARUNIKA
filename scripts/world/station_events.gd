extends "res://scripts/world/area_events.gd"
## What only happens at the station: its train calls, its cat, and its bargaining.

signal cat_visited
signal chase_started

const EVENTS: Array[StringName] = [&"announcement", &"birds", &"gust", &"balloon", &"cat", &"haggle", &"chase"]
const TRAIN_LINES := {&"arriving": "Kereta masuk di jalur satu.", &"closing": "Pintu kereta akan ditutup."}
const RAT_SPEED := 150.0
const TROT := 80.0
const LEAP := 0.3
const CAT_FLOOR := 184.0
## Further than this from the middle of the screen, nothing is seen.
const EDGE := 250.0
const STARTLED := "Duh busett, apaan dah itu?! Wirog gede amat!"


func _init() -> void:
	events = EVENTS


func _ready() -> void:
	super()
	var train := get_node_or_null("../Scenery/train")
	if train:
		train.connect(&"phase_changed", _on_train_phase)


## A big rat runs by, right past Raka, with the station cat after it. The cat leaps from its
## crate when that is in view, and otherwise is already on the rat's heels.
func _event_chase() -> void:
	if has_node("Chase"):
		return
	var from := _view_x() - EDGE
	# Far enough that Raka, running after them, still loses sight of them first.
	var to := _view_x() + EDGE + 450.0
	var chase := Node2D.new()
	chase.name = "Chase"
	chase.z_index = 3
	add_child(chase)
	var rat := _runner(chase, "Rat", "rat", Vector2i(30, 13), Vector2(from, 187))
	var cat := _runner(chase, "Cat", "chase_cat", Vector2i(34, 18), Vector2(from - 46.0, CAT_FLOOR))
	var home := get_node_or_null("../Effects/Cat") as Node2D
	chase_started.emit()

	var seconds := (to - from) / RAT_SPEED
	var run := _tween(chase)
	run.tween_property(rat, "position:x", to, seconds)
	run.tween_interval(0.5)
	run.tween_callback(func() -> void: _bring_home(chase, home))

	var hunt := _tween(chase)
	if home and home.position.x > from:
		cat.hide()
		hunt.tween_interval((home.position.x - from) / RAT_SPEED + 0.1)
		hunt.tween_callback(func() -> void:
			cat.position = home.position
			cat.show()
			home.hide())
		_tween(chase).tween_property(cat, "position:y", CAT_FLOOR, LEAP).set_delay(
				(home.position.x - from) / RAT_SPEED + 0.1).from(home.position.y)
		hunt.tween_property(cat, "position:x", to - 20.0, (to - 20.0 - home.position.x) / RAT_SPEED)
	else:
		if home:
			home.hide()
		hunt.tween_property(cat, "position:x", to - 20.0, seconds + 0.2)

	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player and player.position.x > from and player.position.x < to:
		var startle := _tween(chase)
		startle.tween_interval((player.position.x - from) / RAT_SPEED)
		startle.tween_callback(_startle.bind(player))


## The cat is back on its crate: at once if nobody can see it, else it trots in and hops up.
func _bring_home(chase: Node2D, home: Node2D) -> void:
	chase.get_node("Rat").queue_free()
	if home == null or absf(home.position.x - _view_x()) > EDGE:
		if home:
			home.show()
		remove_child(chase)
		chase.queue_free()
		return
	var cat := chase.get_node("Cat") as AnimatedSprite2D
	cat.flip_h = true
	cat.speed_scale = 0.7
	# Its crate stands behind the people, so it comes home behind them too.
	cat.z_as_relative = false
	cat.z_index = home.z_index
	cat.position = Vector2(_view_x() + EDGE, CAT_FLOOR)
	var foot := home.position.x + 18.0
	var back := _tween(chase)
	back.tween_property(cat, "position:x", foot, absf(cat.position.x - foot) / TROT)
	back.tween_property(cat, "position", home.position, LEAP)
	back.tween_callback(home.show)
	# A moment later, so the two are never both missing.
	back.tween_interval(0.1)
	back.tween_callback(chase.queue_free)


func _tween(node: Node) -> Tween:
	return node.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _startle(player: Node2D) -> void:
	get_node("../Chatter").call("remark", player, STARTLED)
	var sprite := player.get_node_or_null("AnimatedSprite2D") as Node2D
	if sprite:
		var rest := sprite.position.y
		var jump := sprite.create_tween()
		jump.tween_property(sprite, "position:y", rest - 6.0, 0.1)
		jump.tween_property(sprite, "position:y", rest, 0.15)


func _runner(parent: Node, node_name: String, file: String, cell: Vector2i, at: Vector2) -> AnimatedSprite2D:
	var sheet := load(AMBIENCE + file + ".png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 14.0)
	for i in 4:
		var texture := AtlasTexture.new()
		texture.atlas = sheet
		texture.region = Rect2(i * cell.x, 0, cell.x, cell.y)
		frames.add_frame(&"default", texture)
	var runner := AnimatedSprite2D.new()
	runner.name = node_name
	runner.sprite_frames = frames
	runner.position = at
	parent.add_child(runner)
	runner.play()
	return runner


## A passer-by stops to fuss over the cat.
func _event_cat() -> void:
	var crowd := get_node("../Crowd")
	if not crowd.call("pet_the_cat"):
		return
	crowd.connect(&"petting_started", func() -> void:
		cat_visited.emit()
		get_node("../Chatter").call("remark", crowd.get_child(0), "Puss... lucu banget, sih."), CONNECT_ONE_SHOT)


func _on_train_phase(phase: StringName) -> void:
	if TRAIN_LINES.has(phase):
		_announce(TRAIN_LINES[phase])


func _event_haggle() -> void:
	get_node("../Chatter").call("haggle")
