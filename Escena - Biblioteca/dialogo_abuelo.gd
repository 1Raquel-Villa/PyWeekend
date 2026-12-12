extends Area2D

@export_group("Retratos Dead Plate")
@export var retrato_abuelo_normal: Texture2D
@export var retrato_abuelo_serio: Texture2D
@export var retrato_padre_preocupado: Texture2D
@export var retrato_padre_confundido: Texture2D
@export var retrato_padre_sorprendido: Texture2D
@export var retrato_padre_decidido: Texture2D

@export_group("Seguimiento del Abuelo")
@export var velocidad_abuelo: float = 135.0
@export var distancia_minima: float = 65.0

var jugador_cerca: bool = false
var jugador_ref: Node2D = null
var conversacion_hecha: bool = false
var segunda_charla_hecha: bool = false
var siguiendo: bool = false
var cartel: Label

@onready var abuelo_nodo: CharacterBody2D = get_parent() as CharacterBody2D
@onready var animacion: AnimatedSprite2D = abuelo_nodo.find_child("AnimatedSprite2D", true, false)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	cartel = Label.new()
	cartel.text = "Conversar [V]"
	cartel.position = Vector2(-45, -55)
	cartel.visible = false
	add_child(cartel)
	
	# Si regresa de la biblioteca con el libro, lo ubica frente a la puerta y habilita la 2da charla
	if has_node("/root/InventarioGlobal") and get_node("/root/InventarioGlobal").tiene_objeto("Libro de La Tunda"):
		conversacion_hecha = true
		jugador_ref = get_tree().current_scene.find_child("Padre", true, false)
		if jugador_ref and abuelo_nodo:
			# Coloca al Padre recién salido de la puerta y al Abuelo esperándolo cerca
			jugador_ref.global_position = abuelo_nodo.global_position + Vector2(-90, 0)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Padre" or body.is_in_group("jugador"):
		jugador_cerca = true
		jugador_ref = body
		var tiene_libro: bool = has_node("/root/InventarioGlobal") and get_node("/root/InventarioGlobal").tiene_objeto("Libro de La Tunda")

		if (not conversacion_hecha) or (tiene_libro and not segunda_charla_hecha):
			cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Padre" or body.is_in_group("jugador"):
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if not jugador_cerca or not Input.is_key_pressed(KEY_V):
		return
		
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema == null or sistema.activo:
		return
	
	var tiene_libro: bool = has_node("/root/InventarioGlobal") and get_node("/root/InventarioGlobal").tiene_objeto("Libro de La Tunda")

	
	if not conversacion_hecha and not tiene_libro:
		iniciar_primera_charla(sistema)
	elif tiene_libro and not segunda_charla_hecha:
		iniciar_segunda_charla(sistema)

func iniciar_primera_charla(sistema: Node) -> void:
	conversacion_hecha = true
	cartel.visible = false
	
	var hud = get_tree().current_scene.find_child("HUD", true, false)
	if hud:
		hud.visible = false
	
	var charla := [
		{"nombre": "Anciano", "texto": "¿Por qué tan alterado hijo?", "lado": "der", "retrato": retrato_abuelo_normal},
		{"nombre": "Papá", "texto": "Debo buscar sobre algo... algo que se llevó a mi hijo.", "lado": "izq", "retrato": retrato_padre_preocupado},
		{"nombre": "Anciano", "texto": "¿Podría ser de la Tunda?", "lado": "der", "retrato": retrato_abuelo_serio},
		{"nombre": "Papá", "texto": "¿Qué?", "lado": "izq", "retrato": retrato_padre_confundido},
		{"nombre": "Anciano", "texto": "Un ser que cambia de forma y se lleva a niños y hombres infieles.", "lado": "der", "retrato": retrato_abuelo_serio},
		{"nombre": "Papá", "texto": "...", "lado": "izq", "retrato": retrato_padre_sorprendido},
		{"nombre": "Anciano", "texto": "Busca en la biblioteca sobre ella, yo solo sé un poco sobre ese ser.", "lado": "der", "retrato": retrato_abuelo_normal}
	]
	
	sistema.iniciar_dialogo(charla, jugador_ref)
	await sistema.dialogo_terminado
	
	if hud:
		hud.visible = true
		var tarea = hud.find_child("Tarea", true, false)
		if tarea:
			tarea.text = "Entra a la biblioteca y busca información sobre La Tunda."

func iniciar_segunda_charla(sistema: Node) -> void:
	segunda_charla_hecha = true
	cartel.visible = false
	
	var hud = get_tree().current_scene.find_child("HUD", true, false)
	if hud:
		hud.visible = false
	
	var charla := [
		{"nombre": "Papá", "texto": "¡Señor! Encontré un libro que explica cómo romper el hechizo de La Tunda.", "lado": "izq", "retrato": retrato_padre_decidido},
		{"nombre": "Anciano", "texto": "No podrás hacerlo tú solo, hijo. Yo conozco los rezos antiguos... te ayudaré con el ritual.", "lado": "der", "retrato": retrato_abuelo_serio},
		{"nombre": "Papá", "texto": "Muchas gracias... Vámonos rápido a mi casa antes de que sea tarde.", "lado": "izq", "retrato": retrato_padre_decidido}
	]
	
	sistema.iniciar_dialogo(charla, jugador_ref)
	await sistema.dialogo_terminado
	
	# Apaga colisiones físicas del Abuelo para que no tranque al Padre al seguirlo
	if abuelo_nodo:
		abuelo_nodo.collision_layer = 0
		abuelo_nodo.collision_mask = 0
	
	siguiendo = true
	
	if hud:
		hud.visible = true
		var tarea = hud.find_child("Tarea", true, false)
		if tarea:
			tarea.text = "Regresa a tu casa con el anciano para preparar el ritual."

func _physics_process(delta: float) -> void:
	if not siguiendo or abuelo_nodo == null or jugador_ref == null:
		actualizar_animacion(Vector2.ZERO)
		return
	
	var distancia := abuelo_nodo.global_position.distance_to(jugador_ref.global_position)
	if distancia > distancia_minima:
		var direccion := (jugador_ref.global_position - abuelo_nodo.global_position).normalized()
		abuelo_nodo.global_position += direccion * velocidad_abuelo * delta
		actualizar_animacion(direccion)
	else:
		actualizar_animacion(Vector2.ZERO)

func actualizar_animacion(direccion: Vector2) -> void:
	if animacion == null or animacion.sprite_frames == null:
		return
	
	var anim_nombre := "Abuelo-Frente"
	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			anim_nombre = "Abuelo-Derecha" if direccion.x > 0 else "Abuelo-Izquierda"
		else:
			anim_nombre = "Abuelo-Abajo" if direccion.y > 0 else "Abuelo-Arriba"
	
	if animacion.sprite_frames.has_animation(anim_nombre):
		if animacion.animation != anim_nombre or not animacion.is_playing():
			animacion.play(anim_nombre)
