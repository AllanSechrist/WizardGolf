extends MoveStyle
class_name LeapMove

@export var max_distance := 160.0
@export var min_distance := 0.0
@export var leap_duration := 0.45
@export var stomp_radius := 8.0
@export var knockback_radius := 32.0
@export var knockback_strength := 250.0

func create_state(_resuming := false) -> PlayerActionState:
	return PlayerLeapingState.new(self)

const LANDING_STEP := 4.0

# Both the preview and actual shot use the same shape, mask and fallback.
func landing_position(player: PlayerCharacter, dir: Vector2, power: float) -> Vector2:
	var start := player.global_position
	var target := start + dir * lerpf(min_distance, max_distance, power)
	var shape_node: CollisionShape2D = player.get_node("CollisionShape2D")
	var space := player.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape_node.shape
	query.collision_mask = player.collision_mask
	query.exclude = [player.get_rid()]

	var offset := target - start
	var dist := offset.length()
	if is_zero_approx(dist):
		return start
	var heading := offset / dist

	while dist > 0.0:
		var pos := start + heading * dist
		query.transform = Transform2D(0.0, pos + shape_node.position)
		if space.intersect_shape(query, 1).is_empty():
			return pos
		dist -= LANDING_STEP
	return start
