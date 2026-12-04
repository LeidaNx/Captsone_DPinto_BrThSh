extends Control

@export_group("Temporizadores (Segundos)")
@export var segundos_inhalar: float = 4.0
@export var segundos_retener: float = 2.0
@export var segundos_exhalar: float = 6.0
@export var ciclos_meta: int = 2

@onready var arcoiris: Node2D = $ArcoirisAnimado
@onready var boton: Button = $BotonAccion
@onready var contador_label: Label = $ContadorLabel
@onready var fondo: ColorRect = $Fondo
@onready var panel_instrucciones: ColorRect = $intro
@onready var entendido: Button = $intro/VBoxContainer/entendido
@onready var panel_emocion: ColorRect = $PanelEmocion
@onready var pregunta_emocion: Label = $PanelEmocion/VBoxContainer/PreguntaEmocion

var emocion_inicial: String = ""
var emocion_final: String = ""
var evaluando_inicio: bool = true

enum Estado { LISTO, INHALANDO, RETENIENDO, EXHALANDO }
var estado_actual = Estado.LISTO

var progreso_actual: float = 0.0
var temporizador_retencion: float = 0.0
var ciclos_completados: int = 0

var color_base: Color = Color(0.12, 0.14, 0.20)
var color_calma: Color = Color(0.20, 0.30, 0.35)

func _ready() -> void:
	boton.button_down.connect(_al_presionar_boton)
	boton.button_up.connect(_al_soltar_boton)
	reiniciar_a_listo()
	actualizar_contador()
	panel_instrucciones.visible = true
	entendido.pressed.connect(_cerrar_instrucciones)
	$volver.pressed.connect(func(): 
		GestorAudio.silenciar() 
		get_tree().change_scene_to_file("res://Escenas/indice.tscn"))
	$PanelEmocion/VBoxContainer/FilaCaritas/ansioso.pressed.connect(func(): _seleccionar_emocion("Muy Ansioso 😰"))
	$PanelEmocion/VBoxContainer/FilaCaritas/nervioso.pressed.connect(func(): _seleccionar_emocion("Nervioso 😟"))
	$PanelEmocion/VBoxContainer/FilaCaritas/tranquilo.pressed.connect(func(): _seleccionar_emocion("Tranquilo 😌"))
	
	# Mostrar la pregunta inicial al abrir la escena
	evaluando_inicio = true
	pregunta_emocion.text = "Antes de empezar, ¿cómo te sientes ahora?"
	panel_emocion.visible = true


func _process(delta: float) -> void:
	match estado_actual:
		Estado.INHALANDO:
			progreso_actual += delta / segundos_inhalar
			arcoiris.progreso = progreso_actual
			fondo.color = color_base.lerp(color_calma, progreso_actual)
			GestorAudio.sonar_respiracion(progreso_actual, true)
			
			if progreso_actual >= 1.0:
				progreso_actual = 1.0
				arcoiris.progreso = 1.0
				temporizador_retencion = segundos_retener
				estado_actual = Estado.RETENIENDO
				
		Estado.RETENIENDO:
			temporizador_retencion -= delta
			GestorAudio.sonar_campana_estrella()
			if temporizador_retencion > 0:
				boton.text = "¡Estrella formada! Mantén el aire (" + str(ceil(temporizador_retencion)) + "s)"
			else:
				boton.text = "¡Listo! Ahora SUELTA el botón para exhalar"
				
				
		Estado.EXHALANDO:
			progreso_actual -= delta / segundos_exhalar
			# Calculamos cuánto lleva exhalado (de 0.0 a 1.0) para mover las dos estrellas
			arcoiris.progreso_exhalacion = 1.0 - progreso_actual
			fondo.color = color_base.lerp(color_calma, progreso_actual)
			GestorAudio.sonar_respiracion(progreso_actual, false)
			if progreso_actual <= 0.0:
				progreso_actual = 0.0
				arcoiris.exhalando = false
				arcoiris.progreso = 0.0
				ciclos_completados += 1
				actualizar_contador()
				
				if ciclos_completados >= ciclos_meta:
					finalizar_sesion()
				else:
					reiniciar_a_listo()
func _al_presionar_boton() -> void:
	if estado_actual == Estado.LISTO:
		estado_actual = Estado.INHALANDO
		boton.text = "Inhalando... Forma el arcoíris con calma"

func _al_soltar_boton() -> void:
	if estado_actual == Estado.INHALANDO:
		interrumpir_ciclo()
	elif estado_actual == Estado.RETENIENDO:
		if temporizador_retencion > 0:
			interrumpir_ciclo()
		else:
			estado_actual = Estado.EXHALANDO
			arcoiris.exhalando = true
			arcoiris.progreso_exhalacion = 0.0
			boton.disabled = true
			boton.text = "Exhalando... Suelta el aire suavemente"

func interrumpir_ciclo() -> void:
	estado_actual = Estado.LISTO
	progreso_actual = 0.0
	arcoiris.exhalando = false
	arcoiris.progreso = 0.0
	fondo.color = color_base
	GestorAudio.silenciar()

	boton.text = "Ciclo interrumpido. Presiona de nuevo cuando gustes"

func reiniciar_a_listo() -> void:
	estado_actual = Estado.LISTO
	arcoiris.exhalando = false
	arcoiris.progreso = 0.0
	boton.disabled = false
	boton.text = "Mantén presionado para INHALAR"
	fondo.color = color_base
	GestorAudio.silenciar()

func actualizar_contador() -> void:
	contador_label.text = "Ciclos: " + str(ciclos_completados) + " / " + str(ciclos_meta)
	GestorAudio.silenciar()

func finalizar_sesion() -> void:
	estado_actual = Estado.LISTO
	boton.disabled = true
	boton.text = "¡Excelente! Responde cómo te sientes ahora"
	GestorAudio.silenciar()
	
	# Volvemos a mostrar el panel para evaluar el DESPUÉS
	evaluando_inicio = false
	pregunta_emocion.text = "¡Lo lograste! ¿Cómo te sientes ahora después de respirar?"
	panel_emocion.modulate.a = 1.0
	panel_emocion.visible = true

func _seleccionar_emocion(estado_elegido: String) -> void:
	if evaluando_inicio:
		emocion_inicial = estado_elegido
		panel_emocion.visible = false # Oculta el panel para hacer el ejercicio
	else:
		emocion_final = estado_elegido	
		panel_emocion.visible = false
		boton.text = "¡Excelente! Has completado el ejercicio. Gracias por regalarte este momento"
		# Guardamos la evolución completa en el JSON
		GestorHistorial.guardar_nueva_sesion("Respiración en Arcoiris", ciclos_meta, emocion_inicial, emocion_final)

	
func _cerrar_instrucciones() -> void:
	var animacion = create_tween()
	animacion.tween_property(panel_instrucciones, "modulate:a", 0.0, 0.4)
	animacion.tween_callback(panel_instrucciones.hide)
