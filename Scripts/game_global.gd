extends Node
class_name game_global

enum game_states{
	card_selection,
	position_selection,
	game
}

var one_place_area_boundaries: Array[Vector2i] = [Vector2i(0, -1), Vector2i(7, 0)]
var two_place_area_boundaries: Array[Vector2i] = [Vector2i(0, -7), Vector2i(7, -6)]
var one_place_area: Array[Vector2i]:
	get:
		for x in one_place_area_boundaries[1].x - one_place_area_boundaries[0].x+1:
			for y in one_place_area_boundaries[1].y - one_place_area_boundaries[0].y+1:
				#print_debug(Vector2i(one_place_area_boundaries[0].x+x, one_place_area_boundaries[1].y-y))
				one_place_area.append(Vector2i(one_place_area_boundaries[0].x+x, one_place_area_boundaries[1].y-y))
		return one_place_area
var two_place_area: Array[Vector2i]:
	get:
		for x in two_place_area_boundaries[1].x - two_place_area_boundaries[0].x+1:
			for y in two_place_area_boundaries[1].y - two_place_area_boundaries[0].y+1:
				#print_debug(Vector2i(two_place_area_boundaries[0].x+x, two_place_area_boundaries[1].y-y))
				two_place_area.append(Vector2i(two_place_area_boundaries[0].x+x, two_place_area_boundaries[1].y-y))
		return two_place_area

var current_game_state: game_states = game_states.card_selection

var game_scene: PackedScene = preload("res://Scenes/test.tscn")
var game_scene_manager: Node2D

var card_selection_scene: PackedScene = preload("res://Scenes/card_select.tscn")
var card_selection_manager: Control

var position_selection_scene: PackedScene = preload("res://Scenes/test_character_coords_selection.tscn")
var position_selection_manager: Node2D

var player_one_cards:  Dictionary[Character, Vector2i]
var player_two_cards:  Dictionary[Character, Vector2i]

func change_card_selection_scene():
	player_one_cards.clear()
	player_two_cards.clear()
	
	get_tree().change_scene_to_packed(card_selection_scene)
	current_game_state = game_states.card_selection

func change_position_selection_scene(one_cards: Dictionary[Character, Vector2i], two_cards: Dictionary[Character, Vector2i]):
	player_one_cards = one_cards
	player_two_cards = two_cards
	
	get_tree().change_scene_to_packed(position_selection_scene)
	current_game_state = game_states.position_selection

func change_game_scene(one_cards: Dictionary[Character, Vector2i], two_cards: Dictionary[Character, Vector2i]):
	player_one_cards = one_cards
	player_two_cards = two_cards
	
	get_tree().change_scene_to_packed(game_scene)
	current_game_state = game_states.game
	
