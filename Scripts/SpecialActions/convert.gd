extends SpecialAction
class_name Convert

@export var min_life_to_convert: int = 2

func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	if !game_manager.occupied_cells.has(coords):
		return false
		
	if game_manager.all_entitys[coords].is_player_one == entity.is_player_one:
		return false
		
	var attack_distances = entity.data.CellDistanceFromCoords(entity.current_coords, game_manager.game_board, game_manager.occupied_cells, entity.data.attack_type, false, true)
	var array: Array[Vector2i] = []
	for i in attack_distances:
		if attack_distances[i] <= entity.data.reach:
			array.append(i)
		
	if !array.has(coords):
		return false
		
	if game_manager.all_entitys[coords].current_life > min_life_to_convert:
		return false
		
	return true

func Action(game_manager: Node2D, entity: Node2D, card: Control):
	if UsedThisGame(game_manager, entity, card):
		return
		
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.game_state = game_manager.game_states.choosing_special_action_coords
	
	var attack_distances = entity.data.CellDistanceFromCoords(entity.current_coords, game_manager.game_board, game_manager.occupied_cells, entity.data.attack_type, false, true)
	var array: Array[Vector2i] = []
	for i in attack_distances:
		if ValidCoords(i, game_manager, entity) == true:
		#if attack_distances[i] <= entity.data.reach:
			#if game_manager.occupied_cells.has(i):
				#if game_manager.all_entitys[i].is_player_one != entity.is_player_one:
					array.append(i)
	
	
	print_debug(attack_distances)
	print_debug(array)
	#game_manager.highlight_tilemap.HighLightAtCoords(in_range_distances, highlight_data.HighlightColor.green, 1)
	game_manager.highlight_tilemap.HighLightAtCoords(array, highlight_data.HighlightColor.red, 2)

	var mouse_coords = await game_manager.special_action_coords
	if mouse_coords == Vector2i(-1, -1):
		CancelSpecialAction(game_manager)
		return
	game_manager.game_state = game_manager.game_states.performing_actions
	
	var data = game_manager.all_entitys[mouse_coords].data
	var life = game_manager.all_entitys[mouse_coords].current_life
	var starting_is_player_one
	for i in game_manager.hand_manager.all_cards:
		if i.character_node == game_manager.all_entitys[mouse_coords]:
			starting_is_player_one = card.starting_is_player_one
	
	game_manager.FreeCharacter(mouse_coords, game_manager.all_entitys[mouse_coords])
	
	game_manager.hand_manager.InstantiateCard(data, mouse_coords, life, entity.is_player_one, starting_is_player_one)
	
	#game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.has_piece_actioned = true
