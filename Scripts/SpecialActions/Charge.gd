extends SpecialAction
class_name Charge

@export var move_range: int
@export var damage: int

func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	
	if !game_manager.game_board.get_used_cells().has(coords):
		return false
	if game_manager.game_board.get_cell_tile_data(coords).get_custom_data("Wall"):
		return false
	if game_manager.occupied_cells.has(coords):
		return false
	return true

func Action(game_manager: Node2D, entity: Node2D, card: Control):
	
	if UsedThisGame(game_manager, entity, card):
		return
	
	if game_manager.has_piece_moved || entity.is_movement_frozen:
		return 
		
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	var current_coords = entity.current_coords
	game_manager.game_state = game_manager.game_states.choosing_special_action_coords
	
	var move_distances = entity.data.DistancesWithDirections(current_coords, game_manager.game_board, game_manager.occupied_cells, entity.data.direction_types.Normal, true, true)
	var in_range_distances: Array[Vector2i] = []
	var coords_to_damage: Array[Vector2i]
	for i in move_distances:
		if move_distances[i] <= move_range:
			if game_manager.AreCoordsOnTerrain(i):
				if !entity.current_coords == i:
					if !game_manager.occupied_cells.has(i):
						in_range_distances.append(i)
					else:
						coords_to_damage.append(i)
	
	
	game_manager.highlight_tilemap.HighLightAtCoords(in_range_distances, highlight_data.HighlightColor.green, 1)
	game_manager.highlight_tilemap.HighLightAtCoords(coords_to_damage, highlight_data.HighlightColor.red, 2)

	var mouse_coords = await game_manager.special_action_coords
	if mouse_coords == Vector2i(-1, -1):
		CancelSpecialAction(game_manager)
		return
	game_manager.game_state = game_manager.game_states.performing_actions
	
	print_debug("current_coords: "+str(current_coords))
	var path = entity.data.PathfindToCoords(current_coords, mouse_coords, move_distances)
	game_manager.MoveEntityToCoords(entity, path)
	
	
	
	var coords = current_coords
	for i in path:
		coords += i
		if coords_to_damage.has(coords):
			print_debug(coords)
			game_manager.all_entitys[coords].Damage(damage, DamageTypes.damage_types.Knight)
			
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.has_piece_actioned = true
	
