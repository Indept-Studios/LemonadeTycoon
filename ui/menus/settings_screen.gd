class_name SettingsScreen
extends MenuScreen

const LANGUAGE_NAMES: Array[String] = ["English", "Deutsch"]
const TEXT_SCALES: Array[float] = [1.0, 1.25, 1.5]

var _settings: SettingsStore


func _init(settings: SettingsStore, on_back: Callable) -> void:
	super("MENU_SETTINGS", 760.0)
	_settings = settings
	_add_language()
	_add_volume()
	_add_text_size()
	_add_toggle("SETTINGS_FULLSCREEN", &"fullscreen")
	_add_toggle("SETTINGS_REDUCE_MOTION", &"reduce_motion")
	add_button("MENU_BACK", on_back)


func _add_language() -> void:
	var options := _create_options(LANGUAGE_NAMES)
	options.select(SettingsStore.LOCALES.find(_settings.get_locale()))
	options.item_selected.connect(
		func(index: int) -> void: _settings.set_setting(&"locale", SettingsStore.LOCALES[index])
	)
	add_row("SETTINGS_LANGUAGE", options)


func _add_volume() -> void:
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(300.0, 48.0)
	slider.value = _settings.get_setting(&"volume")
	slider.value_changed.connect(func(value: float) -> void: _settings.set_setting(&"volume", value))
	add_row("SETTINGS_VOLUME", slider)


func _add_text_size() -> void:
	var names: Array[String] = []
	for text_scale in TEXT_SCALES:
		names.append("%d %%" % roundi(text_scale * 100.0))
	var options := _create_options(names)
	options.select(maxi(TEXT_SCALES.find(_settings.get_text_scale()), 0))
	options.item_selected.connect(
		func(index: int) -> void: _settings.set_setting(&"text_scale", TEXT_SCALES[index])
	)
	add_row("SETTINGS_TEXT_SIZE", options)


func _add_toggle(label_key: String, setting: StringName) -> void:
	var toggle := CheckButton.new()
	toggle.button_pressed = _settings.get_setting(setting)
	toggle.toggled.connect(func(is_on: bool) -> void: _settings.set_setting(setting, is_on))
	add_row(label_key, toggle)


func _create_options(names: Array[String]) -> OptionButton:
	var options := OptionButton.new()
	options.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	options.custom_minimum_size.x = 300.0
	for option_name in names:
		options.add_item(option_name)
	return options
