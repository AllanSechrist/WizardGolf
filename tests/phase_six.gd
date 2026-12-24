extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = load("res://scenes/levels/sandbox/sandbox.tscn")
	var level = scene.instantiate()
	root.add_child(level)
	current_scene = level
	await physics_frame
	await physics_frame
	var party = level.party_manager
	var warrior = party.selected
	var preview = warrior.get_node("TrajectoryPreview")
	check(not preview.is_physics_processing(), "hidden preview inactive")
	warrior._aiming()
	preview._physics_process(0)
	var previous = preview._last_inputs
	preview._physics_process(0)
	check(not previous.is_empty() and is_same(previous, preview._last_inputs), "stable leap reuses prediction")
	warrior.move_style.max_distance = 45
	preview._physics_process(0)
	check(not is_same(previous, preview._last_inputs), "leap tuning refreshed")
	warrior.direction_snapshot = Vector2.RIGHT
	warrior._charging()
	warrior.shot_power = 0.2
	preview._physics_process(0)
	var target = preview._landing
	warrior.shot_power = 0.6
	preview._physics_process(0)
	check(preview._landing != target, "charge follows live power")
	warrior._grounded()
	party.select_next()
	var wizard = party.selected
	preview = wizard.get_node("TrajectoryPreview")
	wizard._aiming()
	preview._physics_process(0)
	var points = preview._points
	preview._physics_process(0)
	check(is_same(points, preview._points) and points == preview.simulate_trajectory(), "stable dots match simulation")
	wizard.friction += 50
	preview._physics_process(0)
	check(not is_same(points, preview._points) and preview._points == preview.simulate_trajectory(), "runtime stats")
	points = preview._points
	wizard.global_position += Vector2(2, 1)
	preview._physics_process(0)
	check(not is_same(points, preview._points) and preview._points == preview.simulate_trajectory(), "player motion")
	points = preview._points
	level.get_node("Camera2D").global_position += Vector2(20, -40)
	level.get_node("Camera2D").force_update_scroll()
	preview._physics_process(0)
	check(not is_same(points, preview._points) and preview._points == preview.simulate_trajectory(), "camera pan")
	preview.hide()
	check(not preview.is_physics_processing() and not preview._has_prediction, "invalidate on hide")
	preview.show()
	preview._physics_process(0)
	check(preview.is_physics_processing() and preview._has_prediction, "restore on show")
	preview.collision_mask = 5
	preview._physics_process(0)
	points = preview._points
	preview._physics_process(0)
	check(not is_same(points, preview._points), "dynamic mask bypass")
	preview.collision_mask = 1
	level.remove_from_group("static_preview_geometry")
	preview._physics_process(0)
	points = preview._points
	preview._physics_process(0)
	check(not is_same(points, preview._points), "dynamic level bypass")
	level.free()
	await process_frame
	var baseline := get_node_count()
	for i in 10:
		level = scene.instantiate()
		root.add_child(level)
		current_scene = level
		await process_frame
		level.free()
		await process_frame
	check(get_node_count() == baseline, "no retained sandbox nodes")
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
