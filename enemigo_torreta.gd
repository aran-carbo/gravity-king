extends StaticBody2D

@export var vida: int = 3
@export var distancia_deteccion: float = 220.0
@export var cadencia_disparo: float = 2.0
@export var escena_proyectil: PackedScene

var jugador: Node2D = null
var temporizador: float = 0.0


func _ready():
	jugador = get_tree().get_first_node_in_group("jugador")


func _physics_process(delta):
	if jugador == null or escena_proyectil == null:
		return

	var distancia = global_position.distance_to(jugador.global_position)

	# Solo dispara si estás dentro de su rango
	if distancia <= distancia_deteccion:
		temporizador -= delta
		if temporizador <= 0.0:
			disparar()
			temporizador = cadencia_disparo
	else:
		# Pequeña pausa antes del primer disparo cuando vuelves a acercarte
		temporizador = 0.4


func disparar():
	var proyectil = escena_proyectil.instantiate()
	
	# Calculamos la dirección exacta hacia ti EN ESTE INSTANTE
	proyectil.direccion = (jugador.global_position - global_position).normalized()
	proyectil.global_position = global_position
	
	# Lo añadimos a la escena principal para que sea independiente del enemigo
	get_tree().current_scene.add_child(proyectil)


func recibir_dano(cantidad: int):
	vida -= cantidad

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)

	if vida <= 0:
		queue_free()
