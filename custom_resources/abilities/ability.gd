extends Resource
class_name Ability

@export var name: String
@export var icon: Texture2D

var player: PlayerCharacter

func setup(character: PlayerCharacter) -> void:
	player = character
	
func process(_delta: float) -> void:
	pass

func press() -> void:
	pass
	
func on_enemy_contact(_enemy: Enemy) -> bool:
	return false
	
func reset() -> void:
	pass
