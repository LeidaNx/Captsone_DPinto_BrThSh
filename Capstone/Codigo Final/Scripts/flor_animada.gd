extends Node2D

@export_range(0.0, 1.0) var apertura: float = 0.0:
	set(valor):
		apertura = clamp(valor, 0.0, 1.0)
		queue_redraw()

var exhalando: bool = false
var progreso_exhalacion: float = 0.0:
	set(valor):
		progreso_exhalacion = clamp(valor, 0.0, 1.0)
		queue_redraw()

func _draw() -> void:
	var cantidad_petalos: int = 8
	var radio_petalo: float = lerp(22.0, 58.0, apertura)
	var distancia_centro: float = lerp(12.0, 62.0, apertura)
	var rotacion_base: float = apertura * 0.6
	
	var color_petalo = Color(0.96, 0.45, 0.68, 0.9) # Rosado suave
	var color_centro = Color(1.0, 0.85, 0.2)        # Amarillo cálido
	
	if apertura >= 0.99 or exhalando:
		color_petalo = color_petalo.lightened(0.2)
		color_centro = color_centro.lightened(0.2)

	# 1. Tallo y hojas
	draw_line(Vector2(0, 20), Vector2(0, 150), Color(0.35, 0.75, 0.45), 8.0, true)
	draw_circle(Vector2(-18, 90), 14.0, Color(0.35, 0.75, 0.45))
	draw_circle(Vector2(18, 110), 14.0, Color(0.35, 0.75, 0.45))

	# 2. Pétalos que crecen y giran
	for i in range(cantidad_petalos):
		var angulo = (TAU / cantidad_petalos) * i + rotacion_base
		var pos_petalo = Vector2(cos(angulo), sin(angulo)) * distancia_centro
		draw_circle(pos_petalo, radio_petalo, color_petalo)
		
	# 3. Centro de la flor
	var radio_centro = lerp(20.0, 36.0, apertura)
	draw_circle(Vector2.ZERO, radio_centro, color_centro)
	
	# 4. Partículas de polen al exhalar
	if exhalando and progreso_exhalacion > 0.0:
		for i in range(12):
			var angulo_polen = (TAU / 12.0) * i + (progreso_exhalacion * 1.5)
			var distancia_polen = lerp(20.0, 180.0, progreso_exhalacion)
			var pos_polen = Vector2(cos(angulo_polen), sin(angulo_polen)) * distancia_polen
			pos_polen.y -= progreso_exhalacion * 40.0
			draw_circle(pos_polen, 5.0, Color(1.0, 0.95, 0.5, 1.0 - progreso_exhalacion))
