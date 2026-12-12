extends Polygon2D

func _ready():
	texture = preload("res://Animaciones/EscenaEscuela/escuelaAbierta.jpeg")

	var puntos = PackedVector2Array([
		Vector2(-4, -76),
		Vector2(4, -76),
		Vector2(8, -70),
		Vector2(9, -60),
		Vector2(12, -58),
		Vector2(12, -45),
		Vector2(10, -43),
		Vector2(10, 0),
		Vector2(-10, 0),
		Vector2(-10, -43),
		Vector2(-12, -45),
		Vector2(-12, -58),
		Vector2(-9, -60),
		Vector2(-8, -70)
	])

	var coordenadas_uv = PackedVector2Array()

	for punto in puntos:
		coordenadas_uv.append(
			punto + get_parent().position
		)

	polygon = puntos
	uv = coordenadas_uv
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
