extends Resource
class_name highlight_data

enum HighlightColor{
	red,
	green,
	purple
}
var color_to_coords: Dictionary[HighlightColor, Vector2i] = {
	HighlightColor.purple: Vector2i(2, 0),
	HighlightColor.red: Vector2i(1, 0),
	HighlightColor.green: Vector2i(0, 0)
}

var id: int
var color: HighlightColor = HighlightColor.green
var coords: Array[Vector2i]
