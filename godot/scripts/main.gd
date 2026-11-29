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

func _add_quad(surface, a, b, c, d):
    surface.add_vertex(a)
    surface.add_vertex(b)
    surface.add_vertex(c)
    surface.add_vertex(a)
    surface.add_vertex(c)
    surface.add_vertex(d)

func _make_arch_ring(parent, name, outer_radius, inner_radius, center_y, depth, material):
    var surface = SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments = 40
    for i in range(segments):
        var a0 = PI * float(i) / float(segments)
        var a1 = PI * float(i + 1) / float(segments)
        var o0 = Vector3(cos(a0) * outer_radius, center_y + sin(a0) * outer_radius, 0)
        var o1 = Vector3(cos(a1) * outer_radius, center_y + sin(a1) * outer_radius, 0)
        var i0 = Vector3(cos(a0) * inner_radius, center_y + sin(a0) * inner_radius, 0)
        var i1 = Vector3(cos(a1) * inner_radius, center_y + sin(a1) * inner_radius, 0)
        var of0 = o0 + Vector3(0, 0, -depth * 0.5)
        var of1 = o1 + Vector3(0, 0, -depth * 0.5)
        var inf0 = i0 + Vector3(0, 0, -depth * 0.5)
        var inf1 = i1 + Vector3(0, 0, -depth * 0.5)
        var ob0 = o0 + Vector3(0, 0, depth * 0.5)
        var ob1 = o1 + Vector3(0, 0, depth * 0.5)
        var inb0 = i0 + Vector3(0, 0, depth * 0.5)
        var inb1 = i1 + Vector3(0, 0, depth * 0.5)
        _add_quad(surface, of0, of1, inf1, inf0)
        _add_quad(surface, ob1, ob0, inb0, inb1)
        _add_quad(surface, of0, ob0, ob1, of1)
        _add_quad(surface, inf1, inb1, inb0, inf0)
    surface.generate_normals()
    var mesh_instance = MeshInstance.new()
    mesh_instance.name = name
    mesh_instance.mesh = surface.commit()
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    return mesh_instance

func _make_cylinder(parent, name, radius, height, position, material, sides = 12):
    var node = MeshInstance.new()
    node.name = name
    var mesh = CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = sides
    node.mesh = mesh
    node.translation = position
    node.material_override = material
    parent.add_child(node)
    return node

func _make_sphere(parent, name, radius, position, scale, material):
    var node = MeshInstance.new()
    node.name = name
    var mesh = SphereMesh.new()
    mesh.radius = radius
    mesh.radial_segments = 12
    mesh.rings = 8
    node.mesh = mesh
    node.translation = position
    node.scale = scale
    node.material_override = material
    parent.add_child(node)
    return node

func _build_lion(parent, side, bronze):
    var x = side * 15.0
    var lion = Spatial.new()
    lion.name = "BronzeLionLeft" if side < 0 else "BronzeLionRight"
    lion.translation = Vector3(x, 4.4, 3.0)
    parent.add_child(lion)
    _make_sphere(lion, "LionBody", 1.0, Vector3(0, 1.0, 0), Vector3(2.0, 0.9, 1.0), bronze)
    _make_sphere(lion, "LionChest", 0.9, Vector3(0, 1.5, -0.65), Vector3(1.0, 1.2, 0.9), bronze)
    _make_sphere(lion, "LionHead", 0.75, Vector3(0, 2.2, -1.25), Vector3(0.9, 1.0, 0.9), bronze)
    _make_sphere(lion, "LionMane", 0.82, Vector3(0, 2.0, -0.9), Vector3(1.05, 1.1, 0.75), bronze)
    for leg_x in [-1.15, 1.15]:
        for leg_z in [-0.65, 0.75]:
            _make_sphere(lion, "LionPaw", 0.38, Vector3(leg_x, 0.48, leg_z), Vector3(0.8, 0.7, 1.2), bronze)
    _make_sphere(lion, "LionTail", 0.22, Vector3(side * 1.8, 1.4, 0.9), Vector3(0.8, 2.2, 0.8), bronze)

func _build_somoni_statue(parent, bronze, gold):
    var statue = Spatial.new()
    statue.name = "IsmailiSomoniBronzeStatue"
    statue.translation = Vector3(-2.2, 6.5, -1.5)
    statue.scale = Vector3(1.0, 1.42, 1.0) # 13 m figure, scaled from the measured reference height.
    parent.add_child(statue)
    # Layered royal robe and torso silhouette.
    _make_sphere(statue, "LowerRoyalRobe", 1.0, Vector3(0, 2.0, 0), Vector3(1.25, 2.1, 0.85), bronze)
    _make_sphere(statue, "UpperRobe", 0.9, Vector3(0, 4.0, 0), Vector3(1.0, 1.35, 0.78), bronze)
    _make_sphere(statue, "Shoulders", 0.8, Vector3(0, 4.55, 0), Vector3(1.35, 0.62, 0.75), bronze)
    _make_sphere(statue, "Head", 0.48, Vector3(0, 5.35, -0.05), Vector3(0.9, 1.15, 0.9), bronze)
    _make_sphere(statue, "RoyalCrown", 0.5, Vector3(0, 5.95, -0.05), Vector3(1.0, 0.45, 1.0), gold)
    # Raised right arm holding the sun-and-seven-stars sceptre.
    var arm = _make_cylinder(statue, "RaisedRightArm", 0.28, 2.35, Vector3(1.15, 5.15, 0), bronze, 10)
    arm.rotation_degrees.z = -28
    _make_sphere(statue, "RightHand", 0.3, Vector3(1.75, 6.15, 0), Vector3(0.8, 1.0, 0.8), bronze)
    var staff = _make_cylinder(statue, "GoldenSceptre", 0.10, 2.5, Vector3(2.0, 7.25, 0), gold, 10)
    staff.rotation_degrees.z = -8
    _make_sphere(statue, "SceptreSun", 0.58, Vector3(2.0, 8.55, 0), Vector3(1.0, 1.0, 0.25), gold)
    for star_index in range(7):
        var angle = PI * 2.0 * float(star_index) / 7.0
        _make_sphere(statue, "SevenStar_%d" % star_index, 0.12,
            Vector3(2.0 + cos(angle) * 0.78, 8.55 + sin(angle) * 0.78, 0),
            Vector3(1, 1, 0.5), gold)
    # Left arm rests across the chest.
    var left_arm = _make_cylinder(statue, "LeftArm", 0.25, 1.7, Vector3(-0.75, 4.3, -0.1), bronze, 10)
    left_arm.rotation_degrees.z = 55
    _make_sphere(statue, "LeftHand", 0.25, Vector3(-0.15, 4.75, -0.3), Vector3(1, 1, 0.8), bronze)
    # Simplified robe folds, modeled as narrow raised bronze ribs.
    for fold in [-0.55, 0.0, 0.55]:
        var rib = _make_cylinder(statue, "RobeFold", 0.055, 2.7, Vector3(fold, 2.0, -0.78), bronze, 6)
        rib.rotation_degrees.z = fold * 7.0

func _build_somoni_monument():
    var complex = Spatial.new()
    complex.name = "IsmailiSomoniMemorialComplex"
    add_child(complex)
    var pale_stone = _material(Color(0.78, 0.70, 0.57))
    var light_stone = _material(Color(0.88, 0.81, 0.68))
    var red_stone = _material(Color(0.34, 0.12, 0.095))
    var bronze = _material(Color(0.30, 0.19, 0.105))
    var gold = _material(Color(0.88, 0.57, 0.12))
    gold.metallic = 0.72
    gold.metallic_specular = 0.8
    var dark_gold = _material(Color(0.48, 0.29, 0.09))

    # Broad ceremonial stairs and terraced red-stone platform.
    _box(complex, "MainRedGraniteTerrace", Vector3(58, 1.2, 42), Vector3(0, 0.6, 1), red_stone)
    _box(complex, "UpperTerrace", Vector3(45, 1.0, 31), Vector3(0, 1.7, -1), pale_stone)
    for step in range(5):
        var width = 48.0 - float(step) * 3.0
        _box(complex, "FrontStair_%d" % step, Vector3(width, 0.42, 2.4),
            Vector3(0, 0.25 + float(step) * 0.42, 18.0 - float(step) * 2.35), light_stone)
    for side in [-1, 1]:
        for step in range(3):
            _box(complex, "SideStair_%d_%d" % [side, step], Vector3(2.8, 0.35, 24),
                Vector3(side * (23.0 - float(step) * 2.0), 0.35 + float(step) * 0.35, -1), light_stone)

    # Monument's 43m triumphal arch: four piers, a rounded crown and deep inner reveal.
    for side in [-1, 1]:
        _box(complex, "MassiveArchPier", Vector3(6.0, 22.0, 7.0),
            Vector3(side * 13.0, 13.0, -5.0), pale_stone)
        _box(complex, "PierFoot", Vector3(7.2, 2.0, 8.0),
            Vector3(side * 13.0, 2.0, -5.0), light_stone)
        _box(complex, "PierCapital", Vector3(7.0, 2.2, 8.0),
            Vector3(side * 13.0, 24.5, -5.0), light_stone)
        _box(complex, "GoldPierInlay", Vector3(0.32, 18.0, 0.18),
            Vector3(side * 10.25, 14.0, -1.35), gold)
    _make_arch_ring(complex, "OuterRoundedArch", 14.0, 9.0, 24.0, 7.0, pale_stone)
    _make_arch_ring(complex, "InnerGoldArchBand", 9.0, 8.45, 24.0, 7.15, gold)
    _make_arch_ring(complex, "OuterDecorativeArchBand", 14.5, 13.8, 24.0, 7.1, light_stone)

    # Repeated gold ornament blocks on the inner arch, intentionally low-poly.
    for index in range(21):
        var angle = PI * float(index + 1) / 22.0
        var ornament = _make_sphere(complex, "ArchGoldOrnament_%d" % index, 0.20,
            Vector3(cos(angle) * 8.72, 24.0 + sin(angle) * 8.72, -8.72),
            Vector3(1.0, 1.0, 0.35), dark_gold)

    # Gilded crown at the 43m top, with stepped base and central sun.
    _box(complex, "CrownBase", Vector3(13, 0.8, 5), Vector3(0, 38.4, -5), dark_gold)
    for index in range(5):
        var w = 10.0 - float(index) * 1.6
        _box(complex, "CrownTier_%d" % index, Vector3(w, 0.65, 4.0),
            Vector3(0, 38.9 + float(index) * 0.62, -5), gold)
    _make_sphere(complex, "CrownSun", 0.8, Vector3(0, 42.2, -5), Vector3(1.5, 1.0, 0.4), gold)
    for side in [-1, 1]:
        var crown_spike = _make_cylinder(complex, "CrownSideFinial", 0.22, 3.2,
            Vector3(side * 4.0, 41.4, -5), gold, 8)
        crown_spike.rotation_degrees.z = side * -20

    # Statue, raised on a tall central pedestal, and two reclining bronze lions.
    _box(complex, "StatuePedestalLower", Vector3(12, 3.0, 10), Vector3(-2.2, 3.0, -1.5), red_stone)
    _box(complex, "StatuePedestalUpper", Vector3(9.5, 2.0, 8), Vector3(-2.2, 5.5, -1.5), light_stone)
    _build_somoni_statue(complex, bronze, gold)
    _build_lion(complex, -1, bronze)
    _build_lion(complex, 1, bronze)

    # Slim decorative pilasters and gold capitals on the front face.
    for side in [-1, 1]:
        for offset in [-2.0, 2.0]:
            _make_cylinder(complex, "DecorativePilaster", 0.22, 20.0,
                Vector3(side * 13.0 + offset, 13.0, -8.65), light_stone, 8)
            _box(complex, "PilasterGoldCapital", Vector3(1.1, 0.45, 0.5),
                Vector3(side * 13.0 + offset, 23.2, -8.65), gold)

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
