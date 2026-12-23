extends Resource
class_name SpecialAction


@export var name: String
@export var description: String

func Action(game_manager: Node2D, entity: Node2D):
	print_debug(name)
	
func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	return true
