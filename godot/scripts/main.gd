extends Spatial

const PlayerScript = preload("res://scripts/player.gd")

func _ready():
    _build_environment()
    _build_roads()
    _build_blocks()
    _build_somoni_monument()
    _spawn_player()
    _setup_lighting()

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

func _build_somoni_monument():
    var stone = _material(Color(0.78, 0.69, 0.48))
    var bronze = _material(Color(0.34, 0.25, 0.13))
    _box(self, "MonumentPlinth", Vector3(22, 2.5, 22), Vector3(0, 1.25, 0), stone)
    _box(self, "MonumentColumn", Vector3(8, 12, 8), Vector3(0, 8.5, 0), stone)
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
