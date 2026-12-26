extends Node2D

@export var data: Character
var current_life: int

var is_movement_frozen: bool = false
var turns_until_unfrozen: int = 0
		
var moved_this_turn: bool = false



var current_coords: Vector2i = Vector2i(-1, -1)
var cell_distances: Dictionary[Vector2i, int]
var move_distances: Dictionary[Vector2i, int]:
	set(value):
		if is_movement_frozen:
			move_distances = {}
		else:
			move_distances = value
		highlight_move_distances.clear()
		for i in move_distances:
			if i != current_coords:
				highlight_move_distances.get_or_add(i, value[i])
var highlight_move_distances: Dictionary[Vector2i, int]
var attack_distances: Dictionary[Vector2i, int]:
	set(value):
		attack_distances = value
		highlight_attack_distances.clear()
		for i in value:
			if i != current_coords:
				highlight_attack_distances.get_or_add(i, value[i])
var highlight_attack_distances: Dictionary[Vector2i, int]

var is_player_one: bool
var is_dead: bool = false
signal death(coords: Vector2i, node: Node2D)



func Instantiate(char_data: Character, char_current_coords: Vector2i, life: int, player_one: bool):
	data = char_data
	$Sprite2D.texture = data.sprite
	$Sprite2D.scale = data.node_size#testing
	current_life = life
	$Label.text = str(current_life)
	is_player_one = player_one
	
	current_coords = char_current_coords

func Damage(damage: int, type: damage_type_class.damage_types):
	var extra_damage: int = 0
	for i in data.abilitys:
		if i is TakeExtraDamage:
			if i.Condition(self):
				for t in i.from_type:
					if t == type:
						extra_damage += i.amount
	var final_damage = damage + extra_damage
	
	current_life -= final_damage
	$Label.text = str(current_life)
	if current_life <= 0:
		death.emit(current_coords, self)
		
func Heal(_life: int):
	current_life += _life
	$Label.text = str(current_life)
	
func FreezeForTurns(number_of_turns: int):
	#print_debug("freeze for: "+str(number_of_turns)+" turns")
	is_movement_frozen = true
	turns_until_unfrozen = number_of_turns
	
func StepUnfreezing():
	if turns_until_unfrozen <= 0:
		#print_debug("unfreeze")
		is_movement_frozen = false
	if turns_until_unfrozen > 0:
		
		turns_until_unfrozen -= 1
		#print_debug("turns_until_unfrozen: "+ str(turns_until_unfrozen))
	
	
	
func TurnChanged(_is_player_one: bool):
	#print_debug("entity's team: "+str(is_player_one))
	#print_debug("changing to: "+str(_is_player_one)+" turn")
	if _is_player_one == is_player_one:
		StepUnfreezing()
		
	moved_this_turn = false
	
	
