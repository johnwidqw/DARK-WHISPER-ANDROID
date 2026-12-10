extends CharacterBody3D

@export var walk_speed := 3.6
@export var sprint_speed := 5.4
@export var sensitivity := 0.002
@onready var head: Node3D = $Head
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight

var joystick := Vector2.ZERO
var look_id := -1
var last_touch := Vector2.ZERO
var stamina := 100.0
var health := 100.0
var game_ref: Node
var hidden := false

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.42:
            look_id = event.index
            last_touch = event.position
        elif not event.pressed and event.index == look_id:
            look_id = -1
    elif event is InputEventScreenDrag and event.index == look_id:
        var d := event.position - last_touch
        last_touch = event.position
        _look(d)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        if game_ref:
            game_ref.toggle_pause()

func _look(d: Vector2) -> void:
    rotate_y(-d.x * sensitivity)
    head.rotate_x(-d.y * sensitivity)
    head.rotation.x = clampf(head.rotation.x, deg_to_rad(-78), deg_to_rad(78))

func _physics_process(delta: float) -> void:
    if hidden:
        velocity = Vector3.ZERO
        return
    var keyboard := Vector2(Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward"))
    var v := joystick if joystick.length() > 0.08 else keyboard
    v = v.limit_length(1.0)
    var running := Input.is_action_pressed("sprint") and stamina > 0.5 and v.length() > 0.1
    if running:
        stamina = maxf(0.0, stamina - 26.0 * delta)
    else:
        stamina = minf(100.0, stamina + 17.0 * delta)
    var dir := (global_transform.basis * Vector3(v.x, 0, v.y)).normalized()
    var spd := sprint_speed if running else walk_speed
    velocity.x = dir.x * spd
    velocity.z = dir.z * spd
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()

func toggle_flashlight() -> void:
    flashlight.visible = not flashlight.visible

func damage(value: float) -> void:
    health = maxf(0.0, health - value)
    if health <= 0.0 and game_ref:
        game_ref.player_died()
