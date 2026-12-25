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
	var level = load("res://scenes/levels/sandbox/sandbox.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var effects = root.get_node("Effects")
	var party = level.party_manager
	var warrior = party.selected
	warrior.direction_snapshot = Vector2.RIGHT
	warrior.shot_power = 0.55
	warrior._launch()
	for i in 50:
		await physics_frame
	var cracks
	for child in level.get_children():
		if child is Sprite2D and child.texture == load("res://assets/pixel/cracks.png"):
			cracks = child
	check(cracks != null and cracks.global_position == warrior.global_position.round(), "cracks at landing")
	var wizard = party.selected
	wizard.velocity = Vector2.RIGHT * 100
	wizard._resume_movement()
	wizard._casting()
	var fire = wizard.get_node("PixelFire")
	var burn = fire.get_node("Burn")
	check(burn.playing and burn.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "burn loop")
	for i in 40:
		await physics_frame
		if effects.is_time_slow:
			break
	check(level.score == 1 and Engine.time_scale == 0.0, "physical fire contact freezes once")
	await process_frame
	var contact = wizard.position
	for i in 2:
		await physics_frame
	check(wizard.position == contact and burn.playing, "frozen position and uninterrupted sound")
	for i in 36:
		await physics_frame
	check(Engine.time_scale == 1.0 and not is_instance_valid(fire), "wall stops fire and loop")
	var thief = party.selected
	check(thief.spell.name == "Bomb", "bomb selected")
	thief.velocity = Vector2.RIGHT * 150
	thief._resume_movement()
	thief._casting()
	var bomb = thief.spell._traps.front()
	var enemies = level.enemy_manager.alive_enemies
	enemies.front().global_position = bomb.global_position
	for i in 10:
		await physics_frame
	check(level.score == 2 and not is_instance_valid(bomb), "physical bomb contact scores once")
	var exploding := false
	for child in level.get_children():
		if child is Sprite2D and child.hframes == 8 and child.frame > 0:
			exploding = true
	check(exploding, "explosion animates after bomb removal")
	thief.use_ability()
	check(not effects.is_time_slow, "no freeze on press")
	thief.handle_enemy_contact(enemies.front())
	var slap := false
	for child in level.get_children():
		if child is AudioStreamPlayer and child.playing:
			slap = true
	check(slap and Engine.time_scale == 0.0, "grab starts slap and freeze together")
	for i in 75:
		await physics_frame
	check(Engine.time_scale == 1.0 and is_instance_valid(cracks) and cracks.modulate.a < 1.0, "recovery and fading cracks")
	for i in 72:
		await physics_frame
	check(not is_instance_valid(cracks), "cracks removed")
	level.free()
	OS.delay_msec(100)
	await process_frame
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
