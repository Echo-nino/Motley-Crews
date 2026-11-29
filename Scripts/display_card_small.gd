extends Control

var data: Character

@export var art: TextureRect
@export var display_life: Label

func SetData(_data: Character):
	data = _data
	
	art.texture = data.sprite
	display_life.text = str(data.life)
	
