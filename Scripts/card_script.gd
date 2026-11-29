extends Control


@export var data: Character

var character_node: Node2D
var current_life: int

@export var art: TextureRect
@export var display_name: Label
@export var life: Label

@export var display_move: Label
@export var display_attack: Label
@export var display_reach: Label

@export var special_action_header: Label
@export var special_action_button: Button
var special_action_buttons: Array[Button] = []


@export var ability_header: Label
@export var ability_label: Label
var ability_labels: Array[Label] = []

func SetData(_data: Character, _life: int):
	data = _data
	current_life = _life
	
	art.texture = data.sprite
	display_name.text = data.name
	life.text = str(_life)
	
	#display_move.text = "Move: "+ str(data.move)
	#display_attack.text = "Attack: "+str(data.attack)
	#display_reach.text = "Reach: "+str(data.reach)
	
	#Special Actions
	if data.special_actions.size() > 0:
		special_action_header.visible = true
	else:
		special_action_header.visible = false
	
	for i in special_action_buttons:
		i.queue_free()
	special_action_buttons.clear()
	
	for i in data.special_actions:
		var button = special_action_button.duplicate()
		special_action_button.get_parent().add_child(button)
		special_action_buttons.append(button)
		button.visible = true
		button.text = "- " + i.name
		
	#Abilitys
	if data.abilitys.size() > 0:
		ability_header.visible = true
	else:
		ability_header.visible = false
	
	for i in ability_labels:
		i.queue_free()
	ability_labels.clear()
	
	for i in data.abilitys:
		var label = ability_label.duplicate()
		ability_label.get_parent().add_child(label)
		ability_labels.append(label)
		label.visible = true
		label.text = "- " + i.name
