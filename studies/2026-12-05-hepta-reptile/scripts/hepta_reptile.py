# Is a DICTO Heptahedron a rep-tile? (DICTO 5 Dec 2026: "a similar creation which makes the steps follow on"; with Claude (Anthropic)).
# Question: can k*H (k = 2, 3) be filled exactly by k^3 copies of H?
# H = the regular tetrahedron (0,0,0), (3,3,0), (3,0,3), (0,3,3) with its three corners other than the origin cut at one third,
# parallel to the opposite faces (Conway and Torquato 2006; DICTO's T heptahedron). Every DICTO Heptahedron is an affine image of H.
# Run 'affine': copies placed by translations and point reflections only (these motions survive every affine map, so the answer
# holds for all five DICTO Heptahedra). Run 'cube': the 48 orientations of the cube frame (answer for the regular piece only).
# Exactness: every face plane of every copy has a normal (+-1, +-1, +-1) and an integer constant (all corners are integer points);
# the sample points (a + d)/2 with d = (1, 2, 5)/11 never lie on such a plane, so "every sample point covered exactly once" is
# necessary for a tiling and UNSAT is a proof of impossibility. A SAT model is then checked exactly: disjoint interiors by
# separating axes (integer arithmetic) and the volumes summing to vol(kH).
# Usage: hepta_reptile.py K RUN OUT.json      (RUN = affine | cube)
import sys, json, itertools, time
from fractions import Fraction as Fr
import numpy as np
from pysat.solvers import Solver
from pysat.card import CardEnc, EncType
from pysat.formula import IDPool
K, RUN, OUT = int(sys.argv[1]), sys.argv[2], sys.argv[3]
T = np.array([(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)], dtype=np.int64)
H = [T[0]] + [(2 * T[c] + T[d]) // 3 for c in (1, 2, 3) for d in range(4) if d != c]
H = np.array(H, dtype=np.int64)
import os
SUB = int(os.environ.get('SUB', '1'))   # refine the translation grid: coordinates scaled by SUB, so translations step by 1/SUB
H = H * SUB
assert all(((2 * T[c] + T[d]) % 3 == 0).all() for c in (1, 2, 3) for d in range(4) if d != c)
def facets(V):
    """facet inequalities n.x <= c (n primitive integer, outward) of the convex hull of integer points V"""
    out = set(); C = V.sum(0)
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = np.cross(V[b] - V[a], V[c] - V[a])
        if not n.any(): continue
        g = np.gcd.reduce(np.abs(n)); n = n // g; d = int(n @ V[a])
        s = V @ n
        if (s <= d).all() or (s >= d).all():
            if (s >= d).all(): n, d = -n, -d
            if (len(V) * d - n @ C) != 0: out.add((tuple(int(x) for x in n), d))
    return sorted(out)
FH = facets(H)
assert sorted(set(tuple(abs(x) for x in n) for n, _ in FH)) == [(1, 1, 1)], FH
def vol6(V):
    """6 x volume of the convex hull of V (integer), by a fan from the centroid over triangulated facets"""
    tot = Fr(0); C = [Fr(int(x)) for x in V.sum(0)]; C = [x / len(V) for x in C]
    for n, d in facets(V):
        F = [p for p in V if int(np.array(n) @ p) == d]
        c = np.mean(np.array(F, float), 0); u = F[0] - c; w = np.cross(np.array(n, float), u)
        F.sort(key=lambda p: np.arctan2((p - c) @ w, (p - c) @ u))
        for i in range(1, len(F) - 1):
            M = [[Fr(int(q[j])) - C[j] for j in range(3)] for q in (F[0], F[i], F[i + 1])]
            det = (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                   + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
            tot += abs(det)
    return tot
VH = vol6(H); KH = K * H; FK = facets(KH); VK = vol6(KH)
assert VK == K ** 3 * VH, (VK, VH)
if RUN == 'affine': G = [np.eye(3, dtype=np.int64), -np.eye(3, dtype=np.int64)]
else: G = [np.diag(s) @ np.eye(3, dtype=np.int64)[list(p)] for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
inside = lambda V: all(((V @ np.array(n)) <= d).all() for n, d in FK)
lo, hi = KH.min(0), KH.max(0)
places = []
for g in G:
    W = H @ g.T
    for t in itertools.product(*[range(int(lo[i] - W[:, i].min()), int(hi[i] - W[:, i].max()) + 1) for i in range(3)]):
        V = W + np.array(t)
        if inside(V): places.append(V)
dedup = {}
for V in places: dedup.setdefault(tuple(sorted(map(tuple, V.tolist()))), V)
places = list(dedup.values())
print(f'k = {K}, run {RUN}: {len(G)} orientations, {len(places)} placements inside kH, need {K ** 3} copies', flush=True)
dlt = np.array([1, 2, 5]) / 11
pts = []
for a in itertools.product(*[range(2 * int(lo[i]) - 1, 2 * int(hi[i]) + 1) for i in range(3)]):
    p = (np.array(a) + dlt) / 2
    if all(np.array(n) @ p < d for n, d in FK): pts.append(p)
FP = [facets(V) for V in places]
PTS = np.array(pts); cover = [[] for _ in pts]                       # vectorised (5 Dec): one numpy test per placement
for j, F in enumerate(FP):
    Nm = np.array([n for n, _ in F], float); dv = np.array([d for _, d in F], float)
    for i in np.nonzero(((PTS @ Nm.T) < dv).all(axis=1))[0]: cover[i].append(j)
print(f'{len(pts)} sample points', flush=True)
pool = IDPool(); x = lambda j: pool.id(('x', j)); cls = []
for c in cover:
    if not c: print('a sample point lies in no placement: UNSAT'); cls = None; break
    cls += CardEnc.equals(lits=[x(j) for j in c], bound=1, vpool=pool, encoding=EncType.seqcounter).clauses
res = {'k': K, 'run': RUN, 'translation_step': f'1/{SUB}', 'placements': len(places), 'sample_points': len(pts)}
if cls is None: res['verdict'] = 'UNSAT'
else:
    t0 = time.time()
    with Solver(name='cd15', bootstrap_with=cls) as s:
        sat = s.solve(); res['seconds'] = round(time.time() - t0, 1)
        if not sat: res['verdict'] = 'UNSAT'
        else:
            m = set(v for v in s.get_model() if v > 0); sol = [j for j in range(len(places)) if x(j) in m]
            res['verdict'] = 'SAT'; res['copies'] = [places[j].tolist() for j in sol]
# exact check of a SAT model
def disjoint(A, B):
    E = lambda V, F: [q - p for n, d in F for p, q in itertools.combinations([v for v in V if int(np.array(n) @ v) == d], 2)]
    FA, FB = facets(A), facets(B)
    axes = [np.array(n) for n, _ in FA + FB] + [np.cross(u, v) for u in E(A, FA) for v in E(B, FB)]
    for ax in axes:
        if not ax.any(): continue
        pa, pb = A @ ax, B @ ax
        if pa.max() <= pb.min() or pb.max() <= pa.min(): return True
    return False
ok = True
if res['verdict'] == 'SAT':
    C = [np.array(V, dtype=np.int64) for V in res['copies']]
    ok = len(C) == K ** 3 and all(inside(V) for V in C) and all(disjoint(A, B) for A, B in itertools.combinations(C, 2)) and sum(vol6(V) for V in C) == VK
    res['exact_check'] = ok
print('RESULT', json.dumps({k: v for k, v in res.items() if k != 'copies'}), flush=True)
json.dump(res, open(OUT, 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL (exact check)')
