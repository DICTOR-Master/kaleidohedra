# Render data/mixed_block.json: octet | pyrochlore | truncated-octahedron regions on one octet grid, one RD-node type.
# Struts coloured by region (high visibility), nodes small grey balls. blender -b -P render_block.py -- json out.png RES SAMP
# With Claude (Anthropic).
import bpy, sys, json, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; data = json.load(open(a[0])); OUT = a[1]; RES = int(a[2]); SAMP = int(a[3])
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True; sc.render.resolution_x = RES; sc.render.resolution_y = int(RES * 0.5)
sc.render.filepath = OUT; sc.render.threads_mode = 'FIXED'; sc.render.threads = 12
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.95, 0.95, 0.95, 1)
def mat(n, rgb, emit=0.0):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = 0.45
    if emit: b.inputs['Emission Color'].default_value = (*rgb, 1); b.inputs['Emission Strength'].default_value = emit
    return m
COL = {'octet': mat('o', (0.05, 0.25, 0.9)), 'pyrochlore': mat('p', (1.0, 0.25, 0.0)), 'truncated octahedra': mat('t', (0.0, 0.75, 0.05)),
       'cubes': mat('c', (0.05, 0.25, 0.9)), 'RD honeycomb': mat('r', (1.0, 0.25, 0.0)), 'tetrahedral': mat('h', (0.0, 0.75, 0.05))}
NODE = mat('n', (0.12, 0.12, 0.12))
HL = bool(data.get('cells'))
if HL:                      # ruling-cell version: SAME strut and node sizes everywhere (DICTO 13 Dec: thinner frame made the cells look like intruders); the frame faded, the cells in strong colour
    for m_ in list(COL.values()) + [NODE]: m_.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.3
nodes = set()
for A, B, reg in data['edges']:
    A, B = Vector(A), Vector(B); d = B - A; nodes.add(tuple(A)); nodes.add(tuple(B))
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.09, depth=d.length * 0.82, location=(A + B) / 2)
    o = bpy.context.object; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = d.to_track_quat('Z', 'Y'); o.data.materials.append(COL[reg])
for p in nodes:
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.2, location=p); bpy.context.object.data.materials.append(NODE)

DARK = {'octet': (0.0, 0.05, 0.45), 'pyrochlore': (0.55, 0.08, 0.0), 'truncated octahedra': (0.0, 0.35, 0.0)}
import bmesh
for cell in data.get('cells', []):
    reg = cell['region']; md = mat('hl' + reg, DARK[reg]); mf = mat('hf' + reg, tuple(COL[reg].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value)[:3])
    mf.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.45
    for part in cell['parts']:
        pts = [Vector(q) for q in part]
        for i in range(len(pts)):
            for j in range(i + 1, len(pts)):
                d = pts[j] - pts[i]
                if abs(d.length - 2 ** 0.5) < 1e-6:
                    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.09, depth=d.length * 0.82, location=(pts[i] + pts[j]) / 2)
                    o = bpy.context.object; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = d.to_track_quat('Z', 'Y'); o.data.materials.append(md)
        me = bpy.data.meshes.new('cellhull'); bm = bmesh.new()
        for p_ in pts: bm.verts.new(p_)
        bmesh.ops.convex_hull(bm, input=bm.verts); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new('cellhull', me); sc.collection.objects.link(ob); ob.data.materials.append(mf)
ctr = Vector((4, 4, 4)); cp = ctr + Vector((6, -34, 16))
bpy.ops.object.camera_add(location=cp); cam = bpy.context.object; sc.camera = cam
cam.rotation_mode = 'QUATERNION'; cam.rotation_quaternion = (ctr - cp).to_track_quat('-Z', 'Y'); cam.data.lens = 40
bpy.ops.object.light_add(type='SUN'); s = bpy.context.object; s.data.energy = 4; s.rotation_euler = (0.7, 0.2, 0.5)
bpy.ops.object.light_add(type='SUN'); s = bpy.context.object; s.data.energy = 1.5; s.rotation_euler = (2.4, -0.3, 3.0)
bpy.ops.render.render(write_still=True); print('RENDERED', OUT)
