extends Node2D
## The school bell: once the morning's meals have gone by, it rings and every pupil runs in
## at the gate. They stay in class until Raka has slept. Stands at the gate.

const FROM := 6
const UNTIL := 10
## Seconds of quiet after the truck has gone before the bell.
const AFTER := 4.0
const BELL := preload("res://assets/audio/desa_pendek/bell.wav")

var _waited := 0.0
var _checked := false
## Pupils still on their way in -> how fast each one runs.
var _running := {}


func _process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := int(world.get_node("WorldTime").call("hour"))
	if not _checked:
		_checked = true
		if hour < FROM or hour >= UNTIL or world.call("has_flag", &"bell_rung"):
			for pupil: Node2D in _pupils():
				_inside(pupil)
			return
	_run_in(delta)
	if world.call("has_flag", &"bell_rung") or world.call("has_flag", &"riding") or not world.call("has_flag", &"mbg_done"):
		return
	var truck := get_node_or_null("../Mbg/Truck") as CanvasItem
	if truck and truck.visible:
		return
	_waited += delta
	if _waited >= AFTER:
		_ring(world)


func _pupils() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for group: String in ["../NPCs", "../Walkers"]:
		for who: Node2D in get_node(group).get_children():
			if who.name.begins_with("Murid") and who.visible:
				found.append(who)
	return found


func _ring(world: Node) -> void:
	world.call("set_flag", &"bell_rung")
	var bell := AudioStreamPlayer.new()
	bell.stream = BELL
	bell.bus = &"SFX"
	bell.volume_db = -8.0
	add_child(bell)
	bell.play()
	world.call("notice", "Bel masuk berbunyi.")
	var chatter := get_node_or_null("../Chatter")
	if chatter:
		chatter.call("remark", self, "KRIIING!! Masuk, masuk!")
	var n := 0
	for pupil in _pupils():
		n += 1
		pupil.set_meta(&"pace", 0.0)
		# Nobody stops to chat or rest on the way.
		pupil.set_physics_process(false)
		_running[pupil] = 62.0 + (n * 13) % 40


func _run_in(delta: float) -> void:
	for pupil: Node2D in _running.keys():
		var sprite := pupil.get_node("Sprite") as AnimatedSprite2D
		if sprite.animation != &"walk" or not sprite.is_playing():
			sprite.play(&"walk")
		sprite.speed_scale = 1.6
		var goal := position.x + float(hash(pupil.name) % 21 - 10)
		if pupil.position.x != goal:
			sprite.flip_h = goal < pupil.position.x
			pupil.position.x = move_toward(pupil.position.x, goal, float(_running[pupil]) * delta)
			continue
		# Through the gate and away into the school.
		pupil.position.y = move_toward(pupil.position.y, position.y - 6.0, 22.0 * delta)
		pupil.modulate.a = move_toward(pupil.modulate.a, 0.0, 1.6 * delta)
		if pupil.modulate.a == 0.0:
			_inside(pupil)
			_running.erase(pupil)


func _inside(pupil: Node2D) -> void:
	pupil.visible = false
	pupil.set_meta(&"pace", 0.0)
	pupil.set_physics_process(false)
