extends Sprite2D

@onready var caster := get_parent() as PlayerCharacter
var elapsed := 0.0

func _ready() -> void:
	rotation = caster.velocity.angle()
	caster.fsm.state_changed.connect(_on_state_changed)

func _on_state_changed() -> void:
	if caster.fsm.current_state is not PlayerFireballState:
		_stop()

func _process(delta: float) -> void:
	if caster.velocity.is_zero_approx():
		_stop()
		return
	elapsed += delta
	frame = int(elapsed * 14) % hframes

func _stop() -> void:
	$Burn.stop()
	hide()
	queue_free()
