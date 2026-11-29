extends StaticBody2D

@export var vida: int = 3
@export var distancia_deteccion: float = 22000.0
@export var cadencia_disparo: float = 2.0
@export var escena_proyectil: PackedScene
@export var angulo_dispersion: float = 25.0

var temporizador: float = 0.0


func buscar_cuerpo_seta(nodo: Node) -> Node2D:
	for hijo in nodo.get_children():
		if hijo is CollisionShape2D or hijo is AnimatedSprite2D or hijo is Sprite2D:
			return hijo
		var encontrado = buscar_cuerpo_seta(hijo)
		if encontrado != null:
			return encontrado
	return null


func obtener_posicion_seta() -> Vector2:
	var candidatos: Array[Node2D] = []

	for nodo in get_tree().get_nodes_in_group("jugador"):
		if nodo is Node2D:
			candidatos.append(nodo)

	if candidatos.is_empty() and get_tree().current_scene:
		for hijo in get_tree().current_scene.find_children("*Player*", "Node2D", true, false):
			if hijo is Node2D:
				candidatos.append(hijo)

	var mejor_pos: Vector2 = Vector2.INF
	var menor_dist: float = INF

	for nodo in candidatos:
		var cuerpo = buscar_cuerpo_seta(nodo)
		var pos = cuerpo.global_position if cuerpo != null else nodo.global_position
		var d = global_position.distance_to(pos)
		if d < menor_dist:
			menor_dist = d
			mejor_pos = pos

	return mejor_pos


func _physics_process(delta):
	if escena_proyectil == null:
		return

	var objetivo = obtener_posicion_seta()
	if objetivo == Vector2.INF:
		return

	# Si en el Inspector quedó el 220 antiguo, lo adapta ×100 automáticamente
	var rango_real = distancia_deteccion * 100.0 if distancia_deteccion < 1000.0 else distancia_deteccion
	var distancia = global_position.distance_to(objetivo)

	if distancia <= rango_real:
		temporizador -= delta
		if temporizador <= 0.0:
			disparar(objetivo)
			temporizador = cadencia_disparo
	else:
		temporizador = 0.2


func disparar(objetivo: Vector2):
	var dir_base = (objetivo - global_position).normalized()

	for angulo in [-angulo_dispersion, 0.0, angulo_dispersion]:
		var proyectil = escena_proyectil.instantiate()
		var dir = dir_base.rotated(deg_to_rad(angulo))

		# Asignamos dirección y posición ANTES de add_child para que nazca ya en la torreta
		proyectil.direccion = dir
		proyectil.global_position = global_position + dir * 1200.0
		get_tree().current_scene.add_child(proyectil)


func recibir_dano(cantidad: int):
	vida -= cantidad

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)

	if vida <= 0:
		queue_free()
