extends Sprite2D
## A small mark over somebody's head for a moment: startled, puzzled, sweating, out of breath.
## Moves in whole pixels, is never scaled, and frees itself.

const MARKS := preload("res://assets/effects/exports/tanda.png")
## In the order of the cells in tanda.aseprite.
const KINDS: Array[StringName] = [&"seru", &"tanya", &"keringat", &"hembus"]
## Up quickly, a pixel too far, and settled: height at each step and how long it lasts.
const POP := [2, -3, -1, 0]
const STEP := 0.05

var _time := 0.0
var _stays := 1.0
var _rest := Vector2.ZERO


## Over: whoever it is about, with their origin at the feet. high: how tall they are.
static func pop(over: Node2D, kind: StringName, seconds: float = 0.9, high: float = 56.0) -> Sprite2D:
	var old := over.get_node_or_null("Emote")
	if old:
		old.name = "OldEmote"
		old.queue_free()
	var mark := Sprite2D.new()
	mark.set_script(load("res://scripts/characters/emote.gd"))
	mark.name = "Emote"
	mark.texture = MARKS
	mark.region_enabled = true
	mark.region_rect = Rect2(KINDS.find(kind) * 16, 0, 16, 16)
	mark.set("_stays", seconds)
	mark.set("_rest", Vector2(10 if kind == &"keringat" else 2, -high - 8.0))
	mark.z_index = 5
	# Stays bright where the place is dim.
	mark.self_modulate = Color(1.35, 1.35, 1.3)
	over.add_child(mark)
	return mark


func _ready() -> void:
	position = _rest + Vector2(0, POP[0])


func _process(delta: float) -> void:
	_time += delta
	position = (_rest + Vector2(0, POP[mini(int(_time / STEP), POP.size() - 1)])).round()
	if _time >= _stays:
		queue_free()
