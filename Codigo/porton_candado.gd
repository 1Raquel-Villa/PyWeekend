extends Area2D

@export_group("Imágenes y Retratos")
@export var imagen_candado_zoom: Texture2D
@export var fondo_escuela_abierta: Texture2D
@export var retrato_padre_preocupado: Texture2D

@export_group("Nodos del Portón")
@export var fondo_escuela: Sprite2D
@export var barrera_porton: StaticBody2D

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var porton_abierto: bool = false
var en_zoom: bool = false
var cartel: Label

# UI del zoom del candado
var capa_candado: CanvasLayer
var etiqueta_candado: Label
var boton_usar: Button

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	cartel = Label.new()
	cartel.text = "Entrar [E]"
	cartel.position = Vector2(-35, -45)
	cartel.visible = false
	add_child(cartel)
	
	construir_interfaz_candado()

func construir_interfaz_candado() -> void:
	capa_candado = CanvasLayer.new()
	capa_candado.layer = 9
	capa_candado.visible = false
	add_child(capa_candado)
	
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.8)
	fondo.size = Vector2(1152, 648)
	capa_candado.add_child(fondo)
	
	etiqueta_candado = Label.new()
	etiqueta_candado.text = "Necesita una llave"
	etiqueta_candado.position = Vector2(326, 65)
	etiqueta_candado.size = Vector2(500, 45)
	etiqueta_candado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_candado.add_theme_font_size_override("font_size", 28)
	capa_candado.add_child(etiqueta_candado)
	
	var foto_candado := TextureRect.new()
	foto_candado.texture = imagen_candado_zoom
	foto_candado.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto_candado.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto_candado.position = Vector2(401, 130)
	foto_candado.size = Vector2(350, 340)
	capa_candado.add_child(foto_candado)
	
	boton_usar = Button.new()
	boton_usar.text = "Usar llave"
	boton_usar.position = Vector2(496, 500)
	boton_usar.size = Vector2(160, 45)
	boton_usar.pressed.connect(_on_usar_llave_presionado)
	capa_candado.add_child(boton_usar)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not porton_abierto:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not porton_abierto and not en_zoom and Input.is_key_pressed(KEY_E):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema and sistema.activo:
			return
		abrir_zoom_candado()

func abrir_zoom_candado() -> void:
	en_zoom = true
	cartel.visible = false
	if jugador_ref:
		jugador_ref.puede_moverse = false
	
	var tiene_llave := false
	if has_node("/root/InventarioGlobal"):
		tiene_llave = get_node("/root/InventarioGlobal").tiene_objeto("Llave de la Escuela")
	
	if tiene_llave:
		boton_usar.visible = true
		capa_candado.visible = true
	else:
		# Muestra el zoom del candado 1.5s sin botón y luego el pensamiento del padre
		boton_usar.visible = false
		capa_candado.visible = true
		await get_tree().create_timer(1.5).timeout
		capa_candado.visible = false
		en_zoom = false
		
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema:
			sistema.iniciar_dialogo([
				{"nombre": "Papá", "texto": "Debo buscar la llave.", "lado": "izq", "retrato": retrato_padre_preocupado}
			], jugador_ref)
			await sistema.dialogo_terminado
		elif jugador_ref:
			jugador_ref.puede_moverse = true

func _on_usar_llave_presionado() -> void:
	capa_candado.visible = false
	en_zoom = false
	porton_abierto = true
	
	# Cambia el dibujo del portón a abierto y desactiva la colisión que bloqueaba el paso
	if fondo_escuela and fondo_escuela_abierta:
		fondo_escuela.texture = fondo_escuela_abierta
	if barrera_porton:
		for hijo in barrera_porton.get_children():
			if hijo is CollisionShape2D:
				hijo.set_deferred("disabled", true)
	
	var tarea = get_parent().find_child("Tarea", true, false)
	if tarea:
		tarea.text = "Busca pistas de los niños dentro de la escuela."
	
	if jugador_ref:
		jugador_ref.puede_moverse = true
