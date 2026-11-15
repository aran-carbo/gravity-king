extends Area2D

@export var velocidad: float = 150.0
@export var dano: int = 1
@export var tiempo_vida: float = 4.0

var direccion: Vector2 = Vector2.RIGHT:
	set(valor):
		direccion = valor
		rotation = direccion.angle() # Orienta el sprite hacia donde viaja


func _ready():
	body_entered.connect(_on_body_entered)
	
	# Se elimina automáticamente tras unos segundos si no choca con nada
	await get_tree().create_timer(tiempo_vida).timeout
	queue_free()


func _physics_process(delta):
	# Avanza siempre en línea recta sin cambiar de rumbo
	position += direccion * velocidad * delta


func _on_body_entered(body):
	# Si golpea al jugador, le quita vida
	if body.has_method("recibir_dano"):
		body.recibir_dano(dano)
	
	# Tanto si toca al jugador como si choca contra una pared/suelo, desaparece
	queue_free()
