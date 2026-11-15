extends Area2D

@export var dano: int = 1


func _ready():
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	# Comprueba si el cuerpo que entró es el jugador
	if body.has_method("caer_en_pinchos"):
		body.caer_en_pinchos(dano)
		
