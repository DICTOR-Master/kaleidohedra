# Render data/networks.json: pyrochlore (red tetrahedra) and corner-sharing icosahedra (blue), one bottle length, DICTO's
# dodecahedral nodes (violet dodecahedra, each turned to its fitted position: face centres = its 12 ports). Element colours.
# blender -b -P render_networks.py -- networks.json pyrochlore|icosahedra out.png RES SAMP. With Claude (Anthropic).
import bpy, sys, json, bmesh, itertools
from mathutils import Vector, Matrix
a = sys.argv[sys.argv.index('--') + 1:]; data = json.load(open(a[0])); KIND = a[1]; OUT = a[2]; RES = int(a[3]); SAMP = int(a[4])
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
sc.render.resolution_x = RES; sc.render.resolution_y = int(RES * 0.75); sc.render.filepath = OUT; sc.render.threads_mode = 'FIXED'; sc.render.threads = 8
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.95, 0.95, 0.95, 1)
def mat(n, rgb, alpha=1.0):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = 0.4; b.inputs['Alpha'].default_value = alpha
    return m
srgb = lambda r, g, b: tuple(((c / 255 + 0.055) / 1.055) ** 2.4 for c in (r, g, b))
CELL = {'pyrochlore': srgb(205, 62, 40), 'icosahedra': srgb(58, 112, 205)}[KIND]
MF = mat('face', CELL, 0.35); MB = mat('bottle', tuple(0.6 * c for c in CELL)); MN = mat('node', srgb(138, 92, 196))
P = [Vector(p) for p in data['ports']]
F = [t for t in itertools.combinations(range(12), 3) if all(P[i].dot(P[j]) > 0.4 for i, j in itertools.combinations(t, 2))]
DV = [(P[i] + P[j] + P[k]).normalized() for i, j, k in F]          # dodecahedron corners: its face centres are the ports
def hull(pts, name, m):
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    for p in pts: bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); ob.data.materials.append(m); return ob
D = data[KIND]; edges = set(); allp = []
for cell in D['cells']:
    pts = [Vector(q) for q in cell]; allp += pts; hull(pts, 'cell', MF)
    for i, j in itertools.combinations(range(len(pts)), 2):
        if abs((pts[i] - pts[j]).length - 1) < 1e-4: edges.add((tuple(round(x, 4) for x in pts[i]), tuple(round(x, 4) for x in pts[j])))
for A, B in edges:
    A, B = Vector(A), Vector(B); d = B - A
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.035, depth=d.length * 0.8, location=(A + B) / 2)
    o = bpy.context.object; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = d.to_track_quat('Z', 'Y'); o.data.materials.append(MB)
for n in D['nodes']:
    R = Matrix(n['R']); c = Vector(n['p'])
    hull([c + 0.09 * (R @ v) for v in DV], 'node', MN)
ctr = sum(allp, Vector()) / len(allp); rad = max((p - ctr).length for p in allp)
cd = Vector((1.0, -1.5, 0.9)).normalized()
cam = bpy.data.cameras.new('c'); cam.lens = 50; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
co.location = ctr + cd * rad * 3.9; co.rotation_euler = (-cd).to_track_quat('-Z', 'Y').to_euler()
for loc, e in (((1, -1, 2), 4), ((-2, -1, 1), 2)):
    l = bpy.data.lights.new('s', 'SUN'); l.energy = e; lo = bpy.data.objects.new('s', l); sc.collection.objects.link(lo)
    lo.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
bpy.ops.render.render(write_still=True); print('RENDERED', OUT)
