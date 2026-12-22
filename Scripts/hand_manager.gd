extends Control

var game_manager: Node2D
var highlight_controller: TileMapLayer

@export var card_scene: PackedScene

@export var one_hand_node: Control
@export var two_hand_node: Control
var all_cards: Array[Control]

var mouse_is_over_card: Control

func InstantiateCards(player_one_cards: Dictionary[Character, Vector2i], player_two_cards: Dictionary[Character, Vector2i]):
	for i in player_one_cards:
		var card = card_scene.instantiate()
		one_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, i, i.life)
		card.character_node = game_manager.InstantiateCharacter(i, player_one_cards[i], true)
		
		#card.mouse_entered.connect(mouse_entered_card.bind(card))
		#card.mouse_exited.connect(mouse_exited_card.bind(card))
	for i in player_two_cards:
		var card = card_scene.instantiate()
		two_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, i, i.life)
		card.character_node = game_manager.InstantiateCharacter(i, player_two_cards[i], false)
		
		#card.mouse_entered.connect(mouse_entered_card.bind(card))
		#card.mouse_exited.connect(mouse_exited_card.bind(card))
func PerformSpecialAction(card: Control, action: SpecialAction):
	game_manager.PerformSpecialAction(card.character_node.current_coords, action)
		
func DisableSpecialActionButtons(hand_one: bool):
	if hand_one:
		for i in one_hand_node.get_children():
			for j in i.special_action_buttons:
				j.disabled = true
	else:
		for i in two_hand_node.get_children():
			for j in i.special_action_buttons:
				j.disabled = true
func EnableSpecialActionButtons(hand_one: bool):
	if hand_one:
		for i in one_hand_node.get_children():
			for j in i.special_action_buttons:
				j.disabled = false
	else:
		for i in two_hand_node.get_children():
			for j in i.special_action_buttons:
				j.disabled = false
#func mouse_entered_card(card: Control):
	#
	#mouse_is_over_card = card
	#var coords: Array[Vector2i] = [card.character_node.current_coords]
	#highlight_controller.HighLightAtCoords(coords, highlight_data.HighlightColor.purple, 0)
	#
	#
#func mouse_exited_card(card: Control):
	#highlight_controller.StopHighLightWithID(0)
	#
	#if mouse_is_over_card == card:
		#mouse_is_over_card = null
		#
	
