extends Control




func _on_circulo_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/circular.tscn")


func _on_arcoiris_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/arcoiris.tscn")


func _on_flor_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/flor.tscn")


func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/menu.tscn")
