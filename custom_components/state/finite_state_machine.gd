extends Node
class_name FiniteStateMachine

signal state_changed

@onready var parent: Node = get_parent()
var current_state: State

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.unhandled_event(event)
		
# Callers connect transitions before handing the state to the FSM.
func change_state(next: State) -> void:
	if current_state:
		current_state.exit()
	current_state = next
	next.actor = parent
	next.enter()
	# Instant states can transition again during enter().
	if current_state == next:
		state_changed.emit()
