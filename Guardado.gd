extends Node

const RUTA_GUARDADO = "user://partida.cfg"


func guardar_nivel(ruta_nivel: String):
	if ruta_nivel == "":
		return

	var config = ConfigFile.new()
	config.set_value("partida", "nivel", ruta_nivel)

	var error = config.save(RUTA_GUARDADO)
	if error == OK:
		print("Partida guardada en: ", ruta_nivel)


func hay_partida_guardada() -> bool:
	return FileAccess.file_exists(RUTA_GUARDADO)


func obtener_nivel_guardado() -> String:
	if not hay_partida_guardada():
		return ""

	var config = ConfigFile.new()
	if config.load(RUTA_GUARDADO) != OK:
		return ""

	return config.get_value("partida", "nivel", "")


func cargar_partida() -> bool:
	var ruta_nivel = obtener_nivel_guardado()
	if ruta_nivel != "" and ResourceLoader.exists(ruta_nivel):
		get_tree().call_deferred("change_scene_to_file", ruta_nivel)
		return true
	return false


func borrar_partida():
	if hay_partida_guardada():
		DirAccess.remove_absolute(RUTA_GUARDADO)
