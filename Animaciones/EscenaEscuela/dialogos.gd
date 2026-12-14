
extends CanvasLayer

signal conversacion_terminada

@onready var caja = $caja
@onready var jugador = $"../jugadorPrueba"
@onready var mision = $objetivos/mision

var activo: bool = false
@export var amigos_siguiendo: bool = false

const RETRATOS = {
	"José": preload("res://RetratosUnificados/jose/normal.png"),
	"Mateo": preload("res://RetratosUnificados/mateo/alegre.png"),
	"Camila": preload("res://RetratosUnificados/camila/alegre.png"),
	"Mamá": preload("res://RetratosUnificados/elena/expresion_1.png"),
	"La Tunda": preload("res://RetratosUnificados/tunda/malvada.png")
}


func _ready():
	configurar_objetivos()
	caja.hide()


func mostrar_dialogo(personaje: String, contenido: String):
	iniciar_conversacion([[personaje, contenido]])



func iniciar_conversacion(lineas: Array):
	if activo or lineas.is_empty():
		return

	if SistemaDe_dialogo.activo:
		return

	var dialogos_nuevos: Array = []

	for linea in lineas:
		var personaje: String = linea[0]
		var contenido: String = linea[1]

		match personaje:
			"Amigo 1":
				personaje = "Mateo"
			"Amigo 2":
				personaje = "Camila"

		var lado: String = "der"

		if personaje == "José":
			lado = "izq"

		var imagen: Texture2D = RETRATOS.get(personaje, null)

		# Seleccionar una expresion especifica
		if linea.size() >= 3:
			var ruta: String = "res://RetratosUnificados/" + str(linea[2]) + ".png"

			if ResourceLoader.exists(ruta):
				imagen = load(ruta) as Texture2D

		dialogos_nuevos.append({
			"nombre": personaje,
			"texto": contenido,
			"lado": lado,
			"retrato": imagen
		})

	activo = true

	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)

	SistemaDe_dialogo.dialogo_terminado.connect(
		cerrar_dialogo,
		CONNECT_ONE_SHOT
	)

	SistemaDe_dialogo.iniciar_dialogo(dialogos_nuevos)



func cerrar_dialogo():
	activo = false

	jugador.set_physics_process(true)

	if not amigos_siguiendo:
		amigos_siguiendo = true
		mision.text = "Ve al bosque con tus amigos."

	conversacion_terminada.emit()


func configurar_objetivos():
	var panel: Panel = $objetivos
	var titulo: Label = $objetivos/titulo

	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.04, 0.04, 0.04, 0.85)
	estilo.set_corner_radius_all(6)

	panel.add_theme_stylebox_override("panel", estilo)
	panel.position = Vector2(24, 24)
	panel.size = Vector2(350, 85)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	titulo.text = "OBJETIVO ACTUAL"
	titulo.position = Vector2(14, 10)
	titulo.size = Vector2(322, 22)
	titulo.add_theme_font_size_override("font_size", 14)
	titulo.add_theme_color_override("font_color", Color("#D8C69D"))

	mision.position = Vector2(14, 34)
	mision.size = Vector2(322, 46)
	mision.add_theme_font_size_override("font_size", 20)
	mision.add_theme_color_override("font_color", Color.WHITE)
	mision.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
