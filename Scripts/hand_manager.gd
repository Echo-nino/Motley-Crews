extends Control

var game_manager: Node2D
var highlight_controller: TileMapLayer

@export var card_scene: PackedScene

@export var one_hand_node: Control
@export var two_hand_node: Control
var all_cards: Array[Control]

var mouse_is_over_card: Control

#@export var dead_hand_one: Control
#@export var dead_hand_two: Control

@export var character_display_scene: PackedScene = preload("res://Scenes/character_display.tscn")
var one_dead_pieces: Dictionary[Control, Character]
var two_dead_pieces: Dictionary[Control, Character]

signal captured_piece_clicked(card: Control, is_player_one: bool)

func OneCapturedPieceClicked(card: Control):
	print_debug("test")
	captured_piece_clicked.emit(card, true)

func TwoCapturedPieceClicked(card: Control):
	captured_piece_clicked.emit(card, false)
	print_debug("test")
			

		
				

#func AddDeadCharacter(data: Character, is_player_one: bool):
	#var a = character_display_scene.instantiate()
	#a.SetData(data)
	#if !is_player_one:
		#dead_hand_one.add_child(a)
		#one_dead_pieces.get_or_add(a, data)
		#a.clicked.connect(OneCapturedPieceClicked)
		#for i in two_hand_node.get_children():
			#if i.data == data:
				#i.visible = false
	#else:
		#dead_hand_two.add_child(a)
		#two_dead_pieces.get_or_add(a, data)
		#a.clicked.connect(TwoCapturedPieceClicked)
		#for i in one_hand_node.get_children():
			#if i.data == data:
				#i.visible = false
				#
#func RemoveDeadCharacter(data: Character, is_player_one: bool):
	#
	#if !is_player_one:
		#for i in one_dead_pieces:
			#if one_dead_pieces[i] == data:
				#one_dead_pieces.erase(i)
				#i.queue_free()
		#for i in one_hand_node.get_children():
			#if i.data == data:
				#i.visible = true
	#else:
		#for i in two_dead_pieces:
			#if two_dead_pieces[i] == data:
				#two_dead_pieces.erase(i)
				#i.queue_free()
		#for i in two_hand_node.get_children():
			#if i.data == data:
				#i.visible = true
		
func SetDeadCard(node: Node2D, is_player_one: bool):
	
	if is_player_one:
		for i in one_hand_node.get_children():
			if i.character_node == node:
				#if i.starting_is_player_one == starting_is_player_one:
					i.Death()
					if i.starting_is_player_one:
						one_dead_pieces.get_or_add(i, i.data)
					else:
						two_dead_pieces.get_or_add(i, i.data)
					i.clicked.connect(OneCapturedPieceClicked)
	else:
		for i in two_hand_node.get_children():
			if i.character_node == node:
				#if i.starting_is_player_one == starting_is_player_one:
					i.Death()
					if i.starting_is_player_one:
						one_dead_pieces.get_or_add(i, i.data)
					else:
						two_dead_pieces.get_or_add(i, i.data)
					i.clicked.connect(TwoCapturedPieceClicked)
				

func RemoveDeadCard(card: Control, coords: Vector2i, life: int, is_player_one: bool):
	card.character_node = game_manager.InstantiateCharacter(card.data, coords, life, is_player_one)
	
	card.unDeath()
	
	if card.starting_is_player_one:
		one_dead_pieces.erase(card)
	else:
		two_dead_pieces.erase(card)

func InstantiateCards(player_one_cards: Dictionary[Character, Vector2i], player_two_cards: Dictionary[Character, Vector2i]):
	for i in player_one_cards:
		var card = card_scene.instantiate()
		one_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, i, i.life, true)
		card.character_node = game_manager.InstantiateCharacter(i, player_one_cards[i], i.life, true)
		
		#card.mouse_entered.connect(mouse_entered_card.bind(card))
		#card.mouse_exited.connect(mouse_exited_card.bind(card))
	for i in player_two_cards:
		var card = card_scene.instantiate()
		two_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, i, i.life, false)
		card.character_node = game_manager.InstantiateCharacter(i, player_two_cards[i], i.life, false)
		
		#card.mouse_entered.connect(mouse_entered_card.bind(card))
		#card.mouse_exited.connect(mouse_exited_card.bind(card))
		
func InstantiateCard(data: Character, coords: Vector2i, life: int, is_player_one: bool, starting_is_player_one: bool) -> Node2D:
	if is_player_one:
		var card = card_scene.instantiate()
		one_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, data, data.life, starting_is_player_one)
		var character = game_manager.InstantiateCharacter(data, coords, life, true)
		card.character_node = character
		return character
	else:
		var card = card_scene.instantiate()
		two_hand_node.add_child(card)
		all_cards.append(card)
		card.SetData(self, data, data.life, starting_is_player_one)
		var character = game_manager.InstantiateCharacter(data, coords, life, false)
		card.character_node = character
		return character
		
func FreeCard(node: Node2D, is_player_one: bool):
	if is_player_one:
		for i in one_hand_node.get_children():
			#if i.starting_is_player_one == starting_is_player_one:
				if i.character_node == node:
					all_cards.erase(i)
					i.queue_free()
	else:
		for i in two_hand_node.get_children():
			#if i.starting_is_player_one == starting_is_player_one:
				if i.character_node == node:
					all_cards.erase(i)
					i.queue_free()
		
func PerformSpecialAction(card: Control, action: SpecialAction):
	game_manager.PerformSpecialAction(card.character_node.current_coords, action, card)
		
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
	
