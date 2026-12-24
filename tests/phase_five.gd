extends SceneTree

# Run after import to catch broken paths even when the UID cache can recover them.
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func scan(folder: String) -> void:
	for child in DirAccess.get_directories_at(folder):
		scan(folder.path_join(child))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() not in ["tscn", "tres", "gd"]:
			continue
		var path := folder.path_join(file)
		var resource := load(path)
		check(resource != null, path)
		if resource is PackedScene:
			var instance := (resource as PackedScene).instantiate()
			check(instance != null, path + " instance")
			if instance:
				instance.free()
		for dependency in ResourceLoader.get_dependencies(path):
			var parts := dependency.split("::")
			var target := parts[parts.size() - 1]
			check(ResourceLoader.exists(target), path + " -> " + target)
			if parts[0].begins_with("uid://") and target.begins_with("res://"):
				check(ResourceLoader.get_resource_uid(target) == ResourceUID.text_to_id(parts[0]), "UID " + target)

func _initialize() -> void:
	for folder in ["custom_components", "custom_resources", "scenes", "scripts"]:
		scan("res://" + folder)
	for action in ["shoot", "cast", "ability", "cycle_character", "camera_pan", "camera_recenter", "camera_overview"]:
		check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(), action)
	print("CHECKS ", checks, " FAILURES ", failures)
	quit(1 if failures else 0)
