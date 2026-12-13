extends Area2D

@export_group("Imágenes y Retratos")
@export var imagen_telefono_zoom: Texture2D
@export var retrato_padre_preocupado: Texture2D
@export var retrato_padre_desesperado: Texture2D

@export_group("Números (5 dígitos)")
@export var numero_camila: String = "48291"
@export var numero_mateo: String = "73510"

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var en_minijuego: bool = false
var marcando_actual: String = ""
var llamo_camila: bool = false
var llamo_mateo: bool = false
var cartel: Label

var capa_zoom: CanvasLayer
var etiqueta_numeros: Label
var etiqueta_guia: Label
var verificando_numero: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	cartel = Label.new()
	cartel.text = "[E] Usar teléfono"
	cartel.top_level = true
	cartel.size = Vector2(240, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 28)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 20
	add_child(cartel)
	cartel.global_position = global_position + Vector2(-120, -100)
	cartel.hide()

	
	var timbre = find_child("SonidoTimbre", true, false)
	if timbre:
		timbre.stop()
	crear_interfaz_zoom()

func crear_interfaz_zoom() -> void:
	capa_zoom = CanvasLayer.new()
	capa_zoom.layer = 9
	capa_zoom.visible = false
	add_child(capa_zoom)
	
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.78)
	fondo.size = Vector2(1152, 648)
	capa_zoom.add_child(fondo)
	
	var foto_tel := TextureRect.new()
	foto_tel.texture = imagen_telefono_zoom
	foto_tel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto_tel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto_tel.position = Vector2(376, 130)
	foto_tel.size = Vector2(400, 360)
	capa_zoom.add_child(foto_tel)
	
	etiqueta_guia = Label.new()
	etiqueta_guia.position = Vector2(226, 30)
	etiqueta_guia.size = Vector2(700, 50)
	etiqueta_guia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_guia.add_theme_font_size_override("font_size", 22)
	capa_zoom.add_child(etiqueta_guia)
	
	etiqueta_numeros = Label.new()
	etiqueta_numeros.position = Vector2(376, 510)
	etiqueta_numeros.size = Vector2(400, 60)
	etiqueta_numeros.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_numeros.add_theme_font_size_override("font_size", 38)
	capa_zoom.add_child(etiqueta_numeros)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not (llamo_camila and llamo_mateo):
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or en_minijuego:
		return

	if llamo_camila and llamo_mateo:
		return

	if SistemaDe_dialogo.activo:
		return

	if not is_instance_valid(jugador_ref):
		return

	if not jugador_ref.puede_moverse:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()

		if not InventarioGlobal.tiene_objeto("Nota de Teléfonos"):
			SistemaDe_dialogo.iniciar_dialogo([
				{
					"nombre": "Papá",
					"texto": "No recuerdo los números. Debo buscar la nota donde los anoté.",
					"lado": "izq",
					"retrato": retrato_padre_preocupado
				}
			], jugador_ref)
			return

		abrir_minijuego()


func abrir_minijuego() -> void:
	en_minijuego = true
	marcando_actual = ""
	cartel.visible = false
	if jugador_ref:
		jugador_ref.puede_moverse = false
	actualizar_pantalla_marcador()
	capa_zoom.visible = true

func actualizar_pantalla_marcador() -> void:
	var faltan := ""
	if not llamo_camila:
		faltan += "Camila (" + numero_camila + ")  "
	if not llamo_mateo:
		faltan += "Mateo (" + numero_mateo + ")"
	etiqueta_guia.text = "Marca con las teclas numéricas (5 dígitos) | [ESC] Salir\nPendiente: " + faltan
	etiqueta_numeros.text = marcando_actual.rpad(5, "_")

func _input(event: InputEvent) -> void:
	if not en_minijuego:
		return

	if SistemaDe_dialogo.activo:
		return

	if verificando_numero:
		return

	if event is InputEventKey and event.pressed and not event.echo:

		get_viewport().set_input_as_handled()

		if event.keycode == KEY_ESCAPE:
			cerrar_minijuego()
			cartel.visible = jugador_cerca
			return

		if event.keycode == KEY_BACKSPACE:
			marcando_actual = marcando_actual.left(
				maxi(0, marcando_actual.length() - 1)
			)
			actualizar_pantalla_marcador()
			return

		var digito := ""

		if event.keycode >= KEY_0 and event.keycode <= KEY_9:
			digito = str(event.keycode - KEY_0)

		elif event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
			digito = str(event.keycode - KEY_KP_0)

		if digito != "" and marcando_actual.length() < 5:
			marcando_actual += digito
			actualizar_pantalla_marcador()

			if marcando_actual.length() == 5:
				verificando_numero = true
				verificar_numero()


func verificar_numero() -> void:
	await get_tree().create_timer(0.25).timeout
	capa_zoom.visible = false
	
	# Busca el nodo de audio dentro de Telefono (SonidoTimbre o AudioStreamPlayer2D) y lo hace sonar 2 segundos
	var timbre = find_child("SonidoTimbre", true, false)
	if timbre == null:
		for hijo in get_children():
			if hijo is AudioStreamPlayer or hijo is AudioStreamPlayer2D:
				timbre = hijo
				break
	
	if timbre and timbre.stream:
		timbre.play()
		await get_tree().create_timer(2.0).timeout
		timbre.stop()	
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	
	if marcando_actual == numero_camila and not llamo_camila:
		llamo_camila = true
		capa_zoom.visible = false
		if sistema:
			sistema.iniciar_dialogo([
	{"nombre": "Papá", "texto": "Buenas noches, soy el padre de José. ¿Camila ya regresó a casa?", "lado": "izq", "retrato": retrato_padre_preocupado},
	{"nombre": "Madre de Camila", "texto": "¡No! La estamos buscando desde esta mañana. Ya denunciamos su desaparición a la policía.", "lado": "ninguno"},
	{"nombre": "Papá", "texto": "¿Desde esta mañana...? Pensé que José regresaría por su cuenta.", "lado": "izq"},
	{"nombre": "Madre de Camila", "texto": "Por favor, avíseme si encuentra algo.", "lado": "ninguno"},
	{"nombre": "Papá", "texto": "¿Cómo pude quedarme esperando sin hacer nada?", "lado": "izq", "retrato": retrato_padre_desesperado}
], jugador_ref)
			await sistema.dialogo_terminado
	elif marcando_actual == numero_mateo and not llamo_mateo:
		llamo_mateo = true
		capa_zoom.visible = false
		if sistema:
			sistema.iniciar_dialogo([
	{"nombre": "Papá", "texto": "Buenas noches. ¿Mateo está en casa?", "lado": "izq", "retrato": retrato_padre_preocupado},
	{"nombre": "Padre de Mateo", "texto": "No. Esta mañana dijo que iba a jugar al bosque detrás de la escuela.", "lado": "ninguno"},
	{"nombre": "Papá", "texto": "¿Al bosque? ¿Y todavía no ha regresado?", "lado": "izq"},
	{"nombre": "Padre de Mateo", "texto": "Seguro está en casa de algún amigo. Ya volverá.", "lado": "ninguno"},
	{"nombre": "Papá", "texto": "Algo no está bien... No puedo seguir esperando.", "lado": "izq", "retrato": retrato_padre_desesperado}
], jugador_ref)
			await sistema.dialogo_terminado
	else:
		capa_zoom.visible = false
		if sistema:
			sistema.iniciar_dialogo([
				{"nombre": "Papá", "texto": "Me equivoqué al marcar, lo intentaré otra vez.", "lado": "izq", "retrato": retrato_padre_preocupado}
			], jugador_ref)
			await sistema.dialogo_terminado
	
	if llamo_camila and llamo_mateo:
		en_minijuego = false
		if jugador_ref:
			jugador_ref.puede_moverse = true
		get_parent().avanzar_paso(2, "Revisa la hora en el reloj.")
	else:
		marcando_actual = ""

		if is_instance_valid(jugador_ref):
			jugador_ref.puede_moverse = false

		actualizar_pantalla_marcador()
		capa_zoom.visible = true

	verificando_numero = false


func cerrar_minijuego() -> void:
	en_minijuego = false
	capa_zoom.visible = false
	if jugador_ref:
		jugador_ref.puede_moverse = true
