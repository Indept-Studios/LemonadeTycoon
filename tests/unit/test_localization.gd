extends TestCase

const SOURCE: String = "res://assets/localization/translations.csv"


func test_every_key_is_translated_with_the_same_fields() -> void:
	var file := FileAccess.open(SOURCE, FileAccess.READ)
	var header := file.get_csv_line()
	check_equal(Array(header), ["keys", "en", "de"], "Columns")
	var fields := RegEx.create_from_string("\\{\\w+\\}")
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() == 1 and line[0].is_empty():
			continue
		check_equal(line.size(), 3, "Columns of %s" % line[0])
		if line.size() == 3:
			check(not line[1].is_empty() and not line[2].is_empty(), "Missing text: %s" % line[0])
			check_equal(_find(fields, line[1]), _find(fields, line[2]), "Fields of %s" % line[0])


func test_upgrade_and_weather_keys_exist() -> void:
	var previous := TranslationServer.get_locale()
	for locale in SettingsStore.LOCALES:
		TranslationServer.set_locale(locale)
		for upgrade in StandBalance.upgrades:
			for key: String in [upgrade.get_name_key(), upgrade.get_description_key()]:
				check(TranslationServer.translate(key) != key, "Missing %s in %s" % [key, locale])
		for weather: StandBalance.Weather in StandBalance.Weather.values():
			check(not NumberText.weather(weather).begins_with("WEATHER_"), "Missing weather text")
	TranslationServer.set_locale(previous)


func test_money_follows_the_language() -> void:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	check_equal(NumberText.money(1.5), "$1.50", "English")
	check_equal(NumberText.money(9999.0), "$9999", "English without suffix")
	check_equal(NumberText.money(1234567.0), "$1.23M", "English million")
	TranslationServer.set_locale("de")
	check_equal(NumberText.money(1.5), "1,50\u00a0$", "German")
	check_equal(NumberText.money(15000.0), "15,00\u00a0Tsd.\u00a0$", "German thousand")
	TranslationServer.set_locale(previous)


func _find(expression: RegEx, text: String) -> Array:
	var result := expression.search_all(text).map(func(found: RegExMatch) -> String: return found.get_string())
	result.sort()
	return result
