extends Node2D
class_name PartyManager

signal selection_changed(character: PlayerCharacter)
signal shot_finished(character: PlayerCharacter)
signal party_turn_finished

var party: Array[PlayerCharacter] = []
var selected: PlayerCharacter
var _acted: Array[PlayerCharacter] = []
enum Phase { WAITING, ACTIVE, RESOLVING, FINISHED }
var phase := Phase.WAITING

func _ready() -> void:
	for child in get_children():
		if child is PlayerCharacter and child.data:
			party.append(child)
			child.turn_finished.connect(_on_character_turn_finished.bind(child))
	start_party_turn()
	
func start_party_turn() -> void:
	if phase != Phase.WAITING:
		return
	if party.is_empty():
		push_warning("PartyManager has no playable characters")
		return
	_acted.clear()
	for character in party:
		character.turn_start()
	phase = Phase.ACTIVE
	select(party[0])
	print("Turn Start!")
	
func can_switch() -> bool:
	# only switch while current character is idle and nothing is still moving
	if phase != Phase.ACTIVE:
		return false
	return selected == null or selected.fsm.current_state is PlayerGroundedState
	
func select(character: PlayerCharacter) -> void:
	if not can_switch() or character not in party or character in _acted:
		return
	if selected:
		selected.deselect()
	selected = character
	character.select()
	selection_changed.emit(character)
	
func select_next() -> void:
	var i := party.find(selected)
	for step in range(1, party.size() + 1):
		var character := party[(i + step) % party.size()]
		if character not in _acted:
			select(character)
			return
			
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_character"):
		select_next()
		get_viewport().set_input_as_handled()
	
func _on_character_turn_finished(character: PlayerCharacter) -> void:
	if phase != Phase.ACTIVE or character != selected or character in _acted or character.can_act:
		return
	_acted.append(character)
	phase = Phase.RESOLVING
	shot_finished.emit(character)

func continue_turn() -> void:
	if phase != Phase.RESOLVING:
		return
	if _acted.size() == party.size():
		selected.deselect()
		selected = null
		phase = Phase.WAITING
		party_turn_finished.emit()
	else:
		phase = Phase.ACTIVE
		select_next()

func finish_level() -> void:
	phase = Phase.FINISHED
	if selected:
		selected.wand.visible = false
		selected.deselect()
		selected = null
	for character in party:
		character.can_act = false
		character.can_cast = false
