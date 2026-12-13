extends Area2D

@export var retrato_padre_desesperado: Texture2D

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var reloj_visto: bool = false
var cartel: Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	cartel = Label.new()
	cartel.text = "[E] Ver hora"
	cartel.position = Vector2(-120, -90)
	cartel.size = Vector2(240, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 28)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 20
	add_child(cartel)
	cartel.hide()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		jugador_ref = body


func _on_body_exited(body: Node2D) -> void:
	if body == jugador_ref:
		jugador_cerca = false
		jugador_ref = null
		cartel.hide()


func _process(_delta: float) -> void:
	cartel.visible = (
		jugador_cerca
		and not reloj_visto
		and get_parent().paso_actual == 2
		and not SistemaDe_dialogo.activo
	)


func _unhandled_input(event: InputEvent) -> void:
	if not cartel.visible:
		return

	if not is_instance_valid(jugador_ref):
		return

	if not jugador_ref.puede_moverse:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		mirar_reloj(SistemaDe_dialogo)


func mirar_reloj(sistema: Node) -> void:
	reloj_visto = true
	cartel.hide()

	sistema.iniciar_dialogo([
		{
			"nombre": "Papá",
			"texto": "¡Ya son más de las ocho de la noche!",
			"lado": "izq",
			"retrato": retrato_padre_desesperado
		},
		{
			"nombre": "Papá",
			"texto": "José... ¿Dónde estás? Debí salir a buscarte antes.",
			"lado": "izq"
		},
		{
			"nombre": "Papá",
			"texto": "Tengo que encontrarlo. Empezaré por la escuela.",
			"lado": "izq"
		}
	], jugador_ref)

	await sistema.dialogo_terminado

	get_parent().avanzar_paso(3, "Sal de casa y ve a la escuela.")
