extends Node2D

@export var card_scene: PackedScene
@export var one_hand_node: HBoxContainer
@export var two_hand_node: HBoxContainer
var all_cards: Array[Control]
var unplaced_cards: Array[Control]
var one_unplaced_cards: Array[Control]
var two_unplaced_cards: Array[Control]

@export var display_card: Control
var displayed_card: Control
var mouse_is_over_card: Control

enum states{
	selecting_card,
	selecting_coords
}
var current_state: states = states.selecting_card

#enum turn{
	#one,
	#two
#}
#var current_turn: turn = turn.one

@export var highlight_manager: TileMapLayer
@export var board: TileMapLayer

@export var one_place_area: Array[Vector2i]
var one_place_area_boundaries: Array[Vector2i] = [Vector2i(0, -1), Vector2i(7, 0)]

@export var two_place_area: Array[Vector2i]
var two_place_area_boundaries: Array[Vector2i] = [Vector2i(0, -7), Vector2i(7, -6)]

var selected_character_coords: Dictionary[Character, Vector2i]
var player_one_selected_character_coords: Dictionary[Character, Vector2i]
var player_two_selected_character_coords: Dictionary[Character, Vector2i]


var character_node_scene: PackedScene = preload("res://Scenes/character_node_display.tscn")

func _ready() -> void:
	for x in one_place_area_boundaries[1].x - one_place_area_boundaries[0].x+1:
		for y in one_place_area_boundaries[1].y - one_place_area_boundaries[0].y+1:
			print_debug(Vector2i(one_place_area_boundaries[0].x+x, one_place_area_boundaries[1].y-y))
			one_place_area.append(Vector2i(one_place_area_boundaries[0].x+x, one_place_area_boundaries[1].y-y))
	for x in two_place_area_boundaries[1].x - two_place_area_boundaries[0].x+1:
		for y in two_place_area_boundaries[1].y - two_place_area_boundaries[0].y+1:
			print_debug(Vector2i(two_place_area_boundaries[0].x+x, two_place_area_boundaries[1].y-y))
			two_place_area.append(Vector2i(two_place_area_boundaries[0].x+x, two_place_area_boundaries[1].y-y))
			
	InstantiateCards(GameGlobal.player_one_cards, GameGlobal.player_two_cards)
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Primary Input") && mouse_is_over_card != null:
		#if mouse_is_over_card.get_parent() == one_hand_node && current_turn == turn.one || mouse_is_over_card.get_parent() == two_hand_node && current_turn == turn.two:
		DisplayCard(mouse_is_over_card)
		
	if current_state == states.selecting_coords:
		var mouse_tile_coords = highlight_manager.local_to_map(get_local_mouse_position())
		if board.get_used_cells().has(mouse_tile_coords):
			
			if !selected_character_coords.values().has(mouse_tile_coords):
				if one_unplaced_cards.has(displayed_card) && one_place_area.has(mouse_tile_coords) || two_unplaced_cards.has(displayed_card) && two_place_area.has(mouse_tile_coords):
					HighlightTile(mouse_tile_coords, highlight_data.HighlightColor.green)
					if Input.is_action_just_pressed("Primary Input"):
						SelectCoords(displayed_card, mouse_tile_coords)
						
				else:
					HighlightTile(mouse_tile_coords, highlight_data.HighlightColor.red)
			else:
				HighlightTile(mouse_tile_coords, highlight_data.HighlightColor.red)
	else:
		highlight_manager.StopHighLightWithID(3)
		
func StartGame(character_one_coords: Dictionary[Character,Vector2i], character_two_coords: Dictionary[Character,Vector2i]):
	GameGlobal.change_game_scene(character_one_coords, character_two_coords)

func SelectCoords(card: Control, coords: Vector2i):
	
	EndDisplayCard(card)
	HideCard(card)
	SetCharacterOnTile(card, highlight_manager.map_to_local(coords))
	
	
	current_state = states.selecting_card
	
	selected_character_coords.get_or_add(card.data, coords)
	if one_unplaced_cards.has(card):
		player_one_selected_character_coords.get_or_add(card.data, coords)
	elif two_unplaced_cards.has(card):
		player_two_selected_character_coords.get_or_add(card.data, coords)
		
	unplaced_cards.erase(card)
	if one_unplaced_cards.has(card):
		one_unplaced_cards.erase(card)
	elif two_unplaced_cards.has(card):
		two_unplaced_cards.erase(card)
		
	
	
	#ChangeTurn()
	
func SetCharacterOnTile(card: Control, coords: Vector2i):
	var a = character_node_scene.instantiate()
	add_child(a)
	a.global_position = coords
	a.Instantiate(card.data, coords)
	print_debug(a.scale)
	
	
	
			
		
func HighlightTile(mouse_tile_coords: Vector2i, color: highlight_data.HighlightColor):
		var tile_array: Array[Vector2i] = [mouse_tile_coords]
		highlight_manager.HighLightAtCoords(tile_array, color, 3)

func InstantiateCards(one_cards: Dictionary[Character, Vector2i], two_cards: Dictionary[Character, Vector2i]):
	for i in one_cards:
		var card = card_scene.instantiate()
		one_hand_node.add_child(card)
		all_cards.append(card)
		unplaced_cards.append(card)
		one_unplaced_cards.append(card)
		card.SetData(null, i, i.life)
		
		card.mouse_entered.connect(mouse_entered_card.bind(card))
		card.mouse_exited.connect(mouse_exited_card.bind(card))
		
	for i in two_cards:
		var card = card_scene.instantiate()
		two_hand_node.add_child(card)
		all_cards.append(card)
		unplaced_cards.append(card)
		two_unplaced_cards.append(card)
		card.SetData(null, i, i.life)
		
		card.mouse_entered.connect(mouse_entered_card.bind(card))
		card.mouse_exited.connect(mouse_exited_card.bind(card))

func mouse_entered_card(card: Control):
	mouse_is_over_card = card
	
func mouse_exited_card(card: Control):
	if mouse_is_over_card == card:
		mouse_is_over_card = null

func DisplayCard(card: Control):
	if displayed_card != null:
		EndDisplayCard(displayed_card)
	
	card.modulate.a = 0
	
	display_card.SetData(null, card.data, card.data.life)
	display_card.position = card.global_position + Vector2(0, -16)
	display_card.visible = true
	
	displayed_card = card
	current_state = states.selecting_coords
	
func EndDisplayCard(card: Control):
	display_card.visible = false
	
	card.modulate.a = 1
	
	displayed_card = null

func HideCard(card: Control):
	card.modulate.a = 0
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE

#func ChangeTurn():
	#if current_turn == turn.one:
			#current_turn = turn.two
	#elif current_turn == turn.two:
			#current_turn = turn.one
			#
	#if unplaced_cards.size() <= 0:
		#StartGame(player_one_selected_character_coords, player_two_selected_character_coords)
		#return
				#
			#
	#if current_turn == turn.one:
		#if one_unplaced_cards.size() <= 0:
			#print_debug("1"+str(one_unplaced_cards))
			#ChangeTurn()
	#elif current_turn == turn.two:
		#if two_unplaced_cards.size() <= 0:
			#print_debug("2"+str(two_unplaced_cards))
			#ChangeTurn()


func _on_button_pressed() -> void:
	if one_unplaced_cards.size() <= 0 && two_unplaced_cards.size() <= 0:
		StartGame(player_one_selected_character_coords, player_two_selected_character_coords)
