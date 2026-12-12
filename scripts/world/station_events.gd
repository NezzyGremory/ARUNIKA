extends Node2D
## Now and then something happens at the station. Ambient only: no story, no rewards.

## One line of text for the HUD to show.
signal announced(text: String)
## The loudspeaker is used, as opposed to a silent note.
signal announcement_made
signal rain_started(seconds: float)
signal cat_visited
signal chase_started

const EVENTS: Array[StringName] = [&"announcement", &"birds", &"gust", &"balloon", &"cat", &"haggle", &"chase"]
const ANNOUNCEMENTS: Array[String] = [
	"Perhatian: barang bawaan mohon dijaga masing-masing.",
	"Loket melayani sampai sore. Siapkan uang pas.",
	"Harap berdiri di belakang garis kuning.",
]
const TRAIN_LINES := {&"arriving": "Kereta masuk di jalur satu.", &"closing": "Pintu kereta akan ditutup."}
const RAIN_TIME := 14.0
const RAT_SPEED := 150.0
const STARTLED := "Duh busett, apaan dah itu?! Wirog gede amat!"
const AMBIENCE := "res://assets/effects/ambience/"

var _wait: float = 14.0
var _last: StringName
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	var train := get_node_or_null("../Scenery/train")
	if train:
		train.connect(&"phase_changed", _on_train_phase)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = _random.randf_range(20.0, 36.0)
	var choices := EVENTS.filter(func(event: StringName) -> bool: return event != _last)
	trigger(choices[_random.randi() % choices.size()])


func trigger(event: StringName) -> void:
	_last = event
	match event:
		&"announcement":
			_announce(ANNOUNCEMENTS[_random.randi() % ANNOUNCEMENTS.size()])
		&"rain":
			_rain()
			announced.emit("Gerimis turun sebentar.")
			rain_started.emit(RAIN_TIME)
		&"birds":
			_flock()
		&"gust":
			_gust()
		&"balloon":
			_balloon()
		&"cat":
			_visit_cat()
		&"haggle":
			get_node("../Chatter").call("haggle")
		&"chase":
			_chase()


## The station cat leaves its crate after a big rat, right past Raka.
func _chase() -> void:
	if has_node("Chase"):
		return
	var from := _view_x() - 250.0
	var to := _view_x() + 270.0
	var chase := Node2D.new()
	chase.name = "Chase"
	chase.z_index = 3
	add_child(chase)
	var rat := _runner(chase, "Rat", "rat", Vector2i(30, 13), Vector2(from, 187))
	var cat := _runner(chase, "Cat", "chase_cat", Vector2i(34, 18), Vector2(from - 46.0, 184))
	var home := get_node_or_null("../Effects/Cat") as CanvasItem
	if home:
		home.hide()
	chase_started.emit()

	var seconds := (to - from) / RAT_SPEED
	var run := chase.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	run.tween_property(rat, "position:x", to, seconds)
	run.parallel().tween_property(cat, "position:x", to - 20.0, seconds + 0.2)
	run.tween_interval(1.0)
	run.tween_callback(func() -> void:
		if home:
			home.show()
		remove_child(chase)
		chase.queue_free())
	var player := get_tree().root.find_child("Player", true, false) as Node2D
	if player and player.position.x > from and player.position.x < to:
		var startle := chase.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		startle.tween_interval((player.position.x - from) / RAT_SPEED)
		startle.tween_callback(_startle.bind(player))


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


func _announce(text: String) -> void:
	announced.emit(text)
	announcement_made.emit()


## A passer-by stops to fuss over the cat.
func _visit_cat() -> void:
	if not get_node("../Crowd").call("pet_the_cat"):
		return
	var spot := Marker2D.new()
	spot.position = Vector2(430.0, 192.0)
	add_child(spot)
	var timer := Timer.new()
	timer.one_shot = true
	timer.autostart = true
	timer.wait_time = 5.5
	timer.timeout.connect(func() -> void:
		cat_visited.emit()
		get_node("../Chatter").call("remark", spot, "Puss... lucu banget, sih.")
		_expire(spot, 6.0))
	spot.add_child(timer)


func _view_x() -> float:
	var camera := get_viewport().get_camera_2d()
	return camera.get_screen_center_position().x if camera else 213.0


func _particles(amount: int, lifetime: float, colour: Color) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.color = colour
	particles.z_index = 6
	return particles


## Removes a node after a while. The timer belongs to the node, so it dies with the area.
func _expire(node: Node, seconds: float) -> void:
	var timer := Timer.new()
	timer.one_shot = true
	timer.autostart = true
	timer.wait_time = seconds
	timer.timeout.connect(node.queue_free)
	node.add_child(timer)


func _rain() -> void:
	var rain := _particles(260, 0.7, Color("cfe4ff", 0.7))
	rain.name = "Rain"
	rain.position = Vector2(_view_x() + 40.0, -20.0)
	rain.emission_rect_extents = Vector2(280, 8)
	rain.direction = Vector2(-0.25, 1)
	rain.spread = 2.0
	rain.gravity = Vector2.ZERO
	rain.initial_velocity_min = 330.0
	rain.initial_velocity_max = 390.0
	var streak := Image.create(2, 6, false, Image.FORMAT_RGBA8)
	for y in 6:
		streak.set_pixel(1 - floori(y / 3.0), y, Color.WHITE)
	rain.texture = ImageTexture.create_from_image(streak)
	add_child(rain)
	_expire(rain, RAIN_TIME)


func _flock() -> void:
	var sheet := load(AMBIENCE + "bird.png") as Texture2D
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 8.0)
	for i in 4:
		var texture := AtlasTexture.new()
		texture.atlas = sheet
		texture.region = Rect2(i * 9, 0, 9, 5)
		frames.add_frame(&"default", texture)
	var flock := Node2D.new()
	flock.z_index = -8
	add_child(flock)
	var start := _view_x() - 260.0
	for i in 14:
		var bird := AnimatedSprite2D.new()
		bird.sprite_frames = frames
		bird.position = Vector2(start - (i % 5) * 15.0 - i * 3.0, 24.0 + (i * 17) % 52)
		bird.frame = i % 4
		flock.add_child(bird)
		bird.play()
	var tween := flock.create_tween()
	tween.tween_property(flock, "position", Vector2(640.0, -16.0), 9.0)
	tween.tween_callback(flock.queue_free)


func _gust() -> void:
	var gust := _particles(60, 3.0, Color("d9a24a"))
	gust.position = Vector2(_view_x() + 240.0, 120.0)
	gust.emission_rect_extents = Vector2(12, 80)
	gust.direction = Vector2(-1, 0.1)
	gust.spread = 14.0
	gust.gravity = Vector2(0, 14)
	gust.initial_velocity_min = 130.0
	gust.initial_velocity_max = 220.0
	gust.scale_amount_min = 1.0
	gust.scale_amount_max = 3.0
	add_child(gust)
	_expire(gust, 7.0)


func _balloon() -> void:
	var balloon := Sprite2D.new()
	balloon.texture = load("res://assets/ui/pixel/balloon.png") as Texture2D
	balloon.position = Vector2(_view_x() + _random.randf_range(-90.0, 90.0), 170.0)
	balloon.z_index = 3
	add_child(balloon)
	var tween := balloon.create_tween()
	tween.tween_property(balloon, "position", balloon.position + Vector2(-50.0, -200.0), 11.0)
	tween.tween_callback(balloon.queue_free)


func _on_train_phase(phase: StringName) -> void:
	if TRAIN_LINES.has(phase):
		_announce(TRAIN_LINES[phase])
