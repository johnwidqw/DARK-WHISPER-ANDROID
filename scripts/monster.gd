extends CharacterBody3D

var target: CharacterBody3D
var active := false
var speed := 2.2
var hit_timer := 0.0
var game_ref: Node

func _ready() -> void:
    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.46
    mesh.height = 2.5
    visual.mesh = mesh
    visual.position.y = 1.25
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.008, 0.004, 0.009)
    mat.roughness = 0.95
    mat.emission_enabled = true
    mat.emission = Color(0.12, 0.002, 0.012)
    visual.material_override = mat
    add_child(visual)
    var eyes := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.07
    eye_mesh.height = 0.14
    eyes.mesh = eye_mesh
    eyes.position = Vector3(0.18, 1.92, -0.39)
    eyes.material_override = StandardMaterial3D.new()
    eyes.material_override.albedo_color = Color(0.8, 0.015, 0.01)
    eyes.material_override.emission_enabled = true
    eyes.material_override.emission = Color(0.8, 0.005, 0.002)
    add_child(eyes)
    var eyes2 := MeshInstance3D.new()
    eyes2.mesh = eye_mesh
    eyes2.position = Vector3(-0.18, 1.92, -0.39)
    eyes2.material_override = eyes.material_override
    add_child(eyes2)
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 2.2
    col.shape = shape
    col.position.y = 1.1
    add_child(col)

func _physics_process(delta: float) -> void:
    if not active or not is_instance_valid(target):
        return
    var p := target.global_position
    p.y = global_position.y
    var dist := global_position.distance_to(p)
    if dist > 0.9:
        var d := (p - global_position).normalized()
        velocity.x = d.x * speed
        velocity.z = d.z * speed
        look_at(p, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 6.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 6.0 * delta)
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    hit_timer = maxf(0.0, hit_timer - delta)
    if dist < 1.6 and hit_timer <= 0.0:
        hit_timer = 1.35
        target.damage(20.0)
        if game_ref:
            game_ref.trigger_jumpscare()
