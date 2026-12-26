extends Control

var hand_manager: Control
@export var data: Character

var character_node: Node2D
var current_life: int

var is_player_one: bool
var starting_is_player_one: bool

@export var death_panel: Panel

@export var art: TextureRect
@export var display_name: Label
@export var life: Label

@export var display_move: Label
@export var display_attack: Label
@export var display_reach: Label

@export var special_action_header: Label
@export var special_action_margin_container: MarginContainer
@export var special_action_button: Button
var special_action_buttons: Dictionary[Button, SpecialAction] = {}


@export var ability_header: Label
@export var ability_margin_container: MarginContainer
@export var ability_label: Label
var ability_labels: Array[Label] = []

signal clicked(_cardcard: Control)


func SetData(_hand_manager: Control, _data: Character, _life: int, _starting_is_player_one: bool):
	hand_manager = _hand_manager
	data = _data
	current_life = _life
	starting_is_player_one = _starting_is_player_one
	is_player_one = _starting_is_player_one
	
	art.texture = data.sprite
	display_name.text = data.name
	life.text = str(_life)
	
	#display_move.text = "Move: "+ str(data.move)
	#display_attack.text = "Attack: "+str(data.attack)
	#display_reach.text = "Reach: "+str(data.reach)
	
	#Special Actions
	if data.special_actions.size() > 0:
		special_action_header.visible = true
		special_action_margin_container.visible = true
	else:
		special_action_header.visible = false
		special_action_margin_container.visible = false
	
	for i in special_action_buttons:
		i.queue_free()
	special_action_buttons.clear()
	
	for i in data.special_actions:
		var button: Button = special_action_button.duplicate()
		special_action_button.get_parent().add_child(button)
		special_action_buttons.get_or_add(button, i)
		button.visible = true
		button.text = "- " + i.name
		if hand_manager != null:
			button.pressed.connect(hand_manager.PerformSpecialAction.bind(self, special_action_buttons[button]))
		
	#Abilitys
	if data.abilitys.size() > 0:
		ability_header.visible = true
		ability_margin_container.visible = true
	else:
		ability_header.visible = false
		ability_margin_container.visible = false
	
	for i in ability_labels:
		i.queue_free()
	ability_labels.clear()
	
	for i in data.abilitys:
		var label = ability_label.duplicate()
		ability_label.get_parent().add_child(label)
		ability_labels.append(label)
		label.visible = true
		label.text = "- " + i.name
		
func Death():
	death_panel.visible = true
	
func unDeath():
	death_panel.visible = false


func _on_panel_gui_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Primary Input"):
		clicked.emit(self)
