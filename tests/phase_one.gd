extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL ", label)

func run() -> void:
	var level = load("res://scenes/levels/sandbox/sandbox.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var party = level.party_manager
	var warrior = party.get_node("Warrior")
	var wizard = party.get_node("Wizard")
	var thief = party.get_node("Thief")
	check(party.selected == warrior and party.party.size() == 3, "starting party")
	check(level.enemy_manager.alive_enemies.size() == 4, "spawn count")
	check(get_nodes_in_group("enemies").size() == 4, "no unmanaged enemy")
	check(wizard.can_cast and not warrior.can_cast, "immediate spell reset")
	party.select_next()
	check(level.hud.spell_icon.texture == wizard.spell.icon, "wizard icon")
	party.select_next()
	check(level.hud.spell_icon.texture == thief.spell.icon and thief.can_cast, "thief ready and icon")
	party.select_next()
	check(level.hud.spell_icon.texture == null, "warrior clears icon")
	party.select_next()
	wizard.velocity = Vector2(100, 0)
	wizard._resume_movement()
	var roll = wizard.fsm.current_state
	var event := InputEventAction.new()
	event.action = "cast"
	event.pressed = true
	wizard.can_cast = false
	roll.unhandled_event(event)
	check(wizard.fsm.current_state == roll, "cooldown preserves rolling")
	wizard.can_cast = true
	wizard.velocity = Vector2.ZERO
	roll.unhandled_event(event)
	check(wizard.fsm.current_state == roll and wizard.can_cast, "stationary cast rejected")
	wizard.velocity = Vector2(100, 0)
	var mask_before = wizard.collision_mask
	roll.unhandled_event(event)
	check(not wizard.can_cast and wizard.velocity.length() == wizard.full_power_shot, "valid retry fires")
	wizard.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	check(wizard.collision_mask == mask_before and party.selected == thief, "shot resolves and mask restores")
	wizard.turn_finished.emit()
	check(party.selected == thief and level.turn == 1, "ignore stale completion")
	thief.velocity = Vector2(100, 0)
	thief._resume_movement()
	thief.fsm.current_state.unhandled_event(event)
	await physics_frame
	await physics_frame
	check(not thief.can_cast and thief.spell._traps.size() == 1, "one trap")
	var rolling = thief.fsm.current_state
	rolling.unhandled_event(event)
	check(thief.fsm.current_state == rolling, "spent bomb preserves rolling")
	thief.velocity = Vector2.ZERO
	for frame in 4:
		await physics_frame
	check(party.selected == warrior, "thief finishes")
	thief.ability.press()
	var moving = level.enemy_manager.alive_enemies[0]
	moving.velocity = Vector2(40, 0)
	warrior.end_turn()
	warrior.turn_finished.emit()
	check(level.turn == 1 and party.selected == warrior, "wait through duplicate completion")
	moving.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	check(level.turn == 2 and wizard.can_cast and thief.can_cast, "one round and reset")
	check(thief.ability._window_left == 0, "throw reset")
	wizard.can_cast = false
	warrior.direction_snapshot = Vector2.RIGHT
	warrior.shot_power = 0.1
	warrior._launch()
	party.select_next()
	check(party.selected == warrior and warrior.collision_layer == 0, "cannot switch mid-leap")
	for frame in 80:
		await physics_frame
	check(party.selected == wizard and warrior.collision_layer == 2, "leap lands and advances")
	check(not wizard.can_cast, "no delayed reset")
	var enemy = level.enemy_manager.alive_enemies[0]
	party.select_next()
	thief._resume_movement()
	thief.velocity = Vector2(100, 0)
	event.action = "ability"
	thief.fsm.current_state.unhandled_event(event)
	check(thief.handle_enemy_contact(enemy) and enemy.velocity == Vector2(-100, 0), "throw reverses velocity")
	thief.use_ability()
	check(thief.ability._window_left > 0, "successful throw allows immediate reuse")
	thief.ability.process(0.16)
	thief.use_ability()
	check(thief.ability._window_left <= 0 and thief.ability._cooldown_left > 0, "miss locks throw")
	thief.ability.process(0.36)
	thief.use_ability()
	check(thief.ability._window_left > 0, "throw available after cooldown")
	var old_trap = thief.spell._traps.front()
	event.action = "cast"
	thief.fsm.current_state.unhandled_event(event)
	check(old_trap.is_queued_for_deletion() and thief.spell._traps.size() == 1, "replace oldest trap")
	var trap = thief.spell._traps.front()
	trap.body_entered.emit(enemy)
	check(trap.is_queued_for_deletion() and enemy.is_dead, "trap kills and expires")
	enemy.die()
	check(level.score == 1 and level.enemy_manager.alive_enemies.size() == 3, "one defeat one point")
	# Intentionally malformed fixtures should warn and stay out of play.
	var empty = load("res://custom_components/managers/party_manager.gd").new()
	var invalid = load("res://scenes/player/player_character.tscn").instantiate()
	invalid.data = null
	empty.add_child(invalid)
	root.add_child(empty)
	check(empty.selected == null and empty.party.is_empty(), "empty party skips missing data")
	var point = load("res://scenes/Enemy/enemy_spawn_point.tscn").instantiate()
	level.enemy_manager._spawn(point)
	point.free()
	check(level.enemy_manager.alive_enemies.size() == 3, "invalid spawn skipped")
	await process_frame
	check(not is_instance_valid(invalid), "invalid actor removed")
	# The dummy audio driver runs in real time even with fixed-fps simulation.
	level.free()
	OS.delay_msec(100)
	await process_frame
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
