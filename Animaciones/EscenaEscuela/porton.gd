extends Area2D

@export var imagen_abierta: Texture2D
@export var imagen_cerrada: Texture2D

@onready var fondo = $"../fondo"
@onready var colision = $barrera/CollisionShape2D
@onready var mensaje = $mensaje
@onready var jugador = $"../jugadorPrueba"

@onready var visual = $"../portonVisual"
@onready var cerrado = $"../portonVisual/cerrado"
@onready var izquierdo = $"../portonVisual/abiertoIzquierdo"
@onready var derecho = $"../portonVisual/abiertoDerecho"

var abierto: bool = false


func _ready():
	configurar_profundidad()
	actualizar_porton()
	mensaje.hide()


func _physics_process(_delta):
	if $"../dialogos".activo:
		mensaje.hide()
		return

	var cerca = jugador in get_overlapping_bodies()

	mensaje.visible = cerca

	if cerca and Input.is_action_just_pressed("interactuar"):
		cambiar_porton()


func cambiar_porton():
	if abierto:
		if abs(jugador.global_position.y - global_position.y) < 30:
			return

	abierto = not abierto

	actualizar_porton()


func actualizar_porton():
	if abierto:
		fondo.texture = imagen_abierta
		colision.set_deferred("disabled", true)
		mensaje.text = "[E] Cerrar portón"

		cerrado.hide()
		izquierdo.show()
		derecho.show()

	else:
		fondo.texture = imagen_cerrada
		colision.set_deferred("disabled", false)
		mensaje.text = "[E] Abrir portón"

		cerrado.show()
		izquierdo.hide()
		derecho.hide()


func configurar_profundidad():
	crear_poligono(
		cerrado,
		imagen_cerrada,
		Vector2(704, 642),
		PackedVector2Array([
			Vector2(655, 605),
			Vector2(673, 598),
			Vector2(689, 592),
			Vector2(704, 589),
			Vector2(719, 592),
			Vector2(735, 598),
			Vector2(752, 605),
			Vector2(752, 642),
			Vector2(655, 642)
		])
	)

	crear_poligono(
		izquierdo,
		imagen_abierta,
		Vector2(673, 666),
		PackedVector2Array([
			Vector2(655, 607),
			Vector2(683, 585),
			Vector2(690, 589),
			Vector2(690, 666),
			Vector2(655, 642)
		])
	)

	crear_poligono(
		derecho,
		imagen_abierta,
		Vector2(735, 666),
		PackedVector2Array([
			Vector2(718, 589),
			Vector2(725, 585),
			Vector2(752, 607),
			Vector2(752, 642),
			Vector2(718, 666)
		])
	)


func crear_poligono(nodo, imagen, origen, puntos):
	nodo.texture = imagen
	nodo.position = origen - visual.position

	var locales = PackedVector2Array()

	for punto in puntos:
		locales.append(punto - origen)

	nodo.polygon = locales
	nodo.uv = puntos
	nodo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
