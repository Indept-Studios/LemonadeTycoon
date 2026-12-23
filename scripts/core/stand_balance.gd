class_name StandBalance
extends RefCounted

enum Weather { RAIN, CLOUDY, SUNNY, HEATWAVE }
enum PriceLevel { LOW, NORMAL, HIGH }
enum Medal { NONE, BRONZE, SILVER, GOLD }

const TOTAL_DAYS: int = 30
const DAY_SECONDS: float = 20.0
const BASE_CUP_PRICE: float = 1.0

const WEATHER_WEIGHTS: Array[float] = [2.0, 3.0, 4.0, 1.5]
const WEATHER_DEMAND: Array[float] = [0.5, 0.8, 1.0, 1.5]
const PRICE_FACTORS: Array[float] = [0.8, 1.0, 1.3]
const BUYERS_BY_WEATHER: Array[Array] = [
	[1.5, 1.0, 0.5],
	[1.15, 1.0, 0.65],
	[1.1, 1.0, 0.72],
	[1.05, 1.0, 0.95],
]

const CUPS_PER_HANDS_LEVEL: float = 1.0
const PRODUCTION_SHARE_PER_HANDS_LEVEL: float = 0.02
const PRICE_PER_RECIPE_LEVEL: float = 0.25
const DEMAND_PER_ADVERTISING_LEVEL: float = 0.1
const PROTECTION_PER_PARASOL_LEVEL: float = 0.25

const MEDAL_MONEY: Dictionary[Medal, float] = {
	Medal.BRONZE: 5000.0,
	Medal.SILVER: 50000.0,
	Medal.GOLD: 400000.0,
}

static var upgrades: Array[UpgradeDefinition] = [
	UpgradeDefinition.new(&"helper", 15.0, 1.18, UpgradeDefinition.UNLIMITED, 0.5),
	UpgradeDefinition.new(&"juicer", 150.0, 1.18, UpgradeDefinition.UNLIMITED, 3.0),
	UpgradeDefinition.new(&"cooler", 1500.0, 1.18, UpgradeDefinition.UNLIMITED, 15.0),
	UpgradeDefinition.new(&"dispenser", 14000.0, 1.18, UpgradeDefinition.UNLIMITED, 80.0),
	UpgradeDefinition.new(&"robot", 120000.0, 1.18, UpgradeDefinition.UNLIMITED, 450.0),
	UpgradeDefinition.new(&"hands", 40.0, 4.0, 10),
	UpgradeDefinition.new(&"recipe", 150.0, 5.0, 10),
	UpgradeDefinition.new(&"advertising", 300.0, 4.0, 10),
	UpgradeDefinition.new(&"parasol", 750.0, 5.0, 3),
]


static func find_upgrade(id: StringName) -> UpgradeDefinition:
	for upgrade in upgrades:
		if upgrade.id == id:
			return upgrade
	return null


static func get_medal(money: float) -> Medal:
	var result := Medal.NONE
	for medal in MEDAL_MONEY:
		if money >= MEDAL_MONEY[medal]:
			result = medal
	return result
