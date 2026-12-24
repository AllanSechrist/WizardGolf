extends State
class_name PlayerActionState

signal movement_finished
signal cast_requested
signal resume_requested

func allows_cast() -> bool:
	return false

func on_enemy_contact(_enemy: Enemy) -> bool:
	return false
