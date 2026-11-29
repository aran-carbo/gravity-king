extends StaticBody2D

@export var enemigos: Array[Node2D] = []

var abierta: bool = false

@onready var colision: CollisionShape2D = $CollisionShape2D


func _ready():
	# Guarda solo los enemigos válidos que hayas asignado en el Inspector
	var enemigos_validos: Array[Node2D] = []
	for enemigo in enemigos:
		if is_instance_valid(enemigo):
			enemigos_validos.append(enemigo)
			if not enemigo.tree_exited.is_connected(_on_enemigo_eliminado):
				enemigo.tree_exited.connect(_on_enemigo_eliminado)

	enemigos = enemigos_validos


func _on_enemigo_eliminado():
	if abierta or not is_inside_tree():
		return

	# Comprueba si todavía queda vivo algún enemigo de esta zona
	for enemigo in enemigos:
		if is_instance_valid(enemigo) and not enemigo.is_queued_for_deletion():
			return

	abrir_puerta()


func abrir_puerta():
	if abierta:
		return
	abierta = true

	# Quita la colisión para que la seta pueda cruzar
	if colision:
		colision.set_deferred("disabled", true)

	# Desvanece la puerta suavemente y la elimina
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	await tween.finished
	queue_free()
