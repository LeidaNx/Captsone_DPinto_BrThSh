extends Control

@onready var lista_contenedor: VBoxContainer = $ScrollHistorial/ListaContenedor

func _ready() -> void:
	$volver.pressed.connect(func(): get_tree().change_scene_to_file("res://Escenas/menu.tscn"))
	
	# Abre la carpeta donde está el .exe (o user:// si estás probando en el editor)
	$abrircarpeta.pressed.connect(func():
		var ruta = OS.get_executable_path().get_base_dir() if OS.has_feature("standalone") else ProjectSettings.globalize_path("user://")
		OS.shell_open(ruta)
	)
	
	$borrar.pressed.connect(_al_borrar_todo)
	
	# Separación vertical entre tarjetas
	lista_contenedor.add_theme_constant_override("separation", 12)
	actualizar_lista_visual()


func actualizar_lista_visual() -> void:
	for hijo in lista_contenedor.get_children():
		hijo.queue_free()
		
	GestorHistorial.cargar_sesiones()
	var registros = GestorHistorial.lista_sesiones
	
	if registros.is_empty():
		var mensaje_vacio = Label.new()
		mensaje_vacio.text = "Aún no hay sesiones completadas. ¡Completa un ejercicio para verlo aquí!"
		mensaje_vacio.add_theme_font_size_override("font_size", 20)
		mensaje_vacio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lista_contenedor.add_child(mensaje_vacio)
		return
		
	for i in range(registros.size()):
		var item = registros[i]
		
		# 1. CREAR LA TARJETA (PanelContainer con bordes redondeados)
		var tarjeta = PanelContainer.new()
		var estilo_tarjeta = StyleBoxFlat.new()
		estilo_tarjeta.bg_color = Color(0.18, 0.22, 0.30, 0.95) # Azul pizarra elegante
		estilo_tarjeta.corner_radius_top_left = 10
		estilo_tarjeta.corner_radius_top_right = 10
		estilo_tarjeta.corner_radius_bottom_left = 10
		estilo_tarjeta.corner_radius_bottom_right = 10
		estilo_tarjeta.content_margin_left = 20
		estilo_tarjeta.content_margin_right = 20
		estilo_tarjeta.content_margin_top = 14
		estilo_tarjeta.content_margin_bottom = 14
		estilo_tarjeta.border_width_left = 4
		estilo_tarjeta.border_color = Color(0.30, 0.75, 0.95) # Borde izquierdo celeste decorativo
		tarjeta.add_theme_stylebox_override("panel", estilo_tarjeta)
		
		# 2. CONTENEDOR INTERNO DE LA FILA
		var fila = HBoxContainer.new()
		fila.add_theme_constant_override("separation", 20)
		
		# 3. TEXTO FORMATEADO CON ÍCONOS Y TAMAÑO LEGIBLE
		var etiqueta = Label.new()
		var fecha_limpia = str(item["fecha"]).replace("T", "  |  Hora: ")
		var antes = str(item.get("antes", "No registrado"))
		var despues = str(item.get("despues", "No registrado"))
		etiqueta.text = "✨ " + str(item["ejercicio"]).to_upper() + " (" + str(item["ciclos"]) + " ciclos)\n📅 " + fecha_limpia + "\n🧠 Evolución: " + antes + "  ➡️  " + despues
		etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		etiqueta.add_theme_font_size_override("font_size", 17)
		
		# 4. BOTÓN ELIMINAR ESTILIZADO EN ROJO SUAVE
		var btn_eliminar = Button.new()
		btn_eliminar.text = " 🗑️ Eliminar "
		btn_eliminar.add_theme_font_size_override("font_size", 16)
		var estilo_btn = StyleBoxFlat.new()
		estilo_btn.bg_color = Color(0.75, 0.22, 0.25)
		estilo_btn.corner_radius_top_left = 6
		estilo_btn.corner_radius_top_right = 6
		estilo_btn.corner_radius_bottom_left = 6
		estilo_btn.corner_radius_bottom_right = 6
		btn_eliminar.add_theme_stylebox_override("normal", estilo_btn)
		btn_eliminar.pressed.connect(_al_eliminar_uno.bind(i))
		
		# 5. ENSAMBLAR TODO
		fila.add_child(etiqueta)
		fila.add_child(btn_eliminar)
		tarjeta.add_child(fila)
		lista_contenedor.add_child(tarjeta)

func _al_eliminar_uno(indice: int) -> void:
	GestorHistorial.eliminar_sesion(indice)
	actualizar_lista_visual()

func _al_borrar_todo() -> void:
	GestorHistorial.borrar_todo()
	actualizar_lista_visual()
