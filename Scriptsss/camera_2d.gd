extends Camera2D

@export var escenario: Sprite2D

func _ready() -> void:
	var tam_viewport := get_viewport_rect().size
	var rect := escenario.get_rect()
	var tam_escenario := rect.size * escenario.scale

	var z: float = min(tam_viewport.x / tam_escenario.x,
					   tam_viewport.y / tam_escenario.y)
	zoom = Vector2(z, z)

	# Centra la cámara en el escenario
	global_position = escenario.global_position + rect.get_center() * escenario.scale
