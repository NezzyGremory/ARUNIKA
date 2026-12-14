extends Node2D
## Makan Bareng Guys: once a school morning the truck rolls up, its officer carries the meals
## in, and it leaves far too fast, rearing up on its back wheels, past someone who has
## something to say. The truck's origin is the ground under its rear wheel.

const PARK := 800.0
const GATE := 738.0
const WHEEL := 14.0

## Whether the man by the road has shouted.
var startled := false
## Set from the moment it wants to come until it has gone: bicycles keep off the road.
var is_about := false
var _running := false
var _moving := false
var _time := 0.0
var _last_x := 0.0
var _shake := 0.0

@onready var _truck: Node2D = $Truck
@onready var _body: Sprite2D = $Truck/Body
@onready var _wheels: Array[Node] = [$Truck/WheelRear, $Truck/WheelFront]
@onready var _officer: AnimatedSprite2D = $Officer
@onready var _angry: AnimatedSprite2D = $Angry
@onready var _trays: Node2D = $Trays
@onready var _dust: CPUParticles2D = $Dust
@onready var _puff: CPUParticles2D = $Landing
@onready var _smoke: CPUParticles2D = $Truck/Exhaust
@onready var _wind: CPUParticles2D = $Truck/SpeedLines
@onready var _skid: Line2D = $Skid
@onready var _shade: Sprite2D = $Shadow
@onready var _engine: AudioStreamPlayer = $Engine
@onready var _rest := _body.position


func _ready() -> void:
	_truck.visible = false
	_officer.visible = false
	_trays.visible = false
	_skid.visible = false
	_angry.play(&"idle")


func _process(delta: float) -> void:
	_drive(delta)
	var world := get_tree().get_first_node_in_group(&"world")
	if _running or world == null or bool(world.get("is_transitioning")):
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	if hour < 6 or hour >= 10 or world.call("has_flag", &"riding") or world.call("has_flag", &"escorting") or world.call("has_flag", &"mbg_done"):
		return
	is_about = true
	# Lets whoever is on the road get off it first.
	if get_tree().get_nodes_in_group(&"bicycle").any(func(bicycle: Node2D) -> bool: return bicycle.visible) \
			or get_tree().get_nodes_in_group(&"street").any(func(who: Node2D) -> bool: return who.visible and who.position.y > 210.0 and who.position.y < 250.0):
		return
	_running = true
	_deliver(world)


## Wheels turn with the road covered, the body rides on its springs, and the view shakes
## while the rear end is spinning.
func _drive(delta: float) -> void:
	_time += delta
	var covered := _truck.position.x - _last_x
	_last_x = _truck.position.x
	if absf(covered) < 80.0:
		for wheel: Node2D in _wheels:
			wheel.rotation += covered / WHEEL
	var rumble := 0.0 if not _truck.visible else (sin(_time * 34.0) * 0.6 if _moving else sin(_time * 19.0) * 0.35)
	_body.position = _rest + Vector2(0, roundf(rumble))
	# Its shade stays on the road, and thins as the nose leaves it.
	var lift := clampf(-_truck.rotation / 0.21, 0.0, 1.0)
	_shade.visible = _truck.visible
	_shade.scale.x = 1.0 - lift * 0.3
	_shade.modulate.a = 1.0 - lift * 0.35
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.2)
		var camera := get_viewport().get_camera_2d()
		if camera:
			camera.offset.y = roundf(sin(_time * 61.0) * 3.0 * _shake)


func _deliver(world: Node) -> void:
	_truck.visible = true
	_truck.position.x = -220.0
	_last_x = _truck.position.x
	_moving = true
	_smoke.emitting = true
	var drive := create_tween()
	drive.tween_interval(0.8)
	drive.tween_property(_truck, "position:x", PARK, 4.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# The nose dips as it brakes, and settles.
	drive.tween_property(_truck, "rotation", 0.035, 0.16)
	drive.tween_property(_truck, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await drive.finished
	_moving = false
	_say(_officer, "Makan bareng, guys! Antre, yo!")
	_officer.position = Vector2(PARK - 20, 174)
	_officer.modulate.a = 0.0
	_officer.visible = true
	create_tween().tween_property(_officer, "modulate:a", 1.0, 0.3)
	for trip in 2:
		await _walk(GATE, &"act")
		_trays.visible = true
		_officer.play(&"act")
		await get_tree().create_timer(1.2).timeout
		await _walk(PARK - 20, &"walk")
	var gone := create_tween()
	gone.tween_property(_officer, "modulate:a", 0.0, 0.3)
	await gone.finished
	_officer.visible = false
	await get_tree().create_timer(0.6).timeout
	world.call("set_flag", &"mbg_done")
	_look_at(_angry.position.x - 70.0)
	await get_tree().create_timer(0.7).timeout
	await _take_off()


func _take_off() -> void:
	_engine.play()
	_moving = true
	# Squats on its springs, spins the rear wheels, then lifts its nose.
	var squat := create_tween()
	squat.tween_property(_truck, "rotation", 0.04, 0.2)
	for wheel: Node2D in _wheels:
		squat.parallel().tween_property(wheel, "rotation", wheel.rotation + TAU * 3.0, 0.45)
	await squat.finished
	_shake = 1.0
	_dust.position = Vector2(PARK - 8, 214)
	_dust.emitting = true
	_wind.emitting = true
	_skid.visible = true
	_skid.points = PackedVector2Array([Vector2(PARK, 219), Vector2(PARK, 219)])
	var rear := create_tween()
	rear.tween_property(_truck, "rotation", -0.21, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await rear.finished
	var off := create_tween().set_parallel()
	off.tween_property(_truck, "position:x", 1560.0, 2.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	off.tween_method(func(_t: float) -> void:
		var x := _truck.position.x
		if x < 1130.0:
			_dust.position.x = x - 8.0
			_skid.points = PackedVector2Array([Vector2(PARK, 219), Vector2(minf(x, PARK + 190.0), 219)])
		else:
			_dust.emitting = false
		if not startled and x > _angry.position.x - 205.0:
			_startle(), 0.0, 1.0, 2.5)
	# The front comes down with a bump and a bounce.
	var land := create_tween()
	land.tween_interval(0.9)
	land.tween_property(_truck, "rotation", 0.05, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	land.tween_callback(func() -> void:
		_shake = 0.8
		_puff.position = Vector2(_truck.position.x + 100.0, 216)
		_puff.restart())
	land.tween_property(_truck, "rotation", -0.04, 0.14)
	land.tween_property(_truck, "rotation", 0.0, 0.12)
	await off.finished
	_truck.visible = false
	is_about = false
	_moving = false
	_dust.emitting = false
	_smoke.emitting = false
	_wind.emitting = false
	create_tween().tween_property(_skid, "modulate:a", 0.0, 3.0)
	await get_tree().create_timer(1.4).timeout
	_look_at(NAN)


## Slides the view over to x, or back to Raka for NAN.
func _look_at(x: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var camera := player.get_node("Camera2D") as Camera2D
	var shift := 0.0 if is_nan(x) else x - player.position.x
	create_tween().tween_property(camera, "offset:x", shift, 0.8).set_trans(Tween.TRANS_SINE)


func _startle() -> void:
	startled = true
	_angry.play(&"act")
	_say(_angry, "WOYYYY!! Alon-alon, Mas!")
	var hop := create_tween()
	hop.tween_property(_angry, "position:y", _angry.position.y - 16.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.tween_property(_angry, "position:y", _angry.position.y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _walk(to: float, then: StringName) -> void:
	_officer.flip_h = to < _officer.position.x
	_officer.play(&"walk" if then == &"walk" else &"act")
	var walk := create_tween()
	walk.tween_property(_officer, "position:x", to, absf(to - _officer.position.x) / 46.0)
	await walk.finished


func _say(who: Node2D, line: String) -> void:
	var chatter := get_node_or_null("../Chatter")
	if chatter:
		chatter.call("remark", who, line)
