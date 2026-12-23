extends SceneTree

const SAVE_DIRECTORY: String = "user://capture"
const SETTINGS_PATH: String = "user://capture_%d.cfg"


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arguments := OS.get_cmdline_user_args()
	var output := arguments[0]
	var locale := arguments[1]
	var text_scale := float(arguments[2])
	var settings_path := SETTINGS_PATH % OS.get_process_id()
	var settings := SettingsStore.new(settings_path)
	settings.set_setting(&"locale", locale)
	settings.set_setting(&"text_scale", text_scale)
	settings.set_setting(&"volume", 0.0)
	var game := (load("res://scenes/main/game.tscn") as PackedScene).instantiate() as Game
	game.save_directory = SAVE_DIRECTORY.path_join(str(OS.get_process_id()))
	game.settings_path = settings_path
	root.add_child(game)
	await _shoot(output, "menu", 1.5)
	game.start_new_game()
	await _shoot(output, "start", 1.0)
	game.simulation.money = 1.0e9
	for upgrade in StandBalance.upgrades:
		for index in 12:
			game.simulation.buy(upgrade.id)
	game.simulation.money = 48213.0
	game.simulation._forecast[0] = StandBalance.Weather.RAIN
	game.simulation.day_time = 4.0
	for index in 5:
		game._serve()
		await create_timer(0.15).timeout
	await _shoot(output, "rain", 2.5)
	game.simulation._forecast[1] = StandBalance.Weather.HEATWAVE
	game.simulation.advance(StandBalance.DAY_SECONDS - game.simulation.day_time)
	await _shoot(output, "heatwave", 1.0)
	game._open_settings()
	await _shoot(output, "settings", 0.2)
	game.screens.close_all()
	game.simulation.advance(1000.0)
	await _shoot(output, "result", 0.2)
	SaveService.new(game.save_directory).delete_slot(0)
	SaveService.new(game.save_directory).delete_slot(1)
	DirAccess.remove_absolute(game.save_directory)
	DirAccess.remove_absolute(settings_path)
	quit()


func _shoot(output: String, screen_name: String, delay: float) -> void:
	await create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(screen_name + ".png"))
