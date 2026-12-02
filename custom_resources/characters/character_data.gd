extends Resource
class_name CharacterData

@export var icon: Texture2D
@export var weapon: Texture2D
@export var spell: Spell # only once per turn.
@export var ability: Ability # abilities can be used multiple times under correct conditions.
@export var move_style: MoveStyle # if left blank, will fall back to rolling

@export_category("Stats")
@export var min_shot := 35.0
@export var full_power_shot := 420.0
@export var gravity := 1200.0
@export_range(0.0, 1.0, 0.01) var bounciness := 0.9
@export_range(0.1, 10.0, 0.1) var mass: float = 1.0
@export var friction := 60.0
@export var linear_damp := 0.105
@export var stop_speed := 4.2

@export_category("Meter")
@export var meter_speed: float = 1.1

func get_shot_state() -> GDScript:
	return PlayerRollingState
	
func get_cast_state() -> GDScript:
	return PlayerInstantCastState
