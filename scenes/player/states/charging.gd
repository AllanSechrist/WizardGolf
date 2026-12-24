extends State
class_name PlayerChargingState

var player: PlayerCharacter

signal shoot_pressed

func enter() -> void:
	player = actor as PlayerCharacter
	player.start_charge()
	
func physics_update(delta: float) -> void:
	player.update_charge(delta)
	
func unhandled_event(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		shoot_pressed.emit()
