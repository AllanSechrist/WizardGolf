extends PlayerActionState
class_name PlayerCastingState

var player: PlayerCharacter

var _slow_id: int

func _init(slow_id: int) -> void:
	_slow_id = slow_id

func enter() -> void:
	player = actor as PlayerCharacter

func physics_update(_delta: float) -> void:
	player.velocity = player.velocity.move_toward(Vector2.ZERO, player.friction * _delta)
	
	
	var motion = player.velocity * _delta
	var collision = player.move_and_collide(motion)
	
	if collision:
		player.velocity = player.velocity.bounce(collision.get_normal()) * player.bounciness
		
	if player.velocity == Vector2.ZERO:
		movement_finished.emit()
		return
		
	if !Effects.is_slow_active(_slow_id):
		resume_requested.emit()
		return
	
func unhandled_event(event: InputEvent) -> void:
	if event.is_action_pressed("shoot") and Effects.is_slow_active(_slow_id):
		player.spell.spell_action()
		Effects.end_time_slow(_slow_id)

func exit() -> void:
	Effects.end_time_slow(_slow_id)
