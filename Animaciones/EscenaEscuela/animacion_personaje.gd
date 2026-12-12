extends AnimatedSprite2D

@onready var personaje = get_parent()
@onready var posicion_anterior: Vector2 = personaje.global_position


func _ready():
	var inicial = buscar_animacion("frente")

	if inicial != "":
		animation = inicial

	stop()


func _physics_process(_delta):
	var movimiento = personaje.global_position - posicion_anterior

	posicion_anterior = personaje.global_position

	if not is_visible_in_tree():
		return

	if movimiento.length() < 0.01:
		if is_playing():
			stop()
		return

	var direccion: String

	if abs(movimiento.x) > abs(movimiento.y):
		if movimiento.x > 0:
			direccion = "derecha"
		else:
			direccion = "izquierda"
	else:
		if movimiento.y > 0:
			direccion = "abajo"
		else:
			direccion = "arriba"

	var nombre = buscar_animacion(direccion)

	if nombre != "":
		if animation != nombre or not is_playing():
			play(nombre)


func buscar_animacion(direccion: String) -> String:
	for nombre in sprite_frames.get_animation_names():
		if String(nombre).to_lower().ends_with(direccion):
			return String(nombre)

	return ""
