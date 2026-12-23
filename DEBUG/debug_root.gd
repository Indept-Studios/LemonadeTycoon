extends Control

const TOGGLE_ACTION: StringName = &"debug"

@onready var _debug_layer: CanvasLayer = get_parent() as CanvasLayer


func _ready() -> void:
	set_process_unhandled_input(OS.is_debug_build())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(TOGGLE_ACTION):
		_debug_layer.visible = not _debug_layer.visible
		get_viewport().set_input_as_handled()
