extends Area2D
class_name Caltrop

var _sprung := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:
	if _sprung or not body is Enemy:
		return
	_sprung = true
	body.die(&"caltrop")
	queue_free()
