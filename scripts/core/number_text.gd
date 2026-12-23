class_name NumberText
extends RefCounted

const ROUNDING_GUARD: float = 0.000001
const NO_BREAK_SPACE: String = "\u00a0"


static func money(amount: float) -> String:
	var text := _translate(&"MONEY_FORMAT").format({"amount": compact(amount, true)})
	return text.replace(" ", NO_BREAK_SPACE)


static func compact(value: float, show_decimals: bool = false) -> String:
	if value >= 1.0e9:
		return _scaled(value / 1.0e9, &"NUMBER_BILLION")
	if value >= 1.0e6:
		return _scaled(value / 1.0e6, &"NUMBER_MILLION")
	if value >= 1.0e4:
		return _scaled(value / 1.0e3, &"NUMBER_THOUSAND")
	if show_decimals and value < 1000.0 and not is_equal_approx(value, roundf(value)):
		return _two_decimals(value)
	return str(floori(value + ROUNDING_GUARD))


static func weather(value: StandBalance.Weather) -> String:
	return _translate(StringName("WEATHER_%s" % StandBalance.Weather.keys()[value]))


static func _scaled(value: float, key: StringName) -> String:
	return _translate(key).format({"number": _two_decimals(value)})


static func _two_decimals(value: float) -> String:
	var truncated := floorf(value * 100.0 + ROUNDING_GUARD) / 100.0
	return ("%.2f" % truncated).replace(".", _translate(&"DECIMAL_SEPARATOR"))


static func _translate(key: StringName) -> String:
	return String(TranslationServer.translate(key))
