extends Control

var movement := Vector2.ZERO
var active_finger := -1
var knob_position := Vector2.ZERO
const RADIUS := 62.0

func _ready() -> void:
	custom_minimum_size = Vector2(150, 150)
	knob_position = size * 0.5
	set_process(true)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_finger == -1:
			active_finger = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == active_finger:
			active_finger = -1
			movement = Vector2.ZERO
			knob_position = size * 0.5
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == active_finger:
		_update_stick(event.position)

func _update_stick(local_position: Vector2) -> void:
	var offset := local_position - size * 0.5
	if offset.length() > RADIUS:
		offset = offset.normalized() * RADIUS
	knob_position = size * 0.5 + offset
	movement = offset / RADIUS
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + 5.0, Color(0.03, 0.04, 0.05, 0.42))
	draw_circle(center, RADIUS, Color(0.85, 0.88, 0.9, 0.18))
	draw_circle(knob_position, 27.0, Color(0.94, 0.95, 0.96, 0.78))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.42), 2.0)
