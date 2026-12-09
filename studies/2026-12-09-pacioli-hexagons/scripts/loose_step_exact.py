# Exact certification: the dual of the 90-corner solid closes the loose step O ⊂ rTI (#35).
import json, itertools, numpy as np, sympy as sp, mpmath as mp
from scipy.spatial import ConvexHull
mp.mp.dps = 60
r5, r3, r2 = sp.sqrt(5), sp.sqrt(3), sp.sqrt(2)
phi = (1 + r5) / 2
S = json.load(open("stations.json"))
ex = lambda c: sp.Rational(c[0]) + sp.Rational(c[1]) * r5
O = [sp.Matrix([ex(c) for c in v]) for v in S["O"]["exact"]]
R = [sp.Matrix([ex(c) for c in v]) for v in S["rTI"]["exact"]]
# dodecahedron (cube edge 2), roof truncated triangle on (1,1,1), moved to the centre
q = 1 / phi
V = [sp.Matrix([x, y, z]) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
for a in (1, -1):
    for b in (1, -1):
        V += [sp.Matrix([0, a * q, b * phi]), sp.Matrix([a * q, b * phi, 0]), sp.Matrix([a * phi, 0, b * q])]
n = sp.Matrix([1, 1, 1]) / r3
H = [v - (r3 / 3) * n for v in V if sp.simplify(v.dot(n) - r3 / 3) == 0]
assert len(H) == 6
# rotation about n by theta, tan theta = sqrt3 (sqrt5 - 2)/3: cos = sqrt6 (sqrt5+1)/8, sin = tan*cos
c = sp.sqrt(6) * (r5 + 1) / 8; s = sp.sqrt(3) * (r5 - 2) / 3 * c
assert sp.simplify(c**2 + s**2 - 1) == 0
K = sp.Matrix([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]])
Rt = sp.eye(3) + s * K + (1 - c) * K * K
Hr = [sp.simplify(Rt * h) for h in H]
# icosahedral rotation group of this frame, exact: build numerically, snap entries to {0, ±1, ±1/2, ±phi/2, ±1/(2 phi)}
def rotn(ax, t):
    ax = np.array(ax, float); ax /= np.linalg.norm(ax)
    Kk = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + np.sin(t) * Kk + (1 - np.cos(t)) * Kk @ Kk
pf = (1 + 5 ** .5) / 2
G = [np.eye(3)]; gens = [rotn((0, pf, 1), 2 * np.pi / 5), rotn((1, 1, 1), 2 * np.pi / 3)]
while True:
    add = [x for x in [a @ b for a in G for b in gens] if not any(np.allclose(x, y) for y in G)]
    if not add: break
    for x in add:
        if not any(np.allclose(x, y) for y in G): G.append(x)
assert len(G) == 60
cand = {0: sp.Integer(0), 1: sp.Integer(1), -1: sp.Integer(-1), .5: sp.Rational(1, 2), -.5: -sp.Rational(1, 2),
        pf / 2: phi / 2, -pf / 2: -phi / 2, 1 / (2 * pf): 1 / (2 * phi), -1 / (2 * pf): -1 / (2 * phi)}
def snap(x):
    for k, v in cand.items():
        if abs(x - k) < 1e-9: return v
    raise ValueError(x)
GE = [sp.Matrix(3, 3, [snap(x) for x in g.flatten()]) for g in G]
for g in GE: assert sp.simplify(g * g.T - sp.eye(3)) == sp.zeros(3) and sp.simplify(g.det() - 1) == 0
# corners of the 90-corner solid, exact (dedupe numerically, keep exact)
pts = []
for g in GE:
    for h in Hr:
        e = sp.simplify(g * h); f = np.array([float(x) for x in e])
        if not any(np.linalg.norm(f - pf2) < 1e-9 for _, pf2 in pts): pts.append((e, f))
print("corners", len(pts)); assert len(pts) == 90
U = [e for e, _ in pts]; Uf = np.array([f for _, f in pts])
hull = ConvexHull(Uf)
# faces of U -> exact planes n.x = d through three exact corners; dual vertices = n/d (poles)
faces = {}
for eq, simp in zip(hull.equations, hull.simplices):
    faces.setdefault(tuple(np.round(eq, 7)), set()).update(simp)
assert len(faces) == 92
poles = []
for vs in faces.values():
    a, b, cc = [U[i] for i in list(vs)[:3]]
    nn = (b - a).cross(cc - a); d = nn.dot(a)
    if float(d) < 0: nn, d = -nn, -d
    poles.append(sp.Matrix([sp.nsimplify(x) if False else x for x in (nn / d)]))
# Polar dual D = {x : x.u <= 1 for all corners u of U}; its corners are the poles.
# scale to hold O: s_min = max over o in O, u in U of o.u ; scale to stay in rTI: s_max = min over rTI facets (m, e) of e / max_p p.m
fl = lambda x: mp.mpf(str(sp.N(x, 70)))
OU = [[fl(o.dot(u)) for u in U] for o in O]
smin_val = max(max(r) for r in OU)
hR = ConvexHull(np.array([[float(x) for x in v] for v in R]))
Rf = {}
for eq, simp in zip(hR.equations, hR.simplices): Rf.setdefault(tuple(np.round(eq, 7)), set()).update(simp)
Rplanes = []
for vs in Rf.values():
    a, b, cc = [R[i] for i in list(vs)[:3]]
    m = (b - a).cross(cc - a); e = m.dot(a)
    if float(e) < 0: m, e = -m, -e
    Rplanes.append((m, e))
ratios = []
for m, e in Rplanes:
    best = max(range(len(poles)), key=lambda i: fl(poles[i].dot(m)))
    ratios.append((fl(e) / fl(poles[best].dot(m)), m, e, best))
smax_val = min(r[0] for r in ratios)
print("s_min =", mp.nstr(smin_val, 40)); print("s_max =", mp.nstr(smax_val, 40))
# exact equality of the two contact expressions
io, iu = max(((i, j) for i in range(len(O)) for j in range(len(U))), key=lambda ij: OU[ij[0]][ij[1]])
smin_ex = sp.simplify(O[io].dot(U[iu]))
k = min(range(len(ratios)), key=lambda i: ratios[i][0]); _, m, e, best = ratios[k]
smax_ex = sp.simplify(e / poles[best].dot(m))
diff = sp.simplify(sp.radsimp(smin_ex - smax_ex))
print("s_min exact:", sp.nsimplify(sp.simplify(smin_ex)), "   s_max exact:", sp.simplify(smax_ex))
print("exact difference:", diff)
ok_eq = (diff == 0) or sp.minimal_polynomial(smin_ex - smax_ex, sp.Symbol('x')) == sp.Symbol('x')
# margins: every non-contact pair strictly on its side by more than 1e-20 (60-digit arithmetic)
tol = mp.mpf('1e-40'); gap_in = min(smin_val - v for r in OU for v in r if smin_val - v > tol)
gap_out = min(r[0] - smax_val for r in ratios if r[0] - smax_val > tol)
nO = sum(1 for r in OU for v in r if abs(smin_val - v) <= tol); nR = sum(1 for r in ratios if abs(r[0] - smax_val) <= tol)
print("contact pairs (O corner, U corner):", nO, "  rTI faces touched:", nR)
print("smallest margin elsewhere: inside %s, outside %s" % (mp.nstr(gap_in, 5), mp.nstr(gap_out, 5)))
print("FINAL ok" if ok_eq and gap_in > mp.mpf('1e-10') and gap_out > mp.mpf('1e-10') else "FINAL FAIL")
