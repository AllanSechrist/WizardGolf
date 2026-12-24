extends SceneTree

var checks := 0
var failures := 0
var results := []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func sandbox():
	results.clear()
	var level = load("res://scenes/levels/sandbox/sandbox.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	level.level_cleared.connect(func(score, turn): results.append([score, turn]))
	var enemies = level.enemy_manager.alive_enemies
	while enemies.size() > 1:
		enemies.back().die()
	check(level.score == 3 and results.is_empty(), "no premature clear")
	return level

func check_clear(level) -> void:
	var party = level.party_manager
	party.select_next()
	party.continue_turn()
	party.start_party_turn()
	check(results == [[4, 1]], "single clear with final score and turn")
	check(level.score == 4 and level.turn == 1, "no extra turn or points")
	check(party.selected == null and not party.can_switch(), "selection stays locked")
	check(level.hud.spell_icon.texture == null, "cleared HUD")
	for actor in party.party:
		check(not actor.can_act and not actor.is_selected, "inactive " + actor.name)

func run() -> void:
	var level = sandbox()
	var party = level.party_manager
	var enemy = level.enemy_manager.alive_enemies.front()
	party.select_next()
	var wizard = party.selected
	var mask_before = wizard.collision_mask
	wizard.velocity = Vector2.RIGHT * 100
	wizard._resume_movement()
	wizard._casting()
	wizard.handle_enemy_contact(enemy)
	enemy.defeated.emit(enemy, &"duplicate")
	check(results.is_empty() and level.score == 4, "wait for fireball, reject duplicate")
	check(not wizard.fsm.is_processing_unhandled_input(), "no new input while clearing")
	wizard.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	check(wizard.collision_mask == mask_before, "restore mask")
	check_clear(level)
	level.free()

	level = sandbox()
	party = level.party_manager
	enemy = level.enemy_manager.alive_enemies.front()
	var warrior = party.selected
	var shoot := InputEventAction.new()
	shoot.action = "shoot"
	shoot.pressed = true
	warrior.fsm._unhandled_input(shoot)
	check(warrior.get_node("Pivot/Wand").visible and not party.can_switch(), "aim locks selection")
	warrior.fsm._unhandled_input(shoot)
	check(warrior.get_node("PowerMeter").visible, "charging starts")
	warrior.direction_snapshot = Vector2.RIGHT
	warrior.shot_power = 0.1
	warrior.fsm._unhandled_input(shoot)
	check(not warrior.get_node("PowerMeter").visible and warrior.collision_layer == 0, "launch exits charge")
	enemy.die()
	check(results.is_empty(), "wait for leap")
	for frame in 60:
		await physics_frame
	check(warrior.collision_layer == 2, "restore leap layer")
	check_clear(level)
	level.free()

	level = sandbox()
	party = level.party_manager
	enemy = level.enemy_manager.alive_enemies.front()
	party.selected.end_turn()
	party.selected.end_turn()
	var thief = party.selected
	thief._resume_movement()
	thief.velocity = Vector2.ZERO
	var completions := []
	thief.turn_finished.connect(func(): completions.append(true))
	thief._casting()
	check(completions.size() == 1, "instant cast completion received during enter")
	check(thief.can_act and not thief.is_selected, "next round resets thief")
	check(level.turn == 2, "instant completion advances exactly once")
	level.free()

	level = sandbox()
	party = level.party_manager
	enemy = level.enemy_manager.alive_enemies.front()
	party.selected.end_turn()
	party.selected.end_turn()
	enemy.fall_into_pocket(level.get_node("Pockets/Pocket"))
	party.selected.end_turn()
	check(not party.can_switch() and results.is_empty(), "wait for sinking enemy")
	for frame in 30:
		await physics_frame
	check_clear(level)
	level.free()

	level = sandbox()
	level.party_manager.selected._charging()
	level.enemy_manager.alive_enemies.front().die()
	check(not level.get_node("PartyManager/Warrior").get_node("PowerMeter").visible, "charge cancelled")
	check_clear(level)
	level.free()

	level = sandbox()
	level.enemy_manager.alive_enemies.front().velocity = Vector2(200, 0)
	level.party_manager.selected.end_turn()
	var effects = root.get_node("Effects")
	effects.slow_time()
	level.free()
	await physics_frame
	check(effects.camera == null and Engine.time_scale == 1.0, "unload during settlement")
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
