extends Area2D

@export_group("Retratos Diálogo")
@export var retrato_padre_normal: Texture2D
@export var retrato_padre_enojado: Texture2D
@export var retrato_secretaria: Texture2D

@export_group("Siguiente Escena (Sala de Noche)")
@export_file("*.tscn") var escena_sala_noche: String

@onready var sonido_timbre: AudioStreamPlayer2D = find_child("SonidoTimbre", true, false)

@onready var cartel: Label = $Label

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var llamada_contestada: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Crea el cartel "[E] Contestar" automáticamente
	if cartel: cartel.visible = false
	
	if sonido_timbre and sonido_timbre.stream:
		sonido_timbre.play()

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not llamada_contestada:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not llamada_contestada and Input.is_key_pressed(KEY_E):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema != null and not sistema.activo:
			contestar_llamada(sistema)

func contestar_llamada(sistema: Node) -> void:
	llamada_contestada = true
	cartel.visible = false
	
	var hud = get_parent().find_child("HUD", true, false)
	if hud and hud.has_method("ocultar_hud"):
		hud.ocultar_hud()

	if sonido_timbre:
		sonido_timbre.stop()
	
	var conversacion := [
		{"nombre": "Jhon", "texto": "¿Aló? Buenos días, ¿con quién hablo?", "lado": "izq", "retrato": retrato_padre_normal},
		{"nombre": "Secretaria (Voz)", "texto": "Buenos días señor. Le llamamos de la escuela para informarle que su hijo no asistió hoy a las primeras clases.", "lado": "der", "retrato": retrato_secretaria},
		{"nombre": "Jhon", "texto": "¿Cómo que no fue? Si salió temprano de la casa...", "lado": "izq", "retrato": retrato_padre_enojado},
		{"nombre": "Secretaria (Voz)", "texto": "Tampoco vinieron sus compañeros Mateo y Camila. Queríamos avisarle por si usted sabía algo.", "lado": "der","retrado":retrato_secretaria},
		{"nombre": "Jhon", "texto": "Ay ese muchacho... no, señora, no se nada... muchas gracias por avisarme. Se han de haber escapado, mas tarde han de aparecer", "lado": "izq", "retrato": retrato_padre_enojado}
	]
	
	sistema.iniciar_dialogo(conversacion, jugador_ref)
	await sistema.dialogo_terminado
	
	# Actualiza misión y pasa con fundido a negro a la Escena 2 (Sala de Noche)
	var mision = get_parent().find_child("MisionLabel", true, false)
	if mision:
		mision.text = "Pasaron las horas y Ninuo aún no regresa..."
	
	await get_tree().create_timer(1.2).timeout
	pasar_a_la_noche()

func pasar_a_la_noche() -> void:
	if escena_sala_noche == "":
		push_warning("Falta asignar la Escena Sala Noche en el Inspector de Telefono.")
		return
	
	var capa := CanvasLayer.new()
	capa.layer = 20
	var telon := ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	telon.size = Vector2(1152, 648)
	capa.add_child(telon)
	get_tree().root.add_child(capa)
	
	var tween := create_tween()
	tween.tween_property(telon, "color:a", 1.0, 0.8)
	await tween.finished
	
	get_tree().change_scene_to_file(escena_sala_noche)
	capa.queue_free()
