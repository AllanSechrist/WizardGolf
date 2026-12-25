extends Node

var camera: Camera2D
var _time_tween: Tween
var _slow_id := 0
var is_time_slow := false

@onready var _cracks_texture: Texture2D = load("res://assets/pixel/cracks.png")
@onready var _burst_texture: Texture2D = load("res://assets/pixel/explosion.png")
@onready var _impact_texture: Texture2D = load("res://assets/pixel/impact.png")
@onready var _grab_sound: AudioStream = load("res://assets/audio/grab.wav")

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

func landing_cracks(pos: Vector2) -> void:
	var cracks := _sprite(_cracks_texture, pos)
	cracks.z_index = -3
	var fade := cracks.create_tween()
	fade.tween_interval(1.8)
	fade.tween_property(cracks, "modulate:a", 0.0, 1.2)
	fade.tween_callback(cracks.queue_free)

func bomb_burst(pos: Vector2) -> void:
	_burst(_burst_texture, pos, 8, 16)

func grab_impact(pos: Vector2) -> void:
	var hit := _burst(_impact_texture, pos, 4, 24)
	var slap := AudioStreamPlayer.new()
	slap.stream = _grab_sound
	slap.volume_db = -1.0
	hit.get_parent().add_child(slap)
	slap.finished.connect(slap.queue_free)
	slap.play()
	shake()
	slow_time(0.0, 0.075, 0.0)

func fire_impact(pos: Vector2) -> void:
	_burst(_burst_texture, pos, 8, 24)
	slow_time(0.0, 0.075, 0.0)

func _sprite(texture: Texture2D, pos: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	get_tree().current_scene.add_child(sprite)
	sprite.global_position = pos.round()
	return sprite

func _burst(texture: Texture2D, pos: Vector2, frames: int, fps: float) -> Sprite2D:
	var sprite := _sprite(texture, pos)
	sprite.z_index = 3
	sprite.hframes = frames
	var animation := sprite.create_tween()
	for index in range(1, frames):
		animation.tween_interval(1.0 / fps)
		animation.tween_callback(sprite.set_frame.bind(index))
	animation.tween_interval(1.0 / fps)
	animation.tween_callback(sprite.queue_free)
	return sprite
