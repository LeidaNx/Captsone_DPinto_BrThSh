extends Node

var reproductor: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var fase: float = 0.0
var ultimo_ruido: float = 0.0
var frecuencia_actual: float = 110.0
var volumen_objetivo: float = 0.0
var volumen_actual: float = 0.0

func _ready() -> void:
	reproductor = AudioStreamPlayer.new()
	var generador = AudioStreamGenerator.new()
	generador.mix_rate = 22050.0
	generador.buffer_length = 0.1
	reproductor.stream = generador
	reproductor.volume_db = -22.0 # Volumen muy bajo y sutil (tipo susurro ambiental)
	add_child(reproductor)
	reproductor.play()
	playback = reproductor.get_stream_playback()

func _process(delta: float) -> void:
	if not playback:
		return
	
	# Transición súper lenta (delta * 2.0) para que entre y salga sin sobresaltos
	volumen_actual = lerp(volumen_actual, volumen_objetivo, delta * 2.0)
	
	var frames_disponibles = playback.get_frames_available()
	var incremento = frecuencia_actual / 22050.0
	
	for i in range(frames_disponibles):
		# 1. Onda grave muy cálida (sub-armónico)
		var onda_grave = sin(fase * TAU) * 0.15
		
		# 2. Ruido marrón filtrado (simula el sonido de una brisa o respiración suave)
		var blanco = randf_range(-1.0, 1.0)
		ultimo_ruido = (ultimo_ruido + (0.02 * blanco)) / 1.02
		var brisa = ultimo_ruido * 0.45
		
		var muestra = (onda_grave + brisa) * volumen_actual
		playback.push_frame(Vector2(muestra, muestra))
		fase = fmod(fase + incremento, 1.0)

func sonar_respiracion(progreso: float, subiendo: bool) -> void:
	volumen_objetivo = 1.0
	# Frecuencias muy graves y cálidas (110 Hz a 146 Hz), cero pitidos agudos
	frecuencia_actual = lerp(110.0, 146.83, progreso)

func sonar_campana_estrella() -> void:
	# En lugar de subir a un tono agudo, baja el volumen casi a silencio (pausa de calma)
	volumen_objetivo = 0.25
	frecuencia_actual = 130.81

func silenciar() -> void:
	volumen_objetivo = 0.0
