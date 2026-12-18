extends Node2D
## Late afternoon, upstairs: Raka's sister comes up the stairs in her house clothes and asks to
## be taken to the market. Then the two of them set off on foot. Runs once, after the
## computer scene. Put it under the upper floor.

const READY := &"pc_done"
const DONE := &"market_invited"
const TALK := "res://resources/dialogue/pulang/adik_naik.tres"
const STAIRS := 268.0

## Where they go, and the flag that starts the walk there.
@export_file("*.tscn") var market: String = ""

var running := false
var finished := false

var _started := false
var _walking := false

@onready var _sister: Node2D = $Adik


func _ready() -> void:
	_sister.visible = false


func _process(_delta: float) -> void:
	if _started:
		return
	var world := get_tree().get_first_node_in_group(&"world")
	if world == null or bool(world.get("is_transitioning")):
		return
	if not world.call("has_flag", READY) or world.call("has_flag", DONE):
		return
	_started = true
	_play(world)


func _play(world: Node) -> void:
	running = true
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	world.call("hold", true)
	await get_tree().create_timer(1.2, false).timeout
	# Up from the stairs and over to his chair, talking before she gets there.
	_sister.position.x = STAIRS
	_sister.visible = true
	_sister.call("go_to", player.position.x + 34.0, true)
	_sister.call("act", &"run")
	world.call("face_player", STAIRS)
	while _sister.call("is_moving"):
		await get_tree().process_frame
	_sister.call("act", &"idle")
	_sister.call("face", player.position.x)
	world.call("face_player", _sister.position.x)
	var dialogue := get_node("../Dialogue")
	dialogue.set("speakers", {"adik": {"name": "Adik", "node": _sister, "head": 19}})
	await dialogue.call("play", load(TALK))
	world.call("set_flag", DONE)
	world.call("set_flag", &"to_market")
	world.call("mission", "Antar Adik ke pasar", "Jalan kaki lewat kampus Fillya.")
	world.call("notice", "Menuju pasar lewat kampus...")
	_sister.call("go_to", STAIRS, false)
	await get_tree().create_timer(0.8, false).timeout
	running = false
	finished = true
	# The change of area frees this node, so nothing after it would run: give him back first.
	# The change keeps the player still until the road has come in.
	world.call("change_area", market, &"FromCampus")
	world.call("hold", false)
