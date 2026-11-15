extends Area2D

# Crea un selector de archivos en el Inspector para elegir a qué nivel lleva este portal
@export_file("*.tscn") var siguiente_nivel: String
var cambiando: bool = false


func _ready():
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if cambiando:
		return

	if body.is_in_group("jugador"):
		if siguiente_nivel == "":
			print("AVISO: No has asignado ningún 'Siguiente Nivel' en el Inspector del portal.")
			return

		cambiando = true
		# Guardamos la vida y los golpes actuales antes de cambiar de escena
		DatosJuego.guardar_estado(body.vida_actual, body.golpes_actuales)
		
		# Cambiamos de escena de forma segura tras terminar el cálculo de físicas
		get_tree().change_scene_to_file.call_deferred(siguiente_nivel)
