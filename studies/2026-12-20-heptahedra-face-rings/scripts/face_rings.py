# Face rings of the DICTO Heptahedra clusters (20 Dec 2026, DICTO: "an oeis sequence based on a 2d reading of the angles of my
# DICTO Heptahedron how each shell of each platonic solid adds up to 360 degrees starting from the core outwards and including the
# pits/ spikes"; reading A, "through a face each ring going outwards that is different is part of the sequence"; later the same day
# "counting upwards a few degrees at a time getting infinitely smaller divisions"; with Claude (Anthropic)).
# PURPOSE: pilot data only. Cut the cluster (body + shells 1..n, construction of layer2.py / shells_deep.py, copied unchanged) by ONE
# plane through the centre parallel to a face of the solid; for each n the outline of the union of the sections; its corners,
# interior angles, spikes (convex) and pits (reflex), the turns and their sum; holes and components; exact forms of the angles.
# Checks: union area = sum of piece-section areas (pieces have disjoint interiors; guards the GEOS false-overlap fault); random
# points of the plane tested against the 3D pieces agree with the 2D union (section of the union = union of the sections).
# Usage: python3 face_rings.py MAXSHELL [solids...]  -> rings.json
import sys, json, itertools, numpy as np
from fractions import Fraction
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon, MultiPolygon, Point
from shapely.ops import unary_union
exec(open('layer2.py').read().split('def spawn')[0])
def spawn(pieces):
    return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
S5 = 5 ** 0.5
def _cos2(th, tol=1e-9):
    c = np.cos(np.radians(th)); sg = '-' if c < 0 else ''; c2 = c * c
    for d in range(1, 401):
        for b in range(-80, 81):
            a = round(c2 * d - b * S5)
            if abs((a + b * S5) / d - c2) < tol:
                inner = f"{a}" if b == 0 else f"{a}{b:+d}√5"
                return f"arccos({sg}√(({inner})/{d}))" if d != 1 else f"arccos({sg}√({inner}))"
    return None
def exact_angle(th):
    """interior angle th (degrees) -> exact label: rational multiple of 180°, arccos(±√((a+b√5)/d)), or k·30° ± such an arccos"""
    for d in range(1, 121):
        n = round(th / 180 * d)
        if abs(n / d * 180 - th) < 1e-7: return f"{float(Fraction(n, d) * 180):g}°"
    if th > 180: return "360° − " + exact_angle(360 - th)   # reflex corner (pit): the cosine alone cannot tell th from 360 - th
    lab = _cos2(th)
    if lab: return lab
    for k in range(-12, 13):
        for sgn in (1, -1):
            phi = sgn * (th - 30 * k)
            if 0 < phi < 180:
                lab = _cos2(phi)
                if lab: return f"{30 * k}° {'+' if sgn > 0 else '-'} {lab}"
    return f"{th:.9f}° (not identified)"
def section(V, n, e1, e2):
    s = V @ n; pts = [V[i] for i in range(len(V)) if abs(s[i]) < 1e-9]
    for i, j in itertools.combinations(range(len(V)), 2):
        if s[i] * s[j] < 0 and abs(s[i]) > 1e-9 and abs(s[j]) > 1e-9:
            pts.append(V[i] + (V[j] - V[i]) * s[i] / (s[i] - s[j]))
    if len(pts) < 3: return None
    P = np.array([[p @ e1, p @ e2] for p in pts])
    try: h = ConvexHull(P)
    except Exception: return None
    if h.volume < 1e-10: return None
    return Polygon(P[h.vertices])
def clean_ring(coords):
    """drop repeated / collinear points; return corners (ccw) with interior angles"""
    P = [np.array(c) for c in coords[:-1]]
    changed = True
    while changed:
        changed = False
        for k in range(len(P)):
            a, b, c = P[k - 1], P[k], P[(k + 1) % len(P)]
            u, w = b - a, c - b
            if np.linalg.norm(u) < 1e-7 or np.linalg.norm(w) < 1e-7:
                del P[k]; changed = True; break
            t = np.degrees(np.arctan2(u[0] * w[1] - u[1] * w[0], u @ w))
            if abs(t) < 1e-6: del P[k]; changed = True; break
    if SNAP is not None:   # put each corner on the nearest vertex of a piece section (exact to rounding) when within 1e-6
        for k in range(len(P)):
            dd, j = SNAP.query(P[k])
            if dd < 1e-6: P[k] = SNAPV[j].copy()
            else: UNSNAPPED[0] += 1
    if Polygon(P).exterior.is_ccw is False: P = P[::-1]
    out = []
    for k in range(len(P)):
        a, b, c = P[k - 1], P[k], P[(k + 1) % len(P)]
        u, w = b - a, c - b
        t = np.degrees(np.arctan2(u[0] * w[1] - u[1] * w[0], u @ w))   # left turn > 0 = spike
        out.append(dict(xy=[float(b[0]), float(b[1])], turn=float(t), interior=float(180 - t)))
    return out
MAXN = int(sys.argv[1]); names = sys.argv[2:] or ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
from scipy.spatial import cKDTree
SNAP = None; SNAPV = None; UNSNAPPED = [0]
S = solids(); res = {}; rng = np.random.default_rng(1)
for nm in names:
    body = [(np.array(T, float), np.zeros(3)) for T in S[nm]]
    # plane through the centre parallel to one face of the solid
    if nm == 'tetrahedron': n = np.ones(3)                   # face opposite (-1,-1,-1)/... : normal along (1,1,1)
    elif nm == 'octahedron': n = np.ones(3)
    elif nm == 'cube': n = np.array([0., 0, 1])
    elif nm == 'dodecahedron': n = body[0][0][1].copy()     # a face centre (T[1] of a piece)
    else: n = body[0][0][1:].sum(0)                         # icosahedron: centroid of a face
    n = n / np.linalg.norm(n)
    vv = np.vstack([T[1:] for T, _ in body]); vv = vv[np.argsort(-np.linalg.norm(np.cross(vv, n), axis=1))]   # in-plane direction towards a far vertex
    e1 = vv[0] - (vv[0] @ n) * n; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
    layers = [body]; have = {key(*p) for p in body}
    for d in range(1, MAXN + 1):
        nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]
        have |= {key(*p) for p in nxt}; layers.append(nxt)
    secs = []; pieces3 = []; rings = []; shell_of = []
    for d in range(MAXN + 1):
        for T, t in layers[d]:
            V = cut(list(T)) + t
            if (V @ n).min() > 1e-9 or (V @ n).max() < -1e-9: continue
            p = section(V, n, e1, e2)
            if p is not None: secs.append(p); pieces3.append(ConvexHull(V).equations); shell_of.append(d)
        U = unary_union(secs).buffer(1e-9, join_style=2).buffer(-1e-9, join_style=2)
        comps = list(U.geoms) if isinstance(U, MultiPolygon) else [U]
        comps.sort(key=lambda g: -g.area); main = comps[0]
        sumA = sum(p.area for p in secs)
        holes = [h for h in main.interiors if Polygon(h).area > 1e-8]
        tiny_holes = sum(1 for h in main.interiors if Polygon(h).area <= 1e-8)
        # sanity: random points in the bounding box, 3D membership vs 2D union
        x0, y0, x1, y1 = U.bounds; bad = 0; NP = 3000
        for _ in range(NP):
            q2 = np.array([rng.uniform(x0, x1), rng.uniform(y0, y1)]); q3 = q2[0] * e1 + q2[1] * e2
            in3 = any((E[:, :3] @ q3 + E[:, 3]).max() < -1e-7 for E in pieces3)
            on3 = any((E[:, :3] @ q3 + E[:, 3]).max() < 1e-7 for E in pieces3)
            in2 = U.contains(Point(q2))
            if in2 != in3 and in2 != on3: bad += 1
        SNAPV = np.vstack([np.array(p.exterior.coords) for p in secs]); SNAP = cKDTree(SNAPV); UNSNAPPED[0] = 0
        filled = Polygon(main.exterior)
        corners = clean_ring(list(main.exterior.coords))
        for c in corners: c['exact'] = exact_angle(c['interior'])
        hole_info = []  # tiny holes (area <= 1e-8, numerical cracks) are counted only
        for h in holes:
            hc = clean_ring(list(h.coords))
            hole_info.append(dict(area=Polygon(h).area, corners=len(hc), angles=[exact_angle(c['interior']) for c in hc]))
        rings.append(dict(n=d, pieces_cut=len(secs), corners=corners, components=len(comps),
                          comp_areas=[g.area for g in comps], union_area=U.area, sum_section_area=sumA,
                          holes=hole_info, islands=[dict(xy=[list(map(float, c)) for c in g.exterior.coords], area=g.area, dist_to_main=g.distance(main), inside_outline=bool(filled.contains(g.representative_point()))) for g in comps[1:]],
                          main_xy=[list(map(float, c)) for c in main.exterior.coords], mc_mismatch=bad, unsnapped=UNSNAPPED[0], mc_points=NP, tiny_holes=tiny_holes,
                          turn_sum=sum(c['turn'] for c in corners)))
        r = rings[-1]
        print(f"PROGRESS {(names.index(nm) + (d + 1) / (MAXN + 1)) / len(names):.2f} {nm} n={d}: cut {len(secs)}, corners {len(corners)}, spikes {sum(c['turn']>0 for c in corners)}, pits {sum(c['turn']<0 for c in corners)}, "
              f"turn sum {r['turn_sum']:.10f}, comps {len(comps)}, holes {len(holes)}, area {U.area:.9f} vs sum {sumA:.9f}, mc bad {bad}, corners off piece vertices {UNSNAPPED[0]}, unidentified {sum('not identified' in c['exact'] for c in corners)}", flush=True)
    pieces_xy = [dict(shell=k, xy=[list(map(float, c)) for c in p.exterior.coords]) for k, p in zip(shell_of, secs)]
    res[nm] = dict(pieces=pieces_xy, normal=n.tolist(), e1=e1.tolist(), e2=e2.tolist(), rings=rings)
json.dump(res, open('rings.json' if len(names) == 5 else f"rings-{'-'.join(names)}.json", 'w'))
okall = all(r['mc_mismatch'] == 0 and abs(r['union_area'] - r['sum_section_area']) < 1e-6 and abs(r['turn_sum'] - 360) < 1e-6 for v in res.values() for r in v['rings'])
print("checks: union area = sum of section areas, sampled points agree with the 3D pieces, turns sum to 360:", okall)
print("FINAL ok" if okall else "FINAL FAIL")
