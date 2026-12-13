extends Area2D

@export_file("*.tscn") var escena_destino: String
@export var requiere_hablar_con_papa: bool = true

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var cartel: Label
var cambiando_escena: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	cartel = Label.new()
	cartel.text = "[E] Salir"
	cartel.position = Vector2(-100, -85)
	cartel.size = Vector2(200, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 28)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 10
	add_child(cartel)
	cartel.hide()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		jugador_ref = body
		cartel.show()


func _on_body_exited(body: Node2D) -> void:
	if body == jugador_ref:
		jugador_cerca = false
		jugador_ref = null
		cartel.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or cambiando_escena:
		return

	if SistemaDe_dialogo.activo:
		return

	if not jugador_ref.puede_moverse:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		intentar_salir()


func intentar_salir() -> void:
	var papa = get_parent().find_child("NPC-Padre", true, false)

	if requiere_hablar_con_papa:
		if papa and not papa.discusion_completada:
			SistemaDe_dialogo.iniciar_dialogo([
				{
					"nombre": "José",
					"texto": "Debería hablar con papá antes de irme...",
					"lado": "ninguno"
				}
			], jugador_ref)
			return

	var destino = "res://Animaciones/Calles_de_día/Calle_casa/calle_casas.tscn"

	if not ResourceLoader.exists(destino):
		push_error("No se encuentra la calle de las casas.")
		return

	cambiando_escena = true
	jugador_ref.puede_moverse = false
	cartel.hide()

	Global.punto_aparicion = "desde_casa"

	var capa = CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var telon = ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(telon, "color:a", 1.0, 0.6)
	await tween.finished

	var error = get_tree().change_scene_to_file(destino)

	if error != OK:
		capa.queue_free()
		cambiando_escena = false
		if is_instance_valid(jugador_ref):
			jugador_ref.puede_moverse = true
		cartel.show()
