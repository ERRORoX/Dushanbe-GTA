extends Spatial

const PlayerScript = preload("res://scripts/player.gd")

func _ready():
    _configure_input()
    _build_environment()
    _build_roads()
    _build_blocks()
    _build_street_details()
    _build_somoni_monument()
    _spawn_player()
    _setup_lighting()

func _configure_input():
    _bind_key("move_forward", KEY_W)
    _bind_key("move_forward", KEY_UP)
    _bind_key("move_back", KEY_S)
    _bind_key("move_back", KEY_DOWN)
    _bind_key("move_left", KEY_A)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_D)
    _bind_key("move_right", KEY_RIGHT)
    _bind_key("jump", KEY_SPACE)

func _bind_key(action, keycode):
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event = InputEventKey.new()
    event.scancode = keycode
    InputMap.action_add_event(action, event)

func _material(color):
    var material = SpatialMaterial.new()
    material.albedo_color = color
    material.roughness = 0.92
    return material

func _box(parent, name, size, position, material):
    var node = MeshInstance.new()
    node.name = name
    var mesh = CubeMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.translation = position
    node.material_override = material
    parent.add_child(node)
    var body = StaticBody.new()
    body.name = name + "Collision"
    var shape_node = CollisionShape.new()
    var shape = BoxShape.new()
    shape.extents = size * 0.5
    shape_node.shape = shape
    body.add_child(shape_node)
    body.translation = position
    parent.add_child(body)
    return node

func _build_environment():
    var ground = MeshInstance.new()
    ground.name = "DistrictGround"
    var plane = PlaneMesh.new()
    plane.size = Vector2(900, 900)
    ground.mesh = plane
    ground.material_override = _material(Color(0.31, 0.35, 0.29))
    ground.translation = Vector3(0, -0.12, 0)
    add_child(ground)
    var body = StaticBody.new()
    var collision = CollisionShape.new()
    var shape = BoxShape.new()
    shape.extents = Vector3(450, 0.1, 450)
    collision.shape = shape
    body.add_child(collision)
    body.translation.y = -0.1
    add_child(body)

func _build_roads():
    var asphalt = _material(Color(0.105, 0.115, 0.12))
    var sidewalk = _material(Color(0.48, 0.48, 0.44))
    # District prototype grid, aligned around the central square.
    for z in [-180, -90, 0, 90, 180]:
        _box(self, "RoadEastWest", Vector3(520, 0.08, 18), Vector3(0, 0.02, z), asphalt)
        _box(self, "SidewalkNorth", Vector3(520, 0.12, 3), Vector3(0, 0.08, z - 11), sidewalk)
        _box(self, "SidewalkSouth", Vector3(520, 0.12, 3), Vector3(0, 0.08, z + 11), sidewalk)
    for x in [-180, -90, 0, 90, 180]:
        _box(self, "RoadNorthSouth", Vector3(18, 0.08, 520), Vector3(x, 0.03, 0), asphalt)
        _box(self, "SidewalkWest", Vector3(3, 0.12, 520), Vector3(x - 11, 0.08, 0), sidewalk)
        _box(self, "SidewalkEast", Vector3(3, 0.12, 520), Vector3(x + 11, 0.08, 0), sidewalk)

func _build_blocks():
    var palette = [
        _material(Color(0.68, 0.62, 0.50)),
        _material(Color(0.72, 0.70, 0.62)),
        _material(Color(0.55, 0.57, 0.54)),
        _material(Color(0.66, 0.55, 0.43))
    ]
    for x in [-135, -45, 45, 135]:
        for z in [-135, -45, 45, 135]:
            if abs(x) < 50 and abs(z) < 50:
                continue
            var floors = 2 + int(abs(x + z) / 90.0) % 4
            var height = float(floors) * 5.0
            var width = 48.0
            var depth = 48.0
            var material = palette[(abs(x) + abs(z)) % palette.size()]
            _box(self, "DistrictBuilding", Vector3(width, height, depth), Vector3(x, height * 0.5, z), material)

func _visual_box(parent, name, size, position, material):
    var node = MeshInstance.new()
    node.name = name
    var mesh = CubeMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.translation = position
    node.material_override = material
    parent.add_child(node)
    return node

func _build_street_details():
    var line_material = _material(Color(0.82, 0.78, 0.61))
    var trunk_material = _material(Color(0.28, 0.19, 0.12))
    var leaf_material = _material(Color(0.18, 0.34, 0.20))
    # Dashed center lines and pedestrian crossings; visual-only meshes keep physics light.
    for z in [-180, -90, 90, 180]:
        for x in range(-240, 241, 24):
            _visual_box(self, "RoadCenterDash", Vector3(9, 0.025, 0.22), Vector3(x, 0.075, z), line_material)
        for side in [-1, 1]:
            for stripe in range(5):
                _visual_box(self, "CrosswalkStripe", Vector3(0.8, 0.03, 7), Vector3(0, 0.09, z + side * (7 + stripe * 1.5)), line_material)
    # Sparse low-cost trees on selected sidewalks.
    for x in [-205, -115, -25, 65, 155, 245]:
        for z in [-202, -112, -22, 68, 158, 248]:
            if abs(x) < 35 and abs(z) < 35:
                continue
            var trunk = MeshInstance.new()
            var trunk_mesh = CylinderMesh.new()
            trunk_mesh.top_radius = 0.35
            trunk_mesh.bottom_radius = 0.5
            trunk_mesh.height = 3.2
            trunk.mesh = trunk_mesh
            trunk.material_override = trunk_material
            trunk.translation = Vector3(x, 1.6, z)
            add_child(trunk)
            var crown = MeshInstance.new()
            var crown_mesh = SphereMesh.new()
            crown_mesh.radius = 2.0
            crown.mesh = crown_mesh
            crown.material_override = leaf_material
            crown.translation = Vector3(x, 4.0, z)
            add_child(crown)

func _build_somoni_monument():
    var stone = _material(Color(0.78, 0.69, 0.48))
    var bronze = _material(Color(0.34, 0.25, 0.13))
    _box(self, "MonumentPlinth", Vector3(28, 2.5, 28), Vector3(0, 1.25, 0), stone)
    _box(self, "MonumentUpperStep", Vector3(20, 1.2, 20), Vector3(0, 3.1, 0), stone)
    _box(self, "MonumentColumn", Vector3(8, 12, 8), Vector3(0, 9.0, 0), stone)
    # Simplified ceremonial arch silhouette, pending a detailed custom model.
    _box(self, "MonumentArchLeft", Vector3(2.4, 11, 2.4), Vector3(-6.0, 8.0, 0), stone)
    _box(self, "MonumentArchRight", Vector3(2.4, 11, 2.4), Vector3(6.0, 8.0, 0), stone)
    _box(self, "MonumentArchTop", Vector3(14.4, 2.4, 2.4), Vector3(0, 13.5, 0), stone)
    var figure = MeshInstance.new()
    figure.name = "IsmailiSomoniStylizedFigure"
    var capsule = CapsuleMesh.new()
    capsule.radius = 1.25
    capsule.mid_height = 4.0
    figure.mesh = capsule
    figure.material_override = bronze
    figure.translation = Vector3(0, 16.5, 0)
    add_child(figure)
    var crown = MeshInstance.new()
    var sphere = SphereMesh.new()
    sphere.radius = 1.4
    crown.mesh = sphere
    crown.material_override = bronze
    crown.translation = Vector3(0, 19.5, 0)
    add_child(crown)

func _spawn_player():
    var player = KinematicBody.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    player.translation = Vector3(0, 1, 38)
    add_child(player)

func _setup_lighting():
    var sun = DirectionalLight.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 0.85
    sun.shadow_enabled = true
    add_child(sun)
    var environment = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_color = Color(0.58, 0.62, 0.68)
    env.ambient_light_energy = 0.65
    environment.environment = env
    add_child(environment)
