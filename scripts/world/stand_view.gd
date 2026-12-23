class_name StandView
extends Node2D

const COUNTER_WIDTH: float = 460.0
const COUNTER_HEIGHT: float = 150.0
const AWNING_BOTTOM: float = -345.0
const AWNING_HEIGHT: float = 85.0
const HIT_AREA: Rect2 = Rect2(-265.0, -450.0, 530.0, 450.0)

var reduce_motion: bool = false

var _levels: Dictionary[StringName, int] = {}
var _bounce: Tween


func show_levels(simulation: StandSimulation) -> void:
	for upgrade in StandBalance.upgrades:
		_levels[upgrade.id] = simulation.get_level(upgrade.id) if simulation != null else 0
	queue_redraw()


func contains_point(global_point: Vector2) -> bool:
	return HIT_AREA.has_point(to_local(global_point))


func bounce() -> void:
	if reduce_motion:
		return
	if _bounce != null:
		_bounce.kill()
	scale = Vector2(1.03, 0.97)
	_bounce = create_tween()
	_bounce.tween_property(self, ^"scale", Vector2.ONE, 0.12)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.12))
	draw_circle(Vector2.ZERO, 300.0, Color(0.0, 0.0, 0.0, 0.18))
	draw_set_transform(Vector2.ZERO)
	_draw_background_items()
	for side: float in [-1.0, 1.0]:
		Cartoon.box(self, Rect2(side * 215.0 - 9.0, AWNING_BOTTOM, 18.0, -AWNING_BOTTOM), Cartoon.WOOD)
	Cartoon.person(self, Vector2(0.0, -45.0), 235.0, Cartoon.LEAF, Cartoon.SKIN_TONES[0])
	if _has(&"helper"):
		ItemArt.draw(self, &"helper", Vector2(-130.0, -152.0), 200.0)
	if _levels.get(&"helper", 0) >= 10:
		ItemArt.draw(self, &"helper", Vector2(130.0, -152.0), 200.0)
	_draw_counter()
	_draw_counter_items()
	_draw_awning()


func _has(id: StringName) -> bool:
	return _levels.get(id, 0) > 0


func _draw_background_items() -> void:
	if _has(&"parasol"):
		ItemArt.draw(self, &"parasol", Vector2(-330.0, -160.0), 340.0)
	if _has(&"robot"):
		ItemArt.draw(self, &"robot", Vector2(320.0, -110.0), 230.0)


func _draw_counter() -> void:
	var top_left := Vector2(-COUNTER_WIDTH * 0.5, -COUNTER_HEIGHT)
	Cartoon.box(self, Rect2(top_left, Vector2(COUNTER_WIDTH, COUNTER_HEIGHT)), Cartoon.LEMON)
	for index in range(1, 6):
		var x := top_left.x + COUNTER_WIDTH * index / 6.0
		draw_line(Vector2(x, -COUNTER_HEIGHT + 20.0), Vector2(x, -3.0), Cartoon.LEMON_DARK, 4.0)
	Cartoon.box(self, Rect2(top_left - Vector2(15.0, 8.0), Vector2(COUNTER_WIDTH + 30.0, 24.0)), Cartoon.WOOD)
	Cartoon.lemon_slice(self, Vector2(0.0, -62.0), 46.0)
	if _has(&"cooler"):
		ItemArt.draw(self, &"cooler", Vector2(-155.0, -42.0), 110.0)
	if _has(&"recipe"):
		ItemArt.draw(self, &"recipe", Vector2(150.0, -64.0), 90.0)


func _draw_counter_items() -> void:
	var counter_y := -COUNTER_HEIGHT - 8.0
	if _has(&"dispenser"):
		ItemArt.draw(self, &"dispenser", Vector2(172.0, counter_y - 45.0), 100.0)
	if _has(&"juicer"):
		ItemArt.draw(self, &"juicer", Vector2(-175.0, counter_y - 32.0), 72.0)
	for x: float in [-70.0, 62.0, 100.0]:
		Cartoon.cup(self, Vector2(x, counter_y), 36.0)


func _draw_awning() -> void:
	var stripes := 8
	var stripe_width := 520.0 / stripes
	for index in stripes:
		var left := -260.0 + index * stripe_width
		var color := Cartoon.LEMON if index % 2 == 0 else Cartoon.CREAM
		Cartoon.shape(self, [
			Vector2(left * 0.88, AWNING_BOTTOM - AWNING_HEIGHT),
			Vector2((left + stripe_width) * 0.88, AWNING_BOTTOM - AWNING_HEIGHT),
			Vector2(left + stripe_width, AWNING_BOTTOM), Vector2(left, AWNING_BOTTOM)
		], color)
		draw_set_transform(Vector2(left + stripe_width * 0.5, AWNING_BOTTOM), PI)
		Cartoon.dome(self, Vector2.ZERO, Vector2(stripe_width * 0.5, 24.0), color)
		draw_set_transform(Vector2.ZERO)
	if _has(&"advertising"):
		ItemArt.draw(self, &"advertising", Vector2(205.0, AWNING_BOTTOM - AWNING_HEIGHT - 32.0), 80.0)
