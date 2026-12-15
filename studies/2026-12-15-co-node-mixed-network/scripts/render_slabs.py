# blender -b -P render_slabs.py -- cells.json out.png RES SAMP CUT. Element colours: dodecahedra violet (D), RDs green (the
# cube's colour: an RD is a cube with six pyramids), three-roof cells sand; solid faces, crisp dark edges (Freestyle on the true
# edges: pieces joined by a boolean union, coplanar faces merged). Cells with centre.(1,-1,0) > CUT are left out (cut-away view
# so the layers show). With Claude (Anthropic).
import bpy, bmesh, sys, json
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; cells = json.load(open(a[0])); OUT = a[1]; RES = int(a[2]); SAMP = int(a[3]); CUT = float(a[4])
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
sc.render.resolution_x = RES; sc.render.resolution_y = int(RES * 0.75); sc.render.filepath = OUT
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.96, 0.96, 0.96, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.9
srgb = lambda r, g, b: tuple(((c / 255 + 0.055) / 1.055) ** 2.4 for c in (r, g, b))
def mat(n, rgb):
    m = bpy.data.materials.new(n); m.use_nodes = True; bs = m.node_tree.nodes['Principled BSDF']
    bs.inputs['Base Color'].default_value = (*rgb, 1); bs.inputs['Roughness'].default_value = 0.5; return m
M = {'dodecahedron': mat('d', srgb(138, 92, 196)), 'RD': mat('rd', srgb(72, 142, 72)), 'three-roof': mat('t', srgb(226, 196, 140))}
def hull(pts):
    me = bpy.data.meshes.new('p'); bm = bmesh.new()
    for p in pts: bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new('p', me); sc.collection.objects.link(ob); return ob
keep = [c for c in cells if c['centre'][0] - c['centre'][1] <= CUT]
def hull_faces(pts):
    """convex hull with coplanar faces merged: list of faces, each a list of Vectors (outer order)"""
    bm = bmesh.new()
    for p in pts: bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.dissolve_limit(bm, angle_limit=0.001, verts=bm.verts, edges=bm.edges)
    bm.normal_update(); F = [([v.co.copy() for v in f.verts], f.normal.copy()) for f in bm.faces]; bm.free(); return F
for c in keep:
    ctr = Vector(c['centre']); faces = []
    for k, pc in enumerate(c['pieces']):
        F = hull_faces([Vector(p) for p in pc])
        for vs, nrm in F:
            # drop a face lying on the cube (|v - ctr|_axis = 1 on one axis for all corners) if the OTHER piece caps that face
            onc = None
            for ax in range(3):
                for sg in (1, -1):
                    if all(abs((v - ctr)[ax] - sg) < 1e-6 for v in vs): onc = (ax, sg)
            if onc and len(c['pieces']) > 1:
                continue
            faces.append(vs)
    me = bpy.data.meshes.new('cell'); bm = bmesh.new(); vmap = {}
    for vs in faces:
        ids = []
        for v in vs:
            key = tuple(round(x, 5) for x in v)
            if key not in vmap: vmap[key] = bm.verts.new(ctr + (v - ctr) * 0.97)
            ids.append(vmap[key])
        try: bm.faces.new(ids)
        except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new('cell', me); sc.collection.objects.link(ob); ob.data.materials.append(M[c['kind']])
sc.render.use_freestyle = True; ls = bpy.context.view_layer.freestyle_settings.linesets[0]
ls.select_by_visibility = True; ls.select_by_edge_types = True
ls.select_silhouette = True; ls.select_border = True; ls.select_crease = True
bpy.context.view_layer.freestyle_settings.crease_angle = 3.12
ls.linestyle = ls.linestyle or bpy.data.linestyles.new('ls'); ls.linestyle.thickness = 1.6 * RES / 1600; ls.linestyle.color = (0.08, 0.08, 0.1)
pts = [Vector(c['centre']) for c in keep]; ctr = sum(pts, Vector()) / len(pts); rad = max((p - ctr).length for p in pts) + 3
cd = Vector((1.25, -1.0, 0.75)).normalized()
cam = bpy.data.cameras.new('c'); cam.lens = 55; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
co.location = ctr + cd * rad * 3.1; co.rotation_euler = (-cd).to_track_quat('-Z', 'Y').to_euler()
for loc, e in [((1, -1, 2), 3.0), ((-2, -1, 1), 1.2), ((0, 2, -1), 0.6)]:
    L = bpy.data.lights.new('s', 'SUN'); L.energy = e; o = bpy.data.objects.new('s', L); sc.collection.objects.link(o)
    o.rotation_euler = (-Vector(loc)).normalized().to_track_quat('-Z', 'Y').to_euler()
bpy.ops.render.render(write_still=True)
