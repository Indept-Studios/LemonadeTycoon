class_name Hud
extends MarginContainer

signal buy_requested(id: StringName)
signal price_requested(level: StandBalance.PriceLevel)
signal menu_requested

const REFRESH_SECONDS: float = 0.1
const TOAST_SECONDS: float = 3.0
const STACKED_TEXT_SCALE: float = 1.2

var serve_button: Button = Button.new()

var _simulation: StandSimulation
var _serve_key: String = ""
var _refresh_left: float = 0.0
var _toast_left: float = 0.0
var _rows: Array[UpgradeRow] = []
var _price_buttons: Array[Button] = []
var _money_label: Label
var _income_label: Label
var _day_label: Label
var _day_bar: ProgressBar = ProgressBar.new()
var _today_label: Label
var _tomorrow_label: Label
var _price_label: Label
var _demand_label: Label
var _hint_label: Label
var _toast_label: Label
var _toast_panel: PanelContainer = PanelContainer.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		add_theme_constant_override(side, 16)
	var columns := _pass_through(HBoxContainer.new())
	add_child(columns)
	var left := _pass_through(VBoxContainer.new())
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	_build_status(left)
	_build_toast(left)
	var spacer := _pass_through(Control.new())
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(spacer)
	_build_controls(left)
	_build_upgrades(columns)


func show_simulation(simulation: StandSimulation) -> void:
	_simulation = simulation
	_toast_left = 0.0
	_serve_key = _get_serve_key()
	_toast_panel.modulate.a = 0.0
	refresh()
	show()
	serve_button.grab_focus()


func show_toast(text: String) -> void:
	_toast_label.text = text
	_toast_left = TOAST_SECONDS


func apply_text_scale(text_scale: float) -> void:
	for row in _rows:
		row.set_stacked(text_scale > STACKED_TEXT_SCALE)


func refresh() -> void:
	if _simulation == null:
		return
	_day_bar.value = _simulation.day_time / StandBalance.DAY_SECONDS
	_money_label.text = NumberText.money(_simulation.money)
	_income_label.text = tr("HUD_PER_SECOND").format(
		{"money": NumberText.money(_simulation.get_money_per_second())}
	)
	_day_label.text = tr("HUD_DAY").format({"day": _simulation.day, "total": StandBalance.TOTAL_DAYS})
	_today_label.text = tr("HUD_TODAY").format({"weather": NumberText.weather(_simulation.get_weather())})
	if _simulation.has_tomorrow():
		var tomorrow := NumberText.weather(_simulation.get_tomorrow_weather())
		_tomorrow_label.text = tr("HUD_TOMORROW").format({"weather": tomorrow})
	else:
		_tomorrow_label.text = tr("HUD_LAST_DAY")
	_price_label.text = tr("HUD_PRICE").format({"money": NumberText.money(_simulation.get_cup_price())})
	_demand_label.text = tr("HUD_DEMAND").format({"percent": roundi(_simulation.get_demand() * 100.0)})
	_price_buttons[_simulation.price_level].set_pressed_no_signal(true)
	serve_button.text = tr("HUD_SERVE").format(
		{"money": NumberText.money(_simulation.get_money_per_serve())}
	)
	_hint_label.text = tr("HUD_SERVE_HINT").format({"key": _serve_key})
	for row in _rows:
		row.refresh(_simulation)


func _process(delta: float) -> void:
	if _simulation == null:
		return
	_toast_left = maxf(_toast_left - delta, 0.0)
	_toast_panel.modulate.a = minf(_toast_left * 3.0, 1.0)
	_refresh_left -= delta
	if _refresh_left <= 0.0:
		_refresh_left = REFRESH_SECONDS
		refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		refresh()


func _get_serve_key() -> String:
	for event in InputMap.action_get_events(&"serve"):
		if event is InputEventKey:
			var code := (event as InputEventKey).physical_keycode
			if DisplayServer.get_name() != "headless":
				code = DisplayServer.keyboard_get_keycode_from_physical(code)
			return OS.get_keycode_string(code)
	return ""


func _build_status(parent: Control) -> void:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 28)
	panel.add_child(row)
	var money := _add_group(row)
	_money_label = _add_label(money, &"HeadingLabel")
	_income_label = _add_label(money, &"SmallLabel")
	var day := _add_group(row)
	_day_label = _add_label(day)
	_day_bar.max_value = 1.0
	_day_bar.show_percentage = false
	_day_bar.custom_minimum_size.y = 22.0
	day.add_child(_day_bar)
	var weather := _add_group(row)
	_today_label = _add_label(weather)
	_tomorrow_label = _add_label(weather, &"SmallLabel")
	var menu_button := Button.new()
	menu_button.text = "HUD_MENU"
	menu_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	row.add_child(menu_button)


func _build_toast(parent: Control) -> void:
	_toast_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_toast_panel)
	_toast_label = _add_label(_toast_panel)


func _build_controls(parent: Control) -> void:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 28)
	panel.add_child(row)
	var serving := _add_group(row)
	serving.size_flags_stretch_ratio = 1.3
	serve_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	serve_button.custom_minimum_size.y = 70.0
	serve_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	serving.add_child(serve_button)
	_hint_label = _add_label(serving, &"SmallLabel")
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var pricing := _add_group(row)
	var labels := HFlowContainer.new()
	labels.add_theme_constant_override(&"h_separation", 24)
	pricing.add_child(labels)
	_price_label = _add_label(labels)
	_demand_label = _add_label(labels)
	var buttons := HBoxContainer.new()
	pricing.add_child(buttons)
	var group := ButtonGroup.new()
	for level: StandBalance.PriceLevel in StandBalance.PriceLevel.values():
		var button := Button.new()
		button.text = "PRICE_%s" % StandBalance.PriceLevel.keys()[level]
		button.tooltip_text = "PRICE_HINT"
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void: price_requested.emit(level))
		buttons.add_child(button)
		_price_buttons.append(button)


func _build_upgrades(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = StreetLevel.SIDE_PANEL_WIDTH - 16.0
	parent.add_child(panel)
	var content := VBoxContainer.new()
	panel.add_child(content)
	var title := _add_label(content, &"HeadingLabel")
	title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_INHERIT
	title.text = "HUD_UPGRADES"
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	content.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_right", 12)
	scroll.add_child(margin)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 8)
	margin.add_child(list)
	for upgrade in StandBalance.upgrades:
		var row := UpgradeRow.new(upgrade)
		row.buy_requested.connect(func(id: StringName) -> void: buy_requested.emit(id))
		list.add_child(row)
		_rows.append(row)


func _add_group(parent: Control) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	group.add_theme_constant_override(&"separation", 6)
	parent.add_child(group)
	return group


func _add_label(parent: Control, variation: StringName = &"Label") -> Label:
	var label := Label.new()
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.theme_type_variation = variation
	parent.add_child(label)
	return label


func _pass_through(control: Control) -> Control:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return control
