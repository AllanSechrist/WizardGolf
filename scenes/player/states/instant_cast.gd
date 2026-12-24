extends State
class_name PlayerInstantCastState

signal movement_finished
signal resume_requested

var player: PlayerCharacter

func enter() -> void:
	player = actor as PlayerCharacter
	if player.velocity.is_zero_approx():
		movement_finished.emit()
	else:
		resume_requested.emit()
