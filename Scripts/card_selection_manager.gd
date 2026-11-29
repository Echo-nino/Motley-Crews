extends Control


@export var all_cards: Array[Character]
var all_card_nodes: Dictionary[Character, Control] = {}
@export var all_cards_container: VBoxContainer
@export var card_scene: PackedScene

@export var display_card: Control
var mouse_over_card: Control

@export var max_selected_cards: int = 5
var selected_cards: Dictionary[Character, Control] = {}
var mouse_over_selected_card: Control
@export var selected_cards_container: Container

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
	display_card.SetData(card.data)
	
func _on_mouse_exited_card(card:Control):
	if mouse_over_card == card:
		mouse_over_card = null
		display_card.ClearData()
		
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
			SelectCard(mouse_over_card.data)
		elif mouse_over_selected_card != null:
			DeselectCard(mouse_over_selected_card.data)
			
func SelectCard(card: Character):
	if selected_cards.size() >= max_selected_cards:
		return
		
	if selected_cards.has(card):
		return
		
	
	var a = card_scene.instantiate()
	selected_cards_container.add_child(a)
	a.SetData(card)
	
	selected_cards.get_or_add(card, a)
	
	a.mouse_entered.connect(_on_mouse_entered_selected_card.bind(a))
	a.mouse_exited.connect(_on_mouse_exited_selected_card.bind(a))
	
func DeselectCard(card: Character):
	selected_cards[card].queue_free()
	
	selected_cards.erase(card)
	

	


func _on_button_pressed() -> void:
	var cards: Dictionary[Character, Vector2i] = {}
	for i in selected_cards:
		cards.get_or_add(i, Vector2i(-1, -1))
	GameGlobal.change_position_selection_scene(cards)
