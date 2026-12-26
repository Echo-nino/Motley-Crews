extends Ability
class_name TakeExtraDamage

@export var from_type: Array[damage_type_class.damage_types]
@export var amount: int

func Condition(entity: Node2D) -> bool:
	return true
