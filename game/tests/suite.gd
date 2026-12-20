extends SceneTree
## Shared harness for the engine suites. Each suite names its scenarios up front; a run only
## succeeds when every check passed, every named scenario ran at least one check, the suite
## reached the end, and the engine reported no errors. A watchdog ends a stalled run, because a
## GDScript runtime error stops the test coroutine and would otherwise leave Godot running.
const WATCHDOG_MS := 120000

class ErrorCollector extends Logger:
	var lock := Mutex.new()
	var errors: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type==ERROR_TYPE_WARNING:
			return
		lock.lock()
		errors.append("%s (%s:%d %s)" % [rationale if not rationale.is_empty() else code,file,line,function])
		lock.unlock()

	func snapshot() -> Array[String]:
		lock.lock()
		var copy := errors.duplicate()
		lock.unlock()
		return copy

var passed: int = 0
var failures: Array[String] = []
var current_scenario: String = ""
var scenario_checks: int = 0
var completed_scenarios: Array[String] = []
var finished: bool = false
var started_ms: int = 0
var collector := ErrorCollector.new()

## Override: the scenario names this suite must complete, in order.
func expected_scenarios() -> Array[String]:
	return []

## Override: the suite body. Call scenario() before each group of checks, then finish().
func run() -> void:
	pass

func suite_name() -> String:
	return get_script().resource_path.get_file().get_basename()

func _initialize() -> void:
	OS.add_logger(collector)
	started_ms = Time.get_ticks_msec()
	call_deferred("run")

func _process(_delta: float) -> bool:
	if finished:
		return false
	var errors := collector.snapshot()
	if not errors.is_empty():
		failures.append("Engine reported an error during '%s': %s" % [current_scenario,errors[0]])
		finish(false)
	elif Time.get_ticks_msec()-started_ms>WATCHDOG_MS:
		failures.append("Suite stopped making progress during '%s' (watchdog %d ms)" % [current_scenario,WATCHDOG_MS])
		finish(false)
	return false

func frames(count: int) -> void:
	for index in range(count):
		await physics_frame
	await process_frame

func check(condition: bool, message: String) -> void:
	scenario_checks += 1
	if condition:
		passed += 1
		print("PASS: ",message)
	else:
		failures.append(message)
		printerr("FAIL: ",message)

func scenario(name: String) -> void:
	close_scenario()
	current_scenario = name
	scenario_checks = 0
	print("SCENARIO: ",name)

func close_scenario() -> void:
	if current_scenario.is_empty():
		return
	if scenario_checks>0:
		completed_scenarios.append(current_scenario)
	else:
		failures.append("Scenario '%s' ran no checks" % current_scenario)
	current_scenario = ""

## Writes the results file and quits. reached_end is false when the watchdog or an engine error stops the run.
func finish(reached_end: bool = true) -> void:
	if finished:
		return
	close_scenario()
	finished = true
	var expected := expected_scenarios()
	if completed_scenarios!=expected:
		var missing := PackedStringArray(expected.filter(func(name: String) -> bool: return not completed_scenarios.has(name)))
		failures.append("Scenarios incomplete: %d of %d ran (missing: %s)" % [completed_scenarios.size(),expected.size(),", ".join(missing)])
	for error in collector.snapshot():
		if not failures.any(func(failure: String) -> bool: return failure.contains(error)):
			failures.append("Engine error: "+error)
	var result := {
		"suite":suite_name(),
		"passed":passed,
		"failed":failures.size(),
		"failures":failures,
		"scenarios_expected":expected,
		"scenarios_completed":completed_scenarios,
		"complete":reached_end,
		"capture":OS.get_cmdline_user_args().has("--capture"),
		"engine":Engine.get_version_info().string,
		"renderer":RenderingServer.get_current_rendering_method(),
	}
	var path := "res://.artifacts/godot/%s-results.json" % suite_name()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var report := FileAccess.open(path,FileAccess.WRITE)
	if report:
		report.store_string(JSON.stringify(result,"\t"))
		report.close()
	for failure in failures:
		printerr("FAIL: ",failure)
	print("%s RESULT: %d passed, %d failed, %d/%d scenarios" % [suite_name().to_upper(),passed,failures.size(),completed_scenarios.size(),expected.size()])
	quit(0 if failures.is_empty() else 1)
