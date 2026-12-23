class_name UpgradeDefinition
extends RefCounted

const UNLIMITED: int = 0

var id: StringName
var base_cost: float
var cost_growth: float
var max_level: int
var cups_per_second: float


func _init(
	upgrade_id: StringName, cost: float, growth: float, level_limit: int, production: float = 0.0
) -> void:
	id = upgrade_id
	base_cost = cost
	cost_growth = growth
	max_level = level_limit
	cups_per_second = production


func get_name_key() -> String:
	return "UPGRADE_%s_NAME" % String(id).to_upper()


func get_description_key() -> String:
	return "UPGRADE_%s_DESCRIPTION" % String(id).to_upper()


func get_cost(level: int) -> float:
	return ceilf(base_cost * pow(cost_growth, level))


func is_maxed(level: int) -> bool:
	return max_level != UNLIMITED and level >= max_level
