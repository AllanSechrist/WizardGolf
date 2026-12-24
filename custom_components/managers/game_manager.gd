extends Node2D
class_name GameManager

signal level_cleared(final_score: int, final_turn: int)

enum Outcome { PLAYING, CLEARING, CLEARED }
var outcome := Outcome.PLAYING

@onready var enemy_manager: EnemyManager = $EnemyManager
@onready var party_manager: PartyManager = $PartyManager
@onready var hud: HUD = $HUD
@onready var camera_2d: Camera2D = $Camera2D

@export var pan_time := 1.0
@export var switch_pan_time := 0.4

var score := 0
var turn := 1

func _ready() -> void:
	enemy_manager.enemy_defeated.connect(_on_enemy_defeated)
	enemy_manager.all_enemies_defeated.connect(_on_all_enemies_defeated)
	party_manager.shot_finished.connect(_on_shot_finished)
	party_manager.party_turn_finished.connect(_on_party_turn_finished)
	party_manager.selection_changed.connect(_on_selection_changed)
	for character in party_manager.party:
		character.cast_icon_change.connect(_on_character_cast_icon_change.bind(character))

	hud.update_score(score)
	hud.update_turn(turn)
	if party_manager.selected:
		camera_2d.follow(party_manager.selected)
		camera_2d.snap_to_target()
		_update_hud_for(party_manager.selected)
	hud.visible = true

func _exit_tree() -> void:
	if Effects.camera == camera_2d:
		Effects.camera = null
		if Effects.is_time_slow:
			Effects.end_time_slow()

func _on_selection_changed(character: PlayerCharacter) -> void:
	_update_hud_for(character)
	camera_2d.follow(character, switch_pan_time) 
	
# -------------------------------------------
func _update_hud_for(character: PlayerCharacter) -> void:
	hud.update_spell(character.spell)
	_change_icon(character.can_cast)
	
func _on_character_cast_icon_change(can_cast: bool, character: PlayerCharacter) -> void:
	if character == party_manager.selected:
		_change_icon(can_cast)

func _change_icon(can_cast: bool) -> void:
	if can_cast:
		hud.fade_in_icon()
	else:
		hud.fade_out_icon()

func _on_enemy_defeated(_enemy: Enemy, _cause: StringName, _remaining: int) -> void:
	score += 1
	hud.update_score(score)

func _on_party_turn_finished() -> void:
	if outcome != Outcome.PLAYING:
		return
	turn += 1
	hud.update_turn(turn)
	party_manager.start_party_turn()

func _on_all_enemies_defeated() -> void:
	if outcome != Outcome.PLAYING:
		return
	outcome = Outcome.CLEARING
	var actor := party_manager.selected
	if actor and actor.is_in_motion_state():
		# Let the shot finish naturally, including leap and fireball cleanup.
		actor.fsm.set_process_unhandled_input(false)
		return
	_finish_level()

func _on_shot_finished(_character: PlayerCharacter) -> void:
	if outcome == Outcome.CLEARING:
		_finish_level()
		return
	await enemy_manager.wait_until_settled()
	if is_inside_tree() and outcome == Outcome.PLAYING:
		party_manager.continue_turn()

func _finish_level() -> void:
	outcome = Outcome.CLEARED
	party_manager.finish_level()
	hud.update_spell(null)
	print("level cleared!")
	level_cleared.emit(score, turn)
