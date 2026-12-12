extends Area2D

@onready var jugador = $"../jugadorPrueba"
@onready var dialogos = $"../dialogos"
@onready var madre = $"../madreFalsa"
@onready var amigo2 = $"../Amigo2"
@onready var amigo3 = $"../Amigo3"
@onready var destino = $"../destinoMadre"
@onready var mensaje = $"../mensajeMadre"
@onready var salida = $"../salidaBosque"
@onready var aviso_salida = $"../salidaBosque/avisoSalida"
@onready var oscuridad = $"../oscuridad"
@onready var pantalla_negra = $"../finalEscena/pantallaNegra"
@onready var texto_final = $"../finalEscena/pantallaNegra/textoFinal"
@onready var animacion_madre = $"../madreFalsa/animacionMadre"
@onready var animacion_tunda = $"../madreFalsa/animacionTunda"
@onready var camara = $"../jugadorPrueba/Camera2D"

@export var siguiente_escena: PackedScene

@export_file("*.tscn") var siguiente_escena_ruta: String = "res://Animaciones/Sala_EscenaPadre.tscn"
var ambiente_pausado: bool = false
var activado: bool = false
var puede_hablar: bool = false
var segunda_conversacion: bool = false
var revelacion_lista: bool = false
var revelacion_iniciada: bool = false
var regreso_habilitado: bool = false
var desaparicion_iniciada: bool = false
var punto_regreso: Vector2 = Vector2.ZERO
var persecucion_activa: bool = false
var velocidad_tunda: float = 150.0
var perseguidor: CharacterBody2D
var tiempo_gracia: float = 0.5
var tween_oscuridad: Tween
var final_iniciado: bool = false

@export var textura_tunda: Texture2D

func _ready():
	madre.hide()
	mensaje.hide()
	aviso_salida.hide()
	body_entered.connect(iniciar_encuentro)
	madre.self_modulate.a = 0.0
	animacion_madre.show()
	animacion_tunda.hide()

func iniciar_encuentro(cuerpo):
	if cuerpo != jugador:
		return

	if activado or dialogos.activo:
		return

	activado = true

	dialogos.conversacion_terminada.connect(
		mostrar_madre,
		CONNECT_ONE_SHOT
	)

	dialogos.iniciar_conversacion([
		["Amigo 1", "Este lugar se está poniendo extraño."],
		["Amigo 2", "Creo que deberíamos regresar."],
		["José", "Esperen... Hay alguien entre los árboles."],
		["José", "¿Mamá? ¿Qué haces aquí?"]
	])

func mostrar_madre():
	madre.show()
	puede_hablar = true
	dialogos.mision.text = "Acércate a la figura."

func _physics_process(_delta):

	# Persecucion de La Tunda
	if persecucion_activa:
		perseguir_jugador(_delta)
		return

	var distancia = jugador.global_position.distance_to(
		madre.global_position
	)

	mensaje.global_position = madre.global_position + Vector2(-100, -65)

	mensaje.visible = (
		puede_hablar
		and distancia <= 80
		and not dialogos.activo
		and not segunda_conversacion
	)

	# Revelacion de La Tunda
	if revelacion_lista and not revelacion_iniciada:
		if distancia <= 70 and not dialogos.activo:
			iniciar_revelacion()

	# Regreso con los amigos
	if regreso_habilitado and not desaparicion_iniciada:
		var distancia_regreso = jugador.global_position.distance_to(
			punto_regreso
		)

		if distancia_regreso <= 65 and not dialogos.activo:
			iniciar_desaparicion()


	mensaje.global_position = madre.global_position + Vector2(-100, -65)

	mensaje.visible = (
		puede_hablar
		and distancia <= 80
		and not dialogos.activo
		and not segunda_conversacion
	)

	if revelacion_lista and not revelacion_iniciada:
		if distancia <= 70 and not dialogos.activo:
			iniciar_revelacion()

	# Detectar el regreso a donde estaban los amigos
	if regreso_habilitado and not desaparicion_iniciada:

		var distancia_regreso = jugador.global_position.distance_to(
			punto_regreso
		)

		if distancia_regreso <= 65 and not dialogos.activo:
			iniciar_desaparicion()


	mensaje.global_position = madre.global_position + Vector2(-100, -65)

	mensaje.visible = (
		puede_hablar
		and distancia <= 80
		and not dialogos.activo
		and not segunda_conversacion
	)

	if revelacion_lista and not revelacion_iniciada:
		if distancia <= 70 and not dialogos.activo:
			iniciar_revelacion()

	mensaje.global_position = madre.global_position + Vector2(-100, -65)

	mensaje.visible = (
		puede_hablar
		and distancia <= 80
		and not dialogos.activo
		and not segunda_conversacion
	)

func _unhandled_input(event):
	if mensaje.visible and not dialogos.activo:
		if event.is_action_pressed("interactuar") and not event.is_echo():
			hablar_madre()
			get_viewport().set_input_as_handled()

func hablar_madre():
	segunda_conversacion = true
	puede_hablar = false
	mensaje.hide()

	dialogos.conversacion_terminada.connect(
		separar_amigos,
		CONNECT_ONE_SHOT
	)

	dialogos.iniciar_conversacion([
		["Mamá", "José, hijo mío. Ven conmigo."],
		["José", "¿Qué haces aquí, mamá?"],
		["Mamá", "Te estaba buscando. Tengo algo para ti."],
		["Amigo 1", "José, mejor no vayas."],
		["Amigo 2", "Hay algo raro en ella."],
		["José", "Tranquilos, es mi mamá."],
		["Mamá", "Vamos, hijo. Sígueme."]
	])

func separar_amigos():
	amigo2.velocity = Vector2.ZERO
	amigo3.velocity = Vector2.ZERO

	amigo2.set_physics_process(false)
	amigo3.set_physics_process(false)

	dialogos.mision.text = "Sigue a mamá."

	var movimiento = create_tween()

	movimiento.tween_property(
		madre,
		"global_position",
		destino.global_position,
		3.0
	)

	movimiento.finished.connect(habilitar_revelacion)

func habilitar_revelacion():
	revelacion_lista = true

func iniciar_revelacion():
	revelacion_iniciada = true

	dialogos.conversacion_terminada.connect(
		revelar_tunda,
		CONNECT_ONE_SHOT
	)

	dialogos.iniciar_conversacion([
		["José", "Mamá... ¿A dónde vamos?"],
		["Mamá", "No tengas miedo, hijo."],
		["José", "Espera... Tú no eres mi mamá."],
		["Mamá", "¿Estás seguro de eso?"],
		["José", "¡Aléjate de mí!"]
	])

func revelar_tunda():
	animacion_madre.hide()
	animacion_tunda.show()
	madre.modulate = Color.WHITE
	madre.self_modulate.a = 0.0

	vibrar_camara()
	$"../gritoTunda".play()
	acercar_camara()
	iniciar_musica_terror()
	cambiar_iluminacion(Color(0.65, 0.68, 0.78), 1.2)

	# Guardar la ubicación de los amigos
	punto_regreso = amigo2.global_position

	# Desactivar sus colisiones
	amigo2.set_deferred("collision_layer", 0)
	amigo2.set_deferred("collision_mask", 0)

	amigo3.set_deferred("collision_layer", 0)
	amigo3.set_deferred("collision_mask", 0)

	# Desvanecimiento sobrenatural
	var desaparicion = create_tween()
	desaparicion.set_parallel(true)

	desaparicion.tween_property(
		amigo2, "modulate:a", 0.0, 1.2
	)

	desaparicion.tween_property(
		amigo3, "modulate:a", 0.0, 1.2
	)

	await desaparicion.finished

	amigo2.hide()
	amigo3.hide()

	regreso_habilitado = true

	dialogos.mision.text = "¡Regresa con tus amigos!"

func acercar_camara():
	var zoom_original = camara.zoom
	var acercamiento = create_tween()

	acercamiento.tween_property(
		camara,
		"zoom",
		zoom_original * 1.3,
		0.45
	).set_trans(Tween.TRANS_SINE)

	acercamiento.tween_interval(0.8)

	acercamiento.tween_property(
		camara,
		"zoom",
		zoom_original,
		1.5
	).set_trans(Tween.TRANS_SINE)

func iniciar_desaparicion():
	desaparicion_iniciada = true
	regreso_habilitado = false

	dialogos.conversacion_terminada.connect(
		activar_escape,
		CONNECT_ONE_SHOT
	)

	dialogos.iniciar_conversacion([
		["José", "¡Amigos! ¿Dónde están?"],
		["José", "Esto no es gracioso..."],
		["José", "¡Respondan, por favor!"],
		["José", "No debimos venir a este lugar."],
		["José", "Tengo que salir de aquí."]
	])


func activar_escape():
	dialogos.mision.text = "¡Escapa de La Tunda!"
	aviso_salida.show()

	var posicion_inicial = madre.global_position

	perseguidor = CharacterBody2D.new()
	perseguidor.name = "PerseguidorTunda"
	perseguidor.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	perseguidor.collision_layer = 0
	perseguidor.collision_mask = jugador.collision_mask

	var colision = CollisionShape2D.new()
	var forma = CircleShape2D.new()
	forma.radius = 14.0
	colision.shape = forma

	perseguidor.add_child(colision)
	get_parent().add_child(perseguidor)

	perseguidor.global_position = posicion_inicial

	jugador.set_physics_process(true)

	tiempo_gracia = 0.5
	persecucion_activa = true
	cambiar_iluminacion(Color(0.40, 0.45, 0.60), 5.0)


func perseguir_jugador(delta):
	if not persecucion_activa or dialogos.activo:
		return

	# Dar tiempo a Jose para escapar
	if tiempo_gracia > 0:
		tiempo_gracia -= delta
		perseguidor.velocity = Vector2.ZERO
		return

	# Aumentar progresivamente la velocidad
	velocidad_tunda = minf(
		velocidad_tunda + 4.0 * delta,
		205.0
	)

	var direccion: Vector2 = (
		jugador.global_position -
		perseguidor.global_position
	).normalized()

	# Buscar una direccion alternativa si hay obstaculos
	if perseguidor.test_move(
		perseguidor.global_transform,
		direccion * 22.0
	):
		for angulo in [45.0, -45.0, 90.0, -90.0, 135.0, -135.0]:
			var alternativa: Vector2 = direccion.rotated(
				deg_to_rad(angulo)
			)

			if not perseguidor.test_move(
				perseguidor.global_transform,
				alternativa * 22.0
			):
				direccion = alternativa
				break

	perseguidor.velocity = direccion * velocidad_tunda
	perseguidor.move_and_slide()

	madre.global_position = perseguidor.global_position

	# Bloquear la salida
	if jugador.global_position.distance_to(salida.global_position) <= 40:
		aviso_salida.hide()
		dialogos.mision.text = "¡No hay salida!"

	# Capturar solamente si no hay una barrera
	if jugador.global_position.distance_to(madre.global_position) <= 45:
		var consulta = PhysicsRayQueryParameters2D.create(
			perseguidor.global_position,
			jugador.global_position
		)

		consulta.collision_mask = perseguidor.collision_mask
		consulta.exclude = [
			perseguidor.get_rid(),
			jugador.get_rid()
		]

		var resultado = get_world_2d().direct_space_state.intersect_ray(
			consulta
		)

		if resultado.is_empty():
			jugador_atrapado()


func jugador_atrapado():
	if final_iniciado:
		return

	persecucion_activa = false
	perseguidor.velocity = Vector2.ZERO

	aviso_salida.hide()

	dialogos.conversacion_terminada.connect(
		final_captura,
		CONNECT_ONE_SHOT
	)

	dialogos.iniciar_conversacion([
		["La Tunda", "¿Creías que podías escapar?"],
		["José", "¡Déjame regresar a casa!"],
		["La Tunda", "Ahora nunca podrás escapar..."],
		["José", "¡NO!"]
	])


func reiniciar_bosque():
	get_tree().call_deferred("reload_current_scene")


func escapar_bosque():
	persecucion_activa = false
	perseguidor.velocity = Vector2.ZERO

	madre.hide()
	perseguidor.queue_free()
	aviso_salida.hide()

	dialogos.mision.text = "¡Encontraste la salida!"

	cambiar_iluminacion(Color.WHITE, 2.0)

func cambiar_iluminacion(color_final: Color, duracion: float):
	if tween_oscuridad != null and tween_oscuridad.is_valid():
		tween_oscuridad.kill()

	tween_oscuridad = create_tween()

	tween_oscuridad.tween_property(
		oscuridad,
		"color",
		color_final,
		duracion
	)
	
func final_captura():
	if final_iniciado:
		return

	final_iniciado = true
	persecucion_activa = false

	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)

	dialogos.get_node("objetivos").hide()

	# Efectos de captura
	vibrar_camara()
	cambiar_iluminacion(Color(0.65, 0.18, 0.18), 0.4)

	var grito = get_node_or_null("../gritoTunda")
	if grito != null:
		grito.play()

	var golpe = create_tween()
	golpe.set_parallel(true)

	golpe.tween_property(
		camara,
		"zoom",
		camara.zoom * 1.45,
		0.8
	).set_trans(Tween.TRANS_CUBIC)

	var musica = get_node_or_null("../musicaSuspenso")

	if musica != null and musica.playing:
		golpe.tween_property(
			musica,
			"volume_db",
			-60.0,
			1.0
		)

	golpe.tween_interval(1.1)

	await golpe.finished

	if musica != null:
		musica.stop()

	texto_final.text = "Fin del Prólogo"

	finalizar_escena()

func finalizar_escena():
	pantalla_negra.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	texto_final.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	texto_final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_final.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	texto_final.add_theme_font_size_override("font_size", 64)
	texto_final.add_theme_color_override("font_color", Color.WHITE)

	texto_final.hide()

	pantalla_negra.modulate.a = 0.0
	pantalla_negra.show()

	var transicion = create_tween()

	transicion.tween_property(
		pantalla_negra,
		"modulate:a",
		1.0,
		0.9
	)

	await transicion.finished
	await get_tree().create_timer(0.6).timeout

	texto_final.modulate.a = 0.0
	texto_final.show()

	var titulo = create_tween()

	titulo.tween_property(
		texto_final,
		"modulate:a",
		1.0,
		1.5
	)

	await titulo.finished
	await get_tree().create_timer(2.5).timeout

	var cierre = create_tween()

	cierre.tween_property(
		texto_final,
		"modulate:a",
		0.0,
		1.0
	)

	await cierre.finished

	if siguiente_escena != null:
		get_tree().change_scene_to_packed(siguiente_escena)
	elif not siguiente_escena_ruta.is_empty():
		get_tree().change_scene_to_file(siguiente_escena_ruta)

func vibrar_camara():
	var posicion_original = camara.offset
	var vibracion = create_tween()

	for i in range(25):
		var desplazamiento = Vector2(
			randf_range(-24.0, 24.0),
			randf_range(-24.0, 24.0)
		)

		vibracion.tween_property(
			camara,
			"offset",
			posicion_original + desplazamiento,
			0.035
		)

	vibracion.tween_property(
		camara,
		"offset",
		posicion_original,
		0.15
	)
	


func iniciar_musica_terror():
	var musica = get_node_or_null("../musicaSuspenso") as AudioStreamPlayer

	if musica == null:
		push_warning("No se encontró musicaSuspenso")
		return

	var pista = preload("res://sonidos/Suspenso.mp3").duplicate() as AudioStreamMP3
	pista.loop = true
	musica.stream = pista

	var ambiente = get_node_or_null("/root/MusicaAmbiente")

	if ambiente != null:
		if ambiente.playing and not ambiente.stream_paused:
			ambiente.stream_paused = true
			ambiente_pausado = true

	musica.volume_db = -25.0
	musica.play()

	var transicion = create_tween()
	transicion.tween_property(musica, "volume_db", -8.0, 2.0)


func _exit_tree():
	var ambiente = get_node_or_null("/root/MusicaAmbiente")

	if ambiente != null and ambiente_pausado:
		ambiente.stream_paused = false
