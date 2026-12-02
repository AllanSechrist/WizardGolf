extends Ability
class_name ThrowAbility

@export var window := 0.15 # how long the throw is active
@export var cooldown := 0.35 # cooldown to prevent spam
@export var throw_transfer := 1.0
@export var min_throw_speed := 50.0

var _window_left := 0.0
var _cooldown_left := 0.0

func press() -> void:
	if _window_left > 0.0 or _cooldown_left > 0.0:
		return
	_window_left = window
	# add visual/audio effect here
	
func process(delta: float) -> void:
	if _window_left > 0.0:
		_window_left -= delta
		if _window_left <= 0.0:
			_cooldown_left = cooldown # whiff the throw
	elif _cooldown_left > 0.0:
		_cooldown_left -= delta
		
func on_enemy_contact(enemy: Enemy) -> bool:
	if _window_left <= 0.0:
		return false
	var v := player.velocity
	if v.length() < min_throw_speed:
		return false
	_window_left = 0.0 # success: allow the player to use it again without cooldown
	enemy.knock(-v.normalized() * v.length() * throw_transfer)
	Effects.shake() # replace later, for now to show a successful throw
	return true
	
func reset() -> void:
	_window_left = 0.0
	_cooldown_left = 0.0
