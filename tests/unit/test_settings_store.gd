extends TestCase

const PATH: String = "user://test_settings_store.cfg"


func test_settings_survive_a_restart() -> void:
	check_equal(SettingsStore.new(PATH).set_setting(&"locale", "de"), OK, "Saving")
	check_equal(SettingsStore.new(PATH).get_locale(), "de", "Language after a restart")
	DirAccess.remove_absolute(PATH)


func test_invalid_values_fall_back() -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("[settings]\nvolume=\"loud\"\ntext_scale=99.0\nlocale=\"xx\"\n")
	file.close()
	var settings := SettingsStore.new(PATH)
	check_equal(settings.get_setting(&"volume"), 0.8, "Volume")
	check_equal(settings.get_text_scale(), 1.5, "Text scale is limited")
	check(settings.get_locale() in SettingsStore.LOCALES, "Unknown language")
	DirAccess.remove_absolute(PATH)
