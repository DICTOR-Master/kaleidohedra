# v2 (DICTO 13 Dec: 'four gravities per room!!!'; 'the triangle parts are the interconnecting staircases'): each heptahedron
# room has FOUR walking floors (hexagon + 3 pentagons), each with its own down; the corner tetrahedra cut off at the triangles
# are stair hubs whose side faces continue the floors; ESCHER stairs (treads parallel to one floor, risers parallel to the
# other) along each hub edge join each pair of floors meeting there.
# Escher-like space station (DICTO 13 Dec 2026): the twenty-hexagon (Cleo-Icos) construction, heptahedra paired one point up,
# one point down (the six-ball pentagon contact of study 2026-12-12-hexagon-pairs). Hexagons = floors, inhabited on BOTH faces
# (people below stand upside down); the corner triangles = ports with staircases. Scale: ball to ball 10 m (hexagon side 10 m).
# Scene: one piece P (point down) and its three partners 2m - P across its three pentagons (point up). Walls facing the camera
# cut away. Run: blender -b -P station.py -- out.png RES SAMPLES. With Claude (Anthropic).
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix
argv = sys.argv[sys.argv.index("--") + 1:]; OUT = argv[0]; RES = int(argv[1]); SAMP = int(argv[2]); CAMD = float(argv[3]) if len(argv) > 3 else 95; LENS = float(argv[4]) if len(argv) > 4 else 34; ELEV = float(argv[5]) if len(argv) > 5 else 0.42; NROOMS = int(argv[6]) if len(argv) > 6 else 4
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
pieces = pieces[:NROOMS]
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
M_DECKS = [mat('deck%d' % i, srgb(*c), rough=0.6) for i, c in enumerate([(236, 228, 212), (206, 222, 236), (214, 236, 210), (240, 214, 214)])]
M_HUB = mat('hubglass', srgb(255, 160, 40), rough=0.2, alpha=0.18)
def plane_of(f):
    n_ = (f[1] - f[0]).cross(f[2] - f[0]).normalized(); return n_, n_.dot(f[0])
def rand_in_face(f, c, shrink):
    while True:
        i = random.randrange(len(f)); a, b = f[i], f[(i + 1) % len(f)]
        u, v = random.random(), random.random()
        if u + v > 1: u, v = 1 - u, 1 - v
        p = c + u * (a - c) + v * (b - c); return c + shrink * (p - c)
def prism(name, quad, e, w, m):                          # parallelogram quad (4 pts) extruded +-w/2 along e
    v = [q - e * w / 2 for q in quad] + [q + e * w / 2 for q in quad]
    f = [[0, 1, 2, 3], [7, 6, 5, 4], [0, 4, 5, 1], [1, 5, 6, 2], [2, 6, 7, 3], [3, 7, 4, 0]]
    return poly_obj(name, v, f, m)
def escher_stair(E, e, uA, uB, s, k=14, w=1.8):
    t, r = -s / k, s / k
    a = E + s * uA
    for i in range(k):
        p = a + i * (t * uA + r * uB)
        prism('step', [p, p + t * uA, p + t * uA + r * uB, p + r * uB], e, w, M_STEP)
    return a
k = 0
def person_on(face_pts, up, c, shrink=0.7, n_people=3, avoid=None):
    global k
    placed = []
    for _ in range(200):
        if len(placed) >= n_people: break
        p = rand_in_face(face_pts, c, shrink)
        if any((p - q).length < 3.0 for q in placed): continue
        placed.append(p); human(p + up * 0.2, up, random.uniform(0, 2 * math.pi), POSES[k % len(POSES)], k); k += 1
for pi_, (o, T, ud) in enumerate(pieces):
    hexa, pents, tris = piece_faces(o, T)
    cent = mean([o] + T)
    floors = [hexa] + pents
    for fi, f in enumerate(floors):
        fc = mean(f); n_, _ = plane_of(f)
        n_in = n_ if n_.dot(cent - fc) > 0 else -n_
        facing = (-n_in).dot(cam_pos - fc) > 0          # outside of this floor faces the camera: cut away
        if not facing: slab('floor', f, n_in, 0.4, M_DECKS[fi])
        person_on(f, n_in, fc)                            # FOUR gravities: people stand on every floor, down = out of the room
    edges = set()
    for f in floors + tris:
        for i in range(len(f)): edges.add(tuple(sorted((tuple(round(c, 5) for c in f[i]), tuple(round(c, 5) for c in f[(i + 1) % len(f)])))))
    for a_, b_ in edges: beam(a_, b_)
    # corner stair hubs: tetrahedron (triangle + the cut-off corner)
    allv = [o] + list(T)
    for ci in range(1, 4):
        Xc = allv[ci]; tri = tris[ci - 1]; g = mean(tri + [Xc])
        for q in tri: beam(q, Xc, 0.3, M_PORT)
        for i in range(3): beam(tri[i], tri[(i + 1) % 3], 0.3, M_PORT)
        for i in range(3):                               # glass skin of the hub (side faces = continuation of the floors)
            q1, q2 = tri[i], tri[(i + 1) % 3]; fc = (q1 + q2 + Xc) / 3; n_, _ = plane_of([q1, q2, Xc])
            if n_.dot(fc - g) < 0: n_ = -n_
            if n_.dot(cam_pos - fc) <= 0: poly_obj('hub', [q1, q2, Xc], [[0, 1, 2]], M_HUB)
        # hub planes: the three side faces; each hub edge X-q joins two of them
        sides = [[tri[i], tri[(i + 1) % 3], Xc] for i in range(3)]
        for q in tri:
            two = [sd for sd in sides if any((q - v).length < 1e-6 for v in sd)]
            E = (q + Xc) / 2; e = (Xc - q).normalized()
            us = []
            for sd in two:
                n_, _ = plane_of(sd); d = g - E; d = d - d.dot(e) * e - d.dot(n_) * n_; us.append(d.normalized())
            escher_stair(E, e, us[0], us[1], 2.6)
            if random.random() < 0.5:                    # a walker on the stair, standing on a tread (down = first floor)
                n0, _ = plane_of(two[0]); n0 = n0 if n0.dot(g - E) > 0 else -n0
                human(E + 1.6 * us[0] + 1.0 * us[1] + n0 * 0.15, n0, random.uniform(0, 6.28), 'walk', k); k += 1

# DRUMS between flip floors (DICTO 13 Dec: "maybe some stairs work best as cylinders connecting the flip floors"; "yes a drum
# between"): P's hexagon floor (people below it, down +z) and each partner's hexagon floor (people on it, down -z), parallel,
# 15.1 m apart. Drum diameter = the spacing (touches both), axis parallel to the floors, across the region where the two floor
# plans overlap; people walk on its inside wall (down = away from the axis). Half facing the camera cut away.
M_DRUM = mat('drum', srgb(225, 225, 232), rough=0.5)
def clip(poly, a, b):
    out = []
    side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
    for i in range(len(poly)):
        p, q = poly[i], poly[(i + 1) % len(poly)]; sp, sq = side(p), side(q)
        if sp >= 0: out.append(p)
        if (sp >= 0) != (sq >= 0): t = sp / (sp - sq); out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
    return out
def ccw(poly):
    ar = sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1] for i in range(len(poly)))
    return poly if ar > 0 else poly[::-1]
hexP = piece_faces(*pieces[0][:2])[0]; zP = mean(hexP).z
for j in range(1, len(pieces)):
    hexQ = piece_faces(*pieces[j][:2])[0]; zQ = mean(hexQ).z
    A = ccw([(p.x, p.y) for p in hexP]); Bq = ccw([(p.x, p.y) for p in hexQ]); ov = A
    for i in range(len(Bq)): ov = clip(ov, Bq[i], Bq[(i + 1) % len(Bq)])
    if len(ov) < 3: print('no overlap for partner', j); continue
    cx = sum(p[0] for p in ov) / len(ov); cy = sum(p[1] for p in ov) / len(ov)
    d = V(mean(hexQ).x - mean(hexP).x, mean(hexQ).y - mean(hexP).y, 0).normalized(); ax = V(-d.y, d.x, 0)
    ext = [ (V(p[0] - cx, p[1] - cy, 0)).dot(ax) for p in ov ]; L = min(6.0, 0.8 * (max(ext) - min(ext)))
    r = abs(zP - zQ) / 2; C = V(cx, cy, (zP + zQ) / 2); up0 = V(0, 0, 1); side0 = ax.cross(up0)
    verts, faces = [], []
    NS = 48
    for i in range(NS):
        th = 2 * math.pi * i / NS; rad = math.cos(th) * side0 + math.sin(th) * up0
        verts += [C + r * rad - ax * L / 2, C + r * rad + ax * L / 2]
    for i in range(NS):
        th = 2 * math.pi * (i + 0.5) / NS; rad = math.cos(th) * side0 + math.sin(th) * up0
        if rad.dot(cam_pos - (C + r * rad)) > 0 and rad.dot((cam_pos - C).normalized()) > 0.15: continue
        a0, a1, b0, b1 = 2 * i, 2 * i + 1, 2 * ((i + 1) % NS), 2 * ((i + 1) % NS) + 1; faces.append([a0, b0, b1, a1])
    poly_obj('drum', verts, faces, M_DRUM)
    for i in (0, 1): 
        for kk in range(NS):
            th0 = 2 * math.pi * kk / NS; th1 = 2 * math.pi * (kk + 1) / NS
            p0 = C + r * (math.cos(th0) * side0 + math.sin(th0) * up0) + ax * L * (i - 0.5); p1 = C + r * (math.cos(th1) * side0 + math.sin(th1) * up0) + ax * L * (i - 0.5)
            beam(p0, p1, 0.15, M_PORT)
    for kk, th in enumerate([-math.pi / 2, -math.pi / 4, 0.0, math.pi / 4, math.pi / 2, 3 * math.pi / 4, math.pi]):
        rad = math.cos(th) * side0 + math.sin(th) * up0
        human(C + (r - 0.05) * rad + ax * random.uniform(-L / 3, L / 3), -rad, random.uniform(0, 6.28), POSES[(k + kk) % len(POSES)], k + kk)
    k += 7

# TRUE CUT-THROUGH: vertical section plane through the cluster centre, facing the camera; everything in front removed,
# floors / hubs / drums / walls sliced by a boolean cutter (DICTO asked for a cut-through render).
cn = V(cam_dir.x, cam_dir.y, 0).normalized(); OFF = -2.0
bpy.ops.mesh.primitive_cube_add(size=1, location=ctr + cn * (OFF + 150)); cutter = bpy.context.object
cutter.scale = (300, 300, 300); cutter.rotation_mode = 'QUATERNION'; cutter.rotation_quaternion = cn.to_track_quat('X', 'Z')
cutter.hide_render = True; cutter.display_type = 'WIRE'
front = lambda p: (p - ctr).dot(cn) > OFF
dele = []
for ob in list(sc.objects):
    if ob.type != 'MESH' or ob is cutter: continue
    wc = ob.matrix_world @ (sum((Vector(b) for b in ob.bound_box), Vector()) / 8)
    if (wc - ctr).length > 200: continue                       # stars
    big = ob.name.split('.')[0] in ('floor', 'hub', 'drum', 'wall')
    if big:
        import bmesh                                   # open surfaces: slice by the plane, keep the far side (booleans fail on them)
        bm = bmesh.new(); bm.from_mesh(ob.data); bm.transform(ob.matrix_world)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=ctr + cn * OFF, plane_no=cn, clear_outer=True)
        bm.transform(ob.matrix_world.inverted()); bm.to_mesh(ob.data); bm.free()
    elif front(wc):
        dele.append(ob)
for ob in dele: bpy.data.objects.remove(ob, do_unlink=True)
print('removed in front', len(dele))
random.seed(9)
for i in range(400):
    v = V(random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1)).normalized() * 400
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=random.uniform(0.3, 0.9), location=ctr + v); s_ = bpy.context.object
    s_.data.materials.append(mat('star%d' % (i % 3), (1, 1, 1), emit=random.choice([4, 8, 15])) if i < 3 else bpy.data.materials['star%d' % (i % 3)])
print('people', k)
bpy.ops.render.render(write_still=True); print('RENDERED', OUT)
