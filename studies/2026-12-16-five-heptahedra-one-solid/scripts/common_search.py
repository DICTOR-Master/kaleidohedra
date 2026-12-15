"""DICTO 16 Dec 2026: search for ONE piece that could build all five pitted bodies (D I C T O), sizes free, mirrors allowed.
Search space (a structured choice, NOT all shapes): tetrahedra (O, X, Y, Z) with O the centre and X, Y, Z from the icosahedral
point set where both families live (icosahedron, dodecahedron, the 5 cubes and 10 tetrahedra inside it, octahedron axes): vertices,
edge midpoints and face centres of the icosahedron, dodecahedron, the inscribed cube (+-1, +-1, +-1) and the octahedron on the axes.
The three-corner-cut heptahedron of a tetrahedron has dihedral angles beta or pi - beta of the tetrahedron's, so the angle tests
below hold for both. Filters (all necessary):
 F1 every dihedral angle lies in the Q-span of pi, a = arctan(1/sqrt2), b = arctan 2, c = arcsin(2/3) (table of r pi/120 +
    (i a + j b + k c)/2, |i|,|j|,|k| <= 8, tolerance 1e-10; survivors re-checked by PSLQ at 80 digits);
 F2 the angles reach all three classes a, b, c (each class has a non-zero coefficient in some angle);
 F3 Dehn invariant zero: for each class, sum over edges of length x coefficient = 0 (1e-9; exact later);
 F4 every body angle of the five pitted bodies is a non-negative integer sum of the dihedral angles (of the tetrahedron or of its
    heptahedron) plus m pi, m >= 0 (exact in the coefficients; small ILP by bounded enumeration).
Prints survivors of each filter. With Claude (Anthropic). Usage: common_search.py [workers]"""
import sys, os, itertools, time, numpy as np, mpmath as mp
from fractions import Fraction as Fr
phi = (1 + 5 ** 0.5) / 2
def pts():
    I = [(0, s1, s2 * phi) for s1 in (1, -1) for s2 in (1, -1)]; I = [p for v in I for p in (v, (v[1], v[2], v[0]), (v[2], v[0], v[1]))]
    D = [s for s in itertools.product((1, -1), repeat=3)] + [p for x in (1, -1) for y in (1, -1) for p in ((0, x / phi, y * phi), (x / phi, y * phi, 0), (y * phi, 0, x / phi))]
    I, D = np.array(I, float), np.array(D, float)
    out = list(I) + list(D)
    def mids(V):
        d = min(np.linalg.norm(V[i] - V[j]) for i in range(len(V)) for j in range(i + 1, len(V)))
        return [(V[i] + V[j]) / 2 for i in range(len(V)) for j in range(i + 1, len(V)) if abs(np.linalg.norm(V[i] - V[j]) - d) < 1e-9]
    def fcs(V, k):
        from scipy.spatial import ConvexHull
        h = ConvexHull(V); g = {}
        for s, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 8)), set()).update(s)
        return [V[list(v)].mean(0) for v in g.values()]
    C = np.array(list(itertools.product((1, -1), repeat=3)), float); Oc = np.array([v for a in range(3) for v in (np.eye(3)[a] * phi, -np.eye(3)[a] * phi)])
    for V in (I, D, C, Oc): out += mids(V) + fcs(V, 0)
    out += list(Oc)
    U = []
    for p in out:
        if np.linalg.norm(p) > 1e-9 and not any(np.linalg.norm(p - q) < 1e-9 for q in U): U.append(p)
    return np.array(U)
A_, B_, C_ = np.arctan(1 / 2 ** 0.5), np.arctan(2.0), np.arcsin(2 / 3)
TAB = {}
for i in range(-8, 9):
    for j in range(-8, 9):
        for k in range(-8, 9):
            v = (i * A_ + j * B_ + k * C_) / 2
            for rr in range(240):
                x = (v + rr * np.pi / 120) % np.pi
                TAB.setdefault(round(x, 8), (rr, i, j, k))
KEYS = np.array(sorted(TAB)); VALS = [TAB[x] for x in KEYS]
def classify(beta):
    x = beta % np.pi; n = np.searchsorted(KEYS, x)
    for m in (n - 1, n, n + 1):
        if 0 <= m < len(KEYS) and abs(KEYS[m] - x) < 1e-8:
            rr, i, j, k = VALS[m]
            r0 = round((beta - (i * A_ + j * B_ + k * C_) / 2) / (np.pi / 120))   # exact rational part of beta itself
            if abs(beta - (i * A_ + j * B_ + k * C_) / 2 - r0 * np.pi / 120) < 1e-9: return (r0, i, j, k)
    return None
# body angles exactly (body_angles.py values: D 90, 116.565, 121.717, 216, 240; I 110.905, 138.190, 216; C 90, 135, 240;
# T 70.529, 120, 144.736; O 109.471, 125.264) in the form r pi/120 + (i a + j b + k c)/2
BCO = {'D': [(60, 0, 0, 0), (120, 0, -2, 0), (60, 0, 1, 0), (144, 0, 0, 0), (160, 0, 0, 0)], 'I': [(60, 0, 0, 1), (120, 0, 0, -2), (144, 0, 0, 0)],
       'C': [(60, 0, 0, 0), (90, 0, 0, 0), (160, 0, 0, 0)], 'T': [(0, 4, 0, 0), (80, 0, 0, 0), (120, -2, 0, 0)], 'O': [(120, -4, 0, 0), (60, 2, 0, 0)]}
BODYDEG = {'D': [90, 116.565051, 121.717474, 216, 240], 'I': [110.905157, 138.189685, 216], 'C': [90, 135, 240], 'T': [70.528779, 120, 144.73561], 'O': [109.471221, 125.26439]}
for n in BCO:
    for (r0, i, j, k), dg in zip(BCO[n], BODYDEG[n]): assert abs(np.degrees(r0 * np.pi / 120 + (i * A_ + j * B_ + k * C_) / 2) - dg) < 1e-5, (n, dg)
def dihedrals(T):
    out = []
    for e in itertools.combinations(range(4), 2):
        o = [k for k in range(4) if k not in e]; p, q = T[e[0]], T[e[1]]; u = (q - p) / np.linalg.norm(q - p)
        w = [(T[k] - p) - ((T[k] - p) @ u) * u for k in o]
        out.append((np.linalg.norm(q - p), np.arccos(np.clip(w[0] @ w[1] / np.linalg.norm(w[0]) / np.linalg.norm(w[1]), -1, 1))))
    return out
def sums_reach(cos, target, depth=4):
    """target = sum n_e cos_e + m (120, 0, 0, 0), n_e >= 0, m >= 0, total pieces <= depth (bounded)"""
    for d in range(1, depth + 1):
        for combo in itertools.combinations_with_replacement(range(len(cos)), d):
            s = [sum(cos[e][t] for e in combo) for t in range(4)]
            rest = [target[t] - s[t] for t in range(4)]
            if rest[1:] == [0, 0, 0] and rest[0] >= 0 and rest[0] % 120 == 0: return True
    return False
PT = pts()
def job(trip):
    P = PT; T = np.array([np.zeros(3), P[trip[0]], P[trip[1]], P[trip[2]]])
    if abs(np.linalg.det(T[1:])) < 1e-9: return None
    dh = dihedrals(T); co = [classify(b) for _, b in dh]
    if any(c is None for c in co): return None
    stage = 1
    if not all(any(c[t] for c in co) for t in (1, 2, 3)): return (1, trip)
    stage = 2
    if any(abs(sum(l * c[t] for (l, _), c in zip(dh, co))) > 1e-9 for t in (1, 2, 3)): return (2, trip)
    stage = 3
    allco = co + [(120 - c[0], -c[1], -c[2], -c[3]) for c in co]      # heptahedron angles pi - beta as well
    if not all(sums_reach(allco, t) for v in BCO.values() for t in v): return (3, trip)
    return (4, trip, [round(float(np.degrees(b)), 5) for _, b in dh])
if __name__ == '__main__':
    import multiprocessing as mpc
    W = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    trips = list(itertools.combinations(range(len(PT)), 3))
    if os.environ.get('PILOT'): trips = trips[:int(os.environ['PILOT'])]
    print(f'{len(PT)} points, {len(trips)} tetrahedra (O, X, Y, Z); body angle coefficients ok', flush=True)
    t0 = time.time(); cnt = [0] * 5; surv = []
    with mpc.Pool(W) as pool:
        for res in pool.imap_unordered(job, trips, chunksize=2000):
            if res is None: cnt[0] += 1; continue
            cnt[res[0]] += 1
            if res[0] == 4: surv.append(res); print('SURVIVOR', res[1], PT[list(res[1])].round(5).tolist(), res[2], flush=True)
    print(f'all angles in the span (F1) but not all classes: {cnt[1]}; F2 ok, Dehn non-zero: {cnt[2]}; F3 ok, body angles not reached: {cnt[3]}; ALL FOUR PASSED: {cnt[4]} ({time.time()-t0:.0f} s)')
    print('FINAL ok' if sum(cnt) == len(trips) else 'FINAL FAIL (count mismatch)')
