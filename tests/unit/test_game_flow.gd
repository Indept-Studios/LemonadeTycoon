extends TestCase

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const DIRECTORY: String = "user://test_game_flow"
const SETTINGS: String = "user://test_game_flow.cfg"


func test_play_save_restart_continue_and_finish() -> void:
	_clean()
	var game := _create_game()
	check(game.main_menu.visible and not game.hud.visible, "The game starts in the main menu")
	game.start_new_game()
	check(game.hud.visible and not game.main_menu.visible, "A new game shows the HUD")
	game.hud.serve_button.button_down.emit()
	check_equal(game.simulation.money, 1.0, "The serve button sells a cup")
	game.simulation.money = 100.0
	game.hud.buy_requested.emit(&"helper")
	check_equal(game.simulation.get_level(&"helper"), 1, "The HUD buys a helper")
	await _wait(30)
	game.leave_game()
	var saved_money := StandSimulation.from_save_data(SaveService.new(DIRECTORY).load_slot(0)).money
	game.free()

	game = _create_game()
	game.continue_game()
	check(game.simulation != null, "The saved game continues")
	check_equal(game.simulation.money, saved_money, "Money after a restart")
	game.simulation.advance(1000.0)
	check(not game.screens.is_empty(), "The result screen opens")
	check(game.get_record() > 0.0, "The record is saved")
	check(not SaveService.new(DIRECTORY).has_slot(0), "The finished game is removed")
	game.screens.close_top()
	check(game.main_menu.visible, "Closing the result returns to the menu")
	check(not tree.paused, "The game is not left paused")
	game.free()
	_clean()


func test_pause_stops_time_and_restores_focus() -> void:
	_clean()
	var game := _create_game()
	game.start_new_game()
	await _wait(5)
	for index in 5:
		_press(KEY_ESCAPE)
		check(tree.paused, "Escape pauses the game")
		var time := game.simulation.day_time
		await _wait(10)
		check_equal(game.simulation.day_time, time, "Time stands still")
		check(tree.root.gui_get_focus_owner() != game.hud.serve_button, "The menu holds the focus")
		_press(KEY_ESCAPE)
		check(not tree.paused, "Escape resumes the game")
		check_equal(tree.root.gui_get_focus_owner(), game.hud.serve_button, "Focus returns")
	game.free()
	_clean()


func test_keyboard_focus_stays_inside_an_open_menu() -> void:
	_clean()
	var game := _create_game()
	game.start_new_game()
	_press(KEY_ESCAPE)
	for key: Key in [KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_TAB, KEY_TAB, KEY_TAB, KEY_UP, KEY_LEFT]:
		_press(key)
		var owner := tree.root.gui_get_focus_owner()
		check(owner != null and game.screens.is_ancestor_of(owner), "Focus after %s" % OS.get_keycode_string(key))
	tree.paused = false
	game.free()
	_clean()


func test_damaged_save_shows_a_message() -> void:
	_clean()
	DirAccess.make_dir_recursive_absolute(DIRECTORY)
	var file := FileAccess.open(DIRECTORY + "/slot_0.json", FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	var game := _create_game()
	game.continue_game()
	check(game.simulation == null, "A damaged game does not start")
	check(not game.screens.is_empty(), "A message is shown")
	check(SaveService.new(DIRECTORY).has_slot(0), "The damaged file is kept")
	game.screens.close_all()
	game.free()
	_clean()


func test_holding_the_key_serves_repeatedly() -> void:
	_clean()
	var game := _create_game()
	game.start_new_game()
	Input.action_press(&"serve")
	await _wait(60)
	Input.action_release(&"serve")
	var cups := game.simulation.cups_sold
	check(cups >= 5.0 and cups <= 8.0, "Cups after one second: %f" % cups)
	await _wait(30)
	check_equal(game.simulation.cups_sold, cups, "Releasing the key stops the sale")
	game.free()
	_clean()


func _create_game() -> Game:
	var game := GAME_SCENE.instantiate() as Game
	game.save_directory = DIRECTORY
	game.settings_path = SETTINGS
	tree.root.add_child(game)
	return game


func _press(key: Key) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		tree.root.push_input(event)


func _wait(frames: int) -> void:
	for index in frames:
		await tree.process_frame


func _clean() -> void:
	var service := SaveService.new(DIRECTORY)
	service.delete_slot(0)
	service.delete_slot(1)
	if FileAccess.file_exists(SETTINGS):
		DirAccess.remove_absolute(SETTINGS)


func test_layout_fits_every_language_and_text_size() -> void:
	_clean()
	var game := _create_game()
	game.start_new_game()
	game.simulation.money = 987654321.0
	for locale in SettingsStore.LOCALES:
		for text_scale: float in [1.0, 1.5]:
			game._settings.set_setting(&"locale", locale)
			game._settings.set_setting(&"text_scale", text_scale)
			game.hud.refresh()
			await _wait(5)
			var screen := game.hud.get_viewport_rect().size
			check(game.hud.size.is_equal_approx(screen), "HUD %s, screen %s, %s %s" % [game.hud.size, screen, locale, text_scale])
	game.free()
	_clean()


func test_mouse_reaches_the_stand_and_the_buy_button() -> void:
	_clean()
	var game := _create_game()
	game.start_new_game()
	await _wait(5)
	_click(game.street.stand.get_global_transform_with_canvas() * Vector2(0.0, -80.0))
	check_equal(game.simulation.money, 1.0, "Clicking the stand sells a cup")
	_click(Vector2(30.0, 400.0))
	check_equal(game.simulation.money, 1.0, "Clicking the street sells nothing")
	game.simulation.money = 15.0
	game.hud.refresh()
	_click(game.hud._rows[0].buy_button.get_global_rect().get_center())
	check_equal(game.simulation.get_level(&"helper"), 1, "Clicking the price buys a helper")
	game.free()
	_clean()


func _click(position: Vector2) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = position
		event.global_position = position
		event.pressed = is_pressed
		tree.root.push_input(event, true)
