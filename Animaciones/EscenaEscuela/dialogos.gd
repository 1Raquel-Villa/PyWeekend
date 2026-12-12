extends CanvasLayer

@onready var caja = $caja
@onready var nombre = $caja/nombre
@onready var texto = $caja/texto
@onready var continuar = $caja/continuar
@onready var jugador = $"../jugadorPrueba"
@onready var mision = $objetivos/mision

var activo: bool = false
@export var amigos_siguiendo: bool = false
var conversaciones: Array = []
var indice: int = 0

var retrato: TextureRect
var escritura: Tween

signal conversacion_terminada

const RETRATOS = {
	"José": preload("res://personajes para dialogos/niño/79 sin título_20261202234922.png"),
	"Amigo 1": preload("res://personajes para dialogos/amigo1/82 sin título_20261203092918.png"),
	"Amigo 2": preload("res://personajes para dialogos/amiga 2/82 sin título_20261203092905.png"),
	"Mamá": preload("res://personajes para dialogos/tunda escena secuestro/84 sin título_20261202234757.png"),
	"La Tunda": preload("res://personajes para dialogos/TundaReal (1).png")
}


func _ready():
	configurar_interfaz()
	configurar_objetivos()
	caja.hide()


func configurar_interfaz():
	var estilo = StyleBoxFlat.new()

	estilo.bg_color = Color(0.04, 0.05, 0.07, 0.95)
	estilo.border_color = Color(0.7, 0.7, 0.75)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(8)

	estilo.shadow_color = Color(0, 0, 0, 0.6)
	estilo.shadow_size = 6

	caja.add_theme_stylebox_override("panel", estilo)
	caja.offset_top = -190

	nombre.add_theme_color_override(
		"font_color",
		Color(1.0, 0.82, 0.55)
	)

	nombre.add_theme_font_size_override("font_size", 26)

	texto.custom_minimum_size = Vector2.ZERO
	texto.anchor_right = 1.0
	texto.offset_right = -20
	texto.offset_bottom = 125

	texto.add_theme_font_size_override("font_size", 24)

	continuar.anchor_right = 1.0
	continuar.offset_right = -20
	continuar.offset_top = 130
	continuar.offset_bottom = 155
	continuar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	retrato = TextureRect.new()
	retrato.name = "retrato"

	retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	retrato.position = Vector2(-10, -340)
	retrato.size = Vector2(340, 340)
	retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE

	caja.add_child(retrato)


func mostrar_dialogo(personaje: String, contenido: String):
	iniciar_conversacion([[personaje, contenido]])


func iniciar_conversacion(lineas: Array):
	if activo or lineas.is_empty():
		return

	conversaciones = lineas
	indice = 0
	activo = true

	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)

	caja.show()
	mostrar_linea()


func mostrar_linea():
	nombre.text = conversaciones[indice][0]
	texto.text = conversaciones[indice][1]

	retrato.texture = RETRATOS.get(nombre.text)
	retrato.visible = retrato.texture != null

	if escritura != null:
		escritura.kill()

	texto.visible_ratio = 0.0

	escritura = create_tween()

	escritura.tween_property(
		texto,
		"visible_ratio",
		1.0,
		maxf(0.1, texto.text.length() / 45.0)
	)


func _input(event):
	if activo and event.is_action_pressed("interactuar"):

		if not event.is_echo():

			if texto.visible_ratio < 1.0:
				if escritura != null:
					escritura.kill()

				texto.visible_ratio = 1.0

			else:
				indice += 1

				if indice >= conversaciones.size():
					cerrar_dialogo()
				else:
					mostrar_linea()

		get_viewport().set_input_as_handled()


func cerrar_dialogo():
	if escritura != null:
		escritura.kill()

	activo = false
	caja.hide()
	jugador.set_physics_process(true)

	if not amigos_siguiendo:
		amigos_siguiendo = true
		mision.text = "Ve al bosque con tus amigos."

	conversacion_terminada.emit()

func configurar_objetivos():
	var panel: Panel = $objetivos
	var titulo: Label = $objetivos/titulo

	var estilo = StyleBoxFlat.new()

	estilo.bg_color = Color(0.04, 0.05, 0.07, 0.92)
	estilo.border_color = Color(0.65, 0.55, 0.4, 0.7)

	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(8)

	estilo.shadow_color = Color(0, 0, 0, 0.5)
	estilo.shadow_size = 5

	panel.add_theme_stylebox_override("panel", estilo)

	panel.position = Vector2(20, 20)
	panel.size = Vector2(440, 105)

	titulo.text = "◆  OBJETIVO ACTUAL"
	titulo.position = Vector2(20, 12)
	titulo.size = Vector2(400, 25)

	titulo.add_theme_font_size_override("font_size", 15)

	titulo.add_theme_color_override(
		"font_color",
		Color(1.0, 0.82, 0.55)
	)

	mision.position = Vector2(20, 45)
	mision.size = Vector2(400, 50)

	mision.add_theme_font_size_override("font_size", 20)
	mision.add_theme_color_override("font_color", Color.WHITE)

	mision.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var linea = ColorRect.new()
	linea.color = Color(0.7, 0.6, 0.4, 0.35)
	linea.position = Vector2(20, 38)
	linea.size = Vector2(400, 1)
	linea.mouse_filter = Control.MOUSE_FILTER_IGNORE

	panel.add_child(linea)

	var detalle = ColorRect.new()
	detalle.color = Color(1.0, 0.82, 0.55)
	detalle.position = Vector2(0, 15)
	detalle.size = Vector2(4, 75)
	detalle.mouse_filter = Control.MOUSE_FILTER_IGNORE

	panel.add_child(detalle)
