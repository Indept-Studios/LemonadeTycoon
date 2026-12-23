extends SceneTree

const WARM_UP_FRAMES: int = 120
const SAMPLE_SECONDS: float = 8.0
const SAVE_DIRECTORY: String = "user://measure"


func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game := (load("res://scenes/main/game.tscn") as PackedScene).instantiate() as Game
	game.save_directory = SAVE_DIRECTORY
	root.add_child(game)
	game.start_new_game()
	game.simulation.money = 1.0e12
	for upgrade in StandBalance.upgrades:
		for index in 12:
			game.simulation.buy(upgrade.id)
	game.simulation._forecast.fill(StandBalance.Weather.RAIN)
	for index in WARM_UP_FRAMES:
		await process_frame
	var samples: Array[float] = []
	var started := Time.get_ticks_usec()
	var previous := started
	while previous - started < SAMPLE_SECONDS * 1.0e6:
		await process_frame
		var now := Time.get_ticks_usec()
		samples.append((now - previous) / 1000.0)
		previous = now
	samples.sort()
	var average: float = samples.reduce(func(total: float, value: float) -> float: return total + value) / samples.size()
	print("FRAMES: average %.2f ms, 99th percentile %.2f ms, %d samples, %d nodes" % [
		average, samples[int((samples.size() - 1) * 0.99)], samples.size(),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	])
	SaveService.new(SAVE_DIRECTORY).delete_slot(0)
	DirAccess.remove_absolute(SAVE_DIRECTORY)
	quit()
