extends Node2D
## The morning sun at the windows: in from six, strongest about seven, gone by eleven,
## leaning less as it climbs. Children are ColorRects with the sunbeam shader.

const FROM := 6.0
const UNTIL := 11.0


func _process(_delta: float) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null:
		return
	var hour := float(world.get_node("WorldTime").get("minutes")) / 60.0
	visible = hour >= FROM and hour < UNTIL
	if not visible:
		return
	var through := inverse_lerp(FROM, UNTIL, hour)
	var slant := lerpf(1.25, 0.25, through)
	var strength := minf(1.0, 0.6 + (hour - FROM) * 0.5) * (1.0 - smoothstep(0.6, 1.0, through))
	for beam: CanvasItem in get_children():
		var material := beam.material as ShaderMaterial
		material.set_shader_parameter(&"slant", slant)
		material.set_shader_parameter(&"strength", strength)
