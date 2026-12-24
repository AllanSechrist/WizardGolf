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
	var party = level.party_manager
	var warrior = party.selected
	var wizard = party.get_node("Wizard")
	var thief = party.get_node("Thief")
	var view = warrior.get_node("Presentation")
	check(view.reticle.visible and not view.meter.visible and not view.wand.visible, "initial presentation")
	check(not wizard.get_node("SelectionReticle").visible, "inactive reticle")
	check(view.wand.texture == warrior.data.weapon, "weapon texture")
	# Place a wall directly at the charged endpoint.
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(8, 32)
	wall.add_child(shape)
	level.add_child(wall)
	wall.global_position = warrior.global_position + Vector2.RIGHT * 80
	await physics_frame
	await physics_frame
	var adjusted = warrior.move_style.landing_position(warrior, Vector2.RIGHT, 0.5)
	check(adjusted.x < wall.global_position.x - 8 and adjusted.x > warrior.global_position.x, "blocked endpoint backs up")
	wall.queue_free()
	warrior._aiming()
	await physics_frame
	await physics_frame
	check(view.preview.visible and view.preview._has_prediction, "aim preview")
	warrior.direction_snapshot = Vector2.RIGHT
	warrior._charging()
	check(view.meter.visible and not view.wand.visible and view.bar.value == 0, "charge begins")
	for i in 16:
		await physics_frame
	check(abs(view.bar.value - warrior.shot_power) <= 0.051, "meter follows charge")
	var landing = view.preview._landing
	check(landing.is_equal_approx(warrior.global_position + Vector2.RIGHT * warrior.shot_power * 160), "locked charge prediction")
	warrior._launch()
	check(not view.preview.visible and not view.meter.visible, "launch clears preview")
	for i in 40:
		await physics_frame
	check(landing.is_equal_approx(warrior.global_position), "predicted landing matches leap")
	check(not view.reticle.visible and wizard.get_node("SelectionReticle").visible, "reticle follows selection")
	party.select_next()
	party.select_next()
	party.select_next()
	for i in 24:
		await physics_frame
	check(level.hud.spell_icon.texture == thief.spell.icon and is_equal_approx(level.hud.spell_panel.modulate.a, 1.0), "rapid HUD switching")
	thief._aiming()
	await physics_frame
	await physics_frame
	var preview = thief.get_node("TrajectoryPreview")
	check(preview.visible and not preview._points.is_empty(), "rolling dots")
	thief.direction_snapshot = Vector2.RIGHT
	thief._charging()
	check(not preview.visible, "rolling dots hidden when charging")
	thief.shot_power = 1.0
	thief._launch()
	thief._casting()
	var bursts := 0
	for child in level.get_children():
		if child.get_script() == load("res://scenes/FX/explosion/explosion.gd"):
			bursts += 1
			check(child.global_position == thief.global_position, "burst location")
	check(bursts == 1, "no duplicate launch burst")
	for i in 24:
		await physics_frame
	check(is_equal_approx(level.hud.spell_panel.modulate.a, 0.5), "spent spell dimmed")
	var effects = root.get_node("Effects")
	var first = effects.slow_time(0.3)
	var second = effects.slow_time(0.6, 0.05, 0.05)
	effects.end_time_slow(first)
	check(effects.is_slow_active(second) and is_equal_approx(Engine.time_scale, 0.6), "stale request cannot cancel replacement")
	for i in 20:
		await process_frame
	check(not effects.is_time_slow and Engine.time_scale == 1.0, "natural time recovery")
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
