
extends AudioStreamPlayer

const GENERAL = "res://sonidos/AmbienteGeneral.mp3"
const SUSPENSO = "res://sonidos/Suspenso.mp3"

var escena_anterior: String = ""
var pista_actual: String = ""
var transicion: Tween


func _ready() -> void:
	stop()


func _process(_delta: float) -> void:
	var escena = get_tree().current_scene

	if escena == null:
		return

	var ruta = escena.scene_file_path

	if ruta != escena_anterior:
		escena_anterior = ruta
		actualizar_musica(ruta)



func actualizar_musica(ruta: String) -> void:
	var escena = ruta.get_file().to_lower()

	match escena:

		"menú.tscn":
			cambiar_musica("musica_noche.mp3", -18.0)

		"juego.tscn":
			cambiar_musica("musica_triste.mp3", -18.0)

		"calle_casas.tscn", "calle_tiendas.tscn", "escuela.tscn":
			cambiar_musica("musica_escuela.mp3", -18.0)

		"bosque.tscn":
			cambiar_musica("musica_bosque.mp3", -20.0)

		"sala_escenapadre.tscn", "salapadrenoche.tscn":
			cambiar_musica("musica_triste.mp3", -18.0)

		"ciudadnoche_casa.tscn", "cidadnoche_tiendas.tscn", "escuelapadrenoche.tscn":
			cambiar_musica("musica_noche.mp3", -20.0)

		"bosquepadre.tscn":
			cambiar_musica("musica_bosque.mp3", -19.0)

		"biblioteca.tscn", "biblioteca_adentro.tscn", "abuelo.tscn":
			cambiar_musica("musica_noche.mp3", -20.0)

		"casa_culto.tscn":
			cambiar_musica("musica_bosque.mp3", -19.5)
		"escena_9.tscn":
			if transicion != null:
				transicion.kill()
			stop()

		"escena_10.tscn":
			cambiar_musica("musica_final.mp3", -18.0)

		_:
			cambiar_musica("musica_noche.mp3", -20.0)
			
func cambiar_musica(
	archivo: String,
	volumen: float = -14.0,
	alternativa: String = GENERAL
) -> void:

	var ruta = "res://sonidos/" + archivo

	if not ResourceLoader.exists(ruta):
		ruta = alternativa

	if transicion != null:
		transicion.kill()

	stream_paused = false

	# No reiniciar si ya suena la misma pista
	if pista_actual == ruta and playing:
		transicion = create_tween()
		transicion.tween_property(
			self, "volume_db", volumen, 1.0
		)
		return

	transicion = create_tween()

	if playing:
		transicion.tween_property(
			self, "volume_db", -45.0, 0.7
		)

	transicion.tween_callback(
		_iniciar_pista.bind(ruta)
	)

	transicion.tween_property(
		self, "volume_db", volumen, 1.2
	)


func _iniciar_pista(ruta: String) -> void:
	stop()

	var audio = load(ruta) as AudioStream

	if audio == null:
		return

	stream = audio.duplicate()

	if stream is AudioStreamMP3:
		stream.loop = true

	pista_actual = ruta
	volume_db = -45.0
	stream_paused = false
	play()
