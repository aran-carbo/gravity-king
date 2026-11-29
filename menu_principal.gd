extends Control

@export_file("*.tscn") var ruta_nivel_1: String = "res://Escenas/nivel_1.tscn"

@onready var menu_botones: VBoxContainer = $MenuBotones
@onready var boton_continuar: Button = $MenuBotones/BotonContinuar
@onready var boton_nueva_partida: Button = $MenuBotones/BotonNuevaPartida
@onready var boton_ajustes: Button = $MenuBotones/BotonAjustes

@onready var panel_ajustes: PanelContainer = $PanelAjustes
@onready var slider_volumen: HSlider = $PanelAjustes/VBoxContainer/SliderVolumen
@onready var check_pantalla: CheckButton = $PanelAjustes/VBoxContainer/CheckPantallaCompleta
@onready var boton_volver: Button = $PanelAjustes/VBoxContainer/BotonVolver


func _ready():
	menu_botones.visible = true
	panel_ajustes.visible = false

	# Desactiva "Continuar" si todavía no se ha guardado ningún nivel
	boton_continuar.disabled = not Guardado.hay_partida_guardada()

	# Sincroniza los controles de ajustes con el estado actual
	var bus_master = AudioServer.get_bus_index("Master")
	slider_volumen.value = db_to_linear(AudioServer.get_bus_volume_db(bus_master))
	check_pantalla.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

	# Conecta botones y ajustes automáticamente
	boton_continuar.pressed.connect(_on_continuar_pressed)
	boton_nueva_partida.pressed.connect(_on_nueva_partida_pressed)
	boton_ajustes.pressed.connect(_on_ajustes_pressed)
	boton_volver.pressed.connect(_on_volver_pressed)
	slider_volumen.value_changed.connect(_on_volumen_changed)
	check_pantalla.toggled.connect(_on_pantalla_completa_toggled)


func _on_continuar_pressed():
	Guardado.cargar_partida()


func _on_nueva_partida_pressed():
	Guardado.borrar_partida()
	get_tree().change_scene_to_file(ruta_nivel_1)


func _on_ajustes_pressed():
	menu_botones.visible = false
	panel_ajustes.visible = true


func _on_volver_pressed():
	panel_ajustes.visible = false
	menu_botones.visible = true


func _on_volumen_changed(valor: float):
	var bus_master = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_master, valor <= 0.01)
	AudioServer.set_bus_volume_db(bus_master, linear_to_db(valor))


func _on_pantalla_completa_toggled(activado: bool):
	if activado:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
