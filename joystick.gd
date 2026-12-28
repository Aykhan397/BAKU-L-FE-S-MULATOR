extends Control
class_name VirtualJoystick

var output := Vector2.ZERO
var finger := -1
var radius := 65.0
var knob := Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(180, 180)
    mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
    var center := size / 2.0
    draw_circle(center, radius, Color(0.05, 0.08, 0.12, 0.35))
    draw_arc(center, radius, 0, TAU, 48, Color(0.9, 0.94, 1, 0.5), 3)
    draw_circle(center + knob, 29, Color(0.9, 0.94, 1, 0.65))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and finger == -1:
            finger = event.index
            _move_stick(event.position)
        elif not event.pressed and event.index == finger:
            finger = -1
            output = Vector2.ZERO
            knob = Vector2.ZERO
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == finger:
        _move_stick(event.position)

func _move_stick(position: Vector2) -> void:
    var delta := position - size / 2.0
    if delta.length() > radius: delta = delta.normalized() * radius
    knob = delta
    output = Vector2(delta.x / radius, -delta.y / radius)
    queue_redraw()
