extends PlayerActionState
class_name PlayerRollingState

var player: PlayerCharacter

var _resuming: bool

func _init(resuming: bool) -> void:
	_resuming = resuming

func allows_cast() -> bool:
	return true

func enter() -> void:
	player = actor as PlayerCharacter
	if not _resuming:
		player.velocity = player.direction_snapshot * player.get_launch_speed()
		player.direction_snapshot = Vector2.ZERO
		player.trigger_explosion()
	player.trajectory_preview.visible = false
	player.wand.visible = false
	#TODO Animation player update
	
func physics_update(_delta: float) -> void:
	if not player:
		return
	
	player.velocity = player.step_velocity(player.velocity, _delta)
	
	var collision := player.move_and_collide(player.velocity * _delta)
	if collision:
		var normal := collision.get_normal()
		if player.velocity.dot(normal) < 0.0:
			player.velocity = player.velocity.bounce(normal) * player.bounciness
		
	if player.velocity.length() < player.stop_speed:
		player.velocity = Vector2.ZERO
		movement_finished.emit()
		
func unhandled_event(_event: InputEvent) -> void:
	if _event.is_action_pressed("cast") and player.spell:
		cast_requested.emit()
	if _event.is_action_pressed("ability"):
		player.use_ability()
	
