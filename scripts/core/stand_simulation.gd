class_name StandSimulation
extends RefCounted

signal upgrade_bought(id: StringName, level: int)
signal day_started(day: int)
signal day_ended(day: int, earnings: float)
signal finished

const TIME_EPSILON: float = 0.000001

var money: float = 0.0
var cups_sold: float = 0.0
var day: int = 1
var day_time: float = 0.0
var day_earnings: float = 0.0
var best_day_earnings: float = 0.0
var price_level: StandBalance.PriceLevel = StandBalance.PriceLevel.NORMAL
var is_finished: bool = false

var _levels: Dictionary[StringName, int] = {}
var _forecast: Array[int] = []


func _init(weather_seed: int = 0) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = weather_seed
	_forecast.append(StandBalance.Weather.SUNNY)
	while _forecast.size() < StandBalance.TOTAL_DAYS:
		_forecast.append(random.rand_weighted(PackedFloat32Array(StandBalance.WEATHER_WEIGHTS)))


func advance(delta: float) -> void:
	var remaining := maxf(delta, 0.0)
	while remaining > 0.0 and not is_finished:
		var step := minf(remaining, StandBalance.DAY_SECONDS - day_time)
		_sell(get_cups_per_second() * step)
		day_time += step
		remaining -= step
		if day_time >= StandBalance.DAY_SECONDS - TIME_EPSILON:
			_end_day()


func serve() -> float:
	if is_finished:
		return 0.0
	return _sell(get_cups_per_serve())


func buy(id: StringName) -> bool:
	if not can_buy(id):
		return false
	money -= get_cost(id)
	_levels[id] = get_level(id) + 1
	upgrade_bought.emit(id, _levels[id])
	return true


func can_buy(id: StringName) -> bool:
	return not is_finished and not is_maxed(id) and money >= get_cost(id)


func is_maxed(id: StringName) -> bool:
	return StandBalance.find_upgrade(id).is_maxed(get_level(id))


func get_cost(id: StringName) -> float:
	return StandBalance.find_upgrade(id).get_cost(get_level(id))


func get_level(id: StringName) -> int:
	return _levels.get(id, 0)


func get_weather() -> StandBalance.Weather:
	return _forecast[day - 1] as StandBalance.Weather


func has_tomorrow() -> bool:
	return day < StandBalance.TOTAL_DAYS


func get_tomorrow_weather() -> StandBalance.Weather:
	return _forecast[mini(day, StandBalance.TOTAL_DAYS - 1)] as StandBalance.Weather


func get_cups_per_second() -> float:
	var total := 0.0
	for upgrade in StandBalance.upgrades:
		total += upgrade.cups_per_second * get_level(upgrade.id)
	return total


func get_cups_per_serve() -> float:
	var hands := get_level(&"hands")
	var production_share := StandBalance.PRODUCTION_SHARE_PER_HANDS_LEVEL * hands
	return 1.0 + StandBalance.CUPS_PER_HANDS_LEVEL * hands + get_cups_per_second() * production_share


func get_demand() -> float:
	var weather := get_weather()
	var weather_demand := StandBalance.WEATHER_DEMAND[weather]
	if weather_demand < 1.0:
		var protection := StandBalance.PROTECTION_PER_PARASOL_LEVEL * get_level(&"parasol")
		weather_demand = lerpf(weather_demand, 1.0, protection)
	var buyers: float = StandBalance.BUYERS_BY_WEATHER[weather][price_level]
	var advertising := StandBalance.DEMAND_PER_ADVERTISING_LEVEL * get_level(&"advertising")
	return weather_demand * buyers * (1.0 + advertising)


func get_cup_price() -> float:
	var recipe := 1.0 + StandBalance.PRICE_PER_RECIPE_LEVEL * get_level(&"recipe")
	return StandBalance.BASE_CUP_PRICE * recipe * StandBalance.PRICE_FACTORS[price_level]


func get_money_per_second() -> float:
	return get_cups_per_second() * get_demand() * get_cup_price()


func get_money_per_serve() -> float:
	return get_cups_per_serve() * get_demand() * get_cup_price()


func to_save_data() -> Dictionary:
	var levels := {}
	for id in _levels:
		levels[String(id)] = _levels[id]
	return {
		"money": money,
		"cups_sold": cups_sold,
		"day": day,
		"day_time": day_time,
		"day_earnings": day_earnings,
		"best_day_earnings": best_day_earnings,
		"price_level": int(price_level),
		"levels": levels,
		"forecast": _forecast.duplicate(),
	}


static func from_save_data(data: Dictionary) -> StandSimulation:
	if not _is_valid_save_data(data):
		return null
	var result := StandSimulation.new()
	result.money = data["money"]
	result.cups_sold = data["cups_sold"]
	result.day = int(data["day"])
	result.day_time = data["day_time"]
	result.day_earnings = data["day_earnings"]
	result.best_day_earnings = data["best_day_earnings"]
	result.price_level = int(data["price_level"]) as StandBalance.PriceLevel
	for upgrade in StandBalance.upgrades:
		var level := int(data["levels"].get(String(upgrade.id), 0))
		if level > 0:
			result._levels[upgrade.id] = level
	for index in StandBalance.TOTAL_DAYS:
		result._forecast[index] = int(data["forecast"][index])
	return result


static func _is_valid_save_data(data: Dictionary) -> bool:
	var number_keys: Array[String] = [
		"money", "cups_sold", "day", "day_time", "day_earnings", "best_day_earnings", "price_level"
	]
	for key in number_keys:
		if not _is_valid_number(data.get(key)):
			return false
	if data["day"] < 1 or data["day"] > StandBalance.TOTAL_DAYS:
		return false
	if data["day_time"] >= StandBalance.DAY_SECONDS:
		return false
	if data["price_level"] >= StandBalance.PRICE_FACTORS.size():
		return false
	if not data.get("levels") is Dictionary or not data.get("forecast") is Array:
		return false
	for level: Variant in data["levels"].values():
		if not _is_valid_number(level):
			return false
	if data["forecast"].size() != StandBalance.TOTAL_DAYS:
		return false
	for weather: Variant in data["forecast"]:
		if not _is_valid_number(weather) or weather >= StandBalance.WEATHER_DEMAND.size():
			return false
	return true


static func _is_valid_number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= 0


func _sell(cups: float) -> float:
	var sold := cups * get_demand()
	var revenue := sold * get_cup_price()
	cups_sold += sold
	money += revenue
	day_earnings += revenue
	return revenue


func _end_day() -> void:
	var ended_day := day
	var earnings := day_earnings
	best_day_earnings = maxf(best_day_earnings, earnings)
	day_earnings = 0.0
	if has_tomorrow():
		day += 1
		day_time = 0.0
	else:
		day_time = StandBalance.DAY_SECONDS
		is_finished = true
	day_ended.emit(ended_day, earnings)
	if is_finished:
		finished.emit()
	else:
		day_started.emit(day)
