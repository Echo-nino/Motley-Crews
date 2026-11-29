extends Node2D

@export var card_scene: PackedScene
@export var hand_node: HBoxContainer
var all_cards: Array[Control]
var unplaced_cards: Array[Control]

@export var display_card: Control
var displayed_card: Control
var mouse_is_over_card: Control

enum states{
	selecting_card,
	selecting_coords
}
var current_state: states = states.selecting_card

@export var highlight_manager: TileMapLayer
@export var board: TileMapLayer

@export var place_area: Array[Vector2i]
var place_area_boundaries: Array[Vector2i] = [Vector2i(2, -6), Vector2i(6, -2)]

var selected_character_coords: Dictionary[Character, Vector2i]

var character_node_scene: PackedScene = preload("res://Scenes/character_node_display.tscn")

func _ready() -> void:
	for x in place_area_boundaries[1].x - place_area_boundaries[0].x+1:
		for y in place_area_boundaries[1].y - place_area_boundaries[0].y+1:
			print_debug(Vector2i(place_area_boundaries[0].x+x, place_area_boundaries[1].y-y))
			place_area.append(Vector2i(place_area_boundaries[0].x+x, place_area_boundaries[1].y-y))
			
	InstantiateCards(GameGlobal.player_cards)
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Primary Input") && mouse_is_over_card != null:
		DisplayCard(mouse_is_over_card)
		
	if current_state == states.selecting_coords:
		var mouse_tile_coords = highlight_manager.local_to_map(get_local_mouse_position())
		if board.get_used_cells().has(mouse_tile_coords):
			
			if place_area.has(mouse_tile_coords):
				HighlightTile(mouse_tile_coords, highlight_data.HighlightColor.green)
				if Input.is_action_just_pressed("Primary Input"):
					SelectCoords(displayed_card, mouse_tile_coords)
					
			else:
				HighlightTile(mouse_tile_coords, highlight_data.HighlightColor.red)
	else:
		highlight_manager.StopHighLightWithID(3)
		
func StartGame(character_coords: Dictionary[Character,Vector2i]):
	GameGlobal.change_game_scene(character_coords)

func SelectCoords(card: Control, coords: Vector2i):
	
	EndDisplayCard(card)
	HideCard(card)
	SetCharacterOnTile(card, highlight_manager.map_to_local(coords))
	unplaced_cards.erase(card)
	if unplaced_cards.size() <= 0:
		StartGame(selected_character_coords)
	
	current_state = states.selecting_card
	selected_character_coords.get_or_add(card.data, coords)
				
func SetCharacterOnTile(card: Control, coords: Vector2i):
	var a = character_node_scene.instantiate()
	add_child(a)
	a.global_position = coords
	a.Instantiate(card.data, coords)
	print_debug(a.scale)
	
	
	
			
		
func HighlightTile(mouse_tile_coords: Vector2i, color: highlight_data.HighlightColor):
		var tile_array: Array[Vector2i] = [mouse_tile_coords]
		highlight_manager.HighLightAtCoords(tile_array, color, 3)

func InstantiateCards(cards: Dictionary[Character, Vector2i]):
	for i in cards:
		var card = card_scene.instantiate()
		hand_node.add_child(card)
		all_cards.append(card)
		unplaced_cards.append(card)
		card.SetData(i, i.life)
		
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
	
	display_card.SetData(card.data, card.data.life)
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
