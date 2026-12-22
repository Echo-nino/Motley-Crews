extends Control

var data: Character

@export var art: TextureRect
@export var display_name: Label

func SetData(_data: Character):
	data = _data
	
	art.texture = data.sprite
	display_name.text = data.name
	
