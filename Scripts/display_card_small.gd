extends Control

var data: Character

@export var art: TextureRect
@export var display_name: Label

signal clicked(_data: Character)

func SetData(_data: Character):
	data = _data
	
	art.texture = data.sprite
	display_name.text = data.name
	
func _gui_input(event):
	if Input.is_action_just_pressed("Primary Input"):
		clicked.emit(data)
