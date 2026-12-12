extends CanvasLayer

signal ritual_completado

@export var imagen_6_piezas: Texture2D

var piezas: Array[TextureRect] = []
var destinos: Array[Vector2] = []
var pieza_arrastrando: TextureRect = null
var indice_arrastrando: int = -1
var offset_arrastre: Vector2 = Vector2.ZERO
var encajadas: Array[bool] = [false, false, false, false, false, false]
var cartel_guia: Label

func _ready() -> void:
	layer = 12
	if imagen_6_piezas != null:
		construir_tablero()

func iniciar_con_imagen(tex: Texture2D) -> void:
	imagen_6_piezas = tex
	construir_tablero()

func construir_tablero() -> void:
	# Fondo oscuro detrás del rompecabezas
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.85)

	fondo.size = Vector2(1152, 648)
	add_child(fondo)
	
	cartel_guia = Label.new()
	cartel_guia.text = "Arrastra las 6 piezas con el mouse para armar el sello del ritual"
	cartel_guia.position = Vector2(226, 25)
	cartel_guia.size = Vector2(700, 40)
	cartel_guia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel_guia.add_theme_font_size_override("font_size", 22)
	add_child(cartel_guia)
	
	# Marco guía en el centro donde encajan las 6 piezas (3 columnas x 2 filas)
	var ancho_celda := 165.0
	var alto_celda := 165.0
	var inicio_tablero := Vector2(328, 150)
	
	var marco := ReferenceRect.new()
	marco.position = inicio_tablero
	marco.size = Vector2(ancho_celda * 3, alto_celda * 2)
	marco.border_color = Color(0.9, 0.65, 0.3, 0.6)
	marco.border_width = 3.0
	marco.editor_only = false
	add_child(marco)
	
	if imagen_6_piezas == null:
		push_error("Asigna la imagen de las 6 piezas en el Inspector de MinijuegoRitual.")
		return
	
	var w_tex := imagen_6_piezas.get_width() / 3.0
	var h_tex := imagen_6_piezas.get_height() / 2.0
	
	# Posiciones desordenadas alrededor del tablero para que el jugador las arrastre
	var posiciones_inicio := [
		Vector2(60, 110), Vector2(880, 110), Vector2(60, 310),
		Vector2(880, 310), Vector2(150, 470), Vector2(810, 470)
	]
	
	for fila in range(2):
		for col in range(3):
			var idx := fila * 3 + col
			var atlas := AtlasTexture.new()
			atlas.atlas = imagen_6_piezas
			atlas.region = Rect2(col * w_tex, fila * h_tex, w_tex, h_tex)
			
			var pieza := TextureRect.new()
			pieza.texture = atlas
			pieza.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pieza.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			# Ligeramente más grande que la celda para que los encastres de rompecabezas se superpongan
			pieza.size = Vector2(205, 205)
			pieza.position = posiciones_inicio[idx]
			add_child(pieza)
			
			piezas.append(pieza)
			# Destino exacto centrado en cada celda (3x2)
			destinos.append(inicio_tablero + Vector2(col * ancho_celda - 20, fila * alto_celda - 20))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			# Busca de adelante hacia atrás qué pieza tocó el mouse
			for i in range(piezas.size() - 1, -1, -1):
				if not encajadas[i] and piezas[i].get_global_rect().has_point(event.position):
					pieza_arrastrando = piezas[i]
					indice_arrastrando = i
					offset_arrastre = event.position - pieza_arrastrando.position
					pieza_arrastrando.move_to_front()
					break
		else:
			if pieza_arrastrando != null:
				verificar_encaje()
				pieza_arrastrando = null
				indice_arrastrando = -1
	
	elif event is InputEventMouseMotion and pieza_arrastrando != null:
		pieza_arrastrando.position = event.position - offset_arrastre

func verificar_encaje() -> void:
	var dist := pieza_arrastrando.position.distance_to(destinos[indice_arrastrando])
	if dist <= 55.0:
		# Encaja automáticamente en su lugar
		pieza_arrastrando.position = destinos[indice_arrastrando]
		encajadas[indice_arrastrando] = true
		comprobar_victoria()

func comprobar_victoria() -> void:
	for ok in encajadas:
		if not ok:
			return
	
	cartel_guia.text = "¡El círculo del ritual está completo!"
	await get_tree().create_timer(1.0).timeout
	ritual_completado.emit()
	queue_free()
