extends SceneTree

const LEVEL := "res://scenes/levels/sandbox/sandbox.tscn"
const STEP := 1.0 / 60.0
var level
var manager
var samples := PackedInt64Array()

func _initialize() -> void:
	run.call_deferred()

func sandbox() -> void:
	level = load(LEVEL).instantiate()
	root.add_child(level)
	current_scene = level
	manager = level.enemy_manager

func report(label: String, divisor := 1) -> void:
	samples.sort()
	var n := samples.size()
	print("%s median %.2f us p95 %.2f us" % [label, samples[n / 2] / float(divisor), samples[int(n * 0.95)] / float(divisor)])
	samples.clear()

func time_call(label: String, fn: Callable, count: int) -> void:
	fn.call()
	for batch in 21:
		var start := Time.get_ticks_usec()
		for i in count:
			fn.call()
		samples.append(Time.get_ticks_usec() - start)
	report(label, count)

func frames(label: String, moving := false, burst := false) -> void:
	for i in 210:
		if moving:
			for e in manager.alive_enemies:
				e.velocity = Vector2(60 if i % 2 else -60, 0)
		var start := Time.get_ticks_usec()
		if burst and i % 30 == 0:
			root.get_node("Effects").spawn(load("res://scenes/FX/explosion/explosion.tscn"), Vector2(500, 260))
		await process_frame
		if i >= 30:
			samples.append(Time.get_ticks_usec() - start)
	report(label)

func run() -> void:
	print("Driver ", DisplayServer.get_name(), " fixed 60 Hz")
	sandbox()
	await physics_frame
	await physics_frame
	var warrior = level.party_manager.selected
	warrior._aiming()
	var preview = warrior.get_node("TrajectoryPreview")
	time_call("Leap aim", preview._physics_process.bind(STEP), 150)
	warrior._grounded()
	level.party_manager.select_next()
	var wizard = level.party_manager.selected
	wizard._aiming()
	preview = wizard.get_node("TrajectoryPreview")
	time_call("Roll aim", preview._physics_process.bind(STEP), 100)
	time_call("Roll simulation", preview.simulate_trajectory, 100)
	await frames("Aim frames")
	# Alternate order to reduce the influence of warm-up and frame pacing.
	for pair in 3:
		for index in 2:
			var cached := (pair + index) % 2 == 1
			if cached:
				level.add_to_group("static_preview_geometry")
			else:
				level.remove_from_group("static_preview_geometry")
			await frames("Fixed aim cached=%s" % cached)
	wizard._grounded()
	await frames("Idle frames")
	wizard.velocity = Vector2.RIGHT * 100
	var trail = root.get_node("Effects").spawn(wizard.spell.effect_scene, wizard.global_position, wizard)
	await frames("Trail frames")
	await frames("Trail + repeated burst frames", false, true)
	wizard.velocity = Vector2.ZERO
	for i in 60:
		await process_frame
	print("Trail released ", not is_instance_valid(trail))
	for size in [4, 32, 128]:
		while manager.alive_enemies.size() < size:
			manager._spawn(level.get_node("EnemySpawns/EnemySpawnPoint"))
		for i in size:
			manager.alive_enemies[i].global_position = Vector2(1000 + 24 * (i % 16), 1000 + 24 * (i / 16))
		await frames("Idle %d" % size)
		time_call("Settled scan %d" % size, manager.all_settled, 200)
		await frames("Moving %d" % size, true)
	level.free()
	for i in 31:
		await process_frame
		var start := Time.get_ticks_usec()
		sandbox()
		level.free()
		if i > 0:
			samples.append(Time.get_ticks_usec() - start)
		await process_frame
		if i in [5, 30]:
			print("Unload ", i, " nodes ", get_node_count(), " orphans ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), " objects ", Performance.get_monitor(Performance.OBJECT_COUNT), " bytes ", OS.get_static_memory_usage())
	report("Load + instantiate + free")
	var retained = load(LEVEL)
	for i in 30:
		await process_frame
		var start := Time.get_ticks_usec()
		var instance = retained.instantiate()
		root.add_child(instance)
		current_scene = instance
		instance.free()
		samples.append(Time.get_ticks_usec() - start)
	report("Retained scene instantiate + free")
	quit()
