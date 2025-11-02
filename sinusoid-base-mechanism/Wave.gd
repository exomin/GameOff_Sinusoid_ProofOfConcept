extends Node2D

# Wave param init
var amp: float = 50.0
var freq: float = 1.0
var phase: float = 0.0

# Step sizes
const AMP_STEP: float = 5.0
const FREQ_STEP: float = 0.05
const PHASE_STEP: float = 0.2

# Render
var wave_color: Color = Color(0.2, 0.8, 1.0)
var points: PackedVector2Array = []

func _ready():
	set_process(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _process(delta: float) -> void:
	handle_input(delta)
	queue_redraw()

func handle_input(delta: float) -> void:
	# Freq change: LEFT/RIGHT
	if Input.is_action_pressed("ui_right"):
		freq += FREQ_STEP * delta * 60
	elif Input.is_action_pressed("ui_left"):
		freq = max(0.1, freq - FREQ_STEP * delta * 60)

	# Amp change: UP/DOWN
	if Input.is_action_pressed("ui_up"):
		amp += AMP_STEP * delta * 60
	elif Input.is_action_pressed("ui_down"):
		amp = max(1.0, amp - AMP_STEP * delta * 60)

func _input(event: InputEvent) -> void:
	# Phase change: Mouse Wheel
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			phase += PHASE_STEP
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			phase -= PHASE_STEP

func _draw() -> void:
	points.clear()
	var width: float = get_viewport_rect().size.x
	var height: float = get_viewport_rect().size.y
	var mid_y: float = height / 2.0
	for x in range(width):
		var y = mid_y + amp * sin((x / width) * TAU * freq + phase)
		points.append(Vector2(x, y))
	draw_polyline(points, wave_color, 2.0)
