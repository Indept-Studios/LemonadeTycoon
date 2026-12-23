class_name ResultScreen
extends MenuScreen


func _init(
	simulation: StandSimulation, is_record: bool, on_play_again: Callable, on_main_menu: Callable
) -> void:
	super("RESULT_TITLE", 760.0)
	var medal := StandBalance.get_medal(simulation.money)
	_add_value("RESULT_MONEY", "money", NumberText.money(simulation.money), &"HeadingLabel")
	if is_record:
		add_label("RESULT_NEW_RECORD", &"HeadingLabel")
	add_label("MEDAL_%s" % StandBalance.Medal.keys()[medal])
	if medal != StandBalance.Medal.GOLD:
		var next: float = StandBalance.MEDAL_MONEY[medal + 1]
		_add_value("RESULT_NEXT_MEDAL", "money", NumberText.money(next))
	_add_value("RESULT_CUPS", "cups", NumberText.compact(simulation.cups_sold))
	_add_value("RESULT_BEST_DAY", "money", NumberText.money(simulation.best_day_earnings))
	add_button("RESULT_PLAY_AGAIN", on_play_again)
	add_button("RESULT_MAIN_MENU", on_main_menu)


func _add_value(key: String, field: String, value: String, variation: StringName = &"Label") -> void:
	add_label(TranslationServer.translate(key).format({field: value}), variation)
