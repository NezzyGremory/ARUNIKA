extends SceneTree
## Photographs a preview scene at chosen moments (needs a window, not --headless):
##   godot --path . --fixed-fps 60 --script res://tools/capture_shots.gd -- <scene> <folder> name:frames[:x] ...
## frames = how many frames to wait before the shot; x = where to put Raka first.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var game := (load(args[0]) as PackedScene).instantiate()
	root.add_child(game)
	for i in 5:
		await process_frame
	for spec in args.slice(2):
		var parts := spec.split(":")
		if parts.size() > 2:
			(game.get_node("Player") as Node2D).position.x = float(parts[2])
			((game.get_node("Player") as Node2D).get_node("Camera2D") as Camera2D).reset_smoothing()
		for i in int(parts[1]):
			await process_frame
		root.get_texture().get_image().save_png("%s/%s.png" % [args[1], parts[0]])
	quit()
