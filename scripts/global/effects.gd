extends Node

var camera: Camera2D
var _time_tween: Tween
var _slow_id := 0
var is_time_slow := false

# ------------ SHAKE
func shake(strength: float = 4.0, duration: float = 0.2) -> void:
	if camera:
		camera.shake(strength, duration)

# ------------ SLOW TIME
# A newer request supersedes the previous one. Only its owner can cancel it.
func slow_time(scale: float = 0.3, duration: float = 0.5, recover: float = 0.2) -> int:
	end_time_slow()
	_slow_id += 1
	is_time_slow = true
	Engine.time_scale = scale
	_time_tween = create_tween().set_ignore_time_scale(true)
	_time_tween.tween_interval(duration)
	_time_tween.tween_property(Engine, "time_scale", 1.0, recover)
	_time_tween.finished.connect(end_time_slow.bind(_slow_id))
	return _slow_id

func is_slow_active(id: int) -> bool:
	return is_time_slow and id == _slow_id

func end_time_slow(id: int = _slow_id) -> void:
	if not is_slow_active(id):
		return
	if _time_tween and _time_tween.is_running():
		_time_tween.kill()
	_time_tween = null
	is_time_slow = false
	Engine.time_scale = 1.0

# ------------ SPAWN
func spawn(scene: PackedScene, pos: Vector2, parent: Node = null) -> Node2D:
	var fx := scene.instantiate() as Node2D
	if parent:
		parent.add_child(fx)
		fx.position = Vector2.ZERO
	else:
		get_tree().current_scene.add_child(fx)
		fx.global_position = pos
	return fx
