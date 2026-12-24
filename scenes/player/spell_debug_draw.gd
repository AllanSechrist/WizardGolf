extends Node2D
class_name SpellDebugDraw

@export var enabled := true
@onready var player := get_parent() as PlayerCharacter

func _ready() -> void:
	top_level = true
	z_index = 100
	visible = false
	set_process(enabled and OS.is_debug_build())

func _process(_delta: float) -> void:
	visible = player.is_selected and player.spell != null
	if visible:
		global_position = player.global_position
		queue_redraw()

func _draw() -> void:
	if player.is_selected and player.spell:
		player.spell.draw_debug(self, player)
