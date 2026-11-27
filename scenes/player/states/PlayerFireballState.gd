extends State
class_name PlayerFireballState

signal stopped
var player: PlayerCharacter
var _wizard_data: WizardData
var _saved_mask: int

func enter() -> void:
	player = actor as PlayerCharacter
	_wizard_data = player.data as WizardData
	_saved_mask = player.collision_mask
	player.cast_spell()
	if player.velocity.is_zero_approx():
		stopped.emit()
		return
	player.collision_mask &= ~_wizard_data.pass_through_layers

func exit() -> void:
	player.collision_mask = _saved_mask

func physics_update(delta: float) -> void:
	# Copy your Rolling friction line here if you want the fireball to slow down
	var collision := player.move_and_collide(player.velocity * delta)
	if collision:
		# Enemies are masked out, so this is a wall: stop dead, no bounce
		player.velocity = Vector2.ZERO
		Effects.shake()
	if player.velocity.length() < player.data.stop_speed:
		player.velocity = Vector2.ZERO
		stopped.emit()

# Called by an enemy when the player touches it. Return true = "I handled it."
func on_enemy_contact(enemy: Enemy) -> bool:
	enemy.die(&"fireball")
	return true
