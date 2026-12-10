extends Control
signal moved(v: Vector2)
var finger := -1
var vector := Vector2.ZERO
var knob := Vector2.ZERO
var radius := 70.0

func _ready() -> void:
    custom_minimum_size = Vector2(180, 180)
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and finger == -1:
            finger = event.index
            _move(event.position)
        elif not event.pressed and event.index == finger:
            finger = -1
            vector = Vector2.ZERO
            knob = Vector2.ZERO
            moved.emit(vector)
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == finger:
        _move(event.position)

func _move(p: Vector2) -> void:
    vector = ((p - size * 0.5) / radius).limit_length(1.0)
    knob = vector * radius
    moved.emit(vector)
    queue_redraw()

func _draw() -> void:
    var c := size * 0.5
    draw_circle(c, radius, Color(0.04, 0.055, 0.07, 0.55))
    draw_arc(c, radius, 0.0, TAU, 64, Color(0.8, 0.85, 0.9, 0.45), 3.0)
    draw_circle(c + knob, 29.0, Color(0.75, 0.8, 0.86, 0.7))
