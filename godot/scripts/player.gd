extends KinematicBody

export var walk_speed = 7.0
export var acceleration = 22.0
export var gravity = 22.0
export var jump_speed = 8.0
export var mouse_sensitivity = 0.12

var velocity = Vector3.ZERO
var camera_yaw = 0.0
var camera_pitch = -12.0
var camera_pivot
var camera

func _ready():
    var capsule = CapsuleShape.new()
    capsule.radius = 0.55
    capsule.height = 2.0
    var collision = CollisionShape.new()
    collision.shape = capsule
    collision.translation.y = 1.0
    add_child(collision)

    var body_mesh = MeshInstance.new()
    var body_shape = CapsuleMesh.new()
    body_shape.radius = 0.48
    body_shape.mid_height = 1.0
    body_mesh.mesh = body_shape
    var body_material = SpatialMaterial.new()
    body_material.albedo_color = Color(0.16, 0.28, 0.48)
    body_mesh.material_override = body_material
    body_mesh.translation.y = 1.0
    add_child(body_mesh)

    camera_pivot = Spatial.new()
    camera_pivot.translation.y = 1.55
    add_child(camera_pivot)
    var arm = SpringArm.new()
    arm.spring_length = 6.0
    arm.margin = 0.2
    camera_pivot.add_child(arm)
    camera = Camera.new()
    camera.current = true
    camera.translation = Vector3(0, 0, 0.35)
    arm.add_child(camera)
    _update_camera()
    Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
    if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * mouse_sensitivity
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -55, 25)
        _update_camera()
    if event is InputEventKey and event.scancode == KEY_ESCAPE and event.pressed:
        Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    if event is InputEventMouseButton and event.pressed:
        Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
    var input_vector = Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    input_vector = input_vector.normalized()
    var basis = Basis(Vector3.UP, deg2rad(camera_yaw))
    var direction = (basis.x * input_vector.x + basis.z * input_vector.y).normalized()
    var target = direction * walk_speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    if is_on_floor():
        if Input.is_action_just_pressed("jump"):
            velocity.y = jump_speed
        else:
            velocity.y = -0.2
    else:
        velocity.y -= gravity * delta
    velocity = move_and_slide(velocity, Vector3.UP)

func _update_camera():
    if camera_pivot:
        camera_pivot.rotation_degrees = Vector3(camera_pitch, camera_yaw, 0)
