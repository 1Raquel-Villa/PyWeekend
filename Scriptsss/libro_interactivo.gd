extends Area2D

@export_group("Imágenes del Libro")
@export var imagen_libro_abierto: Texture2D
@export var retrato_padre_sorprendido: Texture2D

var jugador_cerca := false
var inspeccionando := false
var pagina_encontrada := false
var pausa_anterior := false
var animacion: Tween

var boton_buscar: Button
var textura_portada: Texture2D

@onready var aviso: Label = $TextoLibro
@onready var pantalla: Control = $VistaLibro/Pantalla
@onready var sombra: ColorRect = $VistaLibro/Pantalla/Sombra
@onready var libro_grande: TextureRect = $VistaLibro/Pantalla/Centro/LibroGrande

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	aviso.hide()
	pantalla.hide()
	sombra.color = Color.BLACK
	sombra.color.a = 0.0
	
	if libro_grande:
		textura_portada = libro_grande.texture
	
	# Añade el botón directamente a VistaLibro (CanvasLayer) y oculto al inicio
	boton_buscar = Button.new()
	boton_buscar.text = "Buscar"
	boton_buscar.size = Vector2(180, 48)
	boton_buscar.position = Vector2((1152.0 - 180.0) / 2.0, 560.0) # Centrado exacto en 1152x648
	boton_buscar.add_theme_font_size_override("font_size", 22)
	boton_buscar.visible = false
	boton_buscar.pressed.connect(_on_boton_buscar_presionado)
	$VistaLibro.add_child(boton_buscar)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = true
	if not inspeccionando:
		aviso.show()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = false
	aviso.hide()

func _process(_delta: float) -> void:
	if inspeccionando:
		if Input.is_action_just_pressed("interactuar") or Input.is_action_just_pressed("ui_cancel"):
			cerrar_libro()
	elif jugador_cerca and Input.is_action_just_pressed("interactuar"):
		abrir_libro()

func abrir_libro() -> void:
	if libro_grande.texture == null:
		push_error("Asigna una imagen a LibroGrande > Texture.")
		return

	inspeccionando = true
	aviso.hide()
	pantalla.show()
	boton_buscar.visible = true

	# Oculta el texto viejo de "IndicacionCerrar" si estorba abajo
	var ind_cerrar = pantalla.find_child("IndicacionCerrar", true, false)
	if ind_cerrar:
		ind_cerrar.hide()
	
	if pagina_encontrada and imagen_libro_abierto != null:
		libro_grande.texture = imagen_libro_abierto
		boton_buscar.text = "Cerrar"
	else:
		libro_grande.texture = textura_portada
		boton_buscar.text = "Buscar"
	
	pantalla.set_anchors_preset(Control.PRESET_FULL_RECT)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	boton_buscar.move_to_front()
	
	libro_grande.pivot_offset = libro_grande.size / 2.0
	libro_grande.scale = Vector2(0.1, 0.1)
	libro_grande.modulate.a = 0.0
	sombra.color.a = 0.0

	pausa_anterior = get_tree().paused
	get_tree().paused = true

	animacion = create_tween().set_parallel(true)
	animacion.tween_property(sombra, "color:a", 0.7, 0.3)
	animacion.tween_property(libro_grande, "modulate:a", 1.0, 0.25)
	animacion.tween_property(
		libro_grande, "scale", Vector2.ONE, 0.35
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_boton_buscar_presionado() -> void:
	if not pagina_encontrada:
		pagina_encontrada = true
		if imagen_libro_abierto != null:
			libro_grande.texture = imagen_libro_abierto
			# Ajusta el tamaño del libro abierto para que se lea nítido sin tapar el botón
			libro_grande.custom_minimum_size = Vector2(680, 440)
		boton_buscar.text = "Guardar y cerrar"
		
		if has_node("/root/InventarioGlobal"):
			var inv = get_node("/root/InventarioGlobal")
			if not inv.tiene_objeto("Libro de La Tunda"):
				inv.agregar_objeto(
					"Libro de La Tunda",
					imagen_libro_abierto,
					"Cómo romper el hechizo: Oraciones comunitarias, agua bendita, velas, humo de tabaco y bulla.",
					"¡Aquí está! 'La Tunda'... Ahora sé cómo romper su hechizo.",
					retrato_padre_sorprendido
				)
	else:
		cerrar_libro()

func cerrar_libro() -> void:
	if animacion != null and animacion.is_running():
		animacion.kill()

	pantalla.hide()
	boton_buscar.visible = false

	inspeccionando = false
	get_tree().paused = pausa_anterior

	if pagina_encontrada:
		var tarea = get_tree().current_scene.find_child("Tarea", true, false)
		if tarea:
			tarea.text = "Sal de la biblioteca y busca ayuda para el ritual."
		
		var puerta_bloq = get_parent().find_child("Puerta bloqueo", true, false)
		if puerta_bloq:
			for hijo in puerta_bloq.get_children():
				if hijo is CollisionShape2D:
					hijo.set_deferred("disabled", true)

	if jugador_cerca:
		aviso.show()

func _exit_tree() -> void:
	if inspeccionando:
		get_tree().paused = pausa_anterior
