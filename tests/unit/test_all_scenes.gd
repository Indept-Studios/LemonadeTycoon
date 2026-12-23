extends TestCase

const SCENE_DIRECTORIES: Array[String] = ["res://scenes", "res://ui", "res://DEBUG"]


func test_all_scenes_can_be_instantiated() -> void:
	var paths: PackedStringArray = []
	for directory in SCENE_DIRECTORIES:
		_collect_scenes(directory, paths)
	check(not paths.is_empty(), "No scenes were found.")
	for path in paths:
		var scene := load(path) as PackedScene
		check(scene != null and scene.can_instantiate(), "Scene cannot be loaded: %s" % path)
		if scene != null and scene.can_instantiate():
			scene.instantiate().free()


func _collect_scenes(directory: String, paths: PackedStringArray) -> void:
	if not DirAccess.dir_exists_absolute(directory):
		return
	for file_name in DirAccess.get_files_at(directory):
		if file_name.ends_with(".tscn"):
			paths.append(directory.path_join(file_name))
	for child in DirAccess.get_directories_at(directory):
		_collect_scenes(directory.path_join(child), paths)
