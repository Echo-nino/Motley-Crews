extends DealExtraDamage
class_name CarefulAim

func Condition(game_manager: Node2D, entity: Node2D) -> bool:
	if entity.moved_this_turn:
		return false
	return true
