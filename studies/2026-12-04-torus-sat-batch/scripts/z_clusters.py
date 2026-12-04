# Solids built from copies of the TRD trapezoid pyramid Z (DICTO 5 Dec 2026: "trapezoid pyramid maybe forms other unknown shapes
# by construction"; plan A: clusters of the verified 4-copy tiling). With Claude (Anthropic).
# Exact throughout: integer TRDP coordinates (the true metric is the rational Gram matrix G below), plane geometry by integer
# covectors, volumes by integer determinants, congruence by exact isometries of G (mirror images included).
# Steps: (1) the tiling's pieces in a box of periods; (2) is the tiling face to face (every face of an inner piece shared whole by one
# other piece)? (3) every connected cluster of 2, 3, 4 pieces joined along whole shared faces (one piece from the base period);
# (4) its outer shape: per plane, (outward region) minus (inward region), coplanar faces merged; corners = polygon corners that are
# not straight; (5) convex iff the convex hull has the same volume; (6) congruence classes.
# Usage: z_clusters.py MODEL.json OUT.json
import sys, json, itertools
from fractions import Fraction as Fr
import numpy as np
from shapely.geometry import Polygon
from shapely.ops import unary_union
from scipy.spatial import ConvexHull
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__))); import kinds
MJ, OUT = sys.argv[1], sys.argv[2]
r = json.load(open(MJ)); spec = kinds.trdp(); L = np.array(r['lattice'], np.int64)
Q = [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), Fr(2, 3)]]; Dg = [Fr(1, 3), Fr(1, 3), Fr(1, 4)]
G = [[Dg[i] * Q[i][j] * Dg[j] for j in range(3)] for i in range(3)]   # true metric on integer TRDP coordinates
def dot(u, v): return sum(u[i] * G[i][j] * v[j] for i in range(3) for j in range(3))
base = [np.array(spec['templates'][p['template']], np.int64) + np.array([int(a) for a, b in p['apex_exact']]) for p in r['tiling']]
assert all(spec['labels'][p['template']] == 'Z' for p in r['tiling'])
R = 2; pieces = []; home = []
for k in itertools.product(range(-R, R + 1), repeat=3):
    for i, V in enumerate(base):
        pieces.append(V + np.array(k) @ L); home.append(k == (0, 0, 0))
def pfaces(V):
    out = [tuple(map(tuple, V[1:5]))] + [tuple(map(tuple, (V[0], V[1 + i], V[1 + (i + 1) % 4]))) for i in range(4)]
    return out
def plane(f, cen):
    a, b, c = (np.array(x, object) for x in f[:3]); n = np.cross(b - a, c - a); g = int(np.gcd.reduce([abs(int(x)) for x in n]))
    n = n // g; d = int(np.dot(n, a))
    if np.dot(n, cen) > d: n, d = -n, -d                                     # outward: centre on the negative side
    return tuple(int(x) for x in n), d
PF = [pfaces(V) for V in pieces]; CEN = [V.sum(0) / 5 for V in pieces]
key = {}
for i, fs in enumerate(PF):
    for f in fs: key.setdefault(frozenset(f), []).append(i)
nbr = {i: set() for i in range(len(pieces))}
for k_, ps in key.items():
    assert len(ps) <= 2
    if len(ps) == 2: nbr[ps[0]].add(ps[1]); nbr[ps[1]].add(ps[0])
inner = [i for i, V in enumerate(pieces) if np.all(np.abs(np.linalg.solve(L.T.astype(float), V.mean(0))) < R - 0.5)]
unshared = sum(1 for i in inner for f in PF[i] if len(key[frozenset(f)]) == 1)
print('face to face:', unshared == 0, f'({unshared} faces of {len(inner)} inner pieces not shared whole)')
vol6 = lambda V: abs(int(round(np.linalg.det(np.array([V[1] - V[0], V[2] - V[0], V[3] - V[0]], float))))) + abs(int(round(np.linalg.det(np.array([V[1] - V[0], V[3] - V[0], V[4] - V[0]], float)))))
PV = vol6(base[0])
clusters = set()
frontier = [frozenset([i]) for i in range(len(pieces)) if home[i]]
for size in range(2, 5):
    nxt = set()
    for c in frontier:
        for i in c:
            for j in nbr[i]:
                if j not in c: nxt.add(c | {j})
    clusters |= nxt; frontier = nxt
print('connected clusters (2-4 pieces, one from the base period):', len(clusters))
def drop_axis(n): return max(range(3), key=lambda i: abs(n[i]))
def shape(c):
    byplane = {}
    for i in c:
        for f in PF[i]:
            n, d = plane(f, CEN[i])
            m = tuple(-x for x in n) if n < tuple(-x for x in n) else n; s = 1 if m == n else -1; dd = d if s == 1 else -d
            byplane.setdefault((m, dd), []).append((s, f))
    faces = []
    for (m, dd), fl in byplane.items():
        ax = drop_axis(m); keep = [i for i in range(3) if i != ax]
        P = lambda f: Polygon([(p[keep[0]], p[keep[1]]) for p in f]).buffer(0)
        plus = unary_union([P(f) for s, f in fl if s == 1]); minus = unary_union([P(f) for s, f in fl if s == -1])
        for reg, s in ((plus.difference(minus), 1), (minus.difference(plus), -1)):
            if reg.is_empty or reg.area < 1e-9: continue
            for poly in getattr(reg, 'geoms', [reg]):
                if poly.area < 1e-9: continue
                ring = list(poly.exterior.coords)[:-1]
                pts = []
                for x, y in ring:                                              # lift back to 3D exactly on the plane
                    q = [None] * 3; q[keep[0]] = Fr(x).limit_denominator(10 ** 4); q[keep[1]] = Fr(y).limit_denominator(10 ** 4)
                    q[ax] = (Fr(dd) - m[keep[0]] * q[keep[0]] - m[keep[1]] * q[keep[1]]) / m[ax]; pts.append(tuple(q))
                cor = []
                for k in range(len(pts)):                                      # drop straight corners
                    a, b, cc = np.array(pts[k - 1], object), np.array(pts[k], object), np.array(pts[(k + 1) % len(pts)], object)
                    if any(x != 0 for x in np.cross(b - a, cc - b)): cor.append(pts[k])
                faces.append({'corners': cor, 'holes': len(poly.interiors), 'normal': [int(x) * s for x in m]})
    V = sorted(set(p for f in faces for p in f['corners']))
    E = set()
    for f in faces:
        for k in range(len(f['corners'])): E.add(frozenset((f['corners'][k - 1], f['corners'][k])))
    return faces, V, E
def hullvol6(V):
    X = np.array([[float(x) for x in p] for p in V]); h = ConvexHull(X); c = X.mean(0)
    return sum(abs(np.linalg.det(np.array([X[s[0]] - c, X[s[1]] - c, X[s[2]] - c]))) for s in h.simplices)
def d2(p, q): u = [p[i] - q[i] for i in range(3)]; return dot(u, u)
def congruent(A, B):
    """an exact isometry of G taking the corner set A onto B: 'direct', 'mirror' or None"""
    import sympy
    S = lambda x: sympy.Rational(Fr(x).numerator, Fr(x).denominator)
    if len(A) != len(B) or sorted(d2(p, q) for p, q in itertools.combinations(A, 2)) != sorted(d2(p, q) for p, q in itertools.combinations(B, 2)): return None
    a0 = A[0]; trip = None
    for t in itertools.combinations(A[1:], 3):
        M = sympy.Matrix([[S(t[k][i] - a0[i]) for i in range(3)] for k in range(3)])
        if M.det() != 0: trip, Mi = t, M; break
    Bs = set(tuple(Fr(x) for x in p) for p in B)
    for b0 in B:
        for bt in itertools.permutations([q for q in B if q != b0], 3):
            if any(d2(b0, bt[k]) != d2(a0, trip[k]) or d2(bt[k], bt[(k + 1) % 3]) != d2(trip[k], trip[(k + 1) % 3]) for k in range(3)): continue
            N = sympy.Matrix([[S(bt[k][i] - b0[i]) for i in range(3)] for k in range(3)])
            T = N.T * Mi.T.inv()
            ok = True
            for p in A:
                w = T * sympy.Matrix([S(p[i] - a0[i]) for i in range(3)])
                if tuple(Fr(int(sympy.fraction(w[i] + S(b0[i]))[0]), int(sympy.fraction(w[i] + S(b0[i]))[1])) for i in range(3)) not in Bs: ok = False; break
            if ok: return 'direct' if T.det() > 0 else 'mirror'
    return None
classes = []
for c in sorted(clusters, key=lambda c: (len(c), sorted(c))):
    faces, V, E = shape(c)
    vol = len(c) * PV; hv = hullvol6(V)
    rec = {'pieces': len(c), 'faces': len(faces), 'face_corners': sorted(len(f['corners']) for f in faces), 'holes': sum(f['holes'] for f in faces),
           'vertices': len(V), 'edges': len(E), 'euler': len(V) - len(E) + len(faces), 'convex': bool(abs(hv - vol) < 1e-6), 'V': V}
    for cl in classes:
        if cl['pieces'] == rec['pieces'] and cl['faces'] == rec['faces'] and congruent(cl['V'], V):
            cl['count'] += 1; break
    else:
        rec['count'] = 1; rec['ids'] = sorted(c); classes.append(rec)
print('congruence classes:', len(classes))
for k, cl in enumerate(classes):
    print(f"class {k}: {cl['pieces']} pieces, {cl['faces']} faces {cl['face_corners']}, V {cl['vertices']} E {cl['edges']} Euler {cl['euler']}, "
          f"holes {cl['holes']}, convex {cl['convex']}, clusters {cl['count']}")
# controls: every base copy is congruent to the first (positive); one corner moved by a unit step is not (negative);
# the merged outer faces enclose the summed piece volume (divergence theorem, exact)
P0 = [tuple(Fr(int(x)) for x in v) for v in base[0]]
pos = [congruent(P0, [tuple(Fr(int(x)) for x in v) for v in Vb]) for Vb in base]
neg = congruent(P0, P0[:-1] + [tuple(P0[-1][i] + (1 if i == 0 else 0) for i in range(3))])
print('control: base copies congruent to copy 0:', pos, '| moved corner:', neg)
def encl6(faces):
    t = Fr(0)
    for f in faces:
        c = f['corners']
        for k in range(1, len(c) - 1):
            M = [[c[0][i] for i in range(3)], [c[k][i] for i in range(3)], [c[k + 1][i] for i in range(3)]]
            t += (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
    return abs(t)
volok = []
for cl in classes:
    faces, V, E = shape(frozenset(cl['ids'])); volok.append(encl6(faces) == cl['pieces'] * PV and all(f['holes'] == 0 for f in faces))
print('control: merged faces enclose the summed volume (no holes):', all(volok), volok)
ok_all = all(x is not None for x in pos) and neg is None and all(volok)
json.dump({'model': MJ, 'classes': [dict(cl, V=[[str(x) for x in p] for p in cl['V']]) for cl in classes]}, open(OUT, 'w'), indent=1)
print('FINAL ok' if ok_all else 'FINAL FAIL (a control failed)')
