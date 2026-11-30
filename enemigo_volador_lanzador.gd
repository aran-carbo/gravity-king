extends CharacterBody2D

@export var vida: int = 3
@export var distancia_deteccion: float = 22000.0
@export var radio_orbita: float = 6500.0       # Distancia a la que gira alrededor tuyo
@export var velocidad_vuelo: float = 13000.0   # Velocidad para acercarse y seguir la órbita
@export var velocidad_giro: float = 1.6        # Qué tan rápido da vueltas (en radianes/segundo)
@export var cadencia_disparo: float = 2.0
@export var escena_proyectil: PackedScene

var temporizador: float = 0.5
var angulo_actual: float = 0.0
var sentido_giro: float = 1.0
var detectado: bool = false
var cooldown_rebote: float = 0.0

@onready var area_dano: Area2D = get_node_or_null("AreaDano")
@onready var sprite = get_node_or_null("AnimatedSprite2D") if has_node("AnimatedSprite2D") else get_node_or_null("Sprite2D")


func _ready():
	if area_dano and not area_dano.body_entered.is_connected(_on_area_dano_body_entered):
		area_dano.body_entered.connect(_on_area_dano_body_entered)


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
	if cooldown_rebote > 0.0:
		cooldown_rebote -= delta

	var objetivo = obtener_posicion_seta()
	if objetivo == Vector2.INF:
		velocity = Vector2.ZERO
		return

	var rango_real = distancia_deteccion * 100.0 if distancia_deteccion < 1000.0 else distancia_deteccion
	var distancia = global_position.distance_to(objetivo)

	if distancia <= rango_real:
		# Al detectarte por primera vez, empieza a orbitar desde su posición actual sin dar saltos
		if not detectado:
			detectado = true
			angulo_actual = (global_position - objetivo).angle()

		# Calcula el siguiente punto en el círculo alrededor de la seta
		angulo_actual += velocidad_giro * sentido_giro * delta
		var punto_orbita = objetivo + Vector2(cos(angulo_actual), sin(angulo_actual)) * radio_orbita
		var hacia_punto = punto_orbita - global_position
		var dist_punto = hacia_punto.length()

		if dist_punto > 10.0:
			velocity = hacia_punto.normalized() * min(velocidad_vuelo, dist_punto / delta)
		else:
			velocity = Vector2.ZERO

		move_and_slide()

		# Si toca el suelo o una pared, invierte el sentido del giro para no quedarse atascado
		if get_slide_collision_count() > 0 and cooldown_rebote <= 0.0:
			sentido_giro = -sentido_giro
			angulo_actual = (global_position - objetivo).angle()
			cooldown_rebote = 0.35

		# Mira siempre hacia el jugador sin romper la escala ×100
		if sprite != null:
			sprite.flip_h = objetivo.x < global_position.x

		# Disparo periódico hacia la seta
		if escena_proyectil != null:
			temporizador -= delta
			if temporizador <= 0.0:
				disparar(objetivo)
				temporizador = cadencia_disparo
	else:
		detectado = false
		velocity = Vector2.ZERO
		temporizador = 0.5


func disparar(objetivo: Vector2):
	var proyectil = escena_proyectil.instantiate()
	var dir = (objetivo - global_position).normalized()

	proyectil.direccion = dir
	proyectil.global_position = global_position + dir * 1200.0
	get_tree().current_scene.add_child(proyectil)


func _on_area_dano_body_entered(body):
	if body.is_in_group("jugador") or body.name == "Player":
		if body.has_method("recibir_dano"):
			body.recibir_dano(1, global_position)


func recibir_dano(cantidad: int):
	vida -= cantidad

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)

	if vida <= 0:
		queue_free()
