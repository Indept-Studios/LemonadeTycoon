class_name ScreenStack
extends Control

signal emptied

var _screens: Array[Control] = []
var _previous_focus: Array[Control] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func open(screen: Control, first_focus: Control) -> void:
	_previous_focus.append(get_viewport().gui_get_focus_owner())
	if not _screens.is_empty():
		_screens.back().hide()
	_screens.append(screen)
	add_child(screen)
	first_focus.grab_focus()
	get_tree().paused = true


func close_top() -> void:
	if _screens.is_empty():
		return
	var screen: Control = _screens.pop_back()
	remove_child(screen)
	screen.queue_free()
	if not _screens.is_empty():
		_screens.back().show()
	_restore_focus()
	if _screens.is_empty():
		get_tree().paused = false
		emptied.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not _screens.is_empty():
		get_viewport().set_input_as_handled()
		close_top()


func _restore_focus() -> void:
	var focus_target: Variant = _previous_focus.pop_back()
	if is_instance_valid(focus_target) and (focus_target as Control).is_inside_tree():
		(focus_target as Control).grab_focus()
