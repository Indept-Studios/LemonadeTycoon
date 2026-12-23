class_name UpgradeRow
extends PanelContainer

signal buy_requested(id: StringName)

var id: StringName
var buy_button: Button = Button.new()

var _level_label: Label = Label.new()
var _row: HBoxContainer = HBoxContainer.new()
var _texts: VBoxContainer = VBoxContainer.new()


func _init(upgrade: UpgradeDefinition) -> void:
	id = upgrade.id
	theme_type_variation = &"RowPanel"
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_row)
	_row.add_child(ItemIcon.new(id))
	_texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texts.add_theme_constant_override(&"separation", 0)
	_row.add_child(_texts)
	var heading := HBoxContainer.new()
	_texts.add_child(heading)
	var name_label := Label.new()
	name_label.text = upgrade.get_name_key()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_child(name_label)
	_level_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	heading.add_child(_level_label)
	var description := Label.new()
	description.text = upgrade.get_description_key()
	description.theme_type_variation = &"SmallLabel"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texts.add_child(description)
	buy_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	buy_button.custom_minimum_size.x = 150.0
	buy_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy_button.mouse_filter = Control.MOUSE_FILTER_PASS
	buy_button.pressed.connect(func() -> void: buy_requested.emit(id))
	_row.add_child(buy_button)


func refresh(simulation: StandSimulation) -> void:
	_level_label.text = "×%d" % simulation.get_level(id)
	buy_button.disabled = not simulation.can_buy(id)
	if simulation.is_maxed(id):
		buy_button.text = tr("HUD_MAXED")
		buy_button.tooltip_text = ""
		return
	var cost := simulation.get_cost(id)
	buy_button.text = NumberText.money(cost)
	var missing := cost - simulation.money
	buy_button.tooltip_text = "" if missing <= 0.0 else tr("HUD_MISSING").format(
		{"money": NumberText.money(missing)}
	)
	buy_button.accessibility_name = "%s, %s" % [
		tr(StandBalance.find_upgrade(id).get_name_key()), buy_button.text
	]


func set_stacked(is_stacked: bool) -> void:
	var target: Control = _texts if is_stacked else _row
	if buy_button.get_parent() != target:
		buy_button.get_parent().remove_child(buy_button)
		target.add_child(buy_button)
