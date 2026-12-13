# Exact checks of the two networks on DICTO's dodecahedral node (12 ports along the five-fold directions), one bottle length,
# and data for the renders. (1) tetrahedron corner and icosahedron corner: symmetric fit, exact bend. (2) pyrochlore: each
# node star is a triple T and its inverse -T (exact integers), so one node position fits both with the same bend (ports are
# centrally symmetric). (3) corner-sharing icosahedra: shared corner = inversion; no overlap: for every lattice vector t with
# |t| < 2R (only those can overlap: each icosahedron lies in its circumscribed ball) an exact separating plane in Q(sqrt5).
# DICTO 13 Dec. With Claude (Anthropic).
import itertools, json, numpy as np, sympy as sp
s5 = sp.sqrt(5); g = (1 + s5) / 2
Ve = [sp.Matrix(v) / 2 for a in (1, -1) for b in (g, -g) for v in ((0, a, b), (a, b, 0), (b, 0, a))]   # icosahedron, edge 1
Pe = [v / sp.sqrt(v.dot(v)) for v in Ve]                                                                # the 12 ports
bad = 0
# (1) tetrahedron corner on three mutually adjacent ports
E = [(i, j) for i, j in itertools.combinations(range(12), 2) if sp.simplify((Ve[i] - Ve[j]).dot(Ve[i] - Ve[j]) - 1) == 0]
F = [t for t in itertools.combinations(range(12), 3) if all(tuple(sorted(p)) in E for p in itertools.combinations(t, 2))]
assert len(E) == 30 and len(F) == 20
p = [Pe[i] for i in F[0]]; u = p[0] + p[1] + p[2]; u = u / sp.sqrt(u.dot(u))
cb = sp.radsimp(sp.simplify(u.dot(p[0]))); assert all(sp.simplify(u.dot(q) - cb) == 0 for q in p)
bend3 = sp.acos(cb) - sp.acos(sp.sqrt(sp.Rational(2, 3)))
print('tetrahedron corner: bend = arccos(%s) - arccos(sqrt(2/3)) = %.6f deg' % (cb, float(bend3 * 180 / sp.pi)))
# icosahedron corner: 5 edges round an axis, neighbours at 60 deg; ports in the ring round one port at arccos(1/sqrt5)
c72 = (s5 - 1) / 4; ca2 = sp.simplify((sp.Rational(1, 2) - c72) / (1 - c72))
bend5 = sp.acos(1 / s5) - sp.acos(sp.sqrt(ca2))
print('icosahedron corner: bend = arccos(1/sqrt5) - arccos(sqrt(%s)) = %.6f deg' % (sp.nsimplify(ca2), float(bend5 * 180 / sp.pi)))
# (2) pyrochlore, integer coordinates: up tetrahedra at A in 4*(even-sum points), vertices A + b; down at A + b
bs = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
Fp = [tuple(4 * x for x in k) for k in itertools.product(range(-1, 3), repeat=3) if sum(k) % 2 == 0]
tets = [[tuple(A[i] + b[i] for i in range(3)) for b in bs] for A in Fp]
tets += [[tuple(A[i] + 2 * bs[0][i] - c[i] for i in range(3)) for c in bs] for A in Fp]
up = {}; dn = {}
for A in Fp:
    for b in bs:
        v = tuple(A[i] + b[i] for i in range(3)); up[v] = [tuple(bb[i] - b[i] for i in range(3)) for bb in bs if bb != b]
        dn[v] = [tuple(b[i] - c[i] for i in range(3)) for c in bs if c != b]
star_ok = all(sorted(dn[v]) == sorted(tuple(-x for x in e) for e in up[v]) for v in up)
print('pyrochlore: every node star is a triple and its inverse:', star_ok); bad += not star_ok
# (3) corner-sharing icosahedra: lattice Z(2a)+Z(2b)+Z(2c), a b c one face
a, b, c = (Ve[i] for i in F[0]); Bm = [2 * a, 2 * b, 2 * c]
R2 = sp.simplify(Ve[0].dot(Ve[0]))
Vn = np.array([[float(x) for x in v] for v in Ve])
dirs = [Ve[j] - Ve[i] for i, j in E]
axes = [ (Ve[t[1]] - Ve[t[0]]).cross(Ve[t[2]] - Ve[t[0]]) for t in F]
axes += [d1.cross(d2) for d1, d2 in itertools.combinations(dirs, 2)]
axes = [x for x in axes if any(sp.simplify(y) != 0 for y in x)]
axn = [np.array([float(y) for y in x]) for x in axes]
checked = touching = 0
for k in itertools.product(range(-3, 4), repeat=3):
    if k == (0, 0, 0): continue
    t = k[0] * Bm[0] + k[1] * Bm[1] + k[2] * Bm[2]
    tt = sp.simplify(t.dot(t))
    if float(tt) >= 4 * float(R2) + 1e-9: continue
    checked += 1; tn = np.array([float(x) for x in t])
    gaps = [max((Vn @ n + tn @ n).min() - (Vn @ n).max(), (Vn @ n).min() - (Vn @ n + tn @ n).max()) for n in axn]
    n = axes[int(np.argmax(gaps))]
    pr = [sp.simplify(v.dot(n)) for v in Ve]; sh = sp.simplify(t.dot(n))
    gap = sp.simplify(max(min(pr) + sh - max(pr), min(pr) - max(pr) - sh, key=lambda e: float(e)))
    if gap == 0: touching += 1
    elif not (gap > 0): bad += 1; print('  NOT SEPARATED', k)
print('icosahedra: lattice vectors with |t| < 2R:', checked, '| exactly touching', touching, '| separated with gap > 0', checked - touching)
bad += checked == 0 or touching != 6
# render data
def kabsch(A, B):
    U, _, Vt = np.linalg.svd(A.T @ B); d = np.sign(np.linalg.det(Vt.T @ U.T)); return Vt.T @ np.diag([1, 1, d]) @ U.T
Pn = np.array([[float(x) for x in q] for q in Pe])
def fit(D):        # best node position for the edge set D (numerical, for drawing): rotation R with ports R @ P;
    best = (99, None)  # every edge takes a different port
    for trip in itertools.permutations(range(12), 3):
        if trip[0] != 0 and len(D) > 0 and False: break
        Rm = kabsch(Pn[list(trip)], D[:3]); Q = Pn @ Rm.T
        idx = [int(np.argmax(Q @ d)) for d in D]
        if len(set(idx)) < len(D): continue
        for _ in range(5):                      # refine: fit the node to all its edges, reassign
            Rm = kabsch(Pn[idx], D); Q = Pn @ Rm.T; idx2 = [int(np.argmax(Q @ d)) for d in D]
            if len(set(idx2)) < len(D) or idx2 == idx: break
            idx = idx2
        m = max(np.degrees(np.arccos(np.clip(Q[i] @ d, -1, 1))) for i, d in zip(idx, D))
        if m < best[0]: best = (m, Rm)
    return best
out = {}
pyro_nodes = sorted({v for T in tets for v in T if v in up and all(-2 <= x <= 10 for x in v)})
pt = [T for T in tets if all(v in up for v in T)]
cen = lambda T: np.mean(np.array(T, float), 0)
pt = [T for T in pt if np.linalg.norm(cen(T) - np.array([4, 4, 4])) < 7.5]      # compact cluster round the middle
while True:                                                                      # every tetrahedron shares >= 2 corners
    cnt = {}
    for T in pt:
        for v in T: cnt[v] = cnt.get(v, 0) + 1
    keep = [T for T in pt if sum(cnt[v] > 1 for v in T) >= 2]
    if len(keep) == len(pt): break
    pt = keep
nodes = []; mb = 0
for v in sorted({v for T in pt for v in T}):
    D = np.array([e for e in up[v] + dn[v]], float); D /= np.linalg.norm(D, axis=1)[:, None]
    m, Rm = fit(D); mb = max(mb, m); nodes.append({'p': [x / (2 * 2 ** .5) for x in v], 'R': Rm.tolist()})
print('pyrochlore render block: tetrahedra', len(pt), 'nodes', len(nodes), 'largest bend %.3f deg' % mb); bad += mb > float(bend3 * 180 / sp.pi) + 1e-6
out['pyrochlore'] = {'cells': [[[x / (2 * 2 ** .5) for x in v] for v in T] for T in pt], 'nodes': nodes}
Bn = [np.array([float(x) for x in q]) for q in Bm]
centres = [i * Bn[0] + j * Bn[1] + k * Bn[2] for i in range(3) for j in range(3) for k in range(2)]
pos = {}
for cc in centres:
    for i in range(12):
        key = tuple(np.round(cc + Vn[i], 6)); pos.setdefault(key, []).extend([(Vn[j] - Vn[i]) for a_, b_ in E for j in (a_, b_) if i in (a_, b_) and j != i])
nodes = []; mb = 0; shared = 0
for key, D in pos.items():
    D = np.array(D); D /= np.linalg.norm(D, axis=1)[:, None]; shared += len(D) == 10
    m, Rm = fit(D); mb = max(mb, m); nodes.append({'p': list(key), 'R': Rm.tolist(), 'shared': len(D) == 10})
print('icosahedra render block: icosahedra', len(centres), 'nodes', len(nodes), 'shared', shared, 'largest bend %.3f deg' % mb); bad += mb > float(bend5 * 180 / sp.pi) + 1e-6
out['icosahedra'] = {'cells': [[list(cc + Vn[i]) for i in range(12)] for cc in centres], 'nodes': nodes}
out['ports'] = Pn.tolist()
json.dump(out, open('networks.json', 'w'))
print('FINAL ok' if bad == 0 else 'FINAL FAIL (%d)' % bad)
