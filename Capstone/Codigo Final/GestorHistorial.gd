extends Node

var lista_sesiones: Array = []

func obtener_ruta() -> String:
	if not OS.has_feature("editor"):
		return OS.get_executable_path().get_base_dir().path_join("sesiones_completadas.json")
	return "user://sesiones_completadas.json"

func _ready() -> void:
	cargar_sesiones()

func guardar_nueva_sesion(nombre_ejercicio: String, ciclos: int, estado_antes: String = "No registrado", estado_despues: String = "No registrado") -> void:
	var registro = {
		"fecha": Time.get_datetime_string_from_system(false, true),
		"ejercicio": nombre_ejercicio,
		"ciclos": ciclos,
		"antes": estado_antes,
		"despues": estado_despues
	}
	lista_sesiones.append(registro)
	guardar_en_disco()

func eliminar_sesion(indice: int) -> void:
	if indice >= 0 and indice < lista_sesiones.size():
		lista_sesiones.remove_at(indice)
		guardar_en_disco()

func borrar_todo() -> void:
	lista_sesiones.clear()
	guardar_en_disco()

func guardar_en_disco() -> void:
	var archivo = FileAccess.open(obtener_ruta(), FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(lista_sesiones, "\t"))
		archivo.close()

func cargar_sesiones() -> void:
	var ruta = obtener_ruta()
	if not FileAccess.file_exists(ruta):
		return
	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo:
		var json = JSON.new()
		if json.parse(archivo.get_as_text()) == OK:
			lista_sesiones = json.get_data()
		archivo.close()
