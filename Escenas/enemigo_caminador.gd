extends CharacterBody2D

@export var velocidad: float = 100.0
@export var distancia: float = 1500000000.0
@export var vidas: int = 2
@export var dano_al_jugador: int = 1

var direccion: int = 1
var posicion_inicial: Vector2

@onready var sprite = get_node_or_null("AnimatedSprite2D")
@onready var area_dano = $AreaDano

@onready var detector_izq: RayCast2D = $DetectorIzquierda
@onready var detector_der: RayCast2D = $DetectorDerecha


func _ready():
	posicion_inicial = global_position
	area_dano.body_entered.connect(_on_area_dano_body_entered)
	call_deferred("_ignorar_colision_jugador")


func _ignorar_colision_jugador():
	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador is PhysicsBody2D:
		add_collision_exception_with(jugador)
		jugador.add_collision_exception_with(self)


func _physics_process(_delta):
	# Al mantener velocity.y en 0 y no aplicar gravedad, flota e ignora los cambios de gravedad
	velocity.x = direccion * velocidad
	velocity.y = 0.0

	move_and_slide()

	# Cambia de sentido si se acaba el suelo, toca una pared o llega a la distancia máxima
	if direccion > 0 and not detector_der.is_colliding() and detector_izq.is_colliding():
		direccion = -1
	elif direccion < 0 and not detector_izq.is_colliding() and detector_der.is_colliding():
		direccion = 1
	elif is_on_wall():
		direccion *= -1
	elif global_position.x >= posicion_inicial.x + distancia:
		direccion = -1
	elif global_position.x <= posicion_inicial.x - distancia:
		direccion = 1

	# Voltea el dibujo horizontalmente según hacia dónde se mueva
	if sprite and direccion != 0:
		sprite.flip_h = direccion > 0


func _on_area_dano_body_entered(body):
	if body.is_in_group("jugador") or body.name == "Player":
		if body.has_method("recibir_dano"):
			body.recibir_dano(dano_al_jugador, global_position, true)

		# Gira al enemigo en sentido contrario a tu posición para que se aleje caminando
		var dir_alejarse = sign(global_position.x - body.global_position.x)
		direccion = int(dir_alejarse) if dir_alejarse != 0 else -direccion


func recibir_dano(cantidad: int):
	vidas -= cantidad

	# Destello rojo al recibir un golpe
	modulate = Color(2.0, 0.4, 0.4)
	await get_tree().create_timer(0.12).timeout
	modulate = Color.WHITE

	if vidas <= 0:
		queue_free()
