class_name Cartoon
extends RefCounted

const INK: Color = Color("4a2c17")
const LEMON: Color = Color("ffd23f")
const LEMON_DARK: Color = Color("f2a900")
const CREAM: Color = Color("fff6dc")
const LEAF: Color = Color("5fa845")
const RED: Color = Color("e4572e")
const BLUE: Color = Color("4d9de0")
const METAL: Color = Color("b8c4cc")
const WOOD: Color = Color("c98a4b")
const SKIN_TONES: Array[Color] = [
	Color("f6d0b1"), Color("e0ac82"), Color("b97a50"), Color("8a5636"), Color("5f3a25")
]


static func box(canvas: CanvasItem, rect: Rect2, color: Color, line: float = 4.0) -> void:
	canvas.draw_rect(rect, color)
	canvas.draw_rect(rect, INK, false, line)


static func disc(canvas: CanvasItem, center: Vector2, radius: float, color: Color, line: float = 4.0) -> void:
	canvas.draw_circle(center, radius, color)
	canvas.draw_arc(center, radius, 0.0, TAU, 32, INK, line, true)


static func shape(canvas: CanvasItem, points: PackedVector2Array, color: Color, line: float = 4.0) -> void:
	canvas.draw_colored_polygon(points, color)
	var outline := points.duplicate()
	outline.append(points[0])
	canvas.draw_polyline(outline, INK, line, true)


static func dome(canvas: CanvasItem, center: Vector2, radius: Vector2, color: Color, line: float = 4.0) -> void:
	var points := PackedVector2Array()
	for index in 17:
		points.append(center + Vector2(-cos(PI * index / 16.0), -sin(PI * index / 16.0)) * radius)
	shape(canvas, points, color, line)


static func lemon_slice(canvas: CanvasItem, center: Vector2, radius: float, line: float = 4.0) -> void:
	disc(canvas, center, radius, LEMON, line)
	canvas.draw_circle(center, radius * 0.78, CREAM)
	for index in 6:
		var direction := Vector2.from_angle(TAU * index / 6.0)
		var left := center + direction.rotated(-0.42) * radius * 0.68
		var right := center + direction.rotated(0.42) * radius * 0.68
		canvas.draw_colored_polygon([center + direction * radius * 0.14, left, right], LEMON)


static func cup(canvas: CanvasItem, base: Vector2, height: float, line: float = 3.0) -> void:
	var top := height * 0.42
	var bottom := height * 0.28
	shape(canvas, [
		base + Vector2(-top, -height), base + Vector2(top, -height),
		base + Vector2(bottom, 0.0), base + Vector2(-bottom, 0.0)
	], LEMON, line)
	canvas.draw_line(base + Vector2(0.0, -height * 0.8), base + Vector2(top * 0.9, -height * 1.5), RED, line)


static func person(
	canvas: CanvasItem, feet: Vector2, height: float, shirt: Color, skin: Color, stride: float = 0.0
) -> void:
	var hip := feet + Vector2(0.0, -height * 0.34)
	for side: float in [-1.0, 1.0]:
		var foot := feet + Vector2(side * stride * height * 0.13 + side * height * 0.05, 0.0)
		canvas.draw_line(hip + Vector2(side * height * 0.05, 0.0), foot, INK, height * 0.075, true)
	box(canvas, Rect2(hip + Vector2(-height * 0.14, -height * 0.32), Vector2(height * 0.28, height * 0.34)), shirt)
	var head := hip + Vector2(0.0, -height * 0.47)
	disc(canvas, head, height * 0.16, skin)
	for side: float in [-1.0, 1.0]:
		canvas.draw_circle(head + Vector2(side * height * 0.055, -height * 0.02), height * 0.018, INK)
	canvas.draw_arc(head + Vector2(0.0, height * 0.02), height * 0.07, 0.4, PI - 0.4, 10, INK, 3.0, true)
