extends SpecialAction
class_name AreaDamage

@export var damage: int

func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	var attack_distances = entity.data.CellDistanceFromCoords(entity.current_coords, game_manager.game_board, game_manager.occupied_cells, entity.data.attack_type, false, true)
	var array: Array[Vector2i] = []
	for i in attack_distances:
		if attack_distances[i] <= entity.data.reach:
			array.append(i)
		
	if !array.has(coords):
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
	
	#print_debug("current_coords: "+str(current_coords))
	#var path = entity.data.PathfindToCoords(current_coords, mouse_coords, move_distances)
	#game_manager.MoveEntityToCoords(entity, path)
	
	
	
	if game_manager.all_entitys.has(mouse_coords):
		game_manager.all_entitys[mouse_coords].Damage(damage, DamageTypes.damage_types.BlackMage)
	var dir = entity.data.enum_to_direction[Character.direction_types.Queen]
	for i in dir:
		if game_manager.all_entitys.has(mouse_coords+i):
			game_manager.all_entitys[mouse_coords+i].Damage(damage, DamageTypes.damage_types.BlackMage)
			
	#game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.has_piece_actioned = true
