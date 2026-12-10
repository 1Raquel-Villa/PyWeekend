extends Area2D

@export var imagen_nota_grande: Texture2D
@export var retrato_padre_normal: Texture2D
@export var numero_camila: String = "48291"
@export var numero_mateo: String = "73510"

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var recogida: bool = false
var cartel: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	cartel = Label.new()
	cartel.text = "[E] Revisar nota"
	cartel.position = Vector2(-45, -45)
	cartel.visible = false
	add_child(cartel)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not recogida:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not recogida and Input.is_key_pressed(KEY_E):
		recoger_nota()

func recoger_nota() -> void:
	recogida = true
	cartel.visible = false
	
	var texto_numeros := "Teléfonos de amigos:\nCamila: " + numero_camila + "  |  Mateo: " + numero_mateo
	if has_node("/root/InventarioGlobal"):
		get_node("/root/InventarioGlobal").agregar_objeto("Nota de Teléfonos", imagen_nota_grande, texto_numeros)
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": "Aquí están los números: Camila (" + numero_camila + ") y Mateo (" + numero_mateo + ").", "lado": "izq", "retrato": retrato_padre_normal},
			{"nombre": "Papá", "texto": "(Puedo presionar [I] si necesito volver a ver la nota). Ahora iré al teléfono.", "lado": "izq", "retrato": retrato_padre_normal}
		], jugador_ref)
		await sistema.dialogo_terminado
	
	# Actualiza la misión y deja visible la nota para recordar los números
	get_parent().avanzar_paso(1, "Llama a Camila (" + numero_camila + ") y Mateo (" + numero_mateo + ").")
