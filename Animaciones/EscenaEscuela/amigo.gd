extends CharacterBody2D

@export_group("Configuración del Amigo")
@export var nombre_amigo: String = "Amigo"
@export var retrato_amigo: Texture2D
@export var retrato_ninuo: Texture2D
@export_multiline var frase_amigo_1: String = "¡Hey Ninuo! Qué bueno que llegaste, ¿nos escapamos un rato hacia el bosque?"
@export_multiline var frase_ninuo: String = "Sí, vámonos antes de que nos vean entrar a clases."
@export_multiline var frase_amigo_2: String = "¡Dale! Vamos delante de ti, síguenos."

@export_group("Seguimiento")
@export var objetivo: Node2D
@export var velocidad: float = 135.0
@export var distancia_minima: float = 65.0
# Arriba en amigo.gd, debajo de distancia_minima:
@export var en_bosque: bool = false

var jugador_cerca: bool = false
var ya_hable_con_el: bool = false
var siguiendo: bool = false
var zona_interaccion: Area2D = null
var cartel_hablar: Label = null
var animacion: AnimatedSprite2D = null

func _ready() -> void:
	# Apaga colisiones físicas del padre Y de los hijos (NPC-Amigo / Amiga) para que no tranquen a Ninuo
	collision_layer = 0
	collision_mask = 0
	for cuerpo in find_children("*", "CollisionObject2D", true, false):
		if not (cuerpo is Area2D):
			cuerpo.collision_layer = 0
			cuerpo.collision_mask = 0
	
	for hijo in get_children():
		if hijo is Area2D:
			zona_interaccion = hijo
		elif hijo is Label:
			cartel_hablar = hijo
	if en_bosque:
		ya_hable_con_el = true
		siguiendo = true

	
	buscar_animacion_visible()
	
	if cartel_hablar:
		cartel_hablar.text = "[V] Hablar"
		cartel_hablar.visible = false
	
	if zona_interaccion:
		zona_interaccion.body_entered.connect(_on_body_entered)
		zona_interaccion.body_exited.connect(_on_body_exited)

func buscar_animacion_visible() -> void:
	for hijo in get_children():
		if hijo.visible:
			if hijo is AnimatedSprite2D:
				animacion = hijo
				return
			for sub in hijo.get_children():
				if sub is AnimatedSprite2D:
					animacion = sub
					return

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ninuo":
		jugador_cerca = true
		if cartel_hablar and not ya_hable_con_el:
			cartel_hablar.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Ninuo":
		jugador_cerca = false
		if cartel_hablar:
			cartel_hablar.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not ya_hable_con_el and Input.is_key_pressed(KEY_V):
		var dialogo = get_node_or_null("/root/SistemaDe_dialogo")
		if dialogo != null and not dialogo.activo:
			iniciar_charla_con_amigo(dialogo)

func iniciar_charla_con_amigo(dialogo: Node) -> void:
	if cartel_hablar:
		cartel_hablar.visible = false
	ya_hable_con_el = true
	
	var ninuo = get_parent().find_child("Ninuo", true, false)
	var conversacion := [
		{"nombre": nombre_amigo, "texto": frase_amigo_1, "lado": "der", "retrato": retrato_amigo},
		{"nombre": "Ninuo", "texto": frase_ninuo, "lado": "izq", "retrato": retrato_ninuo},
		{"nombre": nombre_amigo, "texto": frase_amigo_2, "lado": "der", "retrato": retrato_amigo}
	]
	
	dialogo.iniciar_dialogo(conversacion, ninuo)
	await dialogo.dialogo_terminado
	
	var todos_hablados := true
	for nodo in get_parent().get_children():
		if "ya_hable_con_el" in nodo and not nodo.ya_hable_con_el:
			todos_hablados = false
			break
	
	if todos_hablados:
		for nodo in get_parent().get_children():
			if "siguiendo" in nodo:
				nodo.siguiendo = true
		var mision = get_parent().find_child("mision", true, false)
		if mision:
			mision.text = "Ve al bosque con tus amigos."

func _physics_process(_delta: float) -> void:
	if animacion == null:
		buscar_animacion_visible()
		
	if not siguiendo or objetivo == null:
		actualizar_animacion(Vector2.ZERO)
		return
	
	var distancia := global_position.distance_to(objetivo.global_position)
	if distancia > distancia_minima:
		var direccion := (objetivo.global_position - global_position).normalized()
		# Mueve directo sin atorarse en esquinas de muros
		global_position += direccion * velocidad * _delta
		actualizar_animacion(direccion)
	else:
		actualizar_animacion(Vector2.ZERO)

func actualizar_animacion(direccion: Vector2) -> void:
	if animacion == null or animacion.sprite_frames == null:
		return
	
	# Detecta si usa prefijo "Amiga-" o "Amigo-"
	var prefijo := "Amigo-"
	if animacion.sprite_frames.has_animation("Amiga-Frente"):
		prefijo = "Amiga-"
		
	var sufijo := "Frente"
	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			sufijo = "Derecha" if direccion.x > 0 else "Izquierda"
		else:
			sufijo = "Abajo" if direccion.y > 0 else "Arriba"
	
	var nombre_anim := prefijo + sufijo
	if animacion.sprite_frames.has_animation(nombre_anim):
		if animacion.animation != nombre_anim or not animacion.is_playing():
			animacion.play(nombre_anim)
