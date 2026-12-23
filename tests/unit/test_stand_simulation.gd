extends TestCase


func test_serving_earns_money_and_counts_cups() -> void:
	var stand := StandSimulation.new(1)
	check_equal(stand.serve(), 1.0, "Revenue on a sunny day at the normal price")
	check_equal(stand.money, 1.0, "Money")
	check_equal(stand.cups_sold, 1.0, "Cups sold")


func test_buying_needs_money_and_raises_the_cost() -> void:
	var stand := StandSimulation.new(1)
	check(not stand.buy(&"helper"), "Buying without money is refused")
	stand.money = 15.0
	check(stand.buy(&"helper"), "Buying with the exact amount works")
	check_equal(stand.money, 0.0, "Money after buying")
	check_equal(stand.get_level(&"helper"), 1, "Helper level")
	check(stand.get_cost(&"helper") > 15.0, "The next helper costs more")


func test_limited_upgrades_stop_at_their_maximum() -> void:
	var stand := StandSimulation.new(1)
	stand.money = 1.0e12
	for index in 3:
		check(stand.buy(&"parasol"), "Parasol level %d" % (index + 1))
	check(not stand.buy(&"parasol"), "A fourth parasol is refused")


func test_production_does_not_depend_on_step_size() -> void:
	var coarse := _create_producing_stand()
	var fine := _create_producing_stand()
	coarse.advance(60.0)
	for index in 6000:
		fine.advance(0.01)
	check(absf(coarse.money - fine.money) < 0.5, "Money: %f and %f" % [coarse.money, fine.money])


func test_game_ends_after_thirty_days() -> void:
	var stand := _create_producing_stand()
	var counts := {"days": 0, "finished": 0}
	stand.day_ended.connect(func(_day: int, _earnings: float) -> void: counts["days"] += 1)
	stand.finished.connect(func() -> void: counts["finished"] += 1)
	stand.advance(100000.0)
	check_equal(counts, {"days": 30, "finished": 1}, "Signals")
	var final_money := stand.money
	stand.advance(100.0)
	check_equal(stand.serve(), 0.0, "No sales after the end")
	check(not stand.buy(&"helper"), "No purchases after the end")
	check_equal(stand.money, final_money, "Final money stays")


func test_best_price_depends_on_weather() -> void:
	var expected: Array[int] = [
		StandBalance.PriceLevel.LOW, StandBalance.PriceLevel.NORMAL,
		StandBalance.PriceLevel.NORMAL, StandBalance.PriceLevel.HIGH
	]
	for weather in expected.size():
		var stand := StandSimulation.new(1)
		stand._forecast[0] = weather
		var best := -1
		var best_income := 0.0
		for level: StandBalance.PriceLevel in StandBalance.PriceLevel.values():
			stand.price_level = level
			if stand.get_money_per_serve() > best_income:
				best_income = stand.get_money_per_serve()
				best = level
		check_equal(best, expected[weather], "Best price for weather %d" % weather)


func test_save_data_survives_json() -> void:
	var stand := _create_producing_stand()
	stand.price_level = StandBalance.PriceLevel.HIGH
	stand.advance(47.0)
	var json: Dictionary = JSON.parse_string(JSON.stringify(stand.to_save_data(), "", true, true))
	var restored := StandSimulation.from_save_data(json)
	check(restored != null, "Save data is accepted")
	var expected := stand.to_save_data()
	var actual := restored.to_save_data()
	for key: String in expected:
		if expected[key] is float:
			check(is_equal_approx(actual[key], expected[key]), "Restored %s" % key)
		else:
			check_equal(actual[key], expected[key], "Restored %s" % key)


func test_invalid_save_data_is_rejected() -> void:
	check(StandSimulation.from_save_data({}) == null, "Empty data")
	var changes: Array[Array] = [
		["money", "rich"], ["day", 31], ["day", 0], ["day_time", 20.0], ["price_level", 3],
		["levels", []], ["levels", {"helper": "x"}], ["forecast", [1]], ["money", -5.0]
	]
	for change in changes:
		var data := StandSimulation.new(1).to_save_data()
		data[change[0]] = change[1]
		check(StandSimulation.from_save_data(data) == null, "Rejects %s = %s" % change)


func test_medal_limits() -> void:
	check_equal(StandBalance.get_medal(4999.0), StandBalance.Medal.NONE, "Below bronze")
	check_equal(StandBalance.get_medal(5000.0), StandBalance.Medal.BRONZE, "Bronze")
	check_equal(StandBalance.get_medal(1.0e9), StandBalance.Medal.GOLD, "Gold")


func _create_producing_stand() -> StandSimulation:
	var stand := StandSimulation.new(7)
	stand.money = 15.0
	stand.buy(&"helper")
	return stand
