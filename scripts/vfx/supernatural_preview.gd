extends Node2D
## Isolated visual test for Raka's gold aura and a reusable crimson antagonist aura anchor.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const AURA_SCRIPT: Script = preload("res://scripts/vfx/supernatural_aura.gd")


func _ready() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	player.name = "Raka"
	player.position = Vector2(70.0, 208.0)
	player.get_node("Camera2D").set("enabled", false)
	add_child(player)
	var gold := AURA_SCRIPT.new() as SupernaturalAura
	gold.name = "RakaGoldenAura"
	gold.palette = SupernaturalAura.Palette.GOLDEN_ORANGE
	gold.intensity = 0.72
	gold.start_active = true
	player.add_child(gold)

	var crimson_anchor := Node2D.new()
	crimson_anchor.name = "MurkalaCrimsonEffectAnchor"
	crimson_anchor.position = Vector2(370.0, 208.0)
	add_child(crimson_anchor)
	var crimson := AURA_SCRIPT.new() as SupernaturalAura
	crimson.name = "CrimsonAuraPreview"
	crimson.palette = SupernaturalAura.Palette.CRIMSON
	crimson.intensity = 0.76
	crimson.start_active = true
	crimson_anchor.add_child(crimson)
