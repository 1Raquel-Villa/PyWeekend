extends Area2D

@export_file("*.tscn") var escena_destino: String
@export_file("*.tscn") var escena_si_padre_desperto: String
@export var punto_llegada: String = "" # Ej: "desde_casa", "desde_casas", "desde_tiendas"
@export var automatico_al_pisar: bool = true # True para bordes de calle, False si pide tecla E
@export var texto_cartel: String = "[E] Entrar"
@export var paso_minimo_requerido: int = 0
@export var mensaje_bloqueo: String = "Aún no puedo salir de casa."
@export var requiere_biblioteca_habilitada: bool = false
@export var requiere_anciano_escuchado: bool = false
@export var requiere_libro_leido: bool = false
@export var requiere_pistas_escuela: bool = false

var jugador_cerca: bool = false
var cambiando: bool = false
var cartel: Label = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if not automatico_al_pisar:
		cartel = Label.new()
		cartel.text = texto_cartel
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


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		if automatico_al_pisar:
			cambiar_escena()
		elif cartel:
			cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		if cartel:
			cartel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if automatico_al_pisar or not jugador_cerca or cambiando:
		return

	if SistemaDe_dialogo.activo:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		cambiar_escena()


func cambiar_escena() -> void:
	if requiere_pistas_escuela:
		var escuela = get_parent()

		if not escuela.has_method("puede_entrar_bosque"):
			return

		if not escuela.puede_entrar_bosque():
			if not SistemaDe_dialogo.activo:
				SistemaDe_dialogo.iniciar_dialogo([
					{
						"nombre": "Papá",
						"texto": "Todavía debo buscar más pistas antes de entrar al bosque.",
						"lado": "ninguno"
					}
				], escuela.get_node("Padre"))
			return

	if requiere_anciano_escuchado and not Global.anciano_escuchado:
		return

	if requiere_biblioteca_habilitada and not Global.biblioteca_habilitada:
		return

	if requiere_libro_leido and not Global.libro_leido:
		return

	if paso_minimo_requerido > 0 and "paso_actual" in get_parent():
		if get_parent().paso_actual < paso_minimo_requerido:
			var sistema = get_node_or_null("/root/SistemaDe_dialogo")
			if sistema and not sistema.activo:
				sistema.iniciar_dialogo([
					{"nombre": "Papá", "texto": mensaje_bloqueo, "lado": "ninguno"}
				], get_tree().get_first_node_in_group("jugador"))
			return

	if cambiando or escena_destino == "":
		return
	cambiando = true
	
	if has_node("/root/Global") and punto_llegada != "":
		get_node("/root/Global").punto_aparicion = punto_llegada
	
	# Fundido a negro suave
	var capa := CanvasLayer.new()
	capa.layer = 20
	var telon := ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	telon.size = Vector2(1152, 648)
	capa.add_child(telon)
	get_tree().root.add_child(capa)
	
	var tween := create_tween()
	tween.tween_property(telon, "color:a", 1.0, 0.35)
	await tween.finished
	
	var destino_final := escena_destino
	if escena_si_padre_desperto != "" and has_node("/root/Global"):
		if get_node("/root/Global").padre_ya_desperto:
			destino_final = escena_si_padre_desperto
	
	get_tree().change_scene_to_file(destino_final)

	capa.queue_free()
