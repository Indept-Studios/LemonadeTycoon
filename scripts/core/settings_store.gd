class_name SettingsStore
extends RefCounted

signal setting_changed(key: StringName, value: Variant)

const SECTION: String = "settings"
const LOCALES: Array[String] = ["en", "de"]
const DEFAULTS: Dictionary[StringName, Variant] = {
	&"locale": "",
	&"volume": 0.8,
	&"fullscreen": false,
	&"text_scale": 1.0,
	&"reduce_motion": false,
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


func get_locale() -> String:
	var locale: String = get_setting(&"locale")
	if locale in LOCALES:
		return locale
	return "de" if OS.get_locale_language() == "de" else "en"


func get_text_scale() -> float:
	return clampf(get_setting(&"text_scale"), 1.0, 1.5)
