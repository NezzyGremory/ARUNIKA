extends SceneTree
## Photographs the running game in every light and weather, and reports shader errors that
## only show up with a window:
##   godot --path . --fixed-fps 60 --script res://tools/capture_visuals.gd -- <folder>

const STATION := [["pagi", 7, &"clear", 560.0], ["siang", 12, &"clear", 560.0], ["sore", 17, &"clear", 560.0],
	["senja", 18, &"clear", 940.0], ["malam_peron", 21, &"clear", 330.0], ["malam_kios", 21, &"clear", 940.0],
	["malam_loket", 21, &"clear", 1230.0], ["mendung", 12, &"cloudy", 560.0], ["gerimis", 16, &"light_rain", 560.0],
	["hujan_malam", 21, &"heavy_rain", 1070.0]]

var _out: String


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_out = OS.get_cmdline_user_args()[0]
	var game := (load("res://scenes/world/game.tscn") as PackedScene).instantiate()
	game.set("play_intro", false)
	root.add_child(game)
	game.get_node("Area/Events").process_mode = Node.PROCESS_MODE_DISABLED
	game.get_node("WorldTime").call("pause")
	for shot: Array in STATION:
		(game.get_node("Player") as Node2D).position.x = shot[3]
		game.get_node("WorldTime").call("set_time", shot[1], 30 if shot[0] == "senja" else 0)
		game.get_node("Weather").call("change", shot[2], true)
		Engine.time_scale = 6.0
		await _frames(160 if shot[2] == &"clear" else 260)
		Engine.time_scale = 1.0
		await _frames(30)
		_save(shot[0])
	game.get_node("VisualDebug").set("visible", true)
	await _frames(5)
	_save("panel_uji")
	game.queue_free()
	await process_frame
	root.add_child((load("res://scenes/dev/water_preview.tscn") as PackedScene).instantiate())
	await _frames(40)
	_save("air")
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(shot: String) -> void:
	root.get_texture().get_image().save_png("%s/%s.png" % [_out, shot])
