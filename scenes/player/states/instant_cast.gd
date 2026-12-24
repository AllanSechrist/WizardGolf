extends PlayerActionState
class_name PlayerInstantCastState

var player: PlayerCharacter

func enter() -> void:
	player = actor as PlayerCharacter
	if player.velocity.is_zero_approx():
		movement_finished.emit()
	else:
		resume_requested.emit()
