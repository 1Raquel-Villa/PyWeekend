extends Polygon2D

func _ready():
	texture = preload("res://Animaciones/EscenaEscuela/escuelaAbierta.jpeg")

	var puntos = PackedVector2Array([
		Vector2(430, 329),
		Vector2(450, 329),
		Vector2(467, 335),
		Vector2(479, 346),
		Vector2(484, 359),
		Vector2(488, 371),
		Vector2(493, 384),
		Vector2(500, 396),
		Vector2(503, 411),
		Vector2(497, 425),
		Vector2(484, 435),
		Vector2(468, 439),
		Vector2(453, 442),
		Vector2(453, 471),
		Vector2(458, 481),
		Vector2(460, 487),
		Vector2(446, 493),
		Vector2(431, 490),
		Vector2(428, 483),
		Vector2(434, 470),
		Vector2(433, 441),
		Vector2(420, 436),
		Vector2(410, 427),
		Vector2(401, 412),
		Vector2(392, 399),
		Vector2(389, 386),
		Vector2(396, 374),
		Vector2(402, 363),
		Vector2(408, 348),
		Vector2(418, 339)
	])

	var puntos_locales = PackedVector2Array()

	for punto in puntos:
		puntos_locales.append(punto - Vector2(444, 491))

	polygon = puntos_locales
	uv = puntos
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
