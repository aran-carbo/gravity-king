extends CharacterBody2D

@export var velocidad = 120.0
@export var distancia_ataque = 20.0

var jugador: CharacterBody2D

func _ready():
	jugador = get_tree().get_first_node_in_group("jugador")


func _physics_process(delta):

	if jugador == null:
		return

	# Calcular dirección hacia el jugador
	var direccion = global_position.direction_to(jugador.global_position)

	# Mover al enemigo
	velocity = direccion * velocidad

	move_and_slide()

	# Girar el sprite hacia donde se mueve
	if velocity.x != 0:
		$Sprite2D.flip_h = velocity.x < 0
