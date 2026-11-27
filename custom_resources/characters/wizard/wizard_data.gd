extends CharacterData
class_name WizardData

@export_category("Fireball")
@export_flags_2d_physics var pass_through_layers := 0 

func get_cast_state() -> GDScript:
	return PlayerFireballState
