extends CanvasLayer

@onready var contenedor_vidas = get_node_or_null("ContenedorVidas")
var tween_brillo: Tween


func actualizar_vidas(vida_actual: int, puede_curar: bool = false):
	if contenedor_vidas == null:
		contenedor_vidas = find_child("ContenedorVidas", true, false)

	if contenedor_vidas == null:
		return

	# Detenemos cualquier animación de brillo anterior
	if tween_brillo != null and tween_brillo.is_running():
		tween_brillo.kill()

	# Aplicamos el estado base (sin brillo)
	_animar_brillo(0.0, vida_actual)

	# Si la curación está cargada, iniciamos un pulso brillante infinito
	if puede_curar:
		tween_brillo = create_tween().set_loops()
		tween_brillo.tween_method(_animar_brillo.bind(vida_actual), 0.0, 1.0, 0.45)
		tween_brillo.tween_method(_animar_brillo.bind(vida_actual), 1.0, 0.0, 0.45)


func _animar_brillo(intensidad: float, vida_actual: int):
	if contenedor_vidas == null:
		return

	var corazones = contenedor_vidas.get_children()
	for i in range(corazones.size()):
		if i < vida_actual:
			# Corazones llenos: pulsan entre blanco normal y blanco/dorado brillante
			corazones[i].modulate = Color.WHITE.lerp(Color(4.5, 4.5, 2.5, 1.0), intensidad)
		else:
			# Corazones vacíos: pulsan suavemente para no confundirlos con vidas llenas
			corazones[i].modulate = Color(0.2, 0.2, 0.2, 0.4).lerp(Color(0.7, 0.7, 0.5, 0.7), intensidad)
