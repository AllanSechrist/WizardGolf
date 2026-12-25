extends Node

const EXPLOSION := preload("res://scenes/FX/explosion/explosion.tscn")

@onready var player := get_parent() as PlayerCharacter
@onready var fsm: FiniteStateMachine = $"../FiniteStateMachine"
@onready var pivot: Marker2D = $"../Pivot"
@onready var wand: Sprite2D = %Wand
@onready var preview: TrajectoryPreview = $"../TrajectoryPreview"
@onready var meter: Control = $"../PowerMeter"
@onready var bar: ProgressBar = $"../PowerMeter/PowerBar"
@onready var reticle: Sprite2D = $"../SelectionReticle"
@onready var debug_label: Label = $"../FSMDebugLabel"

func _ready() -> void:
	if not player.data:
		return
	$"../Character".texture = player.data.icon
	wand.texture = player.data.weapon
	debug_label.visible = OS.is_debug_build() and "--fsm-debug" in OS.get_cmdline_user_args()
	fsm.state_changed.connect(_refresh)
	player.charge_changed.connect(_on_charge_changed)
	player.roll_launched.connect(_on_roll_launched)

func _refresh() -> void:
	var state := fsm.current_state
	var active := player.is_selected and player.can_act
	var aiming := state is PlayerAimingState
	var charging := state is PlayerChargingState
	var redirect := state is PlayerCastingState and player.spell.need_aim
	reticle.visible = player.is_selected
	wand.visible = active and (aiming or redirect)
	meter.visible = active and charging
	preview.visible = active and (aiming or redirect or (charging and player.move_style is LeapMove))
	set_physics_process(wand.visible)
	if debug_label.visible:
		debug_label.text = state.get_script().get_global_name()

func _physics_process(_delta: float) -> void:
	pivot.look_at(player.get_global_mouse_position())

func _on_charge_changed(power: float) -> void:
	bar.value = power

func _on_roll_launched() -> void:
	Effects.spawn(EXPLOSION, player.global_position)
