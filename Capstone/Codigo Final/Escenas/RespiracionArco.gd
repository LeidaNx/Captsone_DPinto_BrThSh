extends Node2D

@export_range(0.0, 1.0) var progreso: float = 0.0:
	set(valor):
		progreso = clamp(valor, 0.0, 1.0)
		queue_redraw()

# Nuevas variables para controlar la estrella y el brillo al exhalar
var exhalando: bool = false
var progreso_exhalacion: float = 0.0: # 0.0 = recién empieza a exhalar, 1.0 = terminó de exhalar
	set(valor):
		progreso_exhalacion = clamp(valor, 0.0, 1.0)
		queue_redraw()

var colores = [
	Color(0.95, 0.30, 0.30),
	Color(0.98, 0.60, 0.25),
	Color(0.98, 0.85, 0.30),
	Color(0.35, 0.80, 0.45),
	Color(0.30, 0.75, 0.95),
	Color(0.40, 0.45, 0.90),
	Color(0.70, 0.45, 0.90)
]

func _draw() -> void:
	if progreso <= 0.0 and not exhalando:
		return
		
	var radio_mayor: float = 230.0
	var grosor_franja: float = 16.0
	var radio_medio: float = radio_mayor - (3 * grosor_franja) # Altura media del arcoíris
	
	# 1. DIBUJAR EL ARCOÍRIS
	if not exhalando:
		# Fase de Inhalar / Retener: crece desde los lados hacia el centro
		var inicio_izq: float = PI
		var fin_izq: float = lerp(PI, 1.5 * PI, progreso)
		var inicio_der: float = TAU
		var fin_der: float = lerp(TAU, 1.5 * PI, progreso)
		
		for i in range(colores.size()):
			var radio_actual = radio_mayor - (i * grosor_franja)
			draw_arc(Vector2.ZERO, radio_actual, inicio_izq, fin_izq, 48, colores[i], grosor_franja, true)
			draw_arc(Vector2.ZERO, radio_actual, fin_der, inicio_der, 48, colores[i], grosor_franja, true)
	else:
		# Fase de Exhalar: el arcoíris se queda COMPLETO y brilla suavemente
		var intensidad_brillo = sin(progreso_exhalacion * PI * 4.0) * 0.25 + 0.25
		for i in range(colores.size()):
			var radio_actual = radio_mayor - (i * grosor_franja)
			var color_brillante = colores[i].lightened(intensidad_brillo)
			draw_arc(Vector2.ZERO, radio_actual, PI, TAU, 64, color_brillante, grosor_franja, true)

	# 2. DIBUJAR LA ESTRELLA
	if progreso >= 0.99 and not exhalando:
		# Cuando se juntan en el centro (Retención): Estrella grande dorada en la cima
		var cima = Vector2(0, -radio_medio)
		dibujar_estrella(cima, 38.0, Color(1.0, 0.92, 0.2))
		
	elif exhalando:
		# Al exhalar: La estrella se separa en dos y viaja por el arco hacia los extremos
		var angulo_izq = lerp(1.5 * PI, PI, progreso_exhalacion)
		var angulo_der = lerp(1.5 * PI, TAU, progreso_exhalacion)
		
		var pos_izq = Vector2(cos(angulo_izq), sin(angulo_izq)) * radio_medio
		var pos_der = Vector2(cos(angulo_der), sin(angulo_der)) * radio_medio
		
		var escala_estrella = lerp(28.0, 5.0, progreso_exhalacion) # Se hacen chiquitas al llegar abajo
		var color_estrella = Color(1.0, 0.95, 0.4, 1.0 - progreso_exhalacion) # Se desvanecen suave
		
		dibujar_estrella(pos_izq, escala_estrella, color_estrella)
		dibujar_estrella(pos_der, escala_estrella, color_estrella)

# Función matemática para dibujar una estrella de 5 puntas
func dibujar_estrella(centro: Vector2, radio: float, color: Color) -> void:
	var puntos = PackedVector2Array()
	var puntas = 5
	for i in range(puntas * 2):
		var r = radio if i % 2 == 0 else radio * 0.45
		var angulo = (i * PI / puntas) - (PI / 2.0)
		puntos.append(centro + Vector2(cos(angulo), sin(angulo)) * r)
	draw_colored_polygon(puntos, color)
