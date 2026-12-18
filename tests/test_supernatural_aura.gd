extends SceneTree
## Checks reusable supernatural aura configuration and live particle control.

var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   ", label)
	else:
		_failed += 1
		printerr("  FAIL ", label)


func _run() -> void:
	var aura_script: Script = load("res://scripts/vfx/supernatural_aura.gd") as Script
	var host := Node2D.new()
	root.add_child(host)
	var gold := aura_script.new() as SupernaturalAura
	gold.palette = SupernaturalAura.Palette.GOLDEN_ORANGE
	gold.start_active = true
	host.add_child(gold)
	await process_frame
	_check(gold.is_active(), "gold aura starts active when requested")
	_check((gold.get_node("EnergyParticles") as GPUParticles2D).emitting, "GPU particles emit while active")
	var field_material := (gold.get_node("EnergyField") as ColorRect).material as ShaderMaterial
	_check(field_material.shader.resource_path.ends_with("supernatural_aura.gdshader"), "field uses the shared pixel aura shader")
	var crimson := aura_script.new() as SupernaturalAura
	crimson.palette = SupernaturalAura.Palette.CRIMSON
	crimson.start_active = true
	host.add_child(crimson)
	await process_frame
	_check(crimson.palette == SupernaturalAura.Palette.CRIMSON, "crimson palette is independently selectable")
	crimson.set_active(false, 0.0)
	await create_timer(0.05).timeout
	_check(not (crimson.get_node("EnergyParticles") as GPUParticles2D).emitting, "GPU particles stop after deactivation fade")
	host.queue_free()
	await process_frame
	print("RESULT: %d failed" % _failed)
	quit(1 if _failed > 0 else 0)
