extends CharacterBody2D
class_name PlayerCharacter

@onready var pivot: Marker2D = $Pivot
@onready var wand: Sprite2D = %Wand
@onready var character: Sprite2D = $Character
@onready var trajectory_preview: TrajectoryPreview = $TrajectoryPreview
@onready var power_meter: Control = $PowerMeter
@onready var power_bar: ProgressBar = $PowerMeter/PowerBar
@onready var fsm: FiniteStateMachine = $FiniteStateMachine
@onready var fsm_debug_label: Label = $FSMDebugLabel
@onready var selection_reticle: Sprite2D = $SelectionReticle
@onready var spell_debug_draw: SpellDebugDraw = $SpellDebugDraw

@export_category("Data")
@export var data: CharacterData

signal turn_finished
signal cast_icon_change(can_cast: bool)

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
var shot_direction := Vector2.ZERO
var _meter_time: float = 0.0

var can_act := true
var spell: Spell
var ability: Ability
var direction_snapshot: Vector2

var move_style: MoveStyle

var is_selected: bool = false:
	set(value):
		is_selected = value
		if selection_reticle:
			selection_reticle.visible = value
		_refresh_preview()

var can_cast := false:
	set(value):
		can_cast = value
		cast_icon_change.emit(value)

const ExplosionEffect := preload("res://scenes/FX/explosion/explosion.tscn")

func _ready() -> void:
	if not data:
		push_warning("%s is missing CharacterData" % name)
		queue_free()
		return
	add_to_group("players")
	_apply_data()
	_refresh_preview()
	power_meter.visible = false
	selection_reticle.visible = is_selected
	can_act = true
	_unselected()
	fsm.state_changed.connect(_on_state_changed)
	fsm_debug_label.text = fsm.current_state.get_script().get_global_name()
	
func _apply_data() -> void:
	character.texture = data.icon
	wand.texture = data.weapon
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
	move_style = data.move_style
# -------------- STATE --------------
func _on_state_changed() -> void:
	fsm_debug_label.text = fsm.current_state.get_script().get_global_name()
	_refresh_preview()
	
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

func _leaping() -> void:
	var state := PlayerLeapingState.new()
	state.movement_finished.connect(end_turn, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _rolling() -> void:
	var state := PlayerRollingState.new()
	state.cast_requested.connect(_casting)
	state.movement_finished.connect(end_turn, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _casting() -> void:
	if not try_cast_spell():
		return
	var state = data.get_cast_state().new()
	if state.has_signal("resume_requested"):
		state.resume_requested.connect(_rolling, CONNECT_ONE_SHOT)
	state.movement_finished.connect(end_turn, CONNECT_ONE_SHOT)
	fsm.change_state(state)

func _unselected() -> void:
	fsm.change_state(PlayerUnselectedState.new())

func is_in_motion_state() -> bool:
	return fsm.current_state.has_signal("movement_finished")

func _launch() -> void:
	if data.get_shot_state() == PlayerLeapingState:
		_leaping()
	else:
		trigger_explosion()
		_rolling()

# --------------------------------------
func aim() -> void:
	var mouse_pos := get_global_mouse_position()
	pivot.look_at(mouse_pos)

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
# --------- FX --------------
func trigger_explosion() -> void:
	shot_direction = direction_snapshot
	velocity = direction_snapshot * get_launch_speed()
	var fx := ExplosionEffect.instantiate()
	fx.global_position = global_position
	get_tree().current_scene.add_child(fx)
	direction_snapshot = Vector2.ZERO
	
# --------- METER ---------
func update_power_meter(delta: float) -> void:
	_meter_time += delta
	shot_power = pingpong(_meter_time * meter_speed, 1.0)
	power_bar.value = shot_power
	
func start_power_meter() -> void:
	_meter_time = 0.0
	shot_power = 0.0
	power_bar.value = 0.0
	power_meter.visible = true

func hide_power_meter() -> void:
	power_meter.visible = false
	
# ----------- RETICLE ---------
func toggle_reticle_on() -> void:
	selection_reticle.visible = true
	
func toggle_reticle_off() -> void:
	selection_reticle.visible = false
	
# --------- SPELLS ----------
func try_cast_spell() -> bool:
	if not is_selected or not can_act or not can_cast or not spell:
		return false
	if not fsm.current_state is PlayerRollingState or not spell.is_castable(self):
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
	var state := fsm.current_state
	return state.has_method("on_enemy_contact") and state.on_enemy_contact(enemy)
	

# --------- PREVIEW ----------
func _refresh_preview() -> void:
	if not trajectory_preview:
		return
	var aiming := fsm.current_state is PlayerAimingState
	trajectory_preview.visible = is_selected and can_act and aiming
	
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
