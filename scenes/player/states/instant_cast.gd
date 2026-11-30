extends State
class_name PlayerInstantCastState

signal stopped
signal cast_pressed

var player: PlayerCharacter

func enter() -> void:
	player = actor as PlayerCharacter
	player.cast_spell()
	if player.velocity.is_zero_approx():
		stopped.emit.call_deferred()
	else:
		cast_pressed.emit.call_deferred()
