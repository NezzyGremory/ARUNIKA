extends SceneTree
## The small things that happen in the city at night: a dog is fed, and a cat is got down
## from a tree.

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	print("  ok   " if ok else "  FAIL ", what)


func _run() -> void:
	var area: Node = (load("res://scenes/areas/kota/pusat_kota.tscn") as PackedScene).instantiate()
	root.add_child(area)
	await process_frame
	var events := area.get_node_or_null("Kejadian")
	_check(events != null, "the city has its events")
	if events:
		var cats := 0
		for child in events.get_children():
			if String(child.name).begins_with("Kucing"):
				cats += 1
		_check(cats >= 3, "cats live in the street")
		var dog_did := {}
		var rescue_did := {}
		var highest := INF
		for i in 60 * 100:
			await process_frame
			dog_did[events.get("dog_state")] = true
			rescue_did[events.get("rescue_state")] = true
			highest = minf(highest, (events.get_node("Penolong") as Node2D).position.y)
		for state: String in ["datang", "makan", "kenyang", "pulang"]:
			_check(dog_did.has(state), "the dog: " + state)
		for state: String in ["nyangkut", "naik", "turun", "selamat"]:
			_check(rescue_did.has(state), "the cat in the tree: " + state)
		_check(highest < 150.0, "somebody really climbs up for it")
	for sound in area.find_children("*", "AudioStreamPlayer", true, false) + area.find_children("*", "AudioStreamPlayer2D", true, false):
		sound.call("stop")
	# The audio thread lets go of a stopped sound in its own time.
	for i in 12:
		OS.delay_msec(50)
		await process_frame
	for i in 5:
		await process_frame
	area.queue_free()
	await process_frame
	await process_frame
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
