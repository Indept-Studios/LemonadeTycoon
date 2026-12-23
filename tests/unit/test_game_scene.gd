extends TestCase

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const REQUIRED_ORDER: Array[String] = [
	"Systems", "BackgroundLayer", "World", "HudLayer", "PauseLayer", "TransitionLayer", "DebugLayer"
]
const REQUIRED_LAYERS: Dictionary[String, int] = {
	"BackgroundLayer": -10,
	"HudLayer": 10,
	"PauseLayer": 20,
	"TransitionLayer": 100,
	"DebugLayer": 128,
}
const REQUIRED_PATHS: Array[String] = [
	"BackgroundLayer/BackgroundRoot",
	"World/LevelRoot",
	"World/EntityRoot",
	"World/EffectRoot",
	"HudLayer/HudRoot",
	"PauseLayer/PauseRoot",
	"TransitionLayer/TransitionRoot",
	"DebugLayer/DebugRoot/DebugTextOverlay",
	"DebugLayer/DebugRoot/Panel/VBoxContainer",
]


func test_structure_matches_the_standard() -> void:
	var game := GAME_SCENE.instantiate()
	var previous_index := -1
	for node_name in REQUIRED_ORDER:
		var node := game.get_node_or_null(node_name)
		check(node != null, "Missing node: %s" % node_name)
		if node != null:
			check(node.get_index() > previous_index, "Wrong order: %s" % node_name)
			previous_index = node.get_index()
	for path in REQUIRED_PATHS:
		check(game.has_node(path), "Missing node: %s" % path)
	for child in game.get_children():
		if child is CanvasLayer:
			_check_layer(child as CanvasLayer)
	game.free()


func test_debug_action_toggles_the_layer_even_when_paused() -> void:
	var game := GAME_SCENE.instantiate()
	tree.root.add_child(game)
	var debug_layer := game.get_node("DebugLayer") as CanvasLayer
	check(not debug_layer.visible, "The debug layer starts hidden")
	tree.paused = true
	_press_debug_key()
	check(debug_layer.visible, "The first press shows the debug layer")
	_press_debug_key()
	check(not debug_layer.visible, "The second press hides the debug layer")
	tree.paused = false
	game.free()


func test_overlay_shows_the_project_version() -> void:
	var game := GAME_SCENE.instantiate()
	tree.root.add_child(game)
	var overlay := game.get_node("DebugLayer/DebugRoot/DebugTextOverlay")
	var version: String = ProjectSettings.get_setting("application/config/version")
	check(not version.is_empty(), "The project version is set")
	check_equal((overlay.get_node("%VersionInfo") as Label).text, "Build: " + version, "Version text")
	game.free()


func _check_layer(canvas_layer: CanvasLayer) -> void:
	var layer_name := String(canvas_layer.name)
	if REQUIRED_LAYERS.has(layer_name):
		check_equal(canvas_layer.layer, REQUIRED_LAYERS[layer_name], "Layer of %s" % layer_name)
	else:
		check(canvas_layer.layer in range(11, 20), "Extra layers use 11 to 19: %s" % layer_name)


func _press_debug_key() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_F12
	event.pressed = true
	tree.root.push_input(event)
