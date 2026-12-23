extends SceneTree

const STEP: float = 0.1
const SEEDS: int = 5
const PROFILES: Array[Dictionary] = [
	{"name": "watcher", "clicks": 0.0, "opening": 30.0, "smart": false, "reaction": 5.0},
	{"name": "casual", "clicks": 1.5, "opening": 0.0, "smart": false, "reaction": 3.0},
	{"name": "active", "clicks": 4.0, "opening": 0.0, "smart": true, "reaction": 1.0},
	{"name": "expert", "clicks": 6.0, "opening": 0.0, "smart": true, "reaction": 0.1},
]


func _initialize() -> void:
	var selected := OS.get_cmdline_user_args()
	for profile in PROFILES:
		if not selected.is_empty() and profile["name"] not in selected:
			continue
		var results: Array[String] = []
		for weather_seed in SEEDS:
			results.append(_play(profile, weather_seed))
		print("%s: %s" % [profile["name"], " | ".join(results)])
	quit()


func _play(profile: Dictionary, weather_seed: int) -> String:
	var stand := StandSimulation.new(weather_seed)
	var elapsed := 0.0
	var next_purchase := 0.0
	var clicks := 0.0
	var milestones: Array[String] = []
	stand.upgrade_bought.connect(func(id: StringName, level: int) -> void:
		if level == 1 and weather_seed == 0:
			milestones.append("%s@%d" % [id, (stand.day - 1) * StandBalance.DAY_SECONDS + stand.day_time]))
	while not stand.is_finished:
		var rate: float = profile["clicks"] if elapsed > profile["opening"] else 4.0
		clicks += rate * STEP
		while clicks >= 1.0:
			stand.serve()
			clicks -= 1.0
		if profile["smart"]:
			_choose_price(stand)
		if elapsed >= next_purchase:
			if _purchase(stand, profile["smart"], rate, elapsed):
				next_purchase = elapsed + float(profile["reaction"])
		stand.advance(STEP)
		elapsed += STEP
	return "%d %s" % [stand.money, " ".join(milestones)]


func _choose_price(stand: StandSimulation) -> void:
	var best := stand.price_level
	var best_income := 0.0
	for level: StandBalance.PriceLevel in StandBalance.PriceLevel.values():
		stand.price_level = level
		if stand.get_money_per_serve() > best_income:
			best_income = stand.get_money_per_serve()
			best = level
	stand.price_level = best


func _purchase(stand: StandSimulation, is_smart: bool, rate: float, elapsed: float) -> bool:
	var remaining := StandBalance.DAY_SECONDS * StandBalance.TOTAL_DAYS - elapsed
	var best_id: StringName = &""
	var best_score := INF
	for upgrade in StandBalance.upgrades:
		if stand.is_maxed(upgrade.id):
			continue
		var cost := stand.get_cost(upgrade.id)
		var gain := _get_gain(stand, upgrade.id, rate)
		if gain <= 0.0:
			continue
		var score := cost / gain
		if is_smart:
			score += maxf(cost - stand.money, 0.0) / maxf(_get_income(stand, rate), 0.01)
			if cost / gain > remaining:
				continue
		else:
			score = cost if cost <= stand.money and remaining > StandBalance.DAY_SECONDS * 2.0 else INF
		if score < best_score:
			best_score = score
			best_id = upgrade.id
	return best_id != &"" and stand.buy(best_id)


func _get_gain(stand: StandSimulation, id: StringName, rate: float) -> float:
	var before := _get_income(stand, rate)
	stand._levels[id] = stand.get_level(id) + 1
	var after := _get_income(stand, rate)
	stand._levels[id] -= 1
	return after - before


func _get_income(stand: StandSimulation, rate: float) -> float:
	return stand.get_money_per_second() + stand.get_money_per_serve() * rate
