extends Node2D

# Wave param init
var amp: float = 50.0
var freq: float = 1.0
var phase: float = 10.0

# Step sizes
const AMP_STEP: float = 5.0
const FREQ_STEP: float = 0.05
const PHASE_STEP: float = 0.2

# Bounds
const AMP_MIN: float = -200.0
const AMP_MAX: float = 200.0

# Render init
var wave_color: Color = Color(0.2, 0.8, 1.0)
var points: PackedVector2Array = []

# Audio init
var generator: AudioStreamGenerator
var playback: AudioStreamGeneratorPlayback
const SAMPLE_RATE: int = 44100
var sample_pos: float = 0.0

func _ready() -> void:
	set_process(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	generator = AudioStreamGenerator.new()
	generator.mix_rate = SAMPLE_RATE
	var player = AudioStreamPlayer.new()
	player.stream = generator
	add_child(player)
	player.play()
	playback = player.get_stream_playback()

func _process(delta: float) -> void:
	handle_input(delta)
	update_audio(delta)
	queue_redraw()

func handle_input(delta: float) -> void:
	# Phase change: LEFT/RIGHT
	if Input.is_action_pressed("ui_right"):
		phase -= PHASE_STEP * delta * 60
	elif Input.is_action_pressed("ui_left"):
		phase += PHASE_STEP * delta * 60

	# Amp change: W/S
	if Input.is_key_pressed(KEY_W):
		amp += AMP_STEP * delta * 60
	elif Input.is_key_pressed(KEY_S):
		amp -= AMP_STEP * delta * 60
	amp = clamp(amp, AMP_MIN, AMP_MAX)

	# Wavelength change: A/D
	if Input.is_key_pressed(KEY_D):
		freq = max(0.01, freq - FREQ_STEP * delta * 60)
	elif Input.is_key_pressed(KEY_A):
		freq += FREQ_STEP * delta * 60

func update_audio(delta: float) -> void:
	if playback == null:
		return
	var needed_frames = playback.get_frames_available()
	if needed_frames <= 0:
		return
	var buffer = PackedVector2Array()
	buffer.resize(needed_frames)

	# Audio freq. mapping
	var audio_freq = clamp(freq * 40.0, 100.0, 200.0)

	# Duty cycle depends on amplitude
	var duty_cycle = lerp(0.1, 0.9, (amp - AMP_MIN) / (AMP_MAX - AMP_MIN))

	for i in range(needed_frames):
		var t = sample_pos / SAMPLE_RATE
		var cycle_pos = fmod(t * audio_freq, 1.0)
		var pwm = 1.0 if cycle_pos < duty_cycle else -1.0
		var sine = sin(TAU * audio_freq * t)
		
		# Adjust volume here
		var volume = 0.01
		
		# Hybrid wave: 60% sine + 40% PWM
		var sample = (sine * 0.6 + pwm * 0.4) * volume

		buffer[i] = Vector2(sample, sample)
		sample_pos += 1.0
	playback.push_buffer(buffer)

func _draw() -> void:
	points.clear()
	var width: float = get_viewport_rect().size.x
	var height: float = get_viewport_rect().size.y
	var mid_y: float = height / 2.0

	# Color mapping freq.
	var visible_min: float = 0.1
	var visible_max: float = 5.0
	var clamped_freq: float = clamp(freq, visible_min, visible_max)
	var hue: float = lerp(0.75, 0.0, (visible_max - clamped_freq) / (visible_max - visible_min))
	var alpha: float = 1.0
	if freq < visible_min:
		alpha = clamp((freq - 0.05) / (visible_min - 0.05), 0.0, 1.0)
	elif freq > visible_max:
		alpha = clamp(1.0 - ((freq - visible_max) / (visible_max)), 0.0, 1.0)
	wave_color = Color.from_hsv(hue, 1.0, 1.0, alpha)
	for x in range(width):
		var y: float = mid_y + amp * sin((x / width) * TAU * freq + phase)
		points.append(Vector2(x, y))
	draw_polyline(points, wave_color, 2.0)
