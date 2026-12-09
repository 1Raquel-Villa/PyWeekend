extends Area2D

@export var nombre_npc: String = "Bibliotecario"
@export var retrato: Texture2D
@export_multiline var lineas: PackedStringArray = [
	"Bienvenido. Si buscas algo concreto, dime.",
	"Buscaba un libro sobre leyendas urbanas.",
]
@export var nombres_por_linea: PackedStringArray = [
	"Bibliotecario",
	"Padre",
]
@export var retrato_en_linea: PackedInt32Array = [0, -1]
@export var objetivo_al_terminar: String = "Revisa el libro marcado en la estantería."

@onready var aviso: Label = get_node_or_null("Aviso") as Label

var jugador_cerca: bool = false


func _root(nombre: String) -> Node:
	return get_tree().root.get_node_or_null(nombre)


func _dialogue_ui() -> Node:
	return _root("DialogueUI")


func _quest_hud() -> Node:
	return _root("QuestHUD")


func _dialogo_activo() -> bool:
	var dialogue_ui := _dialogue_ui()
	return dialogue_ui != null and bool(dialogue_ui.get("activo"))


func _ready() -> void:
	if aviso:
		aviso.hide()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

	var dialogue_ui := _dialogue_ui()
	if dialogue_ui != null \
			and dialogue_ui.has_signal("dialogo_terminado") \
			and not dialogue_ui.is_connected("dialogo_terminado", _on_dialogo_terminado):
		dialogue_ui.connect("dialogo_terminado", _on_dialogo_terminado)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	if _dialogo_activo():
		return

	jugador_cerca = true
	_mostrar_aviso("E hablar")


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return

	jugador_cerca = false
	if aviso:
		aviso.hide()


func _process(_delta: float) -> void:
	if jugador_cerca and not _dialogo_activo():
		if Input.is_action_just_pressed("interactuar"):
			hablar()


func hablar() -> void:
	var dialogue_ui := _dialogue_ui()
	if dialogue_ui == null or not dialogue_ui.has_method("iniciar"):
		push_error("Bibliotecario: DialogueUI no está listo.")
		return

	if aviso:
		aviso.hide()

	dialogue_ui.call("iniciar", _construir_lineas())

	var quest_hud := _quest_hud()
	if quest_hud != null and quest_hud.has_method("set_objetivo") and not objetivo_al_terminar.is_empty():
		quest_hud.call("set_objetivo", objetivo_al_terminar)


func _construir_lineas() -> Array[Dictionary]:
	var resultado: Array[Dictionary] = []

	for i in lineas.size():
		var nombre_linea: String = nombre_npc
		if i < nombres_por_linea.size() and not nombres_por_linea[i].is_empty():
			nombre_linea = nombres_por_linea[i]

		var textura_linea: Texture2D = null
		if i < retrato_en_linea.size():
			var indice_retrato: int = retrato_en_linea[i]
			if indice_retrato == 0:
				textura_linea = retrato

		resultado.append({
			"nombre": nombre_linea,
			"texto": lineas[i],
			"retrato": textura_linea,
		})

	return resultado


func _on_dialogo_terminado() -> void:
	if jugador_cerca and not _dialogo_activo():
		_mostrar_aviso("E hablar")


func _mostrar_aviso(texto: String) -> void:
	if aviso == null:
		return
	aviso.text = texto
	aviso.show()
