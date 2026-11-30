extends Spell
class_name Caltrops

@export var trap_scene: PackedScene
@export var max_traps := 1

var _traps: Array[Caltrop] = []

func cast(character: PlayerCharacter) -> void:
	super.cast(character)
	spell_action()
	play_effect()
	finished.emit()
	
func spell_action() -> void:
	_prune_traps()
	
	while _traps.size() >= max_traps and not _traps.is_empty():
		_traps.pop_front().queue_free()
		
	var trap: Caltrop = trap_scene.instantiate()
	player.get_tree().current_scene.add_child(trap)
	trap.global_position = player.global_position
	_traps.append(trap)
	
func _prune_traps() -> void:
	_traps = _traps.filter(func(t): return is_instance_valid(t) and not t.is_queued_for_deletion())
	
func play_effect() -> void:
	Effects.shake()
	
#func _on_trap_removed(trap: Caltrops) -> void:
	#_traps.erase(trap)
