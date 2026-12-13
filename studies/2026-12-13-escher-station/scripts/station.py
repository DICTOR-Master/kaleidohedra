# Escher-like space station (DICTO 13 Dec 2026): the twenty-hexagon (Cleo-Icos) construction, heptahedra paired one point up,
# one point down (the six-ball pentagon contact of study 2026-12-12-hexagon-pairs). Hexagons = floors, inhabited on BOTH faces
# (people below stand upside down); the corner triangles = ports with staircases. Scale: ball to ball 10 m (hexagon side 10 m).
# Scene: one piece P (point down) and its three partners 2m - P across its three pentagons (point up). Walls facing the camera
# cut away. Run: blender -b -P station.py -- out.png RES SAMPLES. With Claude (Anthropic).
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix
argv = sys.argv[sys.argv.index("--") + 1:]; OUT = argv[0]; RES = int(argv[1]); SAMP = int(argv[2]); CAMD = float(argv[3]) if len(argv) > 3 else 95; LENS = float(argv[4]) if len(argv) > 4 else 34; ELEV = float(argv[5]) if len(argv) > 5 else 0.42
random.seed(4)
phi = (1 + 5 ** .5) / 2
V = lambda *c: Vector(c)
mean = lambda L: sum(L, Vector((0, 0, 0))) / len(L)
X0, Y0, Z0 = V(0, 1, phi), V(0, -1, phi), V(phi, 0, 1)   # icosahedron face, edge 2
S = 15.0                                                                              # edge 30 m: ball spacing 10 m
X0, Y0, Z0 = X0 * S, Y0 * S, Z0 * S
nrm = (X0 + Y0 + Z0).normalized()
Rq = nrm.rotation_difference(V(0, 0, 1)); X, Y, Z = Rq @ X0, Rq @ Y0, Rq @ Z0; O = V(0, 0, 0)
def piece_faces(O, T):                                  # cut tetrahedron: kept corner O, corners T[0..2] cut at 1/3
    c = {}
    allv = [O] + list(T)
    for i in range(1, 4):
        for j in range(4):
            if j != i: c[(i, j)] = (2 * allv[i] + allv[j]) / 3
    hexa = [c[(1, 2)], c[(2, 1)], c[(2, 3)], c[(3, 2)], c[(3, 1)], c[(1, 3)]]
    pents = [[O, c[(i, 0)], c[(i, j)], c[(j, i)], c[(j, 0)]] for i, j in ((1, 2), (2, 3), (3, 1))]
    tris = [[c[(i, 0)], c[(i, j)], c[(i, k)]] for i, j, k in ((1, 2, 3), (2, 3, 1), (3, 1, 2))]
    return hexa, pents, tris
pieces = [(O, [X, Y, Z], 'down')]
for A, B in ((X, Y), (Y, Z), (Z, X)):
    m = (A + B) / 3; refl = lambda p: 2 * m - p
    pieces.append((refl(O), [refl(X), refl(Y), refl(Z)], 'up'))
ctr = mean([p for o, T, _ in pieces for p in [o] + T])
# scene
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
sc.render.resolution_x = RES; sc.render.resolution_y = int(RES * 0.62); sc.render.filepath = OUT
sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 20
world = bpy.data.worlds.new('w'); sc.world = world; world.use_nodes = True
bg = world.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.012, 0.014, 0.03, 1); bg.inputs[1].default_value = 1.0
def mat(name, rgb, rough=0.5, metal=0.0, alpha=1.0, trans=0.0, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    b.inputs['Alpha'].default_value = alpha; b.inputs['Transmission Weight'].default_value = trans
    if emit: b.inputs['Emission Color'].default_value = (*rgb, 1); b.inputs['Emission Strength'].default_value = emit
    return m
srgb = lambda r, g, b: tuple(((c / 255) ** 2.2) for c in (r, g, b))
M_GLASS = mat('glass', srgb(58, 112, 205), rough=0.15, alpha=0.28)
M_FLOOR = mat('floor', srgb(232, 226, 214), rough=0.6)
M_FLOOR_UNDER = mat('floor2', srgb(205, 212, 222), rough=0.6)
M_BEAM = mat('beam', srgb(40, 44, 52), rough=0.35, metal=0.8)
M_STEP = mat('step', srgb(160, 160, 165), rough=0.4, metal=0.5)
M_PORT = mat('port', srgb(255, 140, 0), rough=0.4, emit=0.6)
M_SUIT = [mat('suit%d' % i, srgb(*c), rough=0.7) for i, c in enumerate([(240, 240, 240), (230, 230, 225), (210, 220, 235)])]
M_VEST = [mat('vest0', srgb(255, 110, 0), rough=0.6, emit=0.15), mat('vest1', srgb(255, 225, 0), rough=0.6, emit=0.15)]
M_SKIN = [mat('skin%d' % i, srgb(*c), rough=0.6) for i, c in enumerate([(224, 182, 150), (150, 102, 72), (96, 64, 44), (240, 205, 175)])]
M_CRATE = mat('crate', srgb(90, 110, 80), rough=0.7); M_SCREEN = mat('screen', srgb(80, 200, 255), emit=3.0)
M_PLANT = mat('plant', srgb(50, 140, 60), rough=0.8)
def poly_obj(name, verts, faces, m):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); ob.data.materials.append(m); return ob
def slab(name, poly, n, t, m):                           # polygon extruded by +-t/2 along n
    k = len(poly); v = [p + n * t / 2 for p in poly] + [p - n * t / 2 for p in poly]
    f = [list(range(k)), list(range(2 * k - 1, k - 1, -1))] + [[i, (i + 1) % k, k + (i + 1) % k, k + i] for i in range(k)]
    return poly_obj(name, v, f, m)
def beam(a, b, r=0.22, m=M_BEAM):
    a, b = Vector(a), Vector(b); d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=r, depth=d.length, location=(a + b) / 2)
    ob = bpy.context.object; ob.rotation_mode = 'QUATERNION'; ob.rotation_quaternion = d.to_track_quat('Z', 'Y'); ob.data.materials.append(m); return ob
def box(c, size, m, quat=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=c); ob = bpy.context.object; ob.scale = size
    if quat is not None: ob.rotation_mode = 'QUATERNION'; ob.rotation_quaternion = quat
    ob.data.materials.append(m); return ob
# camera
cam_dir = V(0.85, -1.0, ELEV).normalized()
cam_pos = ctr + cam_dir * CAMD
bpy.ops.object.camera_add(location=cam_pos); cam = bpy.context.object; sc.camera = cam
cam.rotation_mode = 'QUATERNION'; cam.rotation_quaternion = (ctr - cam_pos).to_track_quat('-Z', 'Y'); cam.data.lens = LENS
# lights
bpy.ops.object.light_add(type='SUN', location=(0, 0, 50)); sun = bpy.context.object; sun.data.energy = 3.2
sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(35))
bpy.ops.object.light_add(type='SUN', location=(0, 0, -50)); fill = bpy.context.object; fill.data.energy = 1.4
fill.rotation_euler = (math.radians(140), math.radians(-20), math.radians(200))
# human: simple figure; feet at origin, up +Z; poses
def human(loc, up, yaw, pose, k):
    parts = []
    suit = M_SUIT[k % 3]; vest = M_VEST[k % 2]; skin = M_SKIN[k % 4]
    def cap(a, b, r, m):
        parts.append(beam(a, b, r, m)); bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=6, radius=r, location=b); s = bpy.context.object; s.data.materials.append(m); parts.append(s)
    kneel = pose == 'kneel'; hip = 0.55 if kneel else 0.95
    if kneel:
        cap((0.12, 0, 0.05), (0.12, 0.35, 0.05), 0.075, suit); cap((0.12, 0.35, 0.05), (0.12, 0.25, hip), 0.08, suit)
        cap((-0.12, 0, 0), (-0.12, 0.05, 0.5), 0.075, suit); cap((-0.12, 0.05, 0.5), (-0.12, 0.25, hip), 0.08, suit)
    else:
        st = 0.22 if pose == 'walk' else 0.0
        cap((0.11, st, 0.04), (0.11, st / 2, 0.5), 0.075, suit); cap((0.11, st / 2, 0.5), (0.11, 0, hip), 0.085, suit)
        cap((-0.11, -st, 0.04), (-0.11, -st / 2, 0.5), 0.075, suit); cap((-0.11, -st / 2, 0.5), (-0.11, 0, hip), 0.085, suit)
    ch = hip + 0.55
    cap((0, 0, hip), (0, 0.02, ch), 0.17, vest)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=8, radius=0.12, location=(0, 0.03, ch + 0.2)); hd = bpy.context.object; hd.data.materials.append(skin); parts.append(hd)
    if pose in ('carry',):
        cap((0.2, 0, ch - 0.02), (0.22, 0.3, ch - 0.25), 0.055, suit); cap((-0.2, 0, ch - 0.02), (-0.22, 0.3, ch - 0.25), 0.055, suit)
        parts.append(box((0, 0.42, ch - 0.25), (0.5, 0.4, 0.4), M_CRATE))
    elif pose == 'console':
        cap((0.2, 0, ch - 0.02), (0.18, 0.4, ch - 0.3), 0.055, suit); cap((-0.2, 0, ch - 0.02), (-0.18, 0.4, ch - 0.3), 0.055, suit)
        parts.append(box((0, 0.65, 0.5), (0.9, 0.4, 1.0), M_BEAM)); parts.append(box((0, 0.72, 1.25), (0.85, 0.06, 0.55), M_SCREEN))
    elif pose == 'kneel':
        cap((0.2, 0, ch - 0.02), (0.15, 0.45, 0.25), 0.055, suit); cap((-0.2, 0, ch - 0.02), (-0.1, 0.45, 0.3), 0.055, suit)
        parts.append(box((0, 0.6, 0.12), (0.6, 0.3, 0.25), M_PORT))
    elif pose == 'point':
        cap((0.2, 0, ch - 0.02), (0.35, 0.45, ch + 0.3), 0.055, suit); cap((-0.2, 0, ch - 0.02), (-0.22, 0, ch - 0.6), 0.055, suit)
    else:
        sw = 0.25 if pose == 'walk' else 0.05
        cap((0.2, 0, ch - 0.02), (0.22, sw, ch - 0.6), 0.055, suit); cap((-0.2, 0, ch - 0.02), (-0.22, -sw, ch - 0.6), 0.055, suit)
    bpy.ops.object.empty_add(location=(0, 0, 0)); root = bpy.context.object
    for p in parts: p.parent = root
    q_up = Vector(up).to_track_quat('Z', 'Y'); q_yaw = Matrix.Rotation(yaw, 4, 'Z').to_quaternion()
    root.rotation_mode = 'QUATERNION'; root.rotation_quaternion = q_up @ q_yaw; root.location = Vector(loc)
def inside_poly(p2, poly2):
    s = None
    for i in range(len(poly2)):
        a, b = poly2[i], poly2[(i + 1) % len(poly2)]; c = (b[0] - a[0]) * (p2[1] - a[1]) - (b[1] - a[1]) * (p2[0] - a[0])
        if s is None: s = c > 0
        elif (c > 0) != s: return False
    return True
POSES = ['walk', 'carry', 'console', 'kneel', 'stand', 'point']
k = 0
for pi_, (o, T, ud) in enumerate(pieces):
    hexa, pents, tris = piece_faces(o, T)
    hc = mean(hexa); n = V(0, 0, 1.0)
    slab('floor%d' % pi_, hexa, n, 0.5, M_FLOOR)
    # walls: cut away those facing the camera
    for f in pents + tris:
        fc = mean(f); fn = (f[1] - f[0]).cross(f[2] - f[0]).normalized()
        cent = mean([o] + T)
        if fn @ (fc - cent) < 0: fn = -fn
        facing = fn @ (cam_pos - fc) > 0
        if not facing: poly_obj('wall', f, [list(range(len(f)))], M_GLASS)
    edges = set()
    for f in [hexa] + pents + tris:
        for i in range(len(f)): edges.add(tuple(sorted((tuple(round(c, 5) for c in f[i]), tuple(round(c, 5) for c in f[(i + 1) % len(f)])))))
    for a, b in edges: beam(a, b)
    # ports: orange frames on the triangles; staircase inside each from the floor edge to the port apex
    for t in tris:
        for i in range(3): beam(t[i], t[(i + 1) % 3], 0.3, M_PORT)
        base = (t[1] + t[2]) / 2; apex = t[0]; L = (apex - base).length; nst = int(L / 0.6)
        side = 1.0 if apex[2] < base[2] else -1.0
        d = (apex - base) / L; w = (t[2] - t[1]).normalized()
        q = Matrix((tuple(w), tuple(n.cross(w)), tuple(n))).transposed().to_quaternion()
        for s_ in range(1, nst):
            p = base + d * L * s_ / nst + n * 0.25 * (-side) * 0
            box(p, (1.6, 0.5, 0.12), M_STEP, q)
        beam(base + w * 0.85, apex + w * 0.25, 0.05, M_STEP); beam(base - w * 0.85, apex - w * 0.25, 0.05, M_STEP)
    # people on both faces of the floor
    shrink = [hc + 0.72 * (p - hc) for p in hexa]; poly2 = [(p.x, p.y) for p in shrink]
    for face, up in ((+1, V(0, 0, 1.0)), (-1, V(0, 0, -1.0))):
        placed = []
        tries = 0
        while len(placed) < 6 and tries < 400:
            tries += 1
            r = Vector((hc.x + random.uniform(-9, 9), hc.y + random.uniform(-9, 9)))
            if not inside_poly(r, poly2) or any((r - q_).length < 3.0 for q_ in placed): continue
            placed.append(r); loc = V(r.x, r.y, hc.z + face * 0.25)
            human(loc, up, random.uniform(0, 2 * math.pi), POSES[k % len(POSES)], k); k += 1
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, location=(hc[0] + 4.5, hc[1] - 1.5, hc[2] + face * 0.8)); pl = bpy.context.object; pl.scale = (1, 1, 1.2); pl.data.materials.append(M_PLANT)
# stars
random.seed(9)
for i in range(400):
    v = V(random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1)).normalized() * 400
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=random.uniform(0.3, 0.9), location=ctr + v); s = bpy.context.object
    s.data.materials.append(mat('star%d' % (i % 3), (1, 1, 1), emit=random.choice([4, 8, 15])) if i < 3 else bpy.data.materials['star%d' % (i % 3)])
print('people', k)
bpy.ops.render.render(write_still=True); print('RENDERED', OUT)
