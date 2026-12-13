extends Polygon2D

@onready var fondo: Sprite2D = get_tree().current_scene.get_node("fondo")

var puntos: PackedVector2Array
var textura_anterior: Texture2D


func _ready() -> void:
	if get_parent().name == "arbol1":
		puntos = PackedVector2Array([
			Vector2(350, 420),
			Vector2(375, 418),
			Vector2(402, 435),
			Vector2(412, 457),
			Vector2(422, 488),
			Vector2(412, 505),
			Vector2(380, 522),
			Vector2(379, 548),
			Vector2(386, 560),
			Vector2(366, 565),
			Vector2(347, 558),
			Vector2(357, 544),
			Vector2(356, 522),
			Vector2(330, 511),
			Vector2(314, 492),
			Vector2(322, 477),
			Vector2(315, 465),
			Vector2(327, 442)
		])

		get_parent().position = Vector2(366, 565)

	else:
		puntos = PackedVector2Array([
			Vector2(430, 360),
			Vector2(460, 360),
			Vector2(480, 375),
			Vector2(493, 397),
			Vector2(503, 430),
			Vector2(498, 448),
			Vector2(478, 460),
			Vector2(456, 463),
			Vector2(455, 495),
			Vector2(466, 515),
			Vector2(445, 520),
			Vector2(426, 514),
			Vector2(435, 496),
			Vector2(433, 465),
			Vector2(408, 453),
			Vector2(390, 425),
			Vector2(398, 397),
			Vector2(410, 375)
		])

		get_parent().position = Vector2(445, 520)

	position = Vector2.ZERO
	scale = Vector2.ONE
	z_index = 0

	actualizar_textura()


func _process(_delta: float) -> void:
	if fondo.texture != textura_anterior:
		actualizar_textura()


func actualizar_textura() -> void:
	texture = fondo.texture
	textura_anterior = fondo.texture

	var locales = PackedVector2Array()
	var coordenadas_uv = PackedVector2Array()

	for punto in puntos:
		locales.append(to_local(punto))
		coordenadas_uv.append(fondo.to_local(punto))

	polygon = locales
	uv = coordenadas_uv

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
