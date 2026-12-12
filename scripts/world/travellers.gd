extends Node2D
## People just back for the holidays. Each walks through once, in the front lane of the
## platform, and is gone; nobody paces back and forth.

const LANE := 204.0
const FIRST_AFTER := 4.0
const BETWEEN := 17.0
## [design, from x, to x, pixels per second, what they say passing Raka]
const ROSTER := [
	[0, 16.0, 1525.0, 27.0, "Akhire tekan omah juga, Mas..."],
	[1, 520.0, 10.0, 24.0, "Ibu mesti seneng tak gawakke oleh-oleh."],
	[2, 10.0, 1525.0, 20.0, "Alon-alon, sing penting tekan."],
]

## One SpriteFrames per design, set by the station builder.
@export var looks: Array[SpriteFrames] = []

var _next: int = 0
var _wait: float = FIRST_AFTER
## Walker -> its roster entry, until it has spoken.
var _quiet := {}


## Sends the next traveller off. False once everyone has passed.
func start_next() -> bool:
	if _next >= ROSTER.size():
		return false
	var who: Array = ROSTER[_next]
	_next += 1
	var walker := Node2D.new()
	walker.position = Vector2(who[1], LANE)
	walker.z_index = 1
	var shadow := Sprite2D.new()
	shadow.texture = load("res://assets/effects/ambience/shadow.png") as Texture2D
	shadow.position = Vector2(0, -1)
	walker.add_child(shadow)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = looks[who[0]]
	sprite.position = Vector2(0, -32)
	sprite.flip_h = who[2] < who[1]
	walker.add_child(sprite)
	add_child(walker)
	sprite.play(&"walk")
	var walk := walker.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	walk.tween_property(walker, "position:x", who[2], absf(who[2] - who[1]) / who[3])
	walk.tween_callback(walker.queue_free)
	_quiet[walker] = who
	return true


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = BETWEEN
		start_next()
	var player := get_tree().root.find_child("Player", true, false) as Node2D
	for walker: Variant in _quiet.keys():
		if not is_instance_valid(walker):
			_quiet.erase(walker)
		elif player and absf((walker as Node2D).position.x - player.position.x) < 40.0:
			get_node("../Chatter").call("remark", walker, _quiet[walker][4])
			_quiet.erase(walker)
