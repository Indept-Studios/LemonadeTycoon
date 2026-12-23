class_name DebugActions
extends VBoxContainer

const TEST_MONEY: float = 10000.0

@export var game: Game


func _ready() -> void:
	_add_button("AddMoneyButton", "Add $10,000", func(stand: StandSimulation) -> void: stand.money += TEST_MONEY)
	_add_button("NextDayButton", "Finish day", func(stand: StandSimulation) -> void:
		stand.advance(StandBalance.DAY_SECONDS - stand.day_time))
	_add_button("FinishGameButton", "Finish game", func(stand: StandSimulation) -> void:
		stand.advance(StandBalance.DAY_SECONDS * StandBalance.TOTAL_DAYS))


func _add_button(button_name: String, text: String, action: Callable) -> void:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(func() -> void:
		if game.simulation != null and game.screens.is_empty():
			action.call(game.simulation))
	add_child(button)
