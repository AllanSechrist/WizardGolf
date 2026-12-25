extends CanvasLayer
class_name HUD

@export var fade_speed := 0.3

@onready var score: Label = %Score
@onready var turn: Label = %Turn
@onready var spell_panel: Control = $MarginContainer/SpellPanel
@onready var spell_icon: TextureRect = %SpellIcon
@onready var frame: NinePatchRect = %Frame

var fade_tween: Tween

func _ready() -> void:
	score.text = "Score: %d" % 0
	turn.text = "Turn: %d" % 1
	spell_icon.texture = null
	
func update_score(new_score: int) -> void:
	score.text = "Score: %d" % new_score

func update_turn(new_turn: int) -> void:
	turn.text = "Turn: %d" % new_turn
	
func update_action(character: PlayerCharacter) -> void:
	var action: TextureRect = %ActionIcon
	action.texture = character.data.action_icon if character else null
	action.visible = action.texture != null
	action.size_flags_horizontal = Control.SIZE_SHRINK_END if character and character.spell else Control.SIZE_SHRINK_BEGIN

func update_spell(spell: Spell, available: bool) -> void:
	spell_panel.visible = spell != null
	spell_icon.texture = spell.icon if spell else null
	if fade_tween:
		fade_tween.kill()
	var alpha := 1.0 if spell and available else 0.5
	fade_tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(spell_panel, "modulate:a", alpha, fade_speed)
