extends Node2D
## Now and then something small happens in an area. Ambient only: no story, no rewards.
## Each name in `events` is played by a method called _event_<name>; an area with events of
## its own extends this and adds the methods, as station_events.gd does.

## One line of text for the HUD to show.
signal announced(text: String)
## The loudspeaker is used, as opposed to a silent note.
signal announcement_made

const RAIN_TIME := 14.0
const AMBIENCE := "res://assets/effects/ambience/"

## Ready made: announcement, birds, gust, balloon, rain.
@export var events: Array[StringName] = []
@export var announcements: PackedStringArray = []
## Seconds before the first one, then the shortest and longest gap between them.
@export var first_wait: float = 14.0
@export var wait: Vector2 = Vector2(20.0, 36.0)

var _last: StringName
var _random := RandomNumberGenerator.new()

@onready var _wait: float = first_wait


func _ready() -> void:
	_random.randomize()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or events.is_empty():
		return
	_wait = _random.randf_range(wait.x, wait.y)
	var choices := events.filter(func(event: StringName) -> bool: return event != _last)
	trigger(events[0] if choices.is_empty() else choices[_random.randi() % choices.size()])


func trigger(event: StringName) -> void:
	_last = event
	call(&"_event_" + event)


func _event_announcement() -> void:
	if not announcements.is_empty():
		_announce(announcements[_random.randi() % announcements.size()])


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


## A passing shower, if the area's profile allows rain.
func _event_rain() -> void:
	var weather := get_tree().get_first_node_in_group(&"weather")
	if weather == null or not weather.call("change", &"light_rain"):
		return
	announced.emit("Gerimis turun sebentar.")
	get_tree().create_timer(RAIN_TIME).timeout.connect(func() -> void:
		if is_instance_valid(weather):
			weather.call("change", &"clear", true))


func _event_birds() -> void:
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


func _event_gust() -> void:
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


func _event_balloon() -> void:
	var balloon := Sprite2D.new()
	balloon.texture = load("res://assets/ui/pixel/balloon.png") as Texture2D
	balloon.position = Vector2(_view_x() + _random.randf_range(-90.0, 90.0), 170.0)
	balloon.z_index = 3
	add_child(balloon)
	var tween := balloon.create_tween()
	tween.tween_property(balloon, "position", balloon.position + Vector2(-50.0, -200.0), 11.0)
	tween.tween_callback(balloon.queue_free)


func _announce(text: String) -> void:
	announced.emit(text)
	announcement_made.emit()
