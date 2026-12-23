class_name StreetBackdrop
extends Node2D

const SKY_TOP: Array[Color] = [Color("7d93a6"), Color("9dbccf"), Color("4fb3ec"), Color("ff9f45")]
const SKY_BOTTOM: Array[Color] = [Color("b5c3cc"), Color("d5e3ea"), Color("c9ecfb"), Color("ffe3a3")]
const HOUSE_COLORS: Array[Color] = [
	Color("f4a68c"), Color("a5d0b5"), Color("f3d18a"), Color("b8b5dd"), Color("9fcbe3")
]
const HOUSE_WIDTH: float = 290.0
const RAIN_DROPS: int = 90
const CLOUD_COUNT: Array[int] = [7, 6, 2, 0]

var weather: StandBalance.Weather = StandBalance.Weather.SUNNY
var day_progress: float = 0.3
var area: Vector2 = Vector2(1920.0, 1080.0)
var ground_y: float = 700.0

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_sky()
	_draw_hills()
	_draw_houses()
	_draw_ground()
	if weather == StandBalance.Weather.RAIN:
		_draw_rain()


func _draw_sky() -> void:
	var evening := smoothstep(0.75, 1.0, day_progress)
	var top := SKY_TOP[weather].lerp(Color("5a4a86"), evening * 0.7)
	var bottom := SKY_BOTTOM[weather].lerp(Color("ffb37a"), evening * 0.7)
	draw_polygon(
		[Vector2.ZERO, Vector2(area.x, 0.0), Vector2(area.x, ground_y), Vector2(0.0, ground_y)],
		[top, top, bottom, bottom]
	)
	if weather >= StandBalance.Weather.SUNNY:
		var sun := Vector2(
			lerpf(area.x * 0.12, area.x * 0.62, day_progress), 390.0 - sin(day_progress * PI) * 160.0
		)
		var radius := 80.0 if weather == StandBalance.Weather.HEATWAVE else 58.0
		for index in 12:
			var ray := Vector2.from_angle(TAU * index / 12.0 + _time * 0.15)
			draw_line(sun + ray * (radius + 14.0), sun + ray * (radius + 38.0), Cartoon.LEMON, 9.0, true)
		draw_circle(sun, radius, Cartoon.LEMON)
	for index in CLOUD_COUNT[weather]:
		var x := fposmod(index * 337.0 + _time * (9.0 + index % 3 * 4.0), area.x + 400.0) - 200.0
		_draw_cloud(Vector2(x, 190.0 + index * 71 % 190), 0.8 + index % 3 * 0.25)


func _draw_cloud(center: Vector2, size: float) -> void:
	var color := Color("8f9ba5") if weather == StandBalance.Weather.RAIN else Color(1.0, 1.0, 1.0, 0.92)
	for part: Vector3 in [Vector3(-55, 8, 34), Vector3(-14, -14, 48), Vector3(38, 2, 40), Vector3(74, 14, 26)]:
		draw_circle(center + Vector2(part.x, part.y) * size, part.z * size, color)


func _draw_hills() -> void:
	for index in ceili(area.x / 420.0) + 1:
		draw_circle(Vector2(index * 420.0 + 80.0, ground_y + 150.0), 330.0, Color("8cc56b"))


func _draw_houses() -> void:
	for index in ceili(area.x / HOUSE_WIDTH):
		var height := 210.0 + (index * 53) % 90
		var left := index * HOUSE_WIDTH + 25.0
		var width := HOUSE_WIDTH - 50.0
		var top := ground_y - height
		Cartoon.box(self, Rect2(left, top, width, height), HOUSE_COLORS[index % HOUSE_COLORS.size()])
		Cartoon.shape(self, [
			Vector2(left - 18.0, top), Vector2(left + width * 0.5, top - 85.0), Vector2(left + width + 18.0, top)
		], Color("a6533b"))
		for column in 2:
			Cartoon.box(self, Rect2(left + 35.0 + column * 110.0, top + 35.0, 58.0, 62.0), Color("d9f1fb"))
		Cartoon.box(self, Rect2(left + width * 0.5 - 28.0, ground_y - 95.0, 56.0, 95.0), Cartoon.WOOD)


func _draw_ground() -> void:
	draw_rect(Rect2(0.0, ground_y, area.x, 60.0), Color("78b956"))
	draw_rect(Rect2(0.0, ground_y + 60.0, area.x, 185.0), Color("e8dcc4"))
	for index in ceili(area.x / 160.0):
		draw_line(
			Vector2(index * 160.0, ground_y + 62.0), Vector2(index * 160.0 - 40.0, ground_y + 245.0),
			Color("cfc0a3"), 4.0, true
		)
	draw_rect(Rect2(0.0, ground_y + 245.0, area.x, 16.0), Color("b3a58c"))
	draw_rect(Rect2(0.0, ground_y + 261.0, area.x, area.y - ground_y), Color("6c6f7a"))


func _draw_rain() -> void:
	for index in RAIN_DROPS:
		var x := fposmod(index * 97.3 - _time * 120.0, area.x)
		var y := fposmod(index * 211.7 + _time * 780.0, area.y)
		draw_line(Vector2(x, y), Vector2(x - 5.0, y + 26.0), Color(0.85, 0.93, 1.0, 0.65), 3.0)
