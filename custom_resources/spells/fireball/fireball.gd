extends Spell
class_name FireBall

@export_flags_2d_physics var pass_through_layers := 4

func create_cast_state() -> PlayerActionState:
	return PlayerFireballState.new(pass_through_layers)

func is_castable(character: PlayerCharacter) -> bool:
	return not character.velocity.is_zero_approx()

func cast(character: PlayerCharacter) -> void:
	super(character)
	if player.velocity.is_zero_approx():
		return # no motion
	player.velocity = player.velocity.normalized() * player.full_power_shot
	play_effect()
	finished.emit()
