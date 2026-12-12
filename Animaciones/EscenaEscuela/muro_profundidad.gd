extends Polygon2D

@export var ancho: float = 633.0
@export var altura: float = 37.0

func _ready():
	texture = preload("res://Animaciones/EscenaEscuela/escuelaAbierta.jpeg")

	var puntos = PackedVector2Array([
		Vector2(0, -altura),
		Vector2(ancho, -altura),
		Vector2(ancho, 0),
		Vector2(0, 0)
	])

	var coordenadas_uv = PackedVector2Array()

	for punto in puntos:
		coordenadas_uv.append(
			punto + get_parent().position
		)

	polygon = puntos
	uv = coordenadas_uv
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
