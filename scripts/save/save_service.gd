class_name SaveService
extends RefCounted

const SAVE_VERSION: int = 1

var _directory: String


func _init(directory: String = "user://saves") -> void:
	_directory = directory


func save_slot(slot: int, state: Dictionary) -> Error:
	var directory_error := DirAccess.make_dir_recursive_absolute(_directory)
	if directory_error != OK:
		return directory_error
	var path := _get_path(slot)
	var temporary_path := path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"version": SAVE_VERSION, "state": state}))
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		return write_error
	if not _read(path).is_empty():
		var backup_error := DirAccess.rename_absolute(path, path + ".bak")
		if backup_error != OK:
			return backup_error
	return DirAccess.rename_absolute(temporary_path, path)


func load_slot(slot: int) -> Dictionary:
	var path := _get_path(slot)
	var document := _read(path)
	if document.is_empty():
		document = _read(path + ".bak")
	if document.is_empty():
		return {}
	return _migrate(document)


func _get_path(slot: int) -> String:
	return _directory.path_join("slot_%d.json" % slot)


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("Save file is damaged: %s" % path)
		return {}
	var document: Dictionary = json.data
	if not document.get("version") is float or not document.get("state") is Dictionary:
		push_warning("Save file has an invalid structure: %s" % path)
		return {}
	return document


func _migrate(document: Dictionary) -> Dictionary:
	var version := int(document["version"])
	if version > SAVE_VERSION:
		push_error("Save version %d is newer than this game supports." % version)
		return {}
	return document["state"]


func has_slot(slot: int) -> bool:
	var path := _get_path(slot)
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")


func delete_slot(slot: int) -> void:
	for suffix: String in [".bak", ""]:
		var path := _get_path(slot) + suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
