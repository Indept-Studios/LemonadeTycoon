class_name Game
extends Node

const GAME_SLOT: int = 0
const RECORD_SLOT: int = 1
const AUTOSAVE_SECONDS: float = 10.0
const HOLD_REPEAT_SECONDS: float = 0.16

@export var save_directory: String = "user://saves"
@export var settings_path: String = "user://settings.cfg"

var simulation: StandSimulation
var street: StreetLevel
var hud: Hud
var main_menu: MainMenu
var sounds: SoundPlayer

var _settings: SettingsStore
var _saves: SaveService
var _theme: Theme = ThemeFactory.create()
var _autosave_left: float = AUTOSAVE_SECONDS
var _hold_left: float = 0.0
var _is_stand_held: bool = false

@onready var screens: ScreenStack = $PauseLayer/PauseRoot
@onready var _menu_root: Control = $MenuLayer/MenuRoot
@onready var _hud_root: Control = $HudLayer/HudRoot


func _ready() -> void:
	_saves = SaveService.new(save_directory)
	_settings = SettingsStore.new(settings_path)
	_build_world()
	_build_interface()
	_apply_settings()
	_settings.setting_changed.connect(func(_key: StringName, _value: Variant) -> void: _apply_settings())
	_show_main_menu()


func start_new_game() -> void:
	_saves.delete_slot(GAME_SLOT)
	_play(StandSimulation.new(randi()))


func continue_game() -> void:
	var loaded := StandSimulation.from_save_data(_saves.load_slot(GAME_SLOT))
	if loaded == null:
		_show_message("SAVE_DAMAGED_TITLE", "SAVE_DAMAGED_TEXT")
		return
	_play(loaded)


func leave_game() -> void:
	save_game()
	screens.close_all()
	_show_main_menu()


func save_game() -> void:
	_autosave_left = AUTOSAVE_SECONDS
	if simulation == null or simulation.is_finished:
		return
	if _saves.save_slot(GAME_SLOT, simulation.to_save_data()) != OK:
		push_warning("The game could not be saved.")
		hud.show_toast(tr("SAVE_FAILED_TEXT"))


func get_record() -> float:
	var record: Variant = _saves.load_slot(RECORD_SLOT).get("money", 0.0)
	return record if record is float else 0.0


func _process(delta: float) -> void:
	if simulation == null:
		return
	_repeat_held_serve(delta)
	simulation.advance(delta)
	_autosave_left -= delta
	if _autosave_left <= 0.0:
		save_game()


func _unhandled_input(event: InputEvent) -> void:
	if simulation == null:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_open_pause()
	elif event.is_action_pressed(&"serve"):
		get_viewport().set_input_as_handled()
		_serve()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _saves != null:
		save_game()


func _build_world() -> void:
	street = StreetLevel.new()
	sounds = SoundPlayer.new()
	street.entity_root = $World/EntityRoot
	street.effect_root = $World/EffectRoot
	$World/LevelRoot.add_child(street)
	$Systems.add_child(sounds)
	street.stand_pressed.connect(_on_stand_pressed)


func _build_interface() -> void:
	hud = Hud.new()
	main_menu = MainMenu.new()
	for root: Control in [_hud_root, _menu_root, screens]:
		root.theme = _theme
	_hud_root.add_child(hud)
	_menu_root.add_child(main_menu)
	hud.serve_button.button_down.connect(_serve)
	hud.buy_requested.connect(_buy)
	hud.price_requested.connect(func(level: StandBalance.PriceLevel) -> void:
		simulation.price_level = level
		hud.refresh())
	hud.menu_requested.connect(_open_pause)
	main_menu.continue_requested.connect(continue_game)
	main_menu.new_game_requested.connect(_request_new_game)
	main_menu.settings_requested.connect(_open_settings)
	main_menu.credits_requested.connect(func() -> void: _show_message("MENU_CREDITS", "CREDITS_TEXT"))
	main_menu.quit_requested.connect(func() -> void: get_tree().quit())
	screens.opened.connect(_set_background_focus.bind(false))
	screens.closing_last.connect(_set_background_focus.bind(true))
	screens.emptied.connect(_on_screens_emptied)


func _set_background_focus(is_enabled: bool) -> void:
	var behavior := Control.FOCUS_BEHAVIOR_INHERITED if is_enabled else Control.FOCUS_BEHAVIOR_DISABLED
	_hud_root.focus_behavior_recursive = behavior
	_menu_root.focus_behavior_recursive = behavior


func _apply_settings() -> void:
	TranslationServer.set_locale(_settings.get_locale())
	SoundPlayer.set_volume(_settings.get_setting(&"volume"))
	ThemeFactory.apply_text_scale(_theme, _settings.get_text_scale())
	hud.apply_text_scale(_settings.get_text_scale())
	street.reduce_motion = _settings.get_setting(&"reduce_motion")
	if DisplayServer.get_name() == "headless":
		return
	var is_fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if is_fullscreen != _settings.get_setting(&"fullscreen"):
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED if is_fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN
		)


func _play(new_simulation: StandSimulation) -> void:
	simulation = new_simulation
	simulation.day_ended.connect(_on_day_ended)
	simulation.finished.connect(_on_finished)
	_autosave_left = AUTOSAVE_SECONDS
	_is_stand_held = false
	main_menu.hide()
	street.show_simulation(simulation)
	hud.show_simulation(simulation)


func _show_main_menu() -> void:
	simulation = null
	street.show_simulation(null)
	hud.hide()
	main_menu.display(_saves.has_slot(GAME_SLOT), get_record())


func _request_new_game() -> void:
	if not _saves.has_slot(GAME_SLOT):
		start_new_game()
		return
	var screen := MenuScreen.new("NEW_GAME_TITLE")
	screen.add_label("NEW_GAME_WARNING")
	screen.add_button("MENU_CANCEL", screens.close_top)
	screen.add_button("MENU_NEW_GAME", func() -> void:
		screens.close_all()
		start_new_game())
	screens.open(screen, screen.first_focus)


func _open_pause() -> void:
	save_game()
	var screen := MenuScreen.new("PAUSE_TITLE")
	screen.add_button("PAUSE_RESUME", screens.close_top)
	screen.add_button("MENU_SETTINGS", _open_settings)
	screen.add_button("PAUSE_MAIN_MENU", leave_game)
	screens.open(screen, screen.first_focus)


func _open_settings() -> void:
	var screen := SettingsScreen.new(_settings, screens.close_top)
	screens.open(screen, screen.first_focus)


func _show_message(title_key: String, text_key: String) -> void:
	var screen := MenuScreen.new(title_key)
	screen.add_label(text_key)
	screen.add_button("MENU_OK", screens.close_top)
	screens.open(screen, screen.first_focus)


func _serve() -> void:
	if simulation == null or simulation.is_finished:
		return
	_hold_left = HOLD_REPEAT_SECONDS
	street.show_sale(simulation.serve())
	sounds.play(&"serve", 0.08)


func _repeat_held_serve(delta: float) -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_is_stand_held = false
	if not _is_stand_held and not hud.serve_button.is_pressed() and not Input.is_action_pressed(&"serve"):
		return
	_hold_left -= delta
	if _hold_left <= 0.0:
		_serve()


func _buy(id: StringName) -> void:
	if simulation.buy(id):
		sounds.play(&"buy")
		hud.refresh()


func _on_stand_pressed() -> void:
	if simulation != null:
		_is_stand_held = true
		_serve()


func _on_day_ended(day: int, earnings: float) -> void:
	hud.show_toast(tr("HUD_DAY_RESULT").format({"day": day, "money": NumberText.money(earnings)}))
	if not simulation.is_finished:
		sounds.play(&"day")
		save_game()


func _on_finished() -> void:
	var is_record := simulation.money > get_record()
	if is_record and _saves.save_slot(RECORD_SLOT, {"money": simulation.money}) != OK:
		push_warning("The record could not be saved.")
	_saves.delete_slot(GAME_SLOT)
	hud.refresh()
	sounds.play(&"finish")
	var play_again := func() -> void:
		screens.close_all()
		start_new_game()
	var screen := ResultScreen.new(simulation, is_record, play_again, screens.close_top)
	screens.open(screen, screen.first_focus)


func _on_screens_emptied() -> void:
	if simulation != null and simulation.is_finished:
		_show_main_menu()
