extends Area2D
class_name Bomb

var _sprung := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:
	if _sprung or not body is Enemy or body.is_dead or body._sinking:
		return
	_sprung = true
	Effects.bomb_burst(global_position)
	body.die(&"bomb")
	queue_free()
