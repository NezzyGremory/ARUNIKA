extends AnimatedSprite2D
## Wanders through a fixed routine: sleep, sit up, wash, stretch and sleep again.

## [animation, seconds]
const ROUTINE := [[&"sleep", 7.0], [&"sit", 5.0], [&"lick", 4.0], [&"sit", 3.0], [&"stretch", 2.4]]

## The spot to stroke this cat from; empty for a cat that is only looked at.
@export var pet_spot: NodePath = ^"../../Interactables/PetCat"

var _step: int = 0
var _left: float = 0.0


var _purr: AudioStreamPlayer


func _ready() -> void:
	_start(0)
	_purr = AudioStreamPlayer.new()
	_purr.stream = load("res://assets/audio/station/meow.wav") as AudioStream
	_purr.volume_db = -12.0
	add_child(_purr)
	visibility_changed.connect(_on_visibility_changed)
	var pet := get_node_or_null(pet_spot) as Interactable
	if pet:
		pet.opened.connect(func(_visitor: Node2D) -> void: interacted())


## Raka strokes it: it wakes, washes happily and shows it.
func interacted() -> void:
	_start(2)
	_left = 5.0
	_purr.play()
	if has_node("Hearts"):
		return
	var hearts := Node2D.new()
	hearts.name = "Hearts"
	add_child(hearts)
	for i in 3:
		var heart := Polygon2D.new()
		heart.polygon = PackedVector2Array([Vector2(0, 3), Vector2(-3, 0), Vector2(-3, -2), Vector2(-1, -2),
			Vector2(0, -1), Vector2(1, -2), Vector2(3, -2), Vector2(3, 0)])
		heart.color = Color("e86a7a")
		heart.position = Vector2(-6 + i * 7, -8)
		heart.modulate.a = 0.0
		hearts.add_child(heart)
		var rise := heart.create_tween()
		rise.tween_interval(i * 0.35)
		rise.tween_property(heart, "modulate:a", 1.0, 0.15)
		rise.parallel().tween_property(heart, "position:y", -24.0, 1.3)
		rise.tween_property(heart, "modulate:a", 0.0, 0.4)
	var done := hearts.create_tween()
	done.tween_interval(2.8)
	done.tween_callback(hearts.queue_free)


## Away chasing a rat, it cannot be stroked.
func _on_visibility_changed() -> void:
	var pet := get_node_or_null(pet_spot) as Interactable
	if pet:
		pet.enabled = visible


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_start((_step + 1) % ROUTINE.size())


func _start(step: int) -> void:
	_step = step
	_left = ROUTINE[step][1]
	play(ROUTINE[step][0])
