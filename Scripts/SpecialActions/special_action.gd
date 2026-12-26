extends Resource
class_name SpecialAction


@export var name: String
@export var description: String

@export var once_per_game: bool
var used_by_cards: Array[Control]


func Action(game_manager: Node2D, entity: Node2D, card: Control):
		
	print_debug(name)
	
func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	return true

func ValidInput(input: int, game_manager: Node2D, entity: Node2D) -> bool:
	return true
	
func CancelSpecialAction(game_manager: Node2D):
	game_manager.performing_special_action = null
	game_manager.entity_performing_special_action = null
	
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.game_state = game_manager.game_states.selecting_character
	
func UsedThisGame(game_manager: Node2D, entity: Node2D, card: Control) -> bool:
	if used_by_cards.has(card):
		return true
	if once_per_game:
		used_by_cards.append(card)
	return false
