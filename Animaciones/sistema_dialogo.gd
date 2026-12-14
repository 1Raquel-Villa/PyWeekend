extends CanvasLayer

signal dialogo_terminado

@onready var fondo_oscuro: ColorRect = $FondoOscuro
@onready var retrato_izq: TextureRect = $RetratoIzquierda
@onready var retrato_der: TextureRect = $RetratoDerecha
@onready var caja_texto: Panel = $CajaTexto
@onready var nombre_label: Label = $CajaTexto/NombrePersonaje
@onready var texto_label: RichTextLabel = $CajaTexto/TextoDialogo

var lineas_actuales: Array = []
var indice_linea: int = 0
var activo: bool = false
var escribiendo: bool = false
var tween_texto: Tween
var jugador_ref: Node2D = null

func _ready() -> void:
	visible = false
	acomodar_interfaz()
	get_viewport().size_changed.connect(acomodar_interfaz)



func acomodar_interfaz() -> void:
	var pantalla = get_viewport().get_visible_rect().size
	var factor = minf(pantalla.x / 1152.0, pantalla.y / 648.0)
	var ancho = 1032.0 * factor
	var alto = 140.0 * factor
	var margen = 28.0 * factor
	var tamano = 344.0 * factor

	# Fondo oscuro
	fondo_oscuro.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fondo_oscuro.position = Vector2.ZERO
	fondo_oscuro.size = pantalla
	fondo_oscuro.color = Color(0, 0, 0, 0.45)

	# Caja de texto
	caja_texto.set_anchors_preset(Control.PRESET_TOP_LEFT)
	caja_texto.size = Vector2(ancho, alto)
	caja_texto.position = Vector2(
		(pantalla.x - ancho) / 2.0,
		pantalla.y - alto - margen
	)

	# Diseño cinematografico
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.025, 0.025, 0.025, 0.94)
	estilo.border_color = Color(0.42, 0.42, 0.42)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(5)
	estilo.shadow_color = Color(0, 0, 0, 0.65)
	estilo.shadow_size = 5

	caja_texto.add_theme_stylebox_override("panel", estilo)

	# Configuracion de retratos
	for retrato in [retrato_izq, retrato_der]:
		retrato.set_anchors_preset(Control.PRESET_TOP_LEFT)
		retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		retrato.size = Vector2(tamano, tamano)
		retrato.pivot_offset = Vector2(tamano / 2.0, tamano)
		retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
		retrato.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	# Protagonista a la izquierda
	retrato_izq.position = Vector2(
		caja_texto.position.x + 12 * factor,
		caja_texto.position.y - tamano + 36 * factor
	)

	# Interlocutor a la derecha
	retrato_der.position = Vector2(
		caja_texto.position.x + ancho - tamano - 12 * factor,
		caja_texto.position.y - tamano + 36 * factor
	)

	# Caja por encima de los retratos
	caja_texto.z_index = 5

	# Nombre del personaje
	nombre_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	nombre_label.position = Vector2(24, 8) * factor
	nombre_label.size = Vector2(900, 32) * factor
	nombre_label.add_theme_font_size_override(
		"font_size", maxi(1, roundi(24 * factor))
	)
	nombre_label.add_theme_color_override(
		"font_color", Color(1.0, 0.82, 0.55)
	)

	# Texto del dialogo
	texto_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	texto_label.position = Vector2(24, 39) * factor
	texto_label.size = Vector2(984, 76) * factor
	texto_label.add_theme_font_size_override(
		"normal_font_size", maxi(1, roundi(22 * factor))
	)

	# Indicador para continuar
	var continuar = caja_texto.get_node_or_null("Continuar") as Label

	if continuar == null:
		continuar = Label.new()
		continuar.name = "Continuar"
		caja_texto.add_child(continuar)

	continuar.text = "[F] Continuar"
	continuar.position = Vector2(24, 116) * factor
	continuar.size = Vector2(984, 20) * factor
	continuar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	continuar.add_theme_font_size_override(
		"font_size", maxi(1, roundi(14 * factor))
	)
	continuar.add_theme_color_override(
		"font_color", Color(0.55, 0.55, 0.55)
	)
	continuar.mouse_filter = Control.MOUSE_FILTER_IGNORE


func obtener_retrato(personaje: String, imagen: Texture2D) -> Texture2D:
	var equivalencias = {
		"79 sin título_20261202234912.png": "jose/asustado.png",
		"79 sin título_20261202234917.png": "jose/enojado.png",
		"79 sin título_20261202234922.png": "jose/normal.png",
		"79 sin título_20261202234927.png": "jose/hipnotizado.png",
		"80 sin título_20261202235008.png": "padre/normal.png",
		"80 sin título_20261202235012.png": "padre/enojado.png",
		"80 sin título_20261202235017.png": "padre/cansado.png",
		"papá (asustado).png": "padre/asustado.png",
		"papá (confundido) (1).png": "padre/confundido.png",
		"papá (decidido).png": "padre/decidido.png",
		"papá (triste)_20261211113838.png": "padre/triste.png",
		"PadreDesesperado (1).png": "padre/enojado.png",
		"82 sin título_20261203092918.png": "mateo/alegre.png",
		"82 asustado sin título_20261204164242.png": "mateo/asustado.png",
		"82 sin título_20261203092905.png": "camila/alegre.png",
		"82 asustada sin título_20261204164137.png": "camila/asustada.png",
		"84 sin título_20261202234757.png": "elena/expresion_1.png",
		"84 sin título_20261202234805.png": "elena/expresion_2.png",
		"84 sin título_20261202234819.png": "elena/expresion_3.png",
		"84 sin título_20261202234827.png": "elena/expresion_4.png",
		"anciano (normal, dialogos).png": "anciano/normal.png",
		"anciano (irritado, confundido).png": "anciano/irritado.png",
		"bibliotecario (1).png": "bibliotecario/normal.png",
		"bibliotecario (ignorando) (1).png": "bibliotecario/ignorando.png",
		"Tunda (malvada).png": "tunda/malvada.png",
		"Tunda (sería, normal).png": "tunda/normal.png",
		"Secretaria.png": "telefono/silueta_2.png",
		"SiluetaMamaCamila.png": "telefono/silueta_escuela.png",
		"SiluetaPapaMateo 1.png": "telefono/silueta_1.png"
	}

	var predeterminados = {
		"jose": "jose/normal.png",
		"padre": "padre/normal.png",
		"mateo": "mateo/alegre.png",
		"camila": "camila/alegre.png",
		"elena": "elena/expresion_1.png",
		"anciano": "anciano/normal.png",
		"bibliotecario": "bibliotecario/normal.png",
		"tunda": "tunda/normal.png",
		"secretaria": "telefono/silueta_2.png",
		"madre de camila": "telefono/silueta_escuela.png",
		"padre de mateo": "telefono/silueta_1.png"
	}

	var ruta: String = ""

	if imagen != null:
		ruta = equivalencias.get(imagen.resource_path.get_file(), "")
	else:
		ruta = predeterminados.get(personaje, "")

	if ruta != "":
		var archivo = "res://RetratosUnificados/" + ruta

		if ResourceLoader.exists(archivo):
			return load(archivo) as Texture2D

	return imagen


func preparar_lineas(lineas: Array) -> Array:
	var resultado: Array = []
	var expresiones: Dictionary = {}
	var protagonista: String = "padre"

	var escena = get_tree().current_scene

	if escena != null:
		var archivo = escena.scene_file_path.get_file().to_lower()

		if archivo in ["juego.tscn", "escuela.tscn", "bosque.tscn"]:
			protagonista = "jose"

	for original in lineas:
		var datos: Dictionary = original.duplicate()
		var nombre: String = datos.get("nombre", "")
		var personaje: String = nombre.to_lower().strip_edges()

		match personaje:
			"josé":
				personaje = "jose"
			"papá", "papa":
				personaje = "padre"
			"mamá", "mama", "elena (?)":
				personaje = "elena"
			"amigo 1":
				personaje = "mateo"
				datos["nombre"] = "Mateo"
			"amigo 2":
				personaje = "camila"
				datos["nombre"] = "Camila"
			"la tunda":
				personaje = "tunda"
			"abuelo":
				personaje = "anciano"

		var imagen: Texture2D = datos.get("retrato", null)

		if imagen != null:
			imagen = obtener_retrato(personaje, imagen)
			expresiones[personaje] = imagen
		elif expresiones.has(personaje):
			imagen = expresiones[personaje]
		else:
			imagen = obtener_retrato(personaje, null)
			expresiones[personaje] = imagen

		datos["retrato"] = imagen

		if personaje == protagonista:
			datos["lado"] = "izq"
		elif imagen != null:
			datos["lado"] = "der"

		resultado.append(datos)

	return resultado


func iniciar_dialogo(lineas: Array, jugador: Node2D = null) -> void:
	if lineas.is_empty():
		return

	lineas_actuales = preparar_lineas(lineas)
	indice_linea = 0
	activo = true
	jugador_ref = jugador

	if jugador_ref and "puede_moverse" in jugador_ref:
		jugador_ref.puede_moverse = false

	visible = true

	retrato_izq.texture = null
	retrato_der.texture = null

	retrato_izq.scale = Vector2.ONE
	retrato_der.scale = Vector2.ONE

	retrato_izq.modulate = Color.WHITE
	retrato_der.modulate = Color.WHITE

	# Buscar los retratos iniciales
	for datos in lineas_actuales:
		var lado: String = datos.get("lado", "ninguno")
		var imagen: Texture2D = datos.get("retrato", null)

		if imagen == null:
			continue

		if lado == "izq" and retrato_izq.texture == null:
			retrato_izq.texture = imagen

		elif lado == "der" and retrato_der.texture == null:
			retrato_der.texture = imagen

	# Aparicion del fondo oscuro
	fondo_oscuro.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(fondo_oscuro, "modulate:a", 1.0, 0.2)

	mostrar_linea()

func orientar_retratos() -> void:
	retrato_izq.flip_h = false
	retrato_der.flip_h = false

	if retrato_izq.texture == null:
		return

	var ruta = retrato_izq.texture.resource_path

	if ruta.contains("/padre/"):
		var archivo = ruta.get_file()

		if archivo in [
			"normal.png",
			"enojado.png",
			"cansado.png"
		]:
			retrato_izq.flip_h = true
	if ruta.get_file() == "PadreAliviado (1).png":
		retrato_izq.flip_h = true
		
func mostrar_linea() -> void:
	var datos: Dictionary = lineas_actuales[indice_linea]
	
	var nombre_visible: String = datos.get("nombre", "")

	match nombre_visible.to_lower().strip_edges():
		"papá", "papa", "padre":
			nombre_visible = "Esteban"
		"anciano", "abuelo":
			nombre_visible = "Arcersio"

	nombre_label.text = nombre_visible
	texto_label.text = datos.get("texto", "")
	var lado: String = datos.get("lado", "ninguno") # "izq", "der" o "ninguno"
	var imagen: Texture2D = datos.get("retrato", null)
	
	# Actualiza retrato y resalta al que habla (estilo Dead Plate)
	if lado == "izq":
		if imagen != null:
			retrato_izq.texture = imagen
		resaltar_personaje(retrato_izq, true)
		resaltar_personaje(retrato_der, false)
	elif lado == "der":
		if imagen != null:
			retrato_der.texture = imagen
		resaltar_personaje(retrato_der, true)
		resaltar_personaje(retrato_izq, false)
	else:
		resaltar_personaje(retrato_izq, false)
		resaltar_personaje(retrato_der, false)
	
	orientar_retratos()
		# Efecto máquina de escribir (letra por letra)
	texto_label.visible_ratio = 0.0
	escribiendo = true
	if tween_texto:
		tween_texto.kill()
	
	var duracion: float = texto_label.text.length() * 0.03
	tween_texto = create_tween()
	tween_texto.tween_property(texto_label, "visible_ratio", 1.0, duracion)
	tween_texto.finished.connect(func(): escribiendo = false)


func resaltar_personaje(retrato: TextureRect, hablando: bool) -> void:
	if retrato.texture == null:
		return

	var tween := create_tween().set_parallel(true)

	if hablando:
		tween.tween_property(
			retrato, "modulate", Color.WHITE, 0.15
		)
		tween.tween_property(
			retrato, "scale", Vector2(1.03, 1.03), 0.15
		)
	else:
		tween.tween_property(
			retrato, "modulate", Color(0.55, 0.55, 0.55, 1.0), 0.15
		)
		tween.tween_property(
			retrato, "scale", Vector2(0.97, 0.97), 0.15
		)


func _input(event: InputEvent) -> void:
	if not activo:
		return
	
	# Avanza el diálogo con Espacio, Enter, V o clic izquierdo del mouse
	var avanzar: bool = event.is_action_pressed("ui_accept") \
		or (event is InputEventKey and event.pressed and event.keycode == KEY_F and not event.echo) \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	
	if avanzar:
		get_viewport().set_input_as_handled()
		if escribiendo:
			# Si aún está escribiendo, completa la frase al instante
			tween_texto.kill()
			texto_label.visible_ratio = 1.0
			escribiendo = false
		else:
			indice_linea += 1
			if indice_linea < lineas_actuales.size():
				mostrar_linea()
			else:
				cerrar_dialogo()

func cerrar_dialogo() -> void:
	activo = false
	visible = false
	if jugador_ref and "puede_moverse" in jugador_ref:
		jugador_ref.puede_moverse = true
	dialogo_terminado.emit()
