extends Node2D

@export var data: Character







func Instantiate(char_data: Character, char_current_coords: Vector2i):
	data = char_data
	$Sprite2D.texture = data.sprite
	$Sprite2D.scale = data.node_size#testing

	
	
