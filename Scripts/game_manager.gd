extends Node2D

enum game_states{
	selecting_character,
	choosing_special_action_coords,
	choosing_actions,
	performing_actions,
	changing_turns
}
@export var game_state: game_states = game_states.selecting_character:
	set(value):
		game_state_label.text = "Game State: "+str(game_states.keys()[value])
		game_state = value
		if value == game_states.changing_turns:
			ChangeTurn()

@export var is_player_one_turn: bool = true:
	set(value):
		turn_label.text = "Player Turn: "+str(value)
		
		is_player_one_turn = value
signal turn_changed(is_player_one: bool)

@export var has_piece_moved:bool = false:
	set(value):
		print_debug("has_piece_moved")
		has_moved_label.text = "Has Moved: "+str(value)
		has_piece_moved = value

@export var has_piece_actioned: bool = false:
	set(value):
		print_debug("has_piece_actioned")
		has_actioned_label.text = "Has Actioned: "+str(value)
		if value:
			hand_manager.DisableSpecialActionButtons(is_player_one_turn)
		
		has_piece_actioned = value
		CheckGameState()
	#set(value):
		#if value == true:
			#has_piece_moved = true
#@export var starting_characters: Dictionary[Vector2i, character]
#@export var starting_player_one_characters: Dictionary[Vector2i, Character]
#@export var starting_player_two_characters: Dictionary[Vector2i, Character]
@export var character_scene: PackedScene
#@export var card_scene: PackedScene

#@export var one_hand_node: Control
#@export var two_hand_node: Control
#var all_cards: Array[Control]
@export var hand_manager: Control

@export var game_board: TileMapLayer
@export var highlight_tilemap: TileMapLayer

@onready var all_entitys: Dictionary[Vector2i, Node2D]
signal win_signal(is_one: bool)
var one_dead_pieces: Array[Character]
var two_dead_pieces: Array[Character]

var occupied_cells: Dictionary[Vector2i, Node2D]:
	get:
		return all_entitys

var current_target_entity: Node2D = null

var current_target_coords: Vector2i = Vector2i(-1, -1)

signal special_action_coords(coords: Vector2i)
var performing_special_action: SpecialAction
var entity_performing_special_action: Node2D

@export var win_label: Label
var one_starting_number_of_pieces: int
var two_starting_number_of_pieces: int

@export_category("Debug")

@export var game_state_label: Label
@export var turn_label: Label
@export var one_win_label: Label
@export var has_moved_label: Label
@export var has_actioned_label: Label

func _enter_tree() -> void:
	GameGlobal.game_scene_manager = self
	hand_manager.game_manager = self
	hand_manager.highlight_controller = highlight_tilemap
	hand_manager.InstantiateCards(GameGlobal.player_one_cards, GameGlobal.player_two_cards)
	hand_manager.DisableSpecialActionButtons(!is_player_one_turn)
	hand_manager.EnableSpecialActionButtons(is_player_one_turn)
	one_starting_number_of_pieces = GameGlobal.player_one_cards.size()
	two_starting_number_of_pieces = GameGlobal.player_two_cards.size()

#
func InstantiateCharacter(character: Character, coords: Vector2i, life: int, player_one: bool) -> Node2D:
	#this is duplicate code but i don't care!
	#instantiate all player one characters
	
	var a = character_scene.instantiate()
	add_child(a)
				
	a.position = game_board.map_to_local(coords)
	a.Instantiate(character, coords, life, player_one)
	a.death.connect(KillCharacter)
	turn_changed.connect(a.TurnChanged)
	all_entitys.get_or_add(coords, a)
	return a
		
func CheckGameState():
	#if has_piece_actioned == true && has_piece_moved == true:
		##game_state = game_states.performing_actions
		#game_state = game_states.changing_turns
	print_debug("TESTTYYYY")
	WinCondition()
		
func WinCondition():
	var one_entitys: Dictionary[Vector2i, Node2D]
	var two_entitys: Dictionary[Vector2i, Node2D]
	var one_win: bool = false
	var two_win: bool = false
	
	
	
	for i in all_entitys:
		if all_entitys[i].is_player_one:
			one_entitys.get_or_add(i, all_entitys[i])
		else:
			two_entitys.get_or_add(i, all_entitys[i])
	
	print_debug(one_starting_number_of_pieces)
	print_debug(one_dead_pieces.size())
	print_debug(two_starting_number_of_pieces)
	print_debug(two_dead_pieces.size())
			
	#No more controlled pieces
	if one_entitys.size() <= 0:
		two_win = true
	elif two_entitys.size() <= 0:
		one_win = true
		print_debug("test1")
	
	if one_starting_number_of_pieces == 1:
		if one_dead_pieces.size() == one_starting_number_of_pieces:
			two_win = true
	elif one_starting_number_of_pieces > 1:
		if one_dead_pieces.size() >= one_starting_number_of_pieces-1:
			two_win = true
	if two_starting_number_of_pieces == 1:
		if two_dead_pieces.size() == two_starting_number_of_pieces:
			one_win = true
			print_debug("test2")
	elif two_starting_number_of_pieces > 1:
		if two_dead_pieces.size() >= two_starting_number_of_pieces-1:
			one_win = true
			print_debug("test3")
			
			
	#if two_entitys.size() == 1:
		#if one_captured_pieces.size() >= two_entitys.size():
			#one_win = true
	#elif two_entitys.size() >= 1:
		#if one_captured_pieces.size() >= two_entitys.size()-1:
			#one_win = true
	#elif one_entitys.size() == 1:
		#if two_captured_pieces.size() >= one_entitys.size():
			#two_win = true
	#elif one_entitys.size() >= 1:
		#if two_captured_pieces.size() >= one_entitys.size()-1:
			#two_win = true
		#
		#
	#if one_captured_pieces.size() >= two_entitys.size()-1 && two_entitys.size() != 1:
		#one_win = true
	#elif two_captured_pieces.size() >= one_entitys.size()-1 && one_entitys.size() != 1:
		#two_win = true
			
	#var all_one_dead: bool = true
	#for j in one_entitys:
		#if j != Vector2i(-1, -1):
			#all_one_dead = false
	#if all_one_dead == true:
		#two_win = true
	#
	#var all_two_dead: bool = true
	#for j in two_entitys:
		#if j != Vector2i(-1, -1):
			#all_two_dead = false
	#if all_two_dead == true:
		#one_win = true
		
	if one_win:
		win_signal.emit(true)
	elif two_win:
		win_signal.emit(false)
		
func _on_win_signal(is_one: bool):
	if is_one:
		win_label.text = "Player One has Won!"
	else:
		win_label.text = "Player Two has Won!"

func ChangeTurn():
	
	highlight_tilemap.StopHighLightWithID(1)
	highlight_tilemap.StopHighLightWithID(2)
	
	has_piece_actioned = false
	has_piece_moved = false
	
	CancelSpecialAction()
	
	is_player_one_turn = !is_player_one_turn
	game_state = game_states.selecting_character
	
	hand_manager.DisableSpecialActionButtons(!is_player_one_turn)
	hand_manager.EnableSpecialActionButtons(is_player_one_turn)
	
	
	CheckGameState()
	
	turn_changed.emit(is_player_one_turn)
	

func _process(_delta: float) -> void:
	
	GameInput(GetTargetCoords())
	#if Input.is_action_just_pressed("Secondary Input"):
		#ChangeTurn()
	#CheckGameState()
	
		
func GameInput(target_coords: Vector2i):
	
	
	if current_target_coords != target_coords:
		current_target_coords = target_coords
		#print_debug(current_target_coords)
	
	
	#HighLightBasedOnCoords(target_coords)
	
	if Input.is_action_just_pressed("Primary Input"):
		if game_state == game_states.choosing_special_action_coords:
			if performing_special_action.ValidCoords(target_coords, self, entity_performing_special_action):
				special_action_coords.emit(target_coords)
				return
		
		if game_state == game_states.selecting_character:
			var selected = AttemptSelectEntityAtCoords(target_coords)
			print_debug(selected)
			if selected == "SUCCESS":
				
				#current_target_entity.attack_cell_distances = current_target_entity.entity_data.CellDistanceFromCoords(current_target_entity.current_coords, terrain_tile_map_layer, empty_array)
				
				#distance of all cells
				var cell_distances = current_target_entity.data.CellDistanceFromCoords(current_target_entity.current_coords, game_board, occupied_cells, current_target_entity.data.direction_types.Normal, false, true)
				var move_distances = current_target_entity.data.MoveDistanceFromCoords(current_target_entity.current_coords, game_board, occupied_cells, current_target_entity.data.movement_type)
				var attack_distances = current_target_entity.data.AttackDistanceFromCoords(current_target_entity.current_coords, game_board, occupied_cells, current_target_entity.data.attack_type)
				
				current_target_entity.cell_distances = cell_distances
				current_target_entity.move_distances = move_distances
				current_target_entity.attack_distances = attack_distances
				
				#print_debug(move_distances)
				#distance of all cells with attackable entitys
				#var all_attackable_cells = current_target_entity.entity_data.CellDistanceFromCoords(current_target_entity.current_coords, game_board, empty_array, current_target_entity.data.attack_type)
				#var cells_with_attackable_entitys: Dictionary[Vector2i, int]
				#for i in all_attackable_cells :
					#for j in all_entitys:
						#if i == j:
							#cells_with_attackable_entitys.get_or_add(i, all_attackable_cells[i])
				#current_target_entity.attack_cell_distances = cells_with_attackable_entitys
				
				#distance of all cells able to be moved to
				#var cells_to_avoid: Array[Vector2i] = all_entitys.keys()
				#current_target_entity.movement_cell_distances = current_target_entity.entity_data.CellDistanceFromCoords(current_target_entity.current_coords, game_board, cells_to_avoid, current_target_entity.entity_data.movement_type)
				#
				
				game_state = game_states.choosing_actions
				
				#highlight Movement Options
				if !has_piece_moved:
					highlight_tilemap.HighLightAllCoordsWithinRange(current_target_entity.current_coords, current_target_entity.highlight_move_distances, 1, highlight_data.HighlightColor.green)
				#highlight Attack Options
				if !has_piece_actioned:
					highlight_tilemap.HighLightAllCoordsWithinRange(current_target_entity.current_coords, current_target_entity.highlight_attack_distances, 2, highlight_data.HighlightColor.red)
				
				
		elif game_state == game_states.choosing_actions:
			var action_results: String = "FAILURE"
			
			
					
			
			
			if action_results == "FAILURE":
				if has_piece_moved == false:
					action_results = AttemptMoveEntityToCoords(current_target_entity, target_coords)
			if action_results == "FAILURE":
				if has_piece_actioned == false:
					action_results = AttemptAttackEntityAtCoords(current_target_entity, target_coords)
				
			##if using an action on the character using the action
			#if action_results == "FAILURE":
				#if current_target_entity.current_coords == target_coords:
					#game_state = game_states.selecting_character
					#action_results = "SUCCESS"
					#print_debug("current_target_coords: "+str(current_target_entity.current_coords))
					#
			if action_results == "SUCCESS":
				game_state = game_states.selecting_character
				highlight_tilemap.StopHighLightWithID(1)
				highlight_tilemap.StopHighLightWithID(2)
				
			print_debug(action_results)
	
func UpdateEntityCoords(entity: Node2D, new_coords: Vector2i):
	var old_coords = entity.current_coords
	if old_coords != Vector2i(-1, -1):
		all_entitys.erase(old_coords)
	all_entitys.get_or_add(new_coords, entity)
	
	entity.current_coords = new_coords
	entity.cell_distances.clear()
	
	print_debug("move: "+entity.data.name+" to: "+str(new_coords))

func AttemptMoveEntityToCoords(entity: Node2D, target_coords: Vector2i) -> String:
	##if coord are not on terrain
	#if AreCoordsOnTerrain(target_coords) == "FAILURE":
		#return "FAILURE"
	#if target_coords has an entity
	
	if entity.is_movement_frozen:
		return "FAILURE"
	
	if occupied_cells.has(target_coords):
		return "FAILURE"
		
	if !entity.move_distances.has(target_coords):
		return "FAILURE"
		
	#if entity.current_coords == target_coords:
		#return "FAILURE"
	#get path
	#var cells_to_avoid: Array[Vector2i] = all_entitys.keys()
	#var cell_distances_movement = entity.entity_data.CellDistanceFromCoords(entity.current_coords, terrain_tile_map_layer, cells_to_avoid)
	
	var move_distances = entity.move_distances
	move_distances.get_or_add(entity.current_coords, 0)
	
	var path = entity.data.PathfindToCoords(entity.current_coords, target_coords, entity.move_distances)
	#target_coords too far away
	if path.size() > entity.data.move:
		return "FAILURE"
	
	#No path to target
	if path.size() == 0:
		return "FAILURE"
	
	MoveEntityToCoords(entity, path)
	return "SUCCESS"
	
func MoveEntityToCoords(entity: Node2D, path: Array[Vector2i]):
	
	has_piece_moved = true
	entity.moved_this_turn = true
	
	#var path = entity.entity_data.PathfindToCoords(entity.current_coords, target_coords, entity.cell_distances)
	#print_debug("cell_distances: "+str(entity.cell_distances))
	#print_debug("path: "+str(path))
	var current_entity_coords = entity.current_coords
	var target_entity_coords = current_entity_coords
	for cell in path:
		target_entity_coords += cell
	
	UpdateEntityCoords(entity, target_entity_coords)
	
	
	var next_cell_coords = current_entity_coords
	for cell in path:
		
		var current_cell_coords = next_cell_coords
		#entity.position = terrain_tile_map_layer.map_to_local(temp_current_entity_coords+cell)
		next_cell_coords += cell
		
		#var target_coords_x = Vector2i(target_entity_coords.x, premove_entity_coords.y)
		var target_coords = Vector2i(next_cell_coords.x, next_cell_coords.y)
		
		#var target_pos_x = terrain_tile_map_layer.map_to_local(target_coords_x)
		var target_pos = game_board.map_to_local(target_coords)
		
		#var target_pos_x_distance = (premove_entity_coords-target_coords_x).length()
		var target_pos_distance = (current_cell_coords-target_coords).length()
		
		#print_debug(target_pos_x_distance)
		print_debug(target_pos_distance)
		entity.position = target_pos
		
		#var tween = get_tree().create_tween()
		
		#tween.tween_property(entity, "position", target_pos_x, 0.1*target_pos_x_distance)
		#await tween.tween_property(entity, "position", target_pos, 0.3*target_pos_distance).finished
		
func AttemptAttackEntityAtCoords(entity: Node2D, target_coords: Vector2i) -> String:
	#if there is not an entity
	if !all_entitys.has(target_coords):
		return "FAILURE"
	
	#if targeting itself(might change this idk)
	if target_coords == entity.current_coords:
		return "FAILURE"
		
	#if entity is not in attack_distances
	if !entity.attack_distances.has(target_coords):
		return "FAILURE"
		
	##if outside reach
	#if entity.attack_distances[target_coords] > entity.data.reach:
		#return "FAILURE"
		
	#check if the cell is occupied
	if !occupied_cells.has(target_coords):
		return "FAILURE"
		
	#if on same team
	if entity.is_player_one == all_entitys[target_coords].is_player_one:
		return "FAILURE"
	
	AttackEntityAtCoords(entity, target_coords)
	return "SUCCESS"
	
func AttackEntityAtCoords(entity: Node2D, target_coords: Vector2i):
	
	
	var entity_to_attack = all_entitys[target_coords]
	
	var attack_damage: int = entity.data.attack
	
	for i in entity.data.abilitys:
		if i is DealExtraDamage:
			if i.Condition(self, entity):
				attack_damage += i.damage
	
	entity_to_attack.Damage(attack_damage, entity.data.damage_type)
	
	has_piece_actioned = true
	has_piece_moved = true
	
func PerformSpecialAction(entity: Vector2i, action: SpecialAction, card: Control):
	if has_piece_actioned:
		return
	action.Action(self, all_entitys[entity], card)
	performing_special_action = action
	entity_performing_special_action = all_entitys[entity]
	
func CancelSpecialAction():
	if game_state == game_states.choosing_special_action_coords:
		special_action_coords.emit(Vector2i(-1, -1))
	
		
func AreCoordsValidEntityCoords(target_coords: Vector2i) -> String:
	if AreCoordsOnTerrain(target_coords) == "FAILURE":
		return "FAILURE"
	if game_board.get_cell_tile_data(target_coords).get_custom_data("Wall"):
		return "FAILURE"
	if occupied_cells.has(target_coords):
		return "FAILURE"
	return "SUCCESS"
					
func AreCoordsOnTerrain(target_coords: Vector2i) -> String:
	var cells = game_board.get_used_cells()
	#print_debug("cells: "+str(cells))
	#print_debug("target_coords: "+str(target_coords))
	for i in cells:
		if target_coords == i:
			#print_debug(i)
			return "SUCCESS"
	return "FAILURE"
#return coords of the mouse on terrain
func GetTargetCoords() -> Vector2i:
	var mouse_position = get_global_mouse_position()
	var local_mouse_pos = game_board.to_local(mouse_position)
	var target_coords = game_board.local_to_map(local_mouse_pos)
	
	#Check if target_coords is a valid coord on terrain
	var result = AreCoordsOnTerrain(target_coords)
	if result == "SUCCESS":
		return target_coords
	#Vector2i(-1, -1) represents null
	return Vector2i(-1, -1)

func AttemptSelectEntityAtCoords(target_coords: Vector2i) -> String:
	for i in all_entitys:
		if target_coords == i:
			if is_player_one_turn == all_entitys[i].is_player_one:
				if game_board.get_used_cells().has(target_coords):
					current_target_entity = all_entitys[i]
					return "SUCCESS"
	return "FAILURE"
	
func FreeCharacter(coords: Vector2i, node: Node2D):
	hand_manager.FreeCard(node, node.is_player_one)
	
	all_entitys.erase(coords)
	#all_entitys.get_or_add(Vector2i(-1, -1), node)
	
	node.queue_free()
	
func KillCharacter(coords: Vector2i, node: Node2D):
	node.is_dead = true
	
	for i in hand_manager.one_hand_node.get_children():
		if i.character_node == node:
			#if i.starting_is_player_one == starting_is_player_one:
			if i.starting_is_player_one:
				one_dead_pieces.append(node.data)
			else:
				two_dead_pieces.append(node.data)
	for i in hand_manager.two_hand_node.get_children():
		if i.character_node == node:
			#if i.starting_is_player_one == starting_is_player_one:
			if i.starting_is_player_one:
				one_dead_pieces.append(node.data)
			else:
				two_dead_pieces.append(node.data)
	
	#hand_manager.FreeCard(node.data, node.is_player_one)
	hand_manager.SetDeadCard(node, node.is_player_one)
	
	
	
	#if node.is_player_one:
		#one_dead_pieces.append(node.data)
		#
	#else:
		#two_dead_pieces.append(node.data)
		
		
	
	all_entitys.erase(coords)
	#all_entitys.get_or_add(Vector2i(-1, -1), node)
	
	node.queue_free()
	
	#node.visible = false
	#node.position = game_board.map_to_local(Vector2i(-1, -1))
	
	
func AnimateCharacter(coords: Vector2i, card: Control, life: int, is_player_one: bool):
	#print_debug("test!")
	##var node = hand_manager.InstantiateCard(data, coords, life, is_player_one, starting_is_player_one)
	#var node = InstantiateCharacter(data, coords, life, is_player_one)
	#
	##all_entitys.get_or_add(coords, node)
	#
	#if node.starting_is_player_one:
		#one_dead_pieces.erase(data)
	#else:
		#two_dead_pieces.erase(data)
	#hand_manager.RemoveDeadCard(data, is_player_one)
	#
	#if is_player_one:
		#for i in hand_manager.one_hand_node.get_children():
			#if i.data == data:
				#if i.character_node == all_entitys[coords]:
					#i.character_node = node
	#else:
		#for i in hand_manager.two_hand_node.get_children():
			#if i.data == data:
				#if i.character_node == all_entitys[coords]:
					#i.character_node = node
					
	hand_manager.RemoveDeadCard(card, coords, life, is_player_one)
	if card.starting_is_player_one:
		one_dead_pieces.erase(card.data)
	else:
		two_dead_pieces.erase(card.data)
				

	
