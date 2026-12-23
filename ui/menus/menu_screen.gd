class_name MenuScreen
extends Control

var first_focus: Control

var _content: VBoxContainer


func _init(title_key: String, minimum_width: float = 620.0) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.16, 0.09, 0.04, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minimum_width
	center.add_child(panel)
	_content = VBoxContainer.new()
	panel.add_child(_content)
	add_label(title_key, &"HeadingLabel")


func add_label(text: String, variation: StringName = &"Label") -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(label)
	return label


func add_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	add_focusable(button)
	return button


func add_focusable(control: Control, container: Control = null) -> void:
	if first_focus == null:
		first_focus = control
	(container if container != null else _content).add_child(control)


func add_row(label_key: String, control: Control) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_key
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	control.accessibility_name = label_key
	add_focusable(control, row)
	_content.add_child(row)
