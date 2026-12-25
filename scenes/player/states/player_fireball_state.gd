extends PlayerActionState
class_name PlayerFireballState

var player: PlayerCharacter
var _pass_through_layers: int
var _saved_mask: int

func _init(layers: int) -> void:
	_pass_through_layers = layers

func enter() -> void:
	player = actor as PlayerCharacter
	_saved_mask = player.collision_mask
	player.collision_mask &= ~_pass_through_layers

func exit() -> void:
	player.collision_mask = _saved_mask

func physics_update(delta: float) -> void:
	var collision := player.move_and_collide(player.velocity * delta)
	if collision:
		# Enemies are masked out, so this is a wall: stop dead, no bounce
		player.velocity = Vector2.ZERO
		Effects.shake()
	if player.velocity.length() < player.stop_speed:
		player.velocity = Vector2.ZERO
		movement_finished.emit()

func on_enemy_contact(enemy: Enemy) -> bool:
	Effects.fire_impact(enemy.global_position)
	enemy.die(&"fireball")
	return true
