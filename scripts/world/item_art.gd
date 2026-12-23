class_name ItemArt
extends RefCounted


static func draw(canvas: CanvasItem, id: StringName, center: Vector2, size: float) -> void:
	var half := size * 0.5
	match id:
		&"helper":
			Cartoon.person(canvas, center + Vector2(0.0, half), size, Cartoon.BLUE, Cartoon.SKIN_TONES[1])
			Cartoon.dome(canvas, center + Vector2(0.0, -half * 0.72), Vector2(half * 0.36, half * 0.3), Cartoon.RED)
		&"juicer":
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.7, 0.0), Vector2(size * 0.7, half * 0.9)), Cartoon.RED)
			Cartoon.dome(canvas, center, Vector2(half * 0.5, half * 0.8), Cartoon.LEMON)
			canvas.draw_circle(center + Vector2(0.0, half * 0.45), half * 0.16, Cartoon.CREAM)
		&"cooler":
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.85, -half * 0.2), Vector2(size * 0.85, half)), Cartoon.BLUE)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.95, -half * 0.5), Vector2(size * 0.95, half * 0.35)), Cartoon.CREAM)
			for angle: float in [0.0, PI / 3.0, TAU / 3.0]:
				var arm := Vector2.from_angle(angle) * half * 0.3
				var middle := center + Vector2(0.0, half * 0.32)
				canvas.draw_line(middle - arm, middle + arm, Cartoon.CREAM, 3.0, true)
		&"dispenser":
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.55, -half * 0.65), Vector2(size * 0.55, half * 1.2)), Cartoon.LEMON)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.65, -half * 0.9), Vector2(size * 0.65, half * 0.28)), Cartoon.METAL)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.7, half * 0.55), Vector2(size * 0.7, half * 0.35)), Cartoon.WOOD)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.13, half * 0.2), Vector2(half * 0.26, half * 0.3)), Cartoon.RED, 3.0)
		&"robot":
			canvas.draw_line(center + Vector2(0.0, -half * 0.6), center + Vector2(0.0, -half * 0.9), Cartoon.INK, 4.0)
			Cartoon.disc(canvas, center + Vector2(0.0, -half * 0.88), half * 0.12, Cartoon.RED, 3.0)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.5, -half * 0.65), Vector2(half, half * 0.6)), Cartoon.METAL)
			for side: float in [-1.0, 1.0]:
				canvas.draw_circle(center + Vector2(side * half * 0.22, -half * 0.38), half * 0.1, Cartoon.INK)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.65, 0.0), Vector2(size * 0.65, half * 0.9)), Cartoon.METAL)
			Cartoon.lemon_slice(canvas, center + Vector2(0.0, half * 0.44), half * 0.3, 3.0)
		&"hands":
			Cartoon.disc(canvas, center + Vector2(0.0, -half * 0.2), half * 0.55, Cartoon.LEMON)
			for index in 4:
				var finger := center + Vector2((index - 1.5) * half * 0.36, half * 0.12)
				Cartoon.box(canvas, Rect2(finger - Vector2(half * 0.18, half * 0.3), Vector2(half * 0.36, half * 0.6)), Cartoon.SKIN_TONES[1], 3.0)
			canvas.draw_circle(center + Vector2(-half * 0.2, half * 0.7), half * 0.12, Cartoon.LEMON_DARK)
			canvas.draw_circle(center + Vector2(half * 0.25, half * 0.85), half * 0.1, Cartoon.LEMON_DARK)
		&"recipe":
			Cartoon.box(canvas, Rect2(center - Vector2(half * 0.65, half * 0.9), Vector2(size * 0.65, size * 0.9)), Cartoon.CREAM)
			Cartoon.lemon_slice(canvas, center + Vector2(0.0, -half * 0.42), half * 0.32, 3.0)
			for index in 3:
				var line_y := half * (0.15 + 0.23 * index)
				canvas.draw_line(center + Vector2(-half * 0.42, line_y), center + Vector2(half * 0.42, line_y), Cartoon.INK, 3.0)
		&"advertising":
			Cartoon.shape(canvas, [
				center + Vector2(-half * 0.5, -half * 0.25), center + Vector2(half * 0.45, -half * 0.75),
				center + Vector2(half * 0.45, half * 0.65), center + Vector2(-half * 0.5, half * 0.2)
			], Cartoon.RED)
			Cartoon.box(canvas, Rect2(center + Vector2(-half * 0.85, -half * 0.25), Vector2(half * 0.35, half * 0.45)), Cartoon.CREAM)
			for angle: float in [-0.5, 0.0, 0.5]:
				var ray := Vector2.from_angle(angle)
				canvas.draw_line(center + Vector2(half * 0.45, 0.0) + ray * half * 0.18, center + Vector2(half * 0.45, 0.0) + ray * half * 0.48, Cartoon.INK, 4.0)
		&"parasol":
			canvas.draw_line(center + Vector2(0.0, -half * 0.5), center + Vector2(0.0, half * 0.95), Cartoon.INK, 6.0)
			Cartoon.dome(canvas, center, Vector2(half * 0.95, half * 0.85), Cartoon.BLUE)
			Cartoon.dome(canvas, center, Vector2(half * 0.35, half * 0.85), Cartoon.CREAM)
