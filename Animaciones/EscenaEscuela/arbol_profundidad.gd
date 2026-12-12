extends Polygon2D

func _ready():
	texture = preload("res://Animaciones/EscenaEscuela/escuelaAbierta.jpeg")

	var puntos = PackedVector2Array([
		Vector2(350, 390),
		Vector2(363, 385),
		Vector2(378, 392),
		Vector2(392, 397),
		Vector2(402, 405),
		Vector2(405, 415),
		Vector2(409, 429),
		Vector2(414, 442),
		Vector2(418, 457),
		Vector2(419, 469),
		Vector2(411, 481),
		Vector2(396, 491),
		Vector2(377, 500),
		Vector2(374, 505),
		Vector2(375, 521),
		Vector2(379, 531),
		Vector2(370, 537),
		Vector2(359, 531),
		Vector2(348, 529),
		Vector2(357, 519),
		Vector2(357, 503),
		Vector2(336, 495),
		Vector2(322, 487),
		Vector2(310, 470),
		Vector2(319, 454),
		Vector2(311, 442),
		Vector2(321, 429),
		Vector2(324, 418),
		Vector2(322, 410),
		Vector2(328, 403),
		Vector2(334, 393)
	])

	var puntos_locales = PackedVector2Array()

	for punto in puntos:
		puntos_locales.append(punto - Vector2(365, 535))

	polygon = puntos_locales
	uv = puntos
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
