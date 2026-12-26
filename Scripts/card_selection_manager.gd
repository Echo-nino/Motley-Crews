extends Control


@export var all_cards: Array[Character]
var all_card_nodes: Dictionary[Character, Control] = {}
@export var all_cards_container: GridContainer
@export var card_scene: PackedScene

@export var display_card: Control
var mouse_over_card: Control

@export var max_selected_cards: int = 5
var player_one_selected_cards: Dictionary[Character, Control] = {}
var player_two_selected_cards: Dictionary[Character, Control] = {}
var mouse_over_selected_card: Control
@export var player_one_selected_cards_container: Container
@export var player_two_selected_cards_container: Container

func _ready() -> void:
	GameGlobal.card_selection_manager = self
	
	for i in all_cards:
		var a = card_scene.instantiate()
		all_cards_container.add_child(a)
		a.SetData(i)
		
		all_card_nodes.get_or_add(i, a)
		
		a.mouse_entered.connect(_on_mouse_entered_card.bind(a))
		a.mouse_exited.connect(_on_mouse_exited_card.bind(a))
		
func _on_mouse_entered_card(card: Control):
		mouse_over_card = card
		#display_card.SetData(card.data)
	
func _on_mouse_exited_card(card:Control):
	if mouse_over_card == card:
		mouse_over_card = null
		#display_card.ClearData()
		
func _on_mouse_entered_selected_card(card: Control):
	mouse_over_selected_card = card
	display_card.SetData(card.data)
	
func _on_mouse_exited_selected_card(card:Control):
	if mouse_over_selected_card == card:
		mouse_over_selected_card = null
		display_card.ClearData()
		
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Primary Input"):
		if mouse_over_card != null:
			display_card.SetData(mouse_over_card.data)
	#if event.is_action_pressed("Primary Input"):
		#if mouse_over_card != null && !player_one_selected_cards.has(mouse_over_card.data):
			#SelectCard(mouse_over_card.data, true)
		#elif mouse_over_selected_card != null && player_one_selected_cards.values().has(mouse_over_selected_card):
			#DeselectCard(mouse_over_selected_card.data, true)
			
	#if event.is_action_pressed("Secondary Input"):
		#if mouse_over_card != null && !player_two_selected_cards.has(mouse_over_card.data):
			#SelectCard(mouse_over_card.data, false)
		#elif mouse_over_selected_card != null && player_two_selected_cards.values().has(mouse_over_selected_card):
			#DeselectCard(mouse_over_selected_card.data, false)
			
func SelectCard(card: Character, ones: bool):
		
	if ones:
		if player_one_selected_cards.has(card):
			return
	else:
		if player_two_selected_cards.has(card):
			return
	
	var a = card_scene.instantiate()
	a.SetData(card)
	
	if ones:
		player_one_selected_cards.get_or_add(card, a)
		player_one_selected_cards_container.add_child(a)
	elif !ones:
		player_two_selected_cards.get_or_add(card, a)
		player_two_selected_cards_container.add_child(a)
	
	a.mouse_entered.connect(_on_mouse_entered_selected_card.bind(a))
	a.mouse_exited.connect(_on_mouse_exited_selected_card.bind(a))
	
func DeselectCard(data: Character, is_player_one: bool):
	if is_player_one:
		var card_to_deselect = player_one_selected_cards[data]
		player_one_selected_cards.erase(data)
		card_to_deselect.queue_free()
		
	else:
		var card_to_deselect = player_two_selected_cards[data]
		player_two_selected_cards.erase(data)
		card_to_deselect.queue_free()
	

	


func _on_button_pressed() -> void:
	var player_one_cards: Dictionary[Character, Vector2i] = {}
	var player_two_cards: Dictionary[Character, Vector2i] = {}
	for i in player_one_selected_cards:
		player_one_cards.get_or_add(i, Vector2i(-1, -1))
	for i in player_two_selected_cards:
		player_two_cards.get_or_add(i, Vector2i(-1, -1))
	GameGlobal.change_position_selection_scene(player_one_cards, player_two_cards)


func _on_button_2_pressed() -> void:
	if display_card.data != null:
		SelectCard(display_card.data, true)


func _on_button_3_pressed() -> void:
	if display_card.data != null:
		SelectCard(display_card.data, false)
