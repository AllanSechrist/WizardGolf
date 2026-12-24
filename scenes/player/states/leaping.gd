extends PlayerActionState
class_name PlayerLeapingState

@export var shake_strength := 4.0
@export var shake_duration := 0.2

const ENEMY_MASK := 1 << 2

var player: PlayerCharacter
var _saved_layer: int

var leap: LeapMove

func _init(settings: LeapMove) -> void:
	leap = settings

func enter() -> void:
	player = actor as PlayerCharacter
	var dir := player.direction_snapshot
	player.direction_snapshot = Vector2.ZERO
	var target := leap.landing_position(player, dir, player.shot_power)
	
	
	player.velocity = Vector2.ZERO
	_saved_layer = player.collision_layer
	player.collision_layer = 0
	
	#var windup_point := start.lerp(target, 0.3)
	#var windup_time = leap.leap_duration * 0.6
	#var dash_time = leap.leap_duration * 0.4
	
	var tween := player.create_tween()
	tween.tween_property(player, "global_position", target, leap.leap_duration).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.finished.connect(_on_landed)
	
	#var tween := player.create_tween()
	#tween.tween_property(player, "global_position", windup_point, windup_time) \
		#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	#tween.tween_property(player, "global_position", target, dash_time) \
		#.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	#tween.finished.connect(_on_landed)

func _on_landed() -> void:
	_resolve_landing()
	player.collision_layer = _saved_layer
	Effects.shake(shake_strength, shake_duration)
	movement_finished.emit()

func _resolve_landing() -> void:
	var center := player.global_position

	for enemy in _get_enemies_in_radius(center, leap.knockback_radius):
		var offset := enemy.global_position - center
		if offset.length() <= leap.stomp_radius:
			enemy.die(&"stomp")
		else:
			enemy.knock(offset.normalized() * leap.knockback_strength)

func _get_enemies_in_radius(center: Vector2, radius: float) -> Array[Enemy]:
	var circle := CircleShape2D.new()
	circle.radius = radius

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, center)
	query.collision_mask = ENEMY_MASK
	query.collide_with_areas = false

	var enemies: Array[Enemy] = []
	for hit in player.get_world_2d().direct_space_state.intersect_shape(query, 16):
		var enemy := hit.collider as Enemy
		if enemy:
			enemies.append(enemy)
	return enemies
