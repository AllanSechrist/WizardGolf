extends Resource
class_name MoveStyle

# Rolling is the default. Resuming a shot must preserve its current velocity.
func create_state(resuming := false) -> PlayerActionState:
	return PlayerRollingState.new(resuming)
