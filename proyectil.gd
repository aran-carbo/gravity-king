extends Area2D

var velocidad: float = 12000.0
var dano: int = 1
var direccion: Vector2 = Vector2.ZERO


func _ready():
	set_physics_process(true)
	velocidad = 12000.0

	print("Bala -> pos: ", global_position, " | dir: ", direccion)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	# Se destruye sola a los 5 segundos si no choca con nada
	await get_tree().create_timer(5.0).timeout
	queue_free()


func _physics_process(delta):
	global_position += direccion * velocidad * delta


func _on_body_entered(body):
	# Ignora a las torretas y a otros enemigos
	if body.is_in_group("enemigos") or "Torreta" in body.name:
		return

	# Daña al jugador y desaparece
	if body.is_in_group("jugador") or body.name == "Player":
		if body.has_method("recibir_dano"):
			body.recibir_dano(dano)
		queue_free()
		return

	# Desaparece al chocar con paredes o suelo
	queue_free()
