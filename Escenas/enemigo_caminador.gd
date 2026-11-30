extends CharacterBody2D

@export var velocidad: float = 100.0
@export var distancia: float = 1500000000.0
@export var vidas: int = 2
@export var dano_al_jugador: int = 1

var direccion: int = 1
var posicion_inicial: Vector2

@onready var sprite = get_node_or_null("AnimatedSprite2D")
@onready var area_dano = $AreaDano


func _ready():
	posicion_inicial = global_position
	area_dano.body_entered.connect(_on_area_dano_body_entered)


func _physics_process(_delta):
	# Al mantener velocity.y en 0 y no aplicar gravedad, flota e ignora los cambios de gravedad
	velocity.x = direccion * velocidad
	velocity.y = 0.0

	move_and_slide()

	# Cambia de sentido al alcanzar la distancia máxima o al tocar una pared
	if global_position.x >= posicion_inicial.x + distancia:
		direccion = -1
	elif global_position.x <= posicion_inicial.x - distancia:
		direccion = 1
	elif is_on_wall():
		direccion *= -1

	# Voltea el dibujo horizontalmente según hacia dónde se mueva
	if sprite:
		sprite.flip_h = direccion < 0


func _on_area_dano_body_entered(body):
	if body.is_in_group("jugador") or body.name == "Player":
		if body.has_method("recibir_dano"):
			body.recibir_dano(dano_al_jugador)


func recibir_dano(cantidad: int):
	vidas -= cantidad

	# Destello rojo al recibir un golpe
	modulate = Color(2.0, 0.4, 0.4)
	await get_tree().create_timer(0.12).timeout
	modulate = Color.WHITE

	if vidas <= 0:
		queue_free()
