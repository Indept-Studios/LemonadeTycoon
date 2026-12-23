class_name StreetLevel
extends Node2D

signal stand_pressed

const SIDE_PANEL_WIDTH: float = 620.0
const MAX_CUSTOMERS: int = 16
const SPAWN_SECONDS: float = 1.5
const MAX_FLOATING_TEXTS: int = 14

var entity_root: Node2D
var effect_root: Node2D
var reduce_motion: bool = false:
	set(value):
		reduce_motion = value
		stand.reduce_motion = value

var backdrop: StreetBackdrop = StreetBackdrop.new()
var stand: StandView = StandView.new()

var _simulation: StandSimulation
var _spawn_left: float = 0.0


func _ready() -> void:
	add_child(backdrop)
	add_child(stand)
	stand.show_levels(null)
	get_viewport().size_changed.connect(_layout)
	_layout()


func show_simulation(simulation: StandSimulation) -> void:
	_simulation = simulation
	stand.show_levels(simulation)
	if simulation != null:
		simulation.upgrade_bought.connect(func(_id: StringName, _level: int) -> void: stand.show_levels(simulation))


func show_sale(amount: float) -> void:
	stand.bounce()
	if reduce_motion or effect_root.get_child_count() >= MAX_FLOATING_TEXTS:
		return
	var label := Label.new()
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = "+" + NumberText.money(amount)
	label.add_theme_font_size_override(&"font_size", 34)
	label.add_theme_color_override(&"font_color", Color.WHITE)
	label.add_theme_color_override(&"font_outline_color", Cartoon.INK)
	label.add_theme_constant_override(&"outline_size", 12)
	label.position = stand.position + Vector2(randf_range(-150.0, 80.0), -290.0)
	effect_root.add_child(label)
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, ^"position:y", label.position.y - 130.0, 0.8)
	tween.tween_property(label, ^"modulate:a", 0.0, 0.8).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(label.queue_free)


func _process(delta: float) -> void:
	var demand := 1.0
	if _simulation != null:
		backdrop.weather = _simulation.get_weather()
		backdrop.day_progress = _simulation.day_time / StandBalance.DAY_SECONDS
		demand = _simulation.get_demand()
	_spawn_left -= delta
	if _spawn_left <= 0.0:
		_spawn_left = SPAWN_SECONDS / clampf(demand, 0.3, 3.0) * randf_range(0.7, 1.3)
		_spawn_customer()


func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if stand.contains_point(get_canvas_transform().affine_inverse() * click.position):
		stand_pressed.emit()
		get_viewport().set_input_as_handled()


func _layout() -> void:
	var area := get_viewport_rect().size
	backdrop.area = area
	backdrop.ground_y = area.y * 0.63
	stand.position = Vector2((area.x - SIDE_PANEL_WIDTH) * 0.5, backdrop.ground_y + 150.0)


func _spawn_customer() -> void:
	if entity_root.get_child_count() >= MAX_CUSTOMERS:
		return
	var customer := Customer.new()
	var street_width := get_viewport_rect().size.x
	var side := -1.0 if randf() < 0.5 else 1.0
	var start_x := -80.0 if side < 0.0 else street_width - SIDE_PANEL_WIDTH + 80.0
	customer.position = Vector2(start_x, stand.position.y + randf_range(18.0, 58.0))
	customer.stop_x = stand.position.x + side * randf_range(120.0, 330.0)
	customer.exit_x = street_width - SIDE_PANEL_WIDTH + 80.0 if randf() < 0.5 else -80.0
	customer.has_umbrella = backdrop.weather == StandBalance.Weather.RAIN and randf() < 0.75
	entity_root.add_child(customer)
