extends SceneTree

const TEST_DIRECTORY: String = "res://tests/unit"


class ErrorCounter:
	extends Logger

	var _count: int = 0
	var _mutex: Mutex = Mutex.new()

	func _log_error(
		_function: String,
		_file: String,
		_line: int,
		_code: String,
		_rationale: String,
		_editor_notify: bool,
		error_type: int,
		_script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		_count += 1
		_mutex.unlock()

	func take_count() -> int:
		_mutex.lock()
		var result := _count
		_count = 0
		_mutex.unlock()
		return result


var _errors: ErrorCounter = ErrorCounter.new()
var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	OS.add_logger(_errors)
	_run_all.call_deferred()


func _run_all() -> void:
	var selected := OS.get_cmdline_user_args()
	for file_name in DirAccess.get_files_at(TEST_DIRECTORY):
		if not selected.is_empty() and file_name not in selected:
			continue
		if file_name.begins_with("test_") and file_name.ends_with(".gd"):
			await _run_file(TEST_DIRECTORY.path_join(file_name))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	OS.remove_logger(_errors)
	quit(0 if _failed == 0 and _passed > 0 else 1)


func _run_file(path: String) -> void:
	var script := load(path) as GDScript
	if script == null or not script.can_instantiate():
		_report(path, ["Test script could not be loaded."])
		return
	for method in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_"):
			await _run_test(script, path, method_name)


func _run_test(script: GDScript, path: String, method_name: String) -> void:
	_errors.take_count()
	var test: TestCase = script.new()
	test.tree = self
	await test.call(method_name)
	var problems := test.failures.duplicate()
	var error_count := _errors.take_count()
	if error_count > 0 and not test.expects_engine_errors:
		problems.append("%d engine or script errors were reported." % error_count)
	if test.check_count == 0:
		problems.append("The test contains no checks.")
	_report("%s::%s" % [path.get_file(), method_name], problems)


func _report(test_name: String, problems: PackedStringArray) -> void:
	if problems.is_empty():
		_passed += 1
		print("PASS %s" % test_name)
		return
	_failed += 1
	for problem in problems:
		print("FAIL %s - %s" % [test_name, problem])
