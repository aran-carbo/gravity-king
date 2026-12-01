extends AudioStreamPlayer

@export var musica_menu: AudioStream
@export var musica_niveles: AudioStream

var ultima_escena: Node = null


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta):
	var escena_actual = get_tree().current_scene
	if escena_actual == null or escena_actual == ultima_escena:
		return

	ultima_escena = escena_actual

	# Si hay un jugador en la escena es un nivel; si no, es el menú o la pantalla final
	var en_nivel = get_tree().get_first_node_in_group("jugador") != null
	var pista_deseada = musica_niveles if en_nivel else musica_menu

	if pista_deseada != null and stream != pista_deseada:
		stream = pista_deseada
		play()
	elif pista_deseada != null and not playing:
		play()
