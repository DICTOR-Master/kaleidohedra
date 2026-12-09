# DICTO · dictospheres.com — scenes for the new figures of the paper "Which Golden Zonohedra Fill Space" (draft 5, 9 Dec 2026; DICTO:
# "zonohedra too short, not enough figures"). House three.js renderer render3d.py (2026-12-04-ekp-vacuus, unchanged) through the helpers of
# 2026-12-08-lattice-cell-figures/common.py. With Claude (Anthropic). Exact geometry: every solid is built here from the exact generators in
# Q(sqrt5) (q5.py) and converted to floats only for drawing; every placement (lattice copies, reflections, rotations about an edge) is
# checked below. Colours are labels (a neutral palette), not app colours: no Platonic solid is drawn.
# Writes renders/html/paper2.html and data/paper2_figs.json (scene index, camera, label points, 2D sections). Scenes:
#   tile-*   translation patches: 8 copies at a t1 + b t2 + c t3 (a, b, c in {0, 1}), pulled apart by 12 %, of the prolate and oblate
#            golden rhombohedra and Bilinski's dodecahedron; t1, t2, t3 drawn beside the patch. Check: |det(t1, t2, t3)| = volume (so the
#            t's are a basis of the tiling lattice of face translations; Venkov-McMullen).
#   edge-rt  two rhombic triacontahedra sharing a face: 144 + 144 = 288 round the edge, a 72 degree gap (translucent wedge) that no angle of
#            the RT (144) and no face (180) fills.
#   edge-ri  three rhombic icosahedra round one edge with angles 144, 108, 108 (rotations about the edge; checked: each piece lies in its
#            own wedge, the three wedges close to 360 exactly).
#   belt-k   one belt of the golden member on k axes (k = 3, 4, 5, 6): 4, 6, 8, 10 faces.
#   pair-*   each heptahedron kind of the rhombic icosahedron (4) and of the RT (1) beside its mirror image (reflection in the vertical
#            plane of the view); checked: same exact Gram class, opposite hand, and the solid holds both hands in equal numbers.
#   rt-cut   the RT cut into its 120 heptahedra, coloured by hand, pulled apart from the centre.
#   corners  one cone tetrahedron of the RT: the heptahedron (8/9) and its three cut corners (1/27 each, exact), pulled off.
#   mix-*    the 38 solids of Theorem 3 (j five-fold axes plus one three-fold or two-fold axis), unit lengths, coloured by verdict.
import os, json, pickle, itertools, importlib.util, sys
import numpy as np
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
sys.path.insert(0, HERE)
from q5 import Q5, PHI, dot, cross, det3, vadd, vsub, vmul
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
KIND, poly_part, frame, write, hepta_part, line_part = lcf.KIND, lcf.poly_part, lcf.frame, lcf.write, lcf.hepta_part, lcf.line_part
OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
ok = True
def check(c, m):
    global ok
    print(('  ok   ' if c else '  FAIL ') + m, flush=True); ok &= bool(c)

Z0, ONE = Q5(0), Q5(1); H = Q5(Fr(1, 2))
AX = []
for cyc in range(3):
    for s in (1, -1):
        w = [Z0, ONE, s * PHI]; AX.append(tuple(w[-cyc:] + w[:-cyc]) if cyc else tuple(w))
f3 = lambda v: np.array([float(x) for x in v])

def zonotope(gens):
    """exact faces [(pair, centre, corners)] of the zonotope with exact generators (no three coplanar, as for the golden family)"""
    F = []
    for i, j in itertools.combinations(range(len(gens)), 2):
        n = cross(gens[i], gens[j]); c = (Z0, Z0, Z0)
        for k in range(len(gens)):
            if k in (i, j): continue
            s = dot(n, gens[k]).sign(); assert s != 0; c = vadd(c, vmul(Q5(Fr(s, 2)), gens[k]))
        for sg in (1, -1):
            cc = vmul(Q5(sg), c); hi = vmul(H, gens[i]); hj = vmul(H, gens[j])
            F.append(((i, j), cc, [vadd(vadd(cc, hi), hj), vsub(vadd(cc, hi), hj), vsub(vsub(cc, hi), hj), vadd(vsub(cc, hi), hj)]))
    return F

def mesh(polys, tol=1e-9):
    P, idx = [], []
    for f in polys:
        g = []
        for p in f:
            for k, q in enumerate(P):
                if np.linalg.norm(p - q) < tol: g.append(k); break
            else: P.append(np.asarray(p, float)); g.append(len(P) - 1)
        idx.append(g)
    return np.array(P), idx

def volume(gens): return sum((abs(float(det3(*t))) for t in itertools.combinations(gens, 3)), 0.0)
def volume_exact(gens):
    s = Q5(0)
    for t in itertools.combinations(gens, 3):
        d = det3(*t); s = s + (d if d.sign() > 0 else -d)
    return s

sc = []; meta = {}
def add(name, E, d, parts, **kw):
    meta[name] = dict(index=len(sc), E=E, dir=d, **kw); sc.append({'E': E, 'dir': d, 'parts': parts})

TONE = ['#d6b46a', '#7f93a8']; ARROW = '#e3d3b8'; GAP = '#b8604f'; NEUTRAL = '#8f8a80'; BELT = '#d6b46a'; AXL = '#e3d3b8'
# ---------- (1a) translation patches
for name, S in (('tile-prolate', (0, 1, 2)), ('tile-oblate', (0, 1, 4)), ('tile-bilinski', (0, 1, 2, 3))):
    gens = [AX[i] for i in S]; F = zonotope(gens)
    T = []
    for pr, cc, cs in F:
        t = vmul(Q5(2), cc)
        if not any(all(a == b for a, b in zip(t, u)) or all(a == -b for a, b in zip(t, u)) for u in T): T.append(t)
    vol = volume_exact(gens); best = None
    for tri in itertools.combinations(T, 3):
        d = det3(*tri); d = d if d.sign() > 0 else -d
        if d == vol:
            L = sum(np.linalg.norm(f3(t)) for t in tri)
            if best is None or L < best[0] - 1e-9: best = (L, tri)
    check(best is not None, f'{name}: three face translations with |det| = volume exactly ({vol}); {len(T)} face translations up to sign')
    tri = [f3(t) for t in best[1]]
    # view: on a fixed grid of directions (y kept up), the one that shows all three lattice vectors best (largest smallest
    # foreshortening ratio |t - (t.d) d| / |t|)
    best = None
    for th in np.linspace(0.2, 1.35, 24):
        for ph in np.linspace(0, 2 * np.pi, 72, endpoint=False):
            dv = np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)])
            sc_ = min(np.linalg.norm(t - (t @ dv) * dv) / np.linalg.norm(t) for t in tri)
            if best is None or sc_ > best[0] + 1e-9: best = (sc_, dv)
    d = best[1]
    x = np.cross([0, 1, 0], d); x /= np.linalg.norm(x); y = np.cross(d, x)
    tri = [t if t @ y <= 0 else -t for t in tri]          # -t is as good a lattice vector: every t points down the page
    P0, idx = mesh([[f3(p) for p in cs] for _, _, cs in F])
    parts = []
    for a, b, c in itertools.product((0, 1), repeat=3):
        sh = 1.12 * (a * tri[0] + b * tri[1] + c * tri[2])
        parts.append(poly_part(P0 + sh, idx, TONE[(a + b + c) % 2], 1.0, 0.0035))
    allP = np.vstack([np.array(p['v']) for p in parts]); cen = allP.mean(0)
    for p in parts: p['v'] = (np.array(p['v']) - cen).round(6).tolist()
    allP = allP - cen
    # t1, t2, t3 at true length from a point below the patch, pointing down, clear of it
    mt = max(np.linalg.norm(t) for t in tri)
    o = ((allP @ x).min() + 0.4 * mt) * x + ((allP @ y).min() - 0.25 * mt) * y
    tips = []
    for t in tri:
        pt = line_part(o, o + t, ARROW, rad=0.006); pt['balls'] = [[1, ARROW]]; parts.append(pt); tips.append((o + t).tolist())
    allP = np.vstack([allP, [o], tips]); E, dd = frame(allP, d, 1.10)
    add(name, E, dd, parts, origin=o.tolist(), tips=tips, det_equals_volume=True)

# ---------- (1b) the edges that cannot close
def edges_of(F):
    E = {}
    for fi, (pr, cc, cs) in enumerate(F):
        for t in range(4):
            a, b = cs[t], cs[(t + 1) % 4]
            k = frozenset((tuple(x.key() for x in a), tuple(x.key() for x in b))); E.setdefault(k, [a, b, []])[2].append(fi)
    return list(E.values())
def normal_out(F, fi):
    pr, cc, cs = F[fi]; n = cross(vsub(cs[1], cs[0]), vsub(cs[2], cs[0]))
    return n if dot(n, cc).sign() > 0 else vmul(Q5(-1), n)
def dihedral_deg(F, f1, f2):
    n1, n2 = f3(normal_out(F, f1)), f3(normal_out(F, f2))
    return 180 - np.degrees(np.arccos(np.clip(n1 @ n2 / np.linalg.norm(n1) / np.linalg.norm(n2), -1, 1)))
def inward(F, fi, a, b):
    """unit direction in face fi, perpendicular to the edge ab, pointing into the face"""
    pr, cc, cs = F[fi]; m = (f3(a) + f3(b)) / 2; u = f3(b) - f3(a); u /= np.linalg.norm(u)
    w = f3(cc) - m; w = w - (w @ u) * u; return w / np.linalg.norm(w)
def section(Pv, idx, m, u):
    """the polygon cut from a convex solid (corners Pv, faces idx) by the plane through m perpendicular to u"""
    pts = []
    for f in idx:
        for i in range(len(f)):
            a, b = Pv[f[i]], Pv[f[(i + 1) % len(f)]]; sa, sb = (a - m) @ u, (b - m) @ u
            if abs(sa) < 1e-12: pts.append(a)
            elif sa * sb < 0: pts.append(a + (b - a) * sa / (sa - sb))
    uq = []
    for p in pts:
        if not any(np.linalg.norm(p - q_) < 1e-9 for q_ in uq): uq.append(p)
    pts = np.array(uq); c = pts.mean(0)
    return pts, c

def section_exact(F, a, b, mapf=None):
    """EXACT section of the zonotope F by the plane through the midpoint of its edge ab, perpendicular to it (Q(sqrt5)); corners as
    floats, optionally moved by the float map mapf (a rotation placing the solid); convexity and the edge point are checked"""
    me = vmul(H, vadd(a, b)); ue = vsub(b, a); pts = []
    for _, _, cs in F:
        for i in range(4):
            p, q_ = cs[i], cs[(i + 1) % 4]; sp, sq = dot(vsub(p, me), ue), dot(vsub(q_, me), ue)
            if sp == Z0: pts.append(p)
            elif (sp * sq).sign() < 0: pts.append(vadd(p, vmul(sp / (sp - sq), vsub(q_, p))))
    uq = []
    for p in pts:
        if not any(all(x == y for x, y in zip(p, q_)) for q_ in uq): uq.append(p)
    P = np.array([f3(p) for p in uq]); return P if mapf is None else mapf(P)

# RT pair: T and its mirror image in the plane of face f1 at an edge e
RT = zonotope(AX); EDG = edges_of(RT)
a, b, (f1, f2) = EDG[0]
check(abs(dihedral_deg(RT, f1, f2) - 144) < 1e-9, 'RT: the chosen edge has dihedral angle 144')
n1 = normal_out(RT, f1); p1 = RT[f1][2][0]
def refl(p): return vsub(p, vmul(Q5(2) * dot(vsub(p, p1), n1) / dot(n1, n1), n1))
P_rt, idx_rt = mesh([[f3(p) for p in cs] for _, _, cs in RT])
P_rt2, idx_rt2 = mesh([[f3(refl(p)) for p in cs] for _, _, cs in RT])
check(all(dot(vsub(refl(p), p1), n1).sign() >= 0 for _, _, cs in RT for p in cs), 'the reflected RT lies on the far side of the shared face plane (exact)')
m = (f3(a) + f3(b)) / 2; u = f3(b) - f3(a); L = np.linalg.norm(u); u /= L
d1 = inward(RT, f1, a, b); d2 = inward(RT, f2, a, b)
d2r = d2 - 2 * (d2 @ (f3(n1) / np.linalg.norm(f3(n1)))) * (f3(n1) / np.linalg.norm(f3(n1)))      # the mirror image of d2
gap = np.degrees(np.arccos(np.clip(d2 @ d2r, -1, 1)))
check(abs(gap - 72) < 1e-9, f'RT pair: the gap between the free faces at the edge is {gap:.9f} = 72 degrees')
r = 0.9 * L; A_, B_ = m - u * L / 2, m + u * L / 2
W = np.array([A_, B_, A_ + r * d2, B_ + r * d2, A_ + r * d2r, B_ + r * d2r])
WF = [[0, 1, 3, 2], [0, 2, 4], [1, 5, 3], [0, 4, 5, 1], [2, 3, 5, 4]]
cen = (P_rt.mean(0) + P_rt2.mean(0)) / 2
vdir = 0.93 * u + 0.37 * np.cross(u, d1 + d2)
vdir /= np.linalg.norm(vdir)
if vdir[1] < -0.9: vdir = -vdir
parts = [poly_part(P_rt - cen, idx_rt, TONE[0], 1.0, 0.004), poly_part(P_rt2 - cen, idx_rt2, TONE[1], 1.0, 0.004),
         poly_part(W - cen, WF, GAP, 0.6, 0.0)]
parts.append(line_part(A_ - cen - 0.25 * L * u, B_ - cen + 0.25 * L * u, '#efe6d2', rad=0.005))
allP = np.vstack([P_rt - cen, P_rt2 - cen]); E, dd = frame(allP, vdir, 1.06)
basis2 = (d1, np.cross(u, d1))
def sec2(pts):
    from scipy.spatial import ConvexHull
    q = np.c_[(pts - m) @ basis2[0], (pts - m) @ basis2[1]]; hull = ConvexHull(q)
    check(len(hull.vertices) == len(q), f'exact section: {len(q)} corners, all on its convex hull (convex polygon)')
    check(min(np.linalg.norm(q, axis=1)) < 1e-9, 'exact section passes through the edge point')
    return q[hull.vertices].tolist()
add('edge-rt', E, dd, parts, edge_mid=(m - cen).tolist(), wedge_tip=(m - cen + 0.6 * r * (d2 + d2r) / np.linalg.norm(d2 + d2r)).tolist(),
    sections=[sec2(section_exact(RT, a, b)), sec2(section_exact([(pr, cc, [refl(p) for p in cs]) for pr, cc, cs in RT], a, b))], gap_dirs=[[float(d2 @ basis2[0]), float(d2 @ basis2[1])], [float(d2r @ basis2[0]), float(d2r @ basis2[1])]])

# RI triple: A with a 144 edge e; B and C moved by rotations so that a 108 edge of each lies on e, filling 144 -> 252 and 252 -> 360
RI = zonotope(AX[:5]); ER = edges_of(RI)
e144 = [e for e in ER if abs(dihedral_deg(RI, *e[2]) - 144) < 1e-9][0]; e108 = [e for e in ER if abs(dihedral_deg(RI, *e[2]) - 108) < 1e-9][0]
P_ri, idx_ri = mesh([[f3(p) for p in cs] for _, _, cs in RI])
a, b, (g1, g2) = e144; m = (f3(a) + f3(b)) / 2; u = f3(b) - f3(a); L = np.linalg.norm(u); u /= L
d1 = inward(RI, g1, a, b); d2 = inward(RI, g2, a, b); w = d2 - (d2 @ d1) * d1; w /= np.linalg.norm(w)
check(abs(np.degrees(np.arctan2(d2 @ w, d2 @ d1)) - 144) < 1e-9, 'RI: the chosen edge of A has angle 144 (from face 1 to face 2)')
dirr = lambda t: np.cos(np.radians(t)) * d1 + np.sin(np.radians(t)) * w
a2, b2, (h1, h2) = e108; m2 = (f3(a2) + f3(b2)) / 2; u2 = f3(b2) - f3(a2); check(abs(np.linalg.norm(u2) - L) < 1e-12, 'all edges of the RI have one length')
u2 /= np.linalg.norm(u2); c1 = inward(RI, h1, a2, b2); c2 = inward(RI, h2, a2, b2); w2 = c2 - (c2 @ c1) * c1; w2 /= np.linalg.norm(w2)
check(abs(np.degrees(np.arctan2(c2 @ w2, c2 @ c1)) - 108) < 1e-9, 'RI: a second edge with angle 108')
def place(t0):
    src = np.array([u2, c1, w2]).T; tgt = np.array([u, dirr(t0), dirr(t0 + 90)]).T
    if np.linalg.det(src) * np.linalg.det(tgt) < 0: src = np.array([-u2, c1, w2]).T
    R = tgt @ np.linalg.inv(src); assert abs(np.linalg.det(R) - 1) < 1e-9 and np.allclose(R @ R.T, np.eye(3), atol=1e-9)
    return lambda X: (X - m2) @ R.T + m
B = place(144)(P_ri); C = place(252)(P_ri); mapB, mapC = place(144), place(252)
def in_wedge(Pv, t0, t1):
    ang = [(np.degrees(np.arctan2((p - m) @ w, (p - m) @ d1)) % 360) for p in Pv if np.linalg.norm((p - m) - ((p - m) @ u) * u) > 1e-9]
    ang = [x - 360 if x > 360 - 1e-7 else x for x in ang]           # the angle 360 - 0 counts as 0
    return all(t0 - 1e-7 <= x <= t1 + 1e-7 or (t1 >= 360 and x <= 1e-7) for x in ang)
check(in_wedge(P_ri, 0, 144) and in_wedge(B, 144, 252) and in_wedge(C, 252, 360),
      'RI triple: A in the wedge 0-144, B in 144-252, C in 252-360 about the edge: the three meet only on its boundary, 144 + 108 + 108 = 360')
check(max(min(np.linalg.norm(X - a_, axis=1).min() for X in (B,)) for a_ in [f3(a), f3(b)]) < 1e-9 and max(np.linalg.norm(C - a_, axis=1).min() for a_ in [f3(a), f3(b)]) < 1e-9,
      'B and C each carry an edge onto the edge of A (endpoints coincide)')
cen = (P_ri.mean(0) + B.mean(0) + C.mean(0)) / 3
vdir = 0.93 * u + 0.37 * np.cross(u, d1 + d2); vdir /= np.linalg.norm(vdir)
parts = [poly_part(P_ri - cen, idx_ri, TONE[0], 1.0, 0.004), poly_part(B - cen, idx_ri, TONE[1], 1.0, 0.004), poly_part(C - cen, idx_ri, KIND[5], 1.0, 0.004),
         line_part(m - cen - 0.75 * L * u, m - cen + 0.75 * L * u, '#efe6d2', rad=0.005)]
allP = np.vstack([P_ri, B, C]) - cen; E, dd = frame(allP, vdir, 1.06)
basis2 = (d1, np.cross(u, d1))
add('edge-ri', E, dd, parts, edge_mid=(m - cen).tolist(), sections=[sec2(section_exact(RI, a, b)), sec2(section_exact(RI, a2, b2, mapB)), sec2(section_exact(RI, a2, b2, mapC))],
    centres=[(P_ri.mean(0) - cen).tolist(), (B.mean(0) - cen).tolist(), (C.mean(0) - cen).tolist()])

# ---------- (2a) one belt of each golden member
for k in (3, 4, 5, 6):
    gens = AX[:k]; F = zonotope(gens); g = f3(gens[0]); gn = g / np.linalg.norm(g)
    P, idx = mesh([[f3(p) for p in cs] for _, _, cs in F])
    belt = [fi for fi, (pr, _, _) in enumerate(F) if 0 in pr]
    check(len(belt) == 2 * (k - 1), f'golden member on {k} axes: the belt of axis a has {len(belt)} faces')
    tris, cols = [], []
    part = poly_part(P, [f for fi, f in enumerate(idx) if fi in belt], BELT, 1.0, 0.004)            # the belt, opaque
    glass = poly_part(P, [f for fi, f in enumerate(idx) if fi not in belt], NEUTRAL, 0.30, 0.003)  # the other faces, see-through
    # view: 55 degrees from the axis, azimuth (fixed grid) giving the largest projected area of the solid
    from scipy.spatial import ConvexHull
    e1 = np.cross(gn, [0.3, 1, 0.2]); e1 /= np.linalg.norm(e1); e2 = np.cross(gn, e1); best = None
    for ph in np.linspace(0, 2 * np.pi, 72, endpoint=False):
        dv = np.cos(np.radians(55)) * gn + np.sin(np.radians(55)) * (np.cos(ph) * e1 + np.sin(ph) * e2)
        if dv[1] < 0.15: continue
        xx = np.cross([0, 1, 0], dv); xx /= np.linalg.norm(xx); yy = np.cross(dv, xx)
        ar = ConvexHull(np.c_[P @ xx, P @ yy]).volume
        if best is None or ar > best[0] + 1e-9: best = (ar, dv)
    vdir = best[1]
    vdir /= np.linalg.norm(vdir); vdir = vdir if vdir[1] >= 0 else vdir
    R = np.abs(P).max() * 1.45
    ax = line_part(-R * gn, R * gn, AXL, rad=0.006)
    E, dd = frame(np.vstack([P, [-R * gn, R * gn]]), vdir, 1.08)
    add(f'belt-{k}', E, dd, [part, glass, ax], faces=len(F), belt=len(belt), axis_tip=(R * gn).tolist())

# ---------- (3) heptahedra: each kind beside its mirror image; the RT cut; the cut corners
def cones(F):
    return [(np.zeros(3), f3(cc), f3(cs[t]), f3(cs[(t + 1) % 4])) for _, cc, cs in F for t in range(4)]
def cones_exact(F):
    return [((Z0, Z0, Z0), cc, cs[t], cs[(t + 1) % 4]) for _, cc, cs in F for t in range(4)]
def area_view(P, ths=np.linspace(0.25, 1.3, 15)):
    from scipy.spatial import ConvexHull
    best = None
    for th in ths:
        for ph in np.linspace(0, 2 * np.pi, 48, endpoint=False):
            dv = np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)])
            xx = np.cross([0, 1, 0], dv); xx /= np.linalg.norm(xx); yy = np.cross(dv, xx); ar = ConvexHull(np.c_[P @ xx, P @ yy]).volume
            if best is None or ar > best[0] + 1e-12: best = (ar, dv)
    return best[1]
def hand(t): return np.sign(np.linalg.det(np.array([t[1] - t[0], t[2] - t[0], t[3] - t[0]])))
pairs = {}
for sname, F, nk in (('ri', RI, 4), ('rt', RT, 1)):
    T = cones(F); lab, n = lcf.kinds_checked(T)
    check(n == nk, f'{sname}: {n} heptahedron kinds')
    for kk in range(n):
        mem = [i for i in range(len(T)) if lab[i] == kk]; hs = [hand(T[i]) for i in mem]
        check(hs.count(1) == hs.count(-1) == len(mem) // 2, f'{sname} kind {kk + 1}: {len(mem)} pieces, {hs.count(1)} + {hs.count(-1)} of the two hands')
        t = T[mem[0]]; V, _ = lcf.hepta(*t); c0 = V.mean(0)
        dv = area_view(V - c0); x = np.cross([0, 1, 0], dv); x /= np.linalg.norm(x)
        mir = tuple(p - 2 * ((p - c0) @ x) * x for p in t)
        check(lcf.gram_key(*mir) == lcf.gram_key(*t) and hand(mir) == -hand(t), f'{sname} kind {kk + 1}: the mirror image has the same Gram class and the other hand')
        Vm, _ = lcf.hepta(*mir)
        sh = ((V - c0) @ x).max() + 0.10 * np.ptp((V - c0) @ x)        # the two pieces clear of the mirror plane by 10 % of the width
        col = KIND[[0, 2, 5, 6][kk]] if sname == 'ri' else KIND[1]
        pa = hepta_part(t, col, shift=-c0 - sh * x, alpha=1.0, rad=0.006); pb = hepta_part(mir, col, shift=-c0 + sh * x, alpha=1.0, rad=0.006)
        allP = np.vstack([pa['v'], pb['v']]); E, dd = frame(allP, dv, 1.12)
        add(f'pair-{sname}-{kk}', E, dd, [pa, pb], pieces=len(mem), hands=[hs.count(1), hs.count(-1)], mirror_top=(np.array([0, 1, 0]) * np.abs(allP).max()).tolist())
# the RT cut, by hand
T = cones(RT); HC = {1: KIND[1], -1: KIND[3]}
parts = [hepta_part(t, HC[hand(t)], shift=0.30 * (t[1] + t[2] + t[3]) / 3, alpha=1.0, rad=0.0035) for t in T]
check(len(parts) == 120 and sum(hand(t) > 0 for t in T) == 60, 'RT cut: 120 heptahedra, 60 + 60 of the two hands')
d0 = np.array([0.31, 0.47, 0.83]); d0 /= np.linalg.norm(d0)
E, dd = frame(np.vstack([np.array(p['v']) for p in parts]), d0, 1.06); add('rt-cut', E, dd, parts)
# the cut corners of one cone, exact volumes
TE = cones_exact(RT)[0]; O, S, A1, B1 = TE
third = lambda X, Y: vadd(X, vmul(Q5(Fr(1, 3)), vsub(Y, X)))
vol6 = lambda p, q_, r_, s_: det3(vsub(q_, p), vsub(r_, p), vsub(s_, p))
Vc = vol6(O, S, A1, B1); corners = []
for X in (S, A1, B1):
    oth = [Y for Y in (O, S, A1, B1) if Y is not X]; cor = (X, third(X, oth[0]), third(X, oth[1]), third(X, oth[2]))
    vv = vol6(*cor); vv = vv if vv.sign() > 0 else -vv; corners.append(cor)
    check(vv * 27 == (Vc if Vc.sign() > 0 else -Vc), 'cut corner: volume exactly 1/27 of the cone tetrahedron')
t = tuple(f3(p) for p in TE); V, _ = lcf.hepta(*t); c0 = V.mean(0)
parts = [hepta_part(t, KIND[1], shift=-c0, alpha=1.0, rad=0.006)]
cone_out = poly_part(np.array(t) - c0, [[0, 1, 2], [0, 2, 3], [0, 3, 1], [1, 3, 2]], '#e9dfc8', 0.0, 0.0025)
for cor in corners:
    cf = np.array([f3(p) for p in cor]); push = 1.0 * (cf[0] - c0) + 0.35 * np.linalg.norm(cf[0] - c0) * (cf[0] - c0) / np.linalg.norm(cf[0] - c0)
    parts.append(poly_part(cf - c0 + push, [[0, 1, 2], [0, 2, 3], [0, 3, 1], [1, 3, 2]], GAP, 1.0, 0.006))
allP = np.vstack([np.array(p['v']) for p in parts]); cens = [np.array(p['v']).mean(0) for p in parts]; best = None
for th in np.linspace(0.25, 1.3, 15):
    for ph in np.linspace(0, 2 * np.pi, 48, endpoint=False):
        dv_ = np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)])
        sep = min(np.linalg.norm((p - q_) - ((p - q_) @ dv_) * dv_) for i, p in enumerate(cens) for q_ in cens[i + 1:])
        if best is None or sep > best[0] + 1e-12: best = (sep, dv_)
dv = best[1]; E, dd = frame(allP, dv, 1.10)          # the view keeping the four pieces furthest apart on the page: all three corners clear
add('corners', E, dd, parts, apex=(t[0] - c0).tolist())

# ---------- (4) the 38 solids of Theorem 3
geo = pickle.load(open(os.path.join(STUDY, 'data', 'mixed_geo.pkl'), 'rb'))
mix = json.load(open(os.path.join(STUDY, 'data', 'mixed_zonohedra.json')))
types = mix['lines']['types']
for i, gm in enumerate(geo):
    P, idx = mesh([np.array(f) for f in gm['F']])
    ext = [a_ for a_ in gm['axes'] if types[a_] != 5][0]
    col = KIND[1] if gm['status'] == 'T' else KIND[9]
    E, dd = frame(P, np.array([0.31, 0.47, 0.83]) / np.linalg.norm([0.31, 0.47, 0.83]), 1.10)
    add(f'mix-{i}', E, dd, [poly_part(P, idx, col, 1.0, 0.006 * E / 2 / max(1.0, E / 2))], axes=gm['axes'], status=gm['status'],
        five_fold=gm['five_fold'], extra=gm['extra'])
check(len([k for k in meta if k.startswith('mix-')]) == 38, '38 solids of Theorem 3 drawn')
print('scenes', len(sc))
write(os.path.join(OUT, 'paper2.html'), sc)
json.dump(meta, open(os.path.join(STUDY, 'data', 'paper2_figs.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
