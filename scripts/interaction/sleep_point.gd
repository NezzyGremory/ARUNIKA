extends Interactable
## Raka's bed: from evening on he can turn in, and wakes at six.

signal used

const BEDTIME := 18
const WAKE := 6
## Seconds he is seen under the blanket before the lights go.
const LIE := 2.0

## The blanket drawn over him.
@export var lump: NodePath


func _ready() -> void:
	opened.connect(_sleep)


func _sleep(visitor: Node2D) -> void:
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or visitor == null or bool(world.get("is_transitioning")):
		return
	var clock := world.get_node("WorldTime")
	var hour := int(clock.call("hour"))
	if hour >= WAKE and hour < BEDTIME:
		world.call("notice", "Belum ngantuk. Baru juga siang." if hour >= 10 else "Baru bangun, udah pagi.")
		return
	var blanket := get_node(lump) as CanvasItem
	visitor.visible = false
	blanket.visible = true
	enabled = false
	world.call("blink", func() -> void:
		clock.call("set_time", WAKE, 0)
		# A new school morning: the meals come again and the bell has not rung.
		world.call("clear_flag", &"bell_rung")
		world.call("clear_flag", &"mbg_done")
		world.call("clear_flag", &"bike_at_school")
		blanket.visible = false
		visitor.visible = true
		enabled = true
		world.call("notice", "Jam enam pagi. Sudah terang.")
		if not world.call("has_flag", &"took_sister"):
			world.call("mission", "Antar Adik sekolah", "Sepeda di depan rumah. Berangkat jam 7.")
		used.emit(), LIE)
