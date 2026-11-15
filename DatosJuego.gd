extends Node

var tiene_datos_guardados: bool = false
var vida_actual: int = 5
var golpes_actuales: int = 0


func guardar_estado(vida: int, golpes: int):
	vida_actual = vida
	golpes_actuales = golpes
	tiene_datos_guardados = true


func reiniciar():
	tiene_datos_guardados = false
	golpes_actuales = 0
