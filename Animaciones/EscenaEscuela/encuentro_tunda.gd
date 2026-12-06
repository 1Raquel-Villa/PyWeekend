extends Area2D

@export_group("Sonidos Bosque")
@export var sonido_grito: AudioStream
@export var musica_suspenso: AudioStream


@onready var jugador = $"../Ninuo"
@onready var dialogos = $"../dialogos"
@onready var amigo2 = $"../Amigo2"
@onready var amigo3 = $"../Amigo3"
@onready var destino = $"../destinoMadre"
@onready var mensaje = $"../mensajeMadre"
@onready var salida = $"../salidaBosque"
@onready var aviso_salida = $"../salidaBosque/avisoSalida"
@onready var oscuridad = $"../oscuridad"
@onready var pantalla_negra = $"../finalEscena/pantallaNegra"
@onready var texto_final = $"../finalEscena/pantallaNegra/textoFinal"

# Arrastra aquí tus dos escenas animadas (NPC-TundaMadre y NPC-Tunda) y la escena del Padre
@export_group("Personajes y Escena")
@export var madre: Node2D
@export var tunda_real: Node2D
@export var siguiente_escena: PackedScene

# Arrastra aquí los retratos PNG para el estilo Dead Plate
@export_group("Retratos Diálogo")
@export var retrato_ninuo_normal: Texture2D
@export var retrato_ninuo_asustado: Texture2D
@export var retrato_amigo: Texture2D
@export var retrato_amiga: Texture2D
@export var retrato_madre_falsa: Texture2D
@export var retrato_tunda_real: Texture2D

var activado: bool = false
var puede_hablar: bool = false
var segunda_conversacion: bool = false
var revelacion_lista: bool = false
var revelacion_iniciada: bool = false
var regreso_habilitado: bool = false
var desaparicion_iniciada: bool = false
var punto_regreso: Vector2 = Vector2.ZERO
var persecucion_activa: bool = false
var velocidad_tunda: float = 155.0
var perseguidor: CharacterBody2D
var tiempo_gracia: float = 0.5
var tween_oscuridad: Tween
var final_iniciado: bool = false
var revelada: bool = false

func _ready():
	if madre:
		madre.hide()
	if tunda_real:
		tunda_real.hide()
	mensaje.hide()
	aviso_salida.hide()
	body_entered.connect(iniciar_encuentro)

func iniciar_encuentro(cuerpo):
	if cuerpo != jugador:
		return
	if activado or SistemaDe_dialogo.activo:
		return

	activado = true

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Mateo", "texto": "Este lugar se está poniendo extraño.", "lado": "der", "retrato": retrato_amigo},
		{"nombre": "Camila", "texto": "Creo que deberíamos regresar.", "lado": "der", "retrato": retrato_amiga},
		{"nombre": "Ninuo", "texto": "Esperen... Hay alguien entre los árboles.", "lado": "izq", "retrato": retrato_ninuo_normal},
		{"nombre": "Ninuo", "texto": "¿Mamá? ¿Qué haces aquí?", "lado": "izq", "retrato": retrato_ninuo_asustado}
	], jugador)
	await SistemaDe_dialogo.dialogo_terminado
	mostrar_madre()

func mostrar_madre():
	if madre:
		madre.show()
	puede_hablar = true
	dialogos.mision.text = "Acércate a la figura."

func _physics_process(_delta):
	# Persecución de La Tunda
	if persecucion_activa:
		perseguir_jugador(_delta)
		return

	if madre == null:
		return

	var distancia = jugador.global_position.distance_to(madre.global_position)

	mensaje.global_position = madre.global_position + Vector2(-100, -65)
	mensaje.visible = (
		puede_hablar
		and distancia <= 80
		and not SistemaDe_dialogo.activo
		and not segunda_conversacion
	)

	# Revelación de La Tunda
	if revelacion_lista and not revelacion_iniciada:
		if distancia <= 70 and not SistemaDe_dialogo.activo:
			iniciar_revelacion()

	# Regreso a donde estaban los amigos
	if regreso_habilitado and not desaparicion_iniciada:
		var distancia_regreso = jugador.global_position.distance_to(punto_regreso)
		if distancia_regreso <= 65 and not SistemaDe_dialogo.activo:
			iniciar_desaparicion()

func _unhandled_input(event):
	if mensaje.visible and not SistemaDe_dialogo.activo:
		if event.is_action_pressed("interactuar") and not event.is_echo():
			hablar_madre()
			get_viewport().set_input_as_handled()

func hablar_madre():
	segunda_conversacion = true
	puede_hablar = false
	mensaje.hide()

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Mamá", "texto": "Ninuo, hijo mío. Ven conmigo.", "lado": "der", "retrato": retrato_madre_falsa},
		{"nombre": "Ninuo", "texto": "¿Qué haces aquí, mamá?", "lado": "izq", "retrato": retrato_ninuo_normal},
		{"nombre": "Mamá", "texto": "Te estaba buscando. Tengo algo para ti.", "lado": "der", "retrato": retrato_madre_falsa},
		{"nombre": "Mateo", "texto": "Ninuo, mejor no vayas.", "lado": "der", "retrato": retrato_amigo},
		{"nombre": "Camila", "texto": "Hay algo raro en ella.", "lado": "der", "retrato": retrato_amiga},
		{"nombre": "Ninuo", "texto": "Tranquilos, es mi mamá.", "lado": "izq", "retrato": retrato_ninuo_normal},
		{"nombre": "Mamá", "texto": "Vamos, hijo. Sígueme.", "lado": "der", "retrato": retrato_madre_falsa}
	], jugador)
	await SistemaDe_dialogo.dialogo_terminado
	separar_amigos()

func separar_amigos():
	amigo2.velocity = Vector2.ZERO
	amigo3.velocity = Vector2.ZERO
	amigo2.set_physics_process(false)
	amigo3.set_physics_process(false)

	dialogos.mision.text = "Sigue a mamá."

	# Calcula hacia dónde camina la Madre Falsa y activa su animación
	var dir_madre = (destino.global_position - madre.global_position).normalized()
	actualizar_animacion_npc(madre, dir_madre, "TundaMadre-")

	var movimiento = create_tween()
	movimiento.tween_property(madre, "global_position", destino.global_position, 3.0)
	movimiento.finished.connect(func():
		actualizar_animacion_npc(madre, Vector2.ZERO, "TundaMadre-")
		habilitar_revelacion()
	)


func habilitar_revelacion():
	revelacion_lista = true

func iniciar_revelacion():
	revelacion_iniciada = true

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Ninuo", "texto": "Mamá... ¿A dónde vamos?", "lado": "izq", "retrato": retrato_ninuo_normal},
		{"nombre": "Mamá", "texto": "No tengas miedo, hijo.", "lado": "der", "retrato": retrato_madre_falsa},
		{"nombre": "Ninuo", "texto": "Espera... Tú no eres mi mamá.", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "Mamá", "texto": "¿Estás seguro de eso?", "lado": "der", "retrato": retrato_madre_falsa},
		{"nombre": "Ninuo", "texto": "¡Aléjate de mí!", "lado": "izq", "retrato": retrato_ninuo_asustado}
	], jugador)
	await SistemaDe_dialogo.dialogo_terminado
	revelar_tunda()

func revelar_tunda():
	revelada = true
	# Cambia de NPC-TundaMadre a NPC-Tunda en la misma posición
	if tunda_real != null:
		tunda_real.global_position = madre.global_position
		madre.hide()
		tunda_real.show()
	else:
		madre.modulate = Color(0.65, 0.35, 0.8)
	# Detiene la música alegre y pone suspenso + gritos al revelarse La Tunda
	if has_node("/root/MusicaAmbiente"):
		get_node("/root/MusicaAmbiente").stop()
	
	if musica_suspenso != null:
		var reproductor_suspenso := AudioStreamPlayer.new()
		reproductor_suspenso.stream = musica_suspenso
		add_child(reproductor_suspenso)
		reproductor_suspenso.play()
	
	if sonido_grito != null:
		var reproductor_grito := AudioStreamPlayer.new()
		reproductor_grito.stream = sonido_grito
		add_child(reproductor_grito)
		reproductor_grito.play()

	# Guarda la ubicación de los amigos y los oculta
	punto_regreso = amigo2.global_position
	amigo2.hide()
	amigo3.hide()
	amigo2.set_deferred("collision_layer", 0)
	amigo2.set_deferred("collision_mask", 0)
	amigo3.set_deferred("collision_layer", 0)
	amigo3.set_deferred("collision_mask", 0)

	regreso_habilitado = true
	dialogos.mision.text = "¡Regresa con tus amigos!"

func iniciar_desaparicion():
	desaparicion_iniciada = true
	regreso_habilitado = false

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Ninuo", "texto": "¡Amigos! ¿Dónde están?", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "Ninuo", "texto": "Esto no es gracioso...", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "Ninuo", "texto": "¡Respondan, por favor!", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "Ninuo", "texto": "No debimos venir a este lugar.", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "Ninuo", "texto": "Tengo que salir de aquí.", "lado": "izq", "retrato": retrato_ninuo_asustado}
	], jugador)
	await SistemaDe_dialogo.dialogo_terminado
	activar_escape()

func activar_escape():
	dialogos.mision.text = "¡Escapa de La Tunda!"
	aviso_salida.show()

	var nodo_activo = tunda_real if (revelada and tunda_real != null) else madre
	# Apaga colisiones de La Tunda para que nada la empuje ni la trabe al perseguir
	if nodo_activo is CollisionObject2D:
		nodo_activo.collision_layer = 0
		nodo_activo.collision_mask = 0
	if madre is CollisionObject2D:
		madre.collision_layer = 0
		madre.collision_mask = 0

	jugador.set_physics_process(true)
	jugador.puede_moverse = true
	tiempo_gracia = 0.5
	persecucion_activa = true
	cambiar_iluminacion(Color(0.40, 0.45, 0.60), 5.0)

func perseguir_jugador(delta):
	if not persecucion_activa or SistemaDe_dialogo.activo:
		actualizar_animacion_npc(tunda_real, Vector2.ZERO, "Tunda-")
		return

	var nodo_activo = tunda_real if (revelada and tunda_real != null) else madre
	if nodo_activo == null or jugador == null:
		return

	if tiempo_gracia > 0:
		tiempo_gracia -= delta
		actualizar_animacion_npc(nodo_activo, Vector2.ZERO, "Tunda-")
		return

	# Camina directo hacia Ninuo sin desviarse ni salir volando
	var direccion = (jugador.global_position - nodo_activo.global_position).normalized()
	nodo_activo.global_position += direccion * velocidad_tunda * delta
	actualizar_animacion_npc(nodo_activo, direccion, "Tunda-")

	if jugador.global_position.distance_to(salida.global_position) <= 40:
		aviso_salida.hide()
		dialogos.mision.text = "¡No hay salida!"

	if jugador.global_position.distance_to(nodo_activo.global_position) <= 45:
		actualizar_animacion_npc(nodo_activo, Vector2.ZERO, "Tunda-")
		jugador_atrapado()


func jugador_atrapado():
	if final_iniciado:
		return

	persecucion_activa = false
	
	aviso_salida.hide()

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "La Tunda", "texto": "¿Creías que podías escapar?", "lado": "der", "retrato": retrato_tunda_real},
		{"nombre": "Ninuo", "texto": "¡Déjame regresar a casa!", "lado": "izq", "retrato": retrato_ninuo_asustado},
		{"nombre": "La Tunda", "texto": "Ahora nunca podrás escapar...", "lado": "der", "retrato": retrato_tunda_real},
		{"nombre": "Ninuo", "texto": "¡NO!", "lado": "izq", "retrato": retrato_ninuo_asustado}
	], jugador)
	await SistemaDe_dialogo.dialogo_terminado
	final_captura()

func cambiar_iluminacion(color_final: Color, duracion: float):
	if tween_oscuridad != null and tween_oscuridad.is_valid():
		tween_oscuridad.kill()
	tween_oscuridad = create_tween()
	tween_oscuridad.tween_property(oscuridad, "color", color_final, duracion)

func final_captura():
	if final_iniciado:
		return

	final_iniciado = true
	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)
	dialogos.get_node("objetivos").hide()
	texto_final.text = "Fin del Prólogo"
	finalizar_escena()

func finalizar_escena():
	pantalla_negra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto_final.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto_final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_final.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto_final.add_theme_font_size_override("font_size", 72)
	texto_final.hide()
	pantalla_negra.modulate.a = 0.0
	pantalla_negra.show()
	var transicion = create_tween()
	transicion.tween_property(pantalla_negra, "modulate:a", 1.0, 3.0)
	await transicion.finished
	texto_final.show()
	await get_tree().create_timer(2.0).timeout
	if siguiente_escena != null:
		get_tree().change_scene_to_packed(siguiente_escena)
		
func actualizar_animacion_npc(npc: Node2D, direccion: Vector2, prefijo: String) -> void:
	if npc == null:
		return
	var anim: AnimatedSprite2D = npc.find_child("AnimatedSprite2D", true, false)
	if anim == null or anim.sprite_frames == null:
		return
	
	var sufijo := "Frente"
	if direccion.length() > 0.05:
		if abs(direccion.x) > abs(direccion.y):
			sufijo = "Derecha" if direccion.x > 0 else "Izquierda"
		else:
			sufijo = "Abajo" if direccion.y > 0 else "Arriba"
	
	var nombre_anim := prefijo + sufijo
	if anim.sprite_frames.has_animation(nombre_anim):
		if anim.animation != nombre_anim or not anim.is_playing():
			anim.play(nombre_anim)
