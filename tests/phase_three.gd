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

func actor(data):
	var result = load("res://scenes/player/player_character.tscn").instantiate()
	result.data = data
	current_scene.add_child(result)
	result.turn_start()
	result.select()
	return result

func run() -> void:
	var world := Node2D.new()
	root.add_child(world)
	current_scene = world
	var thief = load("res://custom_resources/characters/thief/thief.tres")
	var warrior = load("res://custom_resources/characters/warrior/warrior.tres")
	var wizard = load("res://custom_resources/characters/wizard/wizard.tres")
	var a = actor(thief)
	var b = actor(thief)
	check(a.spell != b.spell and a.spell != thief.spell, "local spells")
	check(a.ability.player == a and b.ability.player == b, "local owner")
	a.use_ability()
	check(b.ability._window_left == 0 and thief.ability._window_left == 0, "local throw")
	a.friction += 10
	check(b.friction == 60 and thief.friction == 60, "local stats")
	a.direction_snapshot = Vector2.RIGHT
	a.shot_power = 0.5
	a._launch()
	check(a.velocity == Vector2(227.5, 0), "default rolling speed")
	a.velocity = Vector2(75, 3)
	a._casting()
	check(a.velocity == Vector2(75, 3), "resume without relaunch")
	check(a.spell._traps.size() == 1 and b.spell._traps.is_empty(), "independent traps")
	check(b.can_cast and not a.can_cast, "independent use")
	var fire_data = thief.duplicate()
	fire_data.spell = wizard.spell
	var fire = actor(fire_data)
	fire.collision_mask = 5
	fire.velocity = Vector2.RIGHT
	fire._resume_movement()
	fire._casting()
	check(fire.collision_mask == 1 and fire.velocity == Vector2(420, 0), "non-wizard fireball")
	fire.stop_speed = 10
	fire.velocity = Vector2(8, 0)
	fire.fsm.current_state.physics_update(0.01)
	check(not fire.can_act and fire.collision_mask == 5, "local threshold and restored mask")
	var instant_data = wizard.duplicate()
	instant_data.spell = load("res://custom_resources/spells/stone_foot/stone_foot.tres")
	var instant = actor(instant_data)
	instant.velocity = Vector2.RIGHT * 90
	instant._resume_movement()
	instant._casting()
	check(instant.velocity == Vector2.ZERO and not instant.can_act, "wizard instant spell")
	var redirect_data = thief.duplicate()
	redirect_data.spell = load("res://custom_resources/spells/shadow_step/shadow_step.tres")
	var redirect = actor(redirect_data)
	redirect.velocity = Vector2.RIGHT * 100
	redirect._resume_movement()
	redirect._casting()
	check(root.get_node("Effects").is_time_slow, "interactive spell")
	redirect.velocity = Vector2.ZERO
	redirect.fsm.current_state.physics_update(0.01)
	check(Engine.time_scale == 1.0 and not redirect.get_node("Pivot/Wand").visible, "redirect cleanup")
	var leap_data = thief.duplicate()
	leap_data.move_style = warrior.move_style
	var jumper = actor(leap_data)
	check(jumper.move_style.leap_duration == 0.45 and jumper.move_style.max_distance == 160, "warrior tuning")
	jumper.move_style.max_distance = 64
	check(warrior.move_style.max_distance == 160, "local leap settings")
	jumper.direction_snapshot = Vector2.RIGHT
	jumper.shot_power = 0.5
	jumper._launch()
	check(not jumper.try_cast_spell(), "leap rejects casting")
	for frame in 40:
		await physics_frame
	check(jumper.position.is_equal_approx(Vector2(32, 0)) and not jumper.can_act, "non-warrior leap")
	var enemy_scene = load("res://scenes/Enemy/enemy.tscn")
	var enemy_data = load("res://custom_resources/enemies/evil_wizard_data.tres")
	var enemy = enemy_scene.instantiate()
	enemy.data = enemy_data
	world.add_child(enemy)
	check(enemy.spell != null and enemy.spell != enemy_data.spell, "enemy owns spell")
	# Allow the real-time audio driver to release the short-lived Fireball playback.
	world.free()
	OS.delay_msec(100)
	await process_frame
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
