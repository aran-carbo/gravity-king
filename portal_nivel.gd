extends Area2D

@export_file("*.tscn") var siguiente_nivel: String
var cambiando: bool = false


func _ready():
	monitoring = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	print("Portal tocado por: ", body.name)
	if cambiando:
		return

	if body.is_in_group("jugador") or body.name == "Player":
		if siguiente_nivel == "":
			print("ERROR: Falta asignar 'Siguiente Nivel' en el Inspector.")
			return

		print("Cargando escena: ", siguiente_nivel)
		cambiando = true
		get_tree().change_scene_to_file.call_deferred(siguiente_nivel)
