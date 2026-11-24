extends CharacterBody2D

@export var velocidad_salto_x: float = 7500.0
@export var fuerza_salto_y: float = -20500.0
@export var fuerza_salto_muro: float = -24500.0
@export var gravedad: float = 36000.0
@export var tiempo_entre_saltos: float = 1.0
@export var distancia_deteccion: float = 22000.0
@export var vidas: int = 3
@export var dano_al_jugador: int = 1

var temporizador_salto: float = 0.0
var direccion_salto_x: float = 0.0

@onready var sprite = get_node_or_null("AnimatedSprite2D")
@onready var area_dano: Area2D = get_node_or_null("AreaDano")


func _ready():
	add_to_group("enemigos")
	temporizador_salto = tiempo_entre_saltos

	if sprite == null:
		sprite = get_node_or_null("Sprite2D")

	if area_dano == null:
		for hijo in get_children():
			if hijo is Area2D:
				area_dano = hijo
				break

	if area_dano:
		if not area_dano.body_entered.is_connected(_on_area_dano_body_entered):
			area_dano.body_entered.connect(_on_area_dano_body_entered)


func obtener_posicion_seta() -> Vector2:
	var jugador: Node2D = null

	for nodo in get_tree().get_nodes_in_group("jugador"):
		if nodo is Node2D and nodo != self and not is_ancestor_of(nodo):
			if nodo.name == "Player" or jugador == null:
				jugador = nodo

	if jugador == null and get_tree().current_scene:
		var p = get_tree().current_scene.find_child("Player", true, false)
		if p is Node2D and p != self:
			jugador = p

	if jugador == null:
		return Vector2.INF

	var col = jugador.find_child("CollisionShape2D", true, false)
	if col is Node2D:
		return col.global_position

	return jugador.global_position


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravedad * delta
		# Mantiene el avance horizontal en el aire aunque roce una pared al subir
		velocity.x = direccion_salto_x * velocidad_salto_x
	else:
		velocity.x = 0.0
		direccion_salto_x = 0.0

		var objetivo = obtener_posicion_seta()
		if objetivo != Vector2.INF:
			var distancia = global_position.distance_to(objetivo)
			if distancia <= distancia_deteccion:
				temporizador_salto -= delta
				if temporizador_salto <= 0.0:
					saltar_hacia(objetivo)
					temporizador_salto = tiempo_entre_saltos
			else:
				temporizador_salto = 0.3

	move_and_slide()


func saltar_hacia(objetivo: Vector2):
	var dir_x = sign(objetivo.x - global_position.x)
	if dir_x == 0:
		dir_x = 1

	direccion_salto_x = dir_x
	velocity.x = direccion_salto_x * velocidad_salto_x

	# Si está pegado a una pared o escalón, salta más alto para superarlo
	if is_on_wall():
		velocity.y = fuerza_salto_muro
	else:
		velocity.y = fuerza_salto_y

	if sprite and "flip_h" in sprite:
		sprite.flip_h = dir_x < 0


func _on_area_dano_body_entered(body):
	if body.is_in_group("jugador") or body.name == "Player":
		if body.has_method("recibir_dano"):
			body.recibir_dano(dano_al_jugador)


func recibir_dano(cantidad: int):
	vidas -= cantidad

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)

	if vidas <= 0:
		queue_free()
