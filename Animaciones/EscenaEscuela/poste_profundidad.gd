extends Polygon2D

func _ready():
	texture = preload("res://Animaciones/EscenaEscuela/escuelaAbierta.jpeg")

	var puntos = PackedVector2Array([
		Vector2(-3, -94),
		Vector2(3, -94),
		Vector2(8, -90),
		Vector2(9, -82),
		Vector2(6, -78),
		Vector2(4, -73),
		Vector2(3, -72),
		Vector2(3, -21),
		Vector2(5, -20),
		Vector2(5, -10),
		Vector2(8, -9),
		Vector2(8, -3),
		Vector2(4, 0),
		Vector2(-4, 0),
		Vector2(-8, -3),
		Vector2(-8, -9),
		Vector2(-5, -10),
		Vector2(-5, -20),
		Vector2(-3, -21),
		Vector2(-3, -72),
		Vector2(-5, -73),
		Vector2(-7, -78),
		Vector2(-9, -82),
		Vector2(-9, -89)
	])

	var coordenadas_uv = PackedVector2Array()

	for punto in puntos:
		coordenadas_uv.append(
			punto + get_parent().position
		)

	polygon = puntos
	uv = coordenadas_uv
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
