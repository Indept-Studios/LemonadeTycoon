class_name TestCase
extends RefCounted

var tree: SceneTree
var failures: PackedStringArray = []
var check_count: int = 0
var expects_engine_errors: bool = false


func check(condition: bool, message: String) -> void:
	check_count += 1
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	var is_equal: bool = typeof(actual) == typeof(expected) and actual == expected
	check(is_equal, "%s: expected %s, got %s" % [message, expected, actual])
