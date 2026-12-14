# Renders for the TI skin study (with Claude (Anthropic)), copied from the TO-pyrochlore study. blender -b -P fig_blender.py -- scenes.json outdir RES SAMPLES [names]
# Dark ground (as the #43 gold-standard figures), solid faces, one edge thickness per scene, glass for see-through cells.
import bpy, sys, json, math, bmesh
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; S = json.load(open(a[0])); OUTD = a[1]; RES = int(a[2]); SAMP = int(a[3]); ONLY = a[4:]
for name, sc_ in S.items():
    if ONLY and name not in ONLY: continue
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
    sc.render.resolution_x = RES; sc.render.resolution_y = int(RES * sc_.get('aspect', 1)); sc.render.film_transparent = False
    sc.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (0.0065, 0.0050, 0.0042, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.0
    mats = {}
    def mat(rgb, alpha):
        k = (tuple(rgb), alpha)
        if k in mats: return mats[k]
        m = bpy.data.materials.new('m'); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
        lin = [c ** 2.2 for c in rgb]
        b.inputs['Base Color'].default_value = (*lin, 1); b.inputs['Roughness'].default_value = 0.38
        b.inputs['Specular IOR Level'].default_value = 0.35
        if alpha < 1: b.inputs['Alpha'].default_value = alpha; b.inputs['Specular IOR Level'].default_value = 0.12
        mats[k] = m; return m
    er = sc_.get('er', 0.022 * sc_['scale'] / 7)
    edges_done = {}
    for o in sc_['objs']:
        if o['t'] == 'tube':
            A, B = Vector(o['a']), Vector(o['b']); d = B - A
            bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=er, depth=d.length, location=(A + B) / 2)
            c = bpy.context.object; c.rotation_mode = 'QUATERNION'; c.rotation_quaternion = d.to_track_quat('Z', 'Y')
            c.data.materials.append(mat(o['col'], o.get('alpha', 1.0))); continue
        if o['t'] == 'ball':
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=2.2 * er, location=o['p']); bpy.context.object.data.materials.append(mat(o['col'], o.get('alpha', 1.0))); continue
        me = bpy.data.meshes.new('p'); bm = bmesh.new(); vid = {}
        for f in o['faces']:
            vs = []
            for p in f:
                t = tuple(round(x, 6) for x in p)
                if t not in vid: vid[t] = bm.verts.new(t)
                vs.append(vid[t])
            try: bm.faces.new(vs)
            except ValueError: pass
        bm.normal_update(); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new('p', me); sc.collection.objects.link(ob); ob.data.materials.append(mat(o['col'], o['a']))
        if o['edge']:
            ecol = tuple(0.35 * c for c in o['col']) if o['a'] >= 1 else tuple(0.5 * c + 0.25 for c in o['col'])
            for f in o['faces']:
                for i in range(len(f)):
                    A, B = Vector(f[i]), Vector(f[(i + 1) % len(f)])
                    key = tuple(sorted((tuple(round(x, 5) for x in A), tuple(round(x, 5) for x in B)))) + (ecol,)
                    if key in edges_done: continue
                    edges_done[key] = 1; d = B - A
                    bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=er, depth=d.length, location=(A + B) / 2)
                    c = bpy.context.object; c.rotation_mode = 'QUATERNION'; c.rotation_quaternion = d.to_track_quat('Z', 'Y')
                    c.data.materials.append(mat(ecol, 1.0 if o['a'] >= 1 else 0.6))
    ctr = Vector(sc_['ctr']); cp = Vector(sc_['cam'])
    bpy.ops.object.camera_add(location=cp); cam = bpy.context.object; sc.camera = cam
    cam.rotation_mode = 'QUATERNION'; cam.rotation_quaternion = (ctr - cp).to_track_quat('-Z', 'Y')
    cam.data.type = 'ORTHO'; cam.data.ortho_scale = sc_['scale']
    for rot, en in (((0.8, 0.15, 0.6), 3.2), ((2.3, -0.4, 3.4), 1.1), ((1.2, 0.0, -2.0), 0.6)):
        bpy.ops.object.light_add(type='SUN'); s = bpy.context.object; s.data.energy = en; s.rotation_euler = rot
    sc.render.filepath = f'{OUTD}/{name}.png'; bpy.ops.render.render(write_still=True); print('RENDERED', name)
