extends Area2D

@export_file("*.tscn") var next_scene_path: String
@export var requiere_interaccion: bool = false
@export var requiere_biblioteca_habilitada: bool = false
@export var requiere_libro_leido: bool = false

var jugador_cerca := false
var cambiando := false

@onready var texto_puerta: Label = get_node_or_null("TextoPuerta") as Label


func _ready() -> void:
	if texto_puerta != null:
		texto_puerta.hide()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	print("Entró en puerta: ", body.name, " | grupo jugador: ", body.is_in_group("jugador"))

	if cambiando or not body.is_in_group("jugador"):
		return

	jugador_cerca = true
	print("Jugador cerca de la puerta.")

	if requiere_interaccion:
		if texto_puerta != null:
			texto_puerta.show()
	else:
		iniciar_cambio()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false
		if texto_puerta != null:
			texto_puerta.hide()
		print("Jugador se alejó de la puerta.")


func _process(_delta: float) -> void:
	if requiere_interaccion and jugador_cerca and not cambiando:
		if Input.is_action_just_pressed("interactuar"):
			print("Tecla E detectada. Cambiando de escena…")
			iniciar_cambio()


func iniciar_cambio() -> void:
	if requiere_libro_leido and not Global.libro_leido:
		return
	if requiere_biblioteca_habilitada and not Global.biblioteca_habilitada:
		return
	if next_scene_path.is_empty():
		push_error("Door: falta asignar la escena de destino en el Inspector.")
		return

	cambiando = true
	print("Cambiando a: ", next_scene_path)
	change_scene.call_deferred()


func change_scene() -> void:
	var capa = CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var telon = ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(telon, "color:a", 1.0, 0.35)

	await tween.finished

	var error = get_tree().change_scene_to_file(next_scene_path)

	if error != OK:
		capa.queue_free()
		cambiando = false
		push_error("No se pudo abrir la escena: " + next_scene_path)
