extends SpecialAction
class_name AnimateDead

@export var damage_to_animate: int = 1
@export var life_to_animate: int = 2

func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	#if game_manager.occupied_cells.has(coords):
		#return false
	if entity.is_player_one:
		if !GameGlobal.one_place_area.has(coords):
			return false
	else:
		if !GameGlobal.two_place_area.has(coords):
			return false
	return true
	


func Action(game_manager: Node2D, entity: Node2D, card: Control):
	if UsedThisGame(game_manager, entity, card):
		return
	
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.game_state = game_manager.game_states.choosing_special_action_coords
	
	
	
	var value = await game_manager.hand_manager.captured_piece_clicked
	print_debug(value)
	var card_to_animate: Control = value[0]
	var is_player_one: bool = value[1]
	if is_player_one != entity.is_player_one:
		CancelSpecialAction(game_manager)
		return
		
	var cells = game_manager.game_board.get_used_cells()
	var array: Array[Vector2i]
	for i in cells:
		if ValidCoords(i, game_manager, entity):
			array.append(i)
	game_manager.highlight_tilemap.HighLightAtCoords(array, highlight_data.HighlightColor.red, 2)

			
	var mouse_coords = await game_manager.special_action_coords
	if mouse_coords == Vector2i(-1, -1):
		CancelSpecialAction(game_manager)
		return
		
	
	
	
			
	
	
	entity.Damage(damage_to_animate, damage_type_class.damage_types.BlackMage)
	
	if life_to_animate <= 0:
		game_manager.AnimateCharacter(mouse_coords, card_to_animate, entity.data.life, entity.is_player_one)
	else:
		game_manager.AnimateCharacter(mouse_coords, card_to_animate, life_to_animate, entity.is_player_one)
	
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.has_piece_actioned = true
