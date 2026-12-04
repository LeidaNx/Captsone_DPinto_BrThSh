extends Control

@onready var status_label: Label = $Label
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var action_button: Button = $Button
@onready var counter_label: Label = $CounterLabel
@onready var background: ColorRect = $ColorRect

@onready var panel_instrucciones: ColorRect = $intro
@onready var entendido: Button = $intro/VBoxContainer/entendido
@onready var panel_emocion: ColorRect = $PanelEmocion
@onready var pregunta_emocion: Label = $PanelEmocion/VBoxContainer/PreguntaEmocion

var emocion_inicial: String = ""
var emocion_final: String = ""
var evaluando_inicio: bool = true

const FRASES_MOTIVACIONALES = [
	"«Sentir miedo o ansiedad no te hace débil; detenerte a respirar te hace valiente.»",
	"«No tienes que romper el cascarón de un golpe; basta con dar un pequeño paso hoy.»",
	"«Está bien no estar bien todo el tiempo. Hoy elegiste cuidarte, y eso ya es ganar.»",
	"«Fallas el 100% de los tiros que no lanzas, pero hoy te atreviste a intentarlo.»",
	"«Tu ritmo es tuyo. Nadie te apura para salir, lo importante es que sigues avanzando.»",
	"«Las tormentas en la cabeza siempre pasan; tú ya tienes la llave para volver a la calma.»"
]

# Estados del ejercicio
enum State { READY, INHALING, HOLDING_AIR, EXHALING }
var current_state: State = State.READY

# Tiempos del ciclo (4s inhalar, 2s retener, 6s exhalar)
var inhale_speed: float = 25.0   # 100% / 4 segundos para inhalar
var exhale_speed: float = 16.67  # 100% / 6 segundos para exhalar
var hold_duration: float = 2.0   # 2 segundos aguantando el aire
var hold_timer: float = 0.0

# Contador
var completed_cycles: int = 0
var target_cycles: int = 2 

# Colores
var color_fondo_base: Color = Color("f0f2f5")
var color_fondo_expansion: Color = Color("dbeafe")
var color_barra_inhalar: Color = Color("3b82f6")
var color_barra_retener: Color = Color("eab308")
var color_barra_exhalar: Color = Color("10b981")

var sb_fill: StyleBoxFlat

func _ready() -> void:
	progress_bar.value = 0
	progress_bar.max_value = 100
	
	sb_fill = StyleBoxFlat.new()
	progress_bar.add_theme_stylebox_override("fill", sb_fill)
	sb_fill.bg_color = color_barra_inhalar
	
	$volver.pressed.connect(func(): 
		GestorAudio.silenciar() 
		get_tree().change_scene_to_file("res://Escenas/indice.tscn")
	)
	
	panel_instrucciones.visible = true
	entendido.pressed.connect(_cerrar_instrucciones)
	
	$PanelEmocion/VBoxContainer/FilaCaritas/ansioso.pressed.connect(func(): _seleccionar_emocion("Muy Ansioso 😰"))
	$PanelEmocion/VBoxContainer/FilaCaritas/nervioso.pressed.connect(func(): _seleccionar_emocion("Nervioso 😟"))
	$PanelEmocion/VBoxContainer/FilaCaritas/tranquilo.pressed.connect(func(): _seleccionar_emocion("Tranquilo 😌"))
	
	evaluando_inicio = true
	pregunta_emocion.text = "Antes de empezar, ¿cómo te sientes ahora?"
	panel_emocion.visible = true
	
	background.color = color_fondo_base
	update_counter_text()
	reset_to_ready_state()
	
	action_button.button_down.connect(_on_button_down)
	action_button.button_up.connect(_on_button_up)

func _process(delta: float) -> void:
	match current_state:
		State.INHALING:
			if progress_bar.value < progress_bar.max_value:
				progress_bar.value += inhale_speed * delta
				
				var peso: float = progress_bar.value / 100.0
				background.color = color_fondo_base.lerp(color_fondo_expansion, peso)
				GestorAudio.sonar_respiracion(peso, true)
				
				if progress_bar.value >= progress_bar.max_value:
					progress_bar.value = progress_bar.max_value
					current_state = State.HOLDING_AIR
					hold_timer = hold_duration
					sb_fill.bg_color = color_barra_retener
		
		State.HOLDING_AIR:
			GestorAudio.sonar_campana_estrella()
			if hold_timer > 0:
				hold_timer -= delta
				status_label.text = "¡Aire lleno! MANTÉN PRESIONADO... " + str(snapped(hold_timer, 0.01)) + "s"
				
				if hold_timer <= 0:
					hold_timer = 0
					status_label.text = "¡Perfecto! Ahora SUELTA el botón para exhalar"
					action_button.text = "¡Suelta ya!"
					sb_fill.bg_color = color_barra_exhalar
					
		State.EXHALING:
			if progress_bar.value > 0:
				progress_bar.value -= exhale_speed * delta
				
				var peso: float = progress_bar.value / 100.0
				background.color = color_fondo_base.lerp(color_fondo_expansion, peso)
				GestorAudio.sonar_respiracion(peso, false)
				
				if progress_bar.value <= 0:
					progress_bar.value = 0
					completed_cycles += 1
					update_counter_text()
					
					if completed_cycles >= target_cycles:
						end_exercise()
					else:
						reset_to_ready_state()

func _on_button_down() -> void:
	if current_state == State.READY:
		current_state = State.INHALING
		sb_fill.bg_color = color_barra_inhalar
		status_label.text = "Inhalando... Llena tus pulmones con calma"

func _on_button_up() -> void:
	if current_state == State.INHALING:
		interrumpir_ejercicio()
	elif current_state == State.HOLDING_AIR:
		if hold_timer > 0:
			interrumpir_ejercicio()
		else:
			current_state = State.EXHALING
			status_label.text = "Exhalando... Libera el aire y vacía tu mente..."
			action_button.disabled = true

func interrumpir_ejercicio() -> void:
	GestorAudio.silenciar()
	current_state = State.READY
	progress_bar.value = 0
	background.color = color_fondo_base
	status_label.text = "Ciclo interrumpido. No te preocupes, vuelve a presionar cuando gustes."
	action_button.text = "Presiona para Inhalar"

func reset_to_ready_state() -> void:
	GestorAudio.silenciar()
	current_state = State.READY
	action_button.disabled = false
	action_button.text = "Mantén presionado"
	status_label.text = "Inicia el ciclo: Mantén presionado para INHALAR..."
	background.color = color_fondo_base
	sb_fill.bg_color = color_barra_inhalar

func update_counter_text() -> void:
	counter_label.text = "Ciclos: " + str(completed_cycles) + " / " + str(target_cycles)

func end_exercise() -> void:
	GestorAudio.silenciar()
	current_state = State.READY
	action_button.disabled = true
	status_label.text = "¡Excelente! Responde cómo te sientes ahora"
	action_button.text = "Sesión Terminada"
	background.color = color_fondo_base
	
	var frase = FRASES_MOTIVACIONALES.pick_random()
	evaluando_inicio = false
	pregunta_emocion.text = frase + "\n\n¿Cómo te sientes ahora después de respirar?"
	panel_emocion.modulate.a = 1.0
	panel_emocion.visible = true

func _seleccionar_emocion(estado_elegido: String) -> void:
	if evaluando_inicio:
		emocion_inicial = estado_elegido
		panel_emocion.visible = false
	else:
		emocion_final = estado_elegido
		panel_emocion.visible = false
		action_button.text = "¡Sesión guardada con éxito!"
		GestorHistorial.guardar_nueva_sesion("Respiración Asistida", target_cycles, emocion_inicial, emocion_final)

func _cerrar_instrucciones() -> void:
	var animacion = create_tween()
	animacion.tween_property(panel_instrucciones, "modulate:a", 0.0, 0.4)
	animacion.tween_callback(panel_instrucciones.hide)
