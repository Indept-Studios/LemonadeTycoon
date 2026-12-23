class_name Customer
extends Node2D

enum State { ARRIVING, DRINKING, LEAVING }

const WALK_SPEED: float = 210.0
const DRINK_SECONDS: float = 0.9
const HEIGHT: float = 190.0
const SHIRTS: Array[Color] = [
	Color("e4572e"), Color("4d9de0"), Color("7768ae"), Color("3bb273"), Color("f28eb1"), Color("fff6dc")
]

var stop_x: float
var exit_x: float
var has_umbrella: bool = false

var _state: State = State.ARRIVING
var _drink_left: float = DRINK_SECONDS
var _walked: float = 0.0
var _shirt: Color = SHIRTS.pick_random()
var _skin: Color = Cartoon.SKIN_TONES.pick_random()
var _height: float = HEIGHT * randf_range(0.82, 1.08)


func _process(delta: float) -> void:
	match _state:
		State.ARRIVING:
			_walk_towards(stop_x, delta)
			if is_equal_approx(position.x, stop_x):
				_state = State.DRINKING
		State.DRINKING:
			_drink_left -= delta
			if _drink_left <= 0.0:
				_state = State.LEAVING
		State.LEAVING:
			_walk_towards(exit_x, delta)
			if is_equal_approx(position.x, exit_x):
				queue_free()
	queue_redraw()


func _walk_towards(target: float, delta: float) -> void:
	position.x = move_toward(position.x, target, WALK_SPEED * delta)
	_walked += delta * 9.0


func _draw() -> void:
	if has_umbrella:
		var top := Vector2(-_height * 0.2, -_height * 1.0)
		draw_line(Vector2(top.x, -_height * 0.42), top, Cartoon.INK, 4.0, true)
		Cartoon.dome(self, top + Vector2(_height * 0.08, 0.0), Vector2(_height * 0.4, _height * 0.24), _shirt.darkened(0.2))
	var stride := 0.0 if _state == State.DRINKING else sin(_walked)
	Cartoon.person(self, Vector2.ZERO, _height, _shirt, _skin, stride)
	if _state != State.ARRIVING:
		Cartoon.cup(self, Vector2(_height * 0.2, -_height * 0.42), _height * 0.17)
