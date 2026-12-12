extends Area2D

@export_group("Imágenes y Retratos")
@export var imagen_telefono_zoom: Texture2D
@export var retrato_padre_preocupado: Texture2D
@export var retrato_padre_desesperado: Texture2D
@export var retrato_silueta_madreC: Texture2D
@export var retrato_silueta_padreM: Texture2D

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

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	cartel = Label.new()
	cartel.text = "[E] Usar teléfono"
	cartel.position = Vector2(-50, -45)
	cartel.visible = false
	add_child(cartel)
	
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

func _process(_delta: float) -> void:
	if jugador_cerca and not en_minijuego and not (llamo_camila and llamo_mateo) and Input.is_key_pressed(KEY_E):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema and sistema.activo:
			return
		
		if not InventarioGlobal.tiene_objeto("Nota de Teléfonos"):
			if sistema:
				sistema.iniciar_dialogo([
					{"nombre": "Papá", "texto": "No me sé los números de memoria... Debo buscar la nota donde los anoté.", "lado": "izq", "retrato": retrato_padre_preocupado}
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
	
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.keycode == KEY_ESCAPE:
			cerrar_minijuego()
			return
		
		var digito := ""
		if event.keycode >= KEY_0 and event.keycode <= KEY_9:
			digito = str(event.keycode - KEY_0)
		elif event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
			digito = str(event.keycode - KEY_KP_0)
		
		if digito != "":
			marcando_actual += digito
			actualizar_pantalla_marcador()
			if marcando_actual.length() == 5:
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
				{"nombre": "Papá", "texto": "¿Aló? Buenas noches, soy el papá de Ninuo... ¿Camila ya regresó?", "lado": "izq", "retrato": retrato_padre_preocupado},
				{"nombre": "Madre de Camila (Voz)", "texto": "¡No! Pensábamos que seguía en casa de ustedes. ¡Estoy muy preocupada!", "lado": "der", "retrato": retrato_silueta_madreC},
				{"nombre": "Papá", "texto": "Tampoco está aquí... Llamaré a la casa de Mateo ahora mismo.", "lado": "izq", "retrato": retrato_padre_desesperado}
			], jugador_ref)
			await sistema.dialogo_terminado
	elif marcando_actual == numero_mateo and not llamo_mateo:
		llamo_mateo = true
		capa_zoom.visible = false
		if sistema:
			sistema.iniciar_dialogo([
				{"nombre": "Papá", "texto": "¿Aló? Buenas noches, ¿Mateo está ahí con ustedes?", "lado": "izq", "retrato": retrato_padre_preocupado},
				{"nombre": "Padre de Mateo (Voz)", "texto": "No señor, no ha llegado desde que salió para la escuela esta mañana.", "lado": "der", "retrato":retrato_silueta_padreM},
				{"nombre": "Papá", "texto": "Ninguno de los tres volvió... ¿Qué hora es ya?", "lado": "izq", "retrato": retrato_padre_desesperado}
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
		actualizar_pantalla_marcador()
		capa_zoom.visible = true

func cerrar_minijuego() -> void:
	en_minijuego = false
	capa_zoom.visible = false
	if jugador_ref:
		jugador_ref.puede_moverse = true
