class_name MainMenu
extends CenterContainer

signal continue_requested
signal new_game_requested
signal settings_requested
signal credits_requested
signal quit_requested

var _continue_button: Button
var _new_game_button: Button
var _record_label: Label
var _record: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 720.0
	add_child(panel)
	var content := VBoxContainer.new()
	panel.add_child(content)
	_add_label(content, "GAME_TITLE", &"TitleLabel")
	_add_label(content, "MENU_TAGLINE", &"Label")
	_record_label = _add_label(content, "", &"Label")
	_record_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_continue_button = _add_button(content, "MENU_CONTINUE", continue_requested)
	_new_game_button = _add_button(content, "MENU_NEW_GAME", new_game_requested)
	_add_button(content, "MENU_SETTINGS", settings_requested)
	_add_button(content, "MENU_CREDITS", credits_requested)
	if not OS.has_feature("web"):
		_add_button(content, "MENU_QUIT", quit_requested)


func display(can_continue: bool, record: float) -> void:
	_record = record
	_continue_button.visible = can_continue
	_update_record()
	show()
	(_continue_button if can_continue else _new_game_button).grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _record_label != null:
		_update_record()


func _update_record() -> void:
	_record_label.visible = _record > 0.0
	_record_label.text = tr("MENU_RECORD").format({"money": NumberText.money(_record)})


func _add_label(parent: Control, text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func _add_button(parent: Control, text: String, request: Signal) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(func() -> void: request.emit())
	parent.add_child(button)
	return button
