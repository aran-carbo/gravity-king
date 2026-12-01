extends Control

@export_file("*.tscn") var ruta_menu_principal: String = "res://Escenas/menu_principal.tscn"


func _on_boton_continuar_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(ruta_menu_principal)
