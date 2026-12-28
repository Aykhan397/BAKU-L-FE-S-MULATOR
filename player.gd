extends CharacterBody3D

var joystick: VirtualJoystick
var pivot: Node3D
var speed := 4.0
var gravity := 18.0
var acceleration := 18.0
var air_control := 5.0

func _ready() -> void:
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    mesh.mesh = capsule
    mesh.position.y = 0.88
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.28, 0.48)
    mesh.material_override = mat
    add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.7
    col.shape = shape
    col.position.y = 0.88
    add_child(col)
    pivot = Node3D.new()
    pivot.name = "Pivot"
    pivot.position.y = 1.45
    add_child(pivot)
    var arm := SpringArm3D.new()
    arm.name = "SpringArm3D"
    arm.spring_length = 5.0
    arm.margin = 0.2
    pivot.add_child(arm)
    var cam := Camera3D.new()
    cam.name = "Camera3D"
    cam.rotation_degrees.x = -8
    cam.current = true
    arm.add_child(cam)
    floor_snap_length = 0.25
    safe_margin = 0.04

func _physics_process(delta: float) -> void:
    if not is_on_floor(): velocity.y -= gravity * delta
    var v := joystick.output if joystick else Vector2.ZERO
    var k := Input.get_vector("left", "right", "forward", "back")
    if k.length() > 0.05: v = k
    var basis := pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0
    right.y = 0
    var direction := (right.normalized() * v.x + forward.normalized() * v.y).normalized()
    var target_speed := 6.0 if Input.is_action_pressed("run") else speed
    var accel := acceleration if is_on_floor() else air_control
    if direction.length() > 0.05:
        velocity.x = move_toward(velocity.x, direction.x * target_speed, accel * delta)
        velocity.z = move_toward(velocity.z, direction.z * target_speed, accel * delta)
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
    if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = 5.0
    move_and_slide()
    # Contact response: a small recoil when colliding with a solid body, without teleporting.
    for i in get_slide_collision_count():
        var hit := get_slide_collision(i)
        if hit.get_collider() is StaticBody3D:
            var normal := hit.get_normal()
            velocity.x += normal.x * 0.25
            velocity.z += normal.z * 0.25
