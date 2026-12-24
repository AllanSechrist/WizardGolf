extends Node2D
class_name TrajectoryPreview

@export var player: PlayerCharacter
@export_range(0.0, 1.0, 0.01) var preview_length_ratio := 0.25
@export var dot_spacing := 12.0
@export var dot_radius := 2.0
@export var dot_color := Color(1, 1, 1, 0.6)
@export var collision_mask := 1
@export var max_sim_steps := 600
@export var max_bounces := 1

var _points: Array[Vector2] = []
var _landing: Vector2
var _has_prediction := false
var _last_inputs: Array = []
const WORLD_MASK := 1

func _ready() -> void:
	visibility_changed.connect(_invalidate)
	_invalidate()

func _invalidate() -> void:
	_has_prediction = false
	set_physics_process(is_visible_in_tree())
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if not is_visible_in_tree() or not player or not player.move_style:
		return
	var leap := player.move_style as LeapMove
	var charging := player.fsm.current_state is PlayerChargingState
	var direction := player.direction_snapshot if charging else player.get_launch_direction()
	var power := player.shot_power if charging else 1.0
	# Only opt in for fixed world walls. Dynamic masks and charging always resimulate.
	var scene := get_tree().current_scene
	var mask := player.collision_mask if leap else collision_mask
	if not charging and mask == WORLD_MASK and scene and scene.is_in_group("static_preview_geometry"):
		var inputs := [global_transform, player.global_position, direction, player.move_style, dot_radius]
		if leap:
			inputs.append_array([leap.min_distance, leap.max_distance, leap.stomp_radius, leap.knockback_radius])
		else:
			inputs.append_array([player.full_power_shot, player.stop_speed, player.friction,
				player.linear_damp, player.bounciness, preview_length_ratio, dot_spacing,
				max_bounces, max_sim_steps, Engine.physics_ticks_per_second, dot_color])
		if _has_prediction and inputs == _last_inputs:
			return
		_last_inputs = inputs
	else:
		_last_inputs.clear()
	if leap:
		_landing = leap.landing_position(player, direction, power)
	else:
		_points = simulate_trajectory(direction)
	_has_prediction = true
	queue_redraw()

func _draw() -> void:
	if not _has_prediction or not player:
		return
	var leap := player.move_style as LeapMove
	if leap:
		var center := to_local(_landing)
		draw_arc(center, leap.knockback_radius, 0, TAU, 64, Color(1, 0.8, 0.4, 0.65), 1.0)
		draw_circle(center, leap.stomp_radius, Color(1, 0.55, 0.2, 0.24))
		draw_arc(center, leap.stomp_radius, 0, TAU, 32, Color(1, 0.65, 0.3), 1.0)
		draw_circle(center, dot_radius, Color.WHITE)
	else:
		for point in _points:
			draw_circle(to_local(point), dot_radius, dot_color)

func simulate_trajectory(dir := player.get_launch_direction()) -> Array[Vector2]:
	var pos := player.global_position
	var vel := dir * player.full_power_shot # always previews a full charge
	var dt := 1.0 / Engine.physics_ticks_per_second # same step size as Rolling

	var full_distance: float = (player.full_power_shot ** 2) / (2.0 * maxf(player.friction, 0.0001))
	var preview_distance := full_distance * preview_length_ratio

	var space_state := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.new()
	query.collision_mask = collision_mask
	query.exclude = [player.get_rid()]

	var points: Array[Vector2] = []
	var travelled := 0.0
	var since_dot := 0.0
	var bounces := 0

	for i in max_sim_steps:
		vel = player.step_velocity(vel, dt)
		if vel.length() < player.stop_speed or travelled >= preview_distance:
			break

		query.from = pos
		query.to = pos + vel * dt
		var hit := space_state.intersect_ray(query)

		if hit:
			travelled += pos.distance_to(hit.position)
			pos = hit.position
			points.append(pos) # mark the bounce point
			if bounces >= max_bounces:
				break
			bounces += 1
			vel = vel.bounce(hit.normal) * player.bounciness
			pos += hit.normal * 0.5 # nudge off the wall
			since_dot = 0.0
			continue

		var moved := pos.distance_to(query.to)
		pos = query.to
		travelled += moved
		since_dot += moved
		if since_dot >= dot_spacing:
			since_dot -= dot_spacing
			points.append(pos)

	return points
