# Fourteen-station audit (12 Dec 2026): re-verify the twelve-station claims of #54 (Theorem A (i)) and of the TI Star
# (spike tips touch no station at golden scales) with the two new stations, the Keystone (KS) and the Dancing Sun (DS).
# (1) Similarity: stations with different corner counts are not similar; the new equal-count pairs are KS / TI (60) and
#     DS / jtI (92). Exact scale-free invariants: KS, TI in Q(sqrt5): R^2 / dmin^2 (circumradius over least corner
#     distance, both from the centre of the corners); DS, jtI: the ratios of their distinct squared corner norms. The
#     values are exact algebraic numbers; distinctness by the minimal polynomial of the difference (exact), ordering at 60 digits.
# (2) TI Star tips (32: the 60 TI corners' hull spiked by twice the face centres, as in spiked-ti/scripts/contacts.py) against
#     KS and DS scaled by phi^k, k = -2..4: tips on faces / at corners, station corners on the spike hull (float screen at 1e-9,
#     as the original claim; the smallest margins are printed).
# Frame: all data in the golden cycle's own frame (stations-exact.json = Dharma frame). With Claude (Anthropic).
import json, itertools, numpy as np, sympy as sp, mpmath as mp
from scipy.spatial import ConvexHull
mp.mp.dps = 60
ST = '~/k-research/studies/'
r5 = sp.sqrt(5); phi = (1 + r5) / 2
ex = lambda c: sp.Rational(c[0]) + sp.Rational(c[1]) * r5
S = json.load(open(ST + '2026-10-25-gnomon-shapes/stations-exact.json'))
EX = {k: [sp.Matrix([ex(c) for c in v]) for v in V] for k, V in S.items()}
KS = [sp.Matrix([ex(c) for c in v]) for v in json.load(open(ST + '2026-12-10-loose-step-dprime-id/data_keystone_exact.json'))['KS']]
EX['KS'] = KS
fl = lambda x: mp.mpf(str(sp.N(x, 70)))
print('corner counts:', {k: len(v) for k, v in EX.items()})

def distinct(vals):
    """sorted distinct exact values (grouped at 50 digits, equality inside a group checked exactly)"""
    vs = sorted(vals, key=fl); out = []
    for v in vs:
        if out and abs(fl(v) - fl(out[-1][0])) < mp.mpf('1e-40'): out[-1].append(v)
        else: out.append([v])
    for g in out:
        for v in g[1:]: assert sp.simplify(sp.radsimp(v - g[0])) == 0, 'group not exactly equal'
    return [g[0] for g in out]
def neq(a, b):
    d = sp.radsimp(sp.expand(a - b))
    return sp.minimal_polynomial(d, sp.Symbol('x')) != sp.Symbol('x')

# (1a) KS vs TI
def R2_d2(P):
    c = sum(P, sp.zeros(3, 1)) / len(P)
    n2 = distinct([sp.expand((p - c).dot(p - c)) for p in P])
    d2 = distinct([sp.expand((p - q).dot(p - q)) for p, q in itertools.combinations(P, 2)])
    return n2, d2
for name in ('TI', 'KS'):
    n2, d2 = R2_d2(EX[name])
    inv = sp.radsimp(n2[-1] / d2[0])
    print(name, 'distinct squared norms', len(n2), ' least squared distance', sp.nsimplify(d2[0]), ' R^2/dmin^2 =', sp.simplify(inv), '=', mp.nstr(fl(inv), 20))
    globals()['inv_' + name] = inv
OK = []
OK.append(neq(inv_KS, inv_TI)); print('KS vs TI: invariants differ exactly:', OK[-1])

# (1b) DS exact (loose_step_exact.py construction: the polar of the 90-corner Dancing Star, scaled to hold O)
r3, r2 = sp.sqrt(3), sp.sqrt(2)
q = 1 / phi
V = [sp.Matrix([x, y, z]) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
for a in (1, -1):
    for b in (1, -1):
        V += [sp.Matrix([0, a * q, b * phi]), sp.Matrix([a * q, b * phi, 0]), sp.Matrix([a * phi, 0, b * q])]
n = sp.Matrix([1, 1, 1]) / r3
H = [v - (r3 / 3) * n for v in V if sp.simplify(v.dot(n) - r3 / 3) == 0]; assert len(H) == 6
c = sp.sqrt(6) * (r5 + 1) / 8; s = sp.sqrt(3) * (r5 - 2) / 3 * c
K = sp.Matrix([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]])
Rt = sp.eye(3) + s * K + (1 - c) * K * K
Hr = [sp.simplify(Rt * h) for h in H]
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
cand = {0: sp.Integer(0), 1: sp.Integer(1), -1: sp.Integer(-1), .5: sp.Rational(1, 2), -.5: -sp.Rational(1, 2),
        pf / 2: phi / 2, -pf / 2: -phi / 2, 1 / (2 * pf): 1 / (2 * phi), -1 / (2 * pf): -1 / (2 * phi)}
def snap(x):
    for k, v in cand.items():
        if abs(x - k) < 1e-9: return v
    raise ValueError(x)
GE = [sp.Matrix(3, 3, [snap(x) for x in g.flatten()]) for g in G]
pts = []
for g in GE:
    for h in Hr:
        e = sp.simplify(g * h); f = np.array([float(x) for x in e])
        if not any(np.linalg.norm(f - f2) < 1e-9 for _, f2 in pts): pts.append((e, f))
assert len(pts) == 90
U = [e for e, _ in pts]; Uf = np.array([f for _, f in pts]); hull = ConvexHull(Uf); faces = {}
for eq, simp in zip(hull.equations, hull.simplices): faces.setdefault(tuple(np.round(eq, 7)), set()).update(simp)
assert len(faces) == 92
poles = []
for vs in faces.values():
    a, b, cc = [U[i] for i in list(vs)[:3]]
    nn = (b - a).cross(cc - a); d = nn.dot(a)
    if float(d) < 0: nn, d = -nn, -d
    poles.append(nn / d)
O = EX['OG']
smin = max((sp.simplify(o.dot(u)) for o in O for u in U), key=fl)
DS = [sp.expand(smin * p) for p in poles]
print('DS corners', len(DS), ' scale', mp.nstr(fl(smin), 20))
def norm_ratios(P):
    n2 = distinct([sp.radsimp(sp.expand(p.dot(p))) for p in P])
    return n2, [sp.radsimp(x / n2[0]) for x in n2[1:]]
nD, rD = norm_ratios(DS); nJ, rJ = norm_ratios(EX['jtI'])
print('DS distinct squared norms', len(nD), [mp.nstr(fl(x), 15) for x in nD], ' ratios', [mp.nstr(fl(x), 15) for x in rD])
print('jtI distinct squared norms', len(nJ), [mp.nstr(fl(x), 15) for x in nJ], ' ratios', [mp.nstr(fl(x), 15) for x in rJ])
same_len = len(rD) == len(rJ)
OK.append((not same_len) or any(neq(x, y) for x, y in zip(rD, rJ))); print('DS vs jtI: ratio lists differ exactly:', OK[-1])

# (2) TI Star tips against KS and DS at phi^k
num = lambda P: np.array([[float(sp.N(x, 30)) for x in p] for p in P])
P = num(EX['TI']); h = ConvexHull(P); T = []; seen = set()
for eq in h.equations:
    k = tuple(np.round(eq, 7))
    if k in seen: continue
    seen.add(k); ids = [i for i, p in enumerate(P) if abs(eq[:3] @ p + eq[3]) < 1e-8]; T.append(2 * P[ids].mean(0))
T = np.array(T); A = np.vstack([P, T]); HT = ConvexHull(A)
pfl = float(pf)
for name, R0 in (('KS', num(KS)), ('DS', num(DS))):
    for k in range(-2, 5):
        R = R0 * pfl ** k; hr = ConvexHull(R)
        dT = T @ hr.equations[:, :3].T + hr.equations[:, 3]
        dR = R @ HT.equations[:, :3].T + HT.equations[:, 3]
        sdT = dT.max(1); sdR = dR.max(1)                        # signed distance to the hull (0 = on its boundary)
        cmin = min(np.min(np.linalg.norm(R - t, axis=1)) for t in T)
        plane = int(np.sum(np.any(np.abs(dT) < 1e-9, axis=1)))   # tips on an (extended) face plane
        on = int(np.sum(np.abs(sdT) < 1e-9)); onh = int(np.sum(np.abs(sdR) < 1e-9)); at = int(cmin < 1e-9)
        OK.append(on == 0 and onh == 0 and at == 0)
        print(f'TI Star vs {name}*phi^{k}: tips ON the boundary {on} (on extended face planes {plane}), tips at corners {at},'
              f' station corners on the spike hull {onh}; margins {np.min(np.abs(sdT)):.3e} {cmin:.3e} {np.min(np.abs(sdR)):.3e}')
print('FINAL ok' if all(OK) else 'FINAL FAIL (a similarity or a contact)')
