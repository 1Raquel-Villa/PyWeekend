extends StaticBody2D

@export_group("Retratos del NPC")
@export var retrato_normal: Texture2D
@export var retrato_hablando: Texture2D

@export_group("Retratos del Padre")
@export var padre_normal: Texture2D

var zona_interaccion: Area2D = null
var cartel_hablar: Label = null
var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var hablado: bool = false


func _ready() -> void:
	zona_interaccion = get_node_or_null("ZonaInteraccion") as Area2D
	cartel_hablar = get_node_or_null("Cartel") as Label

	if zona_interaccion == null:
		push_error("Bibliotecario: falta el nodo hijo 'ZonaInteraccion' (Area2D)")
		return
	if cartel_hablar == null:
		push_error("Bibliotecario: falta el nodo hijo 'Cartel' (Label)")
		return

	cartel_hablar.visible = false   # nace oculto; solo sale al acercarse

	zona_interaccion.body_entered.connect(_on_body_entered)
	zona_interaccion.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not hablado:
		jugador_cerca = true
		jugador_ref = body
		cartel_hablar.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel_hablar.visible = false


func _input(event: InputEvent) -> void:
	if jugador_cerca and not hablado \
			and event is InputEventKey and event.pressed and event.keycode == KEY_V:
		var dialogo = get_node_or_null("/root/SistemaDe_dialogo")
		if dialogo == null:
			push_error("Falta el autoload /root/SistemaDe_dialogo")
			return
		if dialogo.activo:
			return
		get_viewport().set_input_as_handled()   # que la V no avance el diálogo al abrirlo
		iniciar_dialogo_npc(dialogo)


func iniciar_dialogo_npc(dialogo: Node) -> void:
	cartel_hablar.visible = false

	var lineas: Array = [
		{"nombre": "Bibliotecario", "texto": "Buenas noches ¿Le puedo ayudar en algo?", "lado": "der", "retrato": retrato_normal},
		{"nombre": "Padre", "texto": "Buenas noches ¿Tiene algún libro sobre leyendas del Ecuador?", "lado": "izq", "retrato": padre_normal},
		{"nombre": "Bibliotecario", "texto": "Uhhhhhh por las webas, me parece teníamos un libro.", "lado": "der", "retrato": retrato_hablando},
		{"nombre": "Bibliotecario", "texto": "¡Vea! Pasa que yo entré a trabajar hace no mucho, pongale hace 2 semanas.", "lado": "der", "retrato": retrato_hablando},
		{"nombre": "Bibliotecario", "texto": "Entonces no se bien donde estén colocados algunos libros.", "lado": "der", "retrato": retrato_hablando},
		{"nombre": "Padre", "texto": "Mmmm ¿Lo puedo tomar prestado si lo encuentro?", "lado": "izq", "retrato": padre_normal},
		{"nombre": "Bibliotecario", "texto": "Bueno amigo, pero dele rápido que estamos hasta las cachimbas con la hora de cerrada.", "lado": "der", "retrato": retrato_hablando},
		{"nombre": "Padre", "texto": "Ok ... gracias.", "lado": "izq", "retrato": padre_normal},
		]

	dialogo.iniciar_dialogo(lineas, jugador_ref)   # ← pasa el jugador: así se congela
	await dialogo.dialogo_terminado
	hablado = true
	if jugador_cerca:
		cartel_hablar.visible = true
