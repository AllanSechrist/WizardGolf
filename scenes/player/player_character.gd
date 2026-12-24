extends CharacterBody2D
class_name PlayerCharacter

@onready var fsm: FiniteStateMachine = $FiniteStateMachine

@export_category("Data")
@export var data: CharacterData

signal turn_finished
signal cast_availability_changed(available: bool)
signal charge_changed(power: float)
signal roll_launched

var min_shot: float
var full_power_shot: float
var gravity: float
var bounciness: float
var friction: float
var mass: float
var meter_speed: float
var linear_damp: float
var stop_speed: float

var shot_power: float = 0.0
var _meter_time: float = 0.0

var can_act := true
var spell: Spell
var ability: Ability
var direction_snapshot: Vector2

var move_style: MoveStyle

var is_selected := false
var can_cast := false:
	set(value):
		if value != can_cast:
			can_cast = value
			cast_availability_changed.emit(value)

func _ready() -> void:
	if not data:
		push_warning("%s is missing CharacterData" % name)
		queue_free()
		return
	add_to_group("players")
	_apply_data()
	_unselected()

# Snapshot stats and mutable resources per actor. Textures and packed scenes stay shared.
func _apply_data() -> void:
	spell = data.spell.duplicate() if data.spell else null
	ability = data.ability.duplicate() if data.ability else null
	if ability:
		ability.setup(self)
	min_shot = data.min_shot
	full_power_shot = data.full_power_shot
	gravity = data.gravity
	bounciness = data.bounciness
	friction = data.friction
	mass = data.mass
	meter_speed = data.meter_speed
	linear_damp = data.linear_damp
	stop_speed = data.stop_speed
	move_style = data.move_style.duplicate() if data.move_style else MoveStyle.new()
# -------------- STATE --------------
func _grounded() -> void:
	var state := PlayerGroundedState.new()
	state.shoot_pressed.connect(_aiming, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _aiming() -> void:
	var state := PlayerAimingState.new()
	state.shoot_pressed.connect(_charging, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _charging() -> void:
	var state := PlayerChargingState.new()
	state.shoot_pressed.connect(_launch, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _enter_action(state: PlayerActionState) -> void:
	state.movement_finished.connect(end_turn, CONNECT_ONE_SHOT)
	state.cast_requested.connect(_casting)
	state.resume_requested.connect(_resume_movement, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _launch() -> void:
	_enter_action(move_style.create_state())

func _resume_movement() -> void:
	_enter_action(move_style.create_state(true))

func _casting() -> void:
	if try_cast_spell():
		_enter_action(spell.create_cast_state())

func _unselected() -> void:
	fsm.change_state(PlayerUnselectedState.new())

func is_in_motion_state() -> bool:
	return fsm.current_state is PlayerActionState

# --------------------------------------
func snapshot_direction() -> void:
	direction_snapshot = get_launch_direction()
	
func get_launch_direction() -> Vector2:
	return (global_position - get_global_mouse_position()).normalized()
	
func get_launch_speed() -> float:
	return lerpf(min_shot, full_power_shot, shot_power)
	
func apply_hit_response(delta_velocity: Vector2) -> void:
	velocity += delta_velocity
	
func step_velocity(vector: Vector2, delta: float) -> Vector2:
	vector *= exp(-linear_damp * delta)
	vector = vector.move_toward(Vector2.ZERO, friction * delta)
	return vector

func update_charge(delta: float) -> void:
	_meter_time += delta
	shot_power = pingpong(_meter_time * meter_speed, 1.0)
	charge_changed.emit(shot_power)

func start_charge() -> void:
	_meter_time = 0.0
	update_charge(0.0)

# --------- SPELLS ----------
func try_cast_spell() -> bool:
	if not is_selected or not can_act or not can_cast or not spell:
		return false
	var action := fsm.current_state as PlayerActionState
	if not action or not action.allows_cast() or not spell.is_castable(self):
		return false
	can_cast = false
	spell.cast(self)
	return true

# ---------- ABILITY -------------

	
func _physics_process(delta: float) -> void:
	if ability:
		ability.process(delta)
		
func use_ability() -> void:
	if ability and can_act:
		ability.press()
		
func handle_enemy_contact(enemy: Enemy) -> bool:
	if ability and ability.on_enemy_contact(enemy):
		return true
	var action := fsm.current_state as PlayerActionState
	return action != null and action.on_enemy_contact(enemy)
	

# --------- TURN -------------
func select() -> void:
	is_selected = true
	_grounded()
	
func deselect() -> void:
	is_selected = false
	_unselected()

func turn_start() -> void:
	can_act = true
	can_cast = spell != null
	if ability:
		ability.reset()
		
func end_turn() -> void:
	if not is_selected or not can_act:
		return
	can_act = false
	_grounded()
	turn_finished.emit()
