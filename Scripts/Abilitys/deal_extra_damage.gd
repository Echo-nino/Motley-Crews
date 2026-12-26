extends Ability
class_name DealExtraDamage

@export var damage: int

func Condition(game_manager: Node2D, entity: Node2D) -> bool:
	return true
