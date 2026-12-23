class_name ItemIcon
extends Control

const ICON_SIZE: float = 64.0

var item_id: StringName


func _init(id: StringName) -> void:
	item_id = id
	custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	ItemArt.draw(self, item_id, size * 0.5, ICON_SIZE)
