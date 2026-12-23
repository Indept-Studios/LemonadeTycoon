class_name SettingsStore
extends RefCounted

signal setting_changed(key: StringName, value: Variant)

const SECTION: String = "settings"
const DEFAULTS: Dictionary[StringName, Variant] = {
	&"locale": "en",
	&"volume_master": 1.0,
	&"volume_music": 0.8,
	&"volume_sfx": 1.0,
	&"volume_voice": 1.0,
	&"fullscreen": true,
	&"vsync": true,
	&"text_scale": 1.0,
	&"screen_shake": 1.0,
	&"reduce_flashes": false,
	&"subtitles": true,
}

var _path: String
var _config: ConfigFile = ConfigFile.new()


func _init(path: String = "user://settings.cfg") -> void:
	_path = path
	if FileAccess.file_exists(_path) and _config.load(_path) != OK:
		push_warning("Settings are damaged; defaults are used.")
		_config.clear()


func get_setting(key: StringName) -> Variant:
	assert(DEFAULTS.has(key), "Unknown setting: %s" % key)
	var fallback: Variant = DEFAULTS[key]
	var value: Variant = _config.get_value(SECTION, key, fallback)
	return value if typeof(value) == typeof(fallback) else fallback


func set_setting(key: StringName, value: Variant) -> Error:
	assert(DEFAULTS.has(key), "Unknown setting: %s" % key)
	assert(typeof(value) == typeof(DEFAULTS[key]), "Wrong type for setting: %s" % key)
	_config.set_value(SECTION, key, value)
	setting_changed.emit(key, value)
	return _config.save(_path)
