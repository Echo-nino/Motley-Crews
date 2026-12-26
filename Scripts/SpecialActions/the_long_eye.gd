extends SpecialAction
class_name TheLongEye

@export var attack_range: int = 99
@export var damage: int

func ValidCoords(coords: Vector2i, game_manager: Node2D, entity: Node2D) -> bool:
	if !game_manager.occupied_cells.has(coords):
		return false
	if coords == entity.current_coords:
		return false
	return true

func Action(game_manager: Node2D, entity: Node2D, card: Control):
	if UsedThisGame(game_manager, entity, card):
		return
	
		
	game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	var current_coords = entity.current_coords
	game_manager.game_state = game_manager.game_states.choosing_special_action_coords
	
	var move_distances = entity.data.DistancesWithDirections(current_coords, game_manager.game_board, game_manager.occupied_cells, entity.data.direction_types.Queen, false, false)
	var in_range_distances: Array[Vector2i] = []
	var coords_to_damage: Array[Vector2i]
	for i in move_distances:
		if move_distances[i] <= attack_range:
			if game_manager.AreCoordsOnTerrain(i):
				if !entity.current_coords == i:
					if !game_manager.occupied_cells.has(i):
						in_range_distances.append(i)
					else:
						coords_to_damage.append(i)
	
	
	#game_manager.highlight_tilemap.HighLightAtCoords(in_range_distances, highlight_data.HighlightColor.green, 1)
	game_manager.highlight_tilemap.HighLightAtCoords(coords_to_damage, highlight_data.HighlightColor.red, 2)

	var mouse_coords = await game_manager.special_action_coords
	if mouse_coords == Vector2i(-1, -1):
		CancelSpecialAction(game_manager)
		return
	game_manager.game_state = game_manager.game_states.performing_actions
	
	#print_debug("current_coords: "+str(current_coords))
	#var path = entity.data.PathfindToCoords(current_coords, mouse_coords, move_distances)
	#game_manager.MoveEntityToCoords(entity, path)
	
	
	
	
	game_manager.all_entitys[mouse_coords].Damage(damage, DamageTypes.damage_types.Knight)
			
	#game_manager.highlight_tilemap.StopHighLightWithID(1)
	game_manager.highlight_tilemap.StopHighLightWithID(2)
	
	game_manager.has_piece_actioned = true
