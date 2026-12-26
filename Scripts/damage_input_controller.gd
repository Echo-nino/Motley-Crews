extends Control

signal damage_input(amount: int)
var game_manager: Node2D
var entity: Node2D
var performing_special_action: SpecialAction

func Instantiate(_game_manager: Node2D, _entity: Node2D, _performing_special_action: SpecialAction):
	game_manager = _game_manager
	entity = _entity
	performing_special_action = _performing_special_action
	$LineEdit.grab_focus()

func _on_line_edit_text_submitted(new_text: String) -> void:
	if new_text.is_valid_int():
		if performing_special_action.ValidInput(int(new_text), game_manager, entity):
			damage_input.emit(int(new_text))
