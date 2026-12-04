extends Control




func _on_play_pressed():
	get_tree().change_scene_to_file("res://Escenas/indice.tscn")



func _on_quit_pressed():
	get_tree().quit()


func _on_datos_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/pantalla_historial.tscn")
