extends Node2D
## Small things that happen in the city at night whether Raka looks or not: somebody feeds a
## stray dog, and somebody else goes up a ladder for a cat that cannot get down. Each runs
## round and round, with its own waits. Presentation only: nothing here touches the story.

const DOG_REST_X := 676.0
const DOG_BOWL_X := 588.0
const DOG_PACE := 26.0
const LADDER_FOOT := Vector2(1794, 192)
const LADDER_TOP := Vector2(1808, 130)
const BRANCH := Vector2(1822, 106)
const HELPER_HOME := Vector2(1772, 192)
const CAT_GROUND := Vector2(1754, 189)

## Where each story has got to; read by the tests.
var dog_state := ""
var rescue_state := ""

var _random := RandomNumberGenerator.new()

@onready var _dog: AnimatedSprite2D = $Anjing
@onready var _feeder: Node2D = $PemberiMakan
@onready var _helper: Node2D = $Penolong
@onready var _cat: AnimatedSprite2D = $Terjebak
@onready var _meow: AudioStreamPlayer2D = $Meong


func _ready() -> void:
	_random.randomize()
	_feeder.call("direct", true)
	_helper.call("direct", true)
	_feed()
	_rescue()


func _process(_delta: float) -> void:
	# Nothing of this belongs behind what is said under the lamp.
	var story := get_node_or_null("../Cerita")
	visible = story == null or not bool(story.get("confronting"))


func _cry() -> void:
	if visible:
		_meow.play()


func _wait(seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_interval(seconds)
	return tween.finished


func _move(who: Node2D, to: Vector2, seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_property(who, "position", to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween.finished


func _trot(x: float) -> Signal:
	_dog.flip_h = x < _dog.position.x
	_dog.play(&"walk")
	var tween := create_tween()
	tween.tween_property(_dog, "position:x", x, absf(x - _dog.position.x) / DOG_PACE)
	return tween.finished


func _feed() -> void:
	while true:
		dog_state = "tidur"
		_dog.play(&"sleep")
		_feeder.call("act", &"idle")
		await _wait(_random.randf_range(3.0, 7.0))
		dog_state = "datang"
		_feeder.call("face", DOG_BOWL_X)
		_feeder.call("act", &"act")
		_dog.play(&"sit")
		await _wait(1.8)
		await _trot(DOG_BOWL_X + 17.0)
		_dog.flip_h = true
		dog_state = "makan"
		_dog.play(&"makan")
		_feeder.call("act", &"idle")
		await _wait(_random.randf_range(6.0, 10.0))
		dog_state = "kenyang"
		_dog.play(&"sit")
		_hearts(_dog.position + Vector2(-6, -16))
		await _wait(_random.randf_range(3.5, 5.5))
		dog_state = "pulang"
		await _trot(DOG_REST_X)


func _rescue() -> void:
	while true:
		rescue_state = "nyangkut"
		_cat.position = BRANCH
		_cat.play(&"sit")
		_cat.flip_h = true
		_helper.position = HELPER_HOME
		_helper.call("face", BRANCH.x)
		_helper.call("act", &"act")
		for cry in 2:
			await _wait(_random.randf_range(2.5, 4.5))
			_cry()
			var shiver := create_tween()
			for side: float in [1.0, -1.0, 1.0, -1.0, 0.0]:
				shiver.tween_property(_cat, "position:x", BRANCH.x + side, 0.09)
			await shiver.finished
		rescue_state = "naik"
		_helper.call("act", &"walk")
		await _move(_helper, LADDER_FOOT, 1.0)
		await _move(_helper, LADDER_TOP, 3.2)
		_helper.call("act", &"idle")
		await _wait(0.6)
		await _move(_cat, LADDER_TOP + Vector2(3, -38), 0.7)
		rescue_state = "turun"
		var down := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		down.tween_property(_helper, "position", LADDER_FOOT, 3.2)
		down.tween_property(_cat, "position", LADDER_FOOT + Vector2(3, -38), 3.2)
		_helper.call("act", &"walk")
		await down.finished
		_helper.call("face", CAT_GROUND.x)
		var home := _move(_helper, HELPER_HOME, 0.9)
		await _move(_cat, CAT_GROUND, 0.9)
		if _helper.position != HELPER_HOME:
			await home
		rescue_state = "selamat"
		_helper.call("act", &"idle")
		_cat.flip_h = false
		_cat.play(&"lick")
		_cry()
		_hearts(CAT_GROUND + Vector2(0, -12))
		await _wait(_random.randf_range(5.0, 7.0))
		_cat.play(&"stretch")
		await _wait(3.0)
		# And, being a cat, straight back up.
		_cat.play(&"sit")
		var up := create_tween()
		up.tween_property(_cat, "position", Vector2(1796, 118), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		up.tween_property(_cat, "position", BRANCH, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await up.finished


func _hearts(at: Vector2) -> void:
	for i in 3:
		var heart := Polygon2D.new()
		heart.polygon = PackedVector2Array([Vector2(0, 3), Vector2(-3, 0), Vector2(-3, -2), Vector2(-1, -2),
			Vector2(0, -1), Vector2(1, -2), Vector2(3, -2), Vector2(3, 0)])
		heart.color = Color("e86a7a")
		heart.position = at + Vector2(-7 + i * 7, 0)
		heart.modulate.a = 0.0
		add_child(heart)
		var rise := heart.create_tween()
		rise.tween_interval(i * 0.35)
		rise.tween_property(heart, "modulate:a", 1.0, 0.15)
		rise.parallel().tween_property(heart, "position:y", at.y - 18.0, 1.3)
		rise.tween_property(heart, "modulate:a", 0.0, 0.4)
		rise.tween_callback(heart.queue_free)
