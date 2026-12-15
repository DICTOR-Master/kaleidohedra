"""DICTO 16 Dec 2026: common piece for the five pitted bodies among the seven-faced Scutoid-Frusta ("a heptahedra of a
Scutoid-Frusta could provide another way in"; "the numbers 12 and 14 will be crucial"). Search space (structured, not all shapes):
heptahedra whose 7 face normals are taken from DICTO's 12 + 14 directions: the 12 pentagon normals (icosahedron vertices
(0, +-1, +-phi) cyclic) and the 14 of the cube system (6 axes, 8 diagonals), cube inscribed in the dodecahedron. Angles between
these directions lie in the span of pi, a, b, c, so every dihedral angle is classified exactly. For each set of 7 normals that
positively spans space: random offsets h find the combinatorial chambers with 7 faces (simple, 10 vertices); in each chamber edge
lengths are linear in h, so the Dehn condition (three classes) is linear; an LP looks for h in the chamber with D = 0.
Filters: F2 the actual edges use all three classes a, b, c; F4 every body angle of the five pitted bodies is a non-negative
integer sum of the piece's dihedral angles plus m pi; F3 Dehn zero inside the chamber (LP). With Claude (Anthropic)."""
import sys, os, itertools, time, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
from scipy.optimize import linprog
import common_search as CS
phi = (1 + 5 ** 0.5) / 2
P12 = [(0, s1, s2 * phi) for s1 in (1, -1) for s2 in (1, -1)]; P12 = [p for v in P12 for p in (v, (v[1], v[2], v[0]), (v[2], v[0], v[1]))]
AX = [tuple(s * np.eye(3)[i]) for i in range(3) for s in (1, -1)]; DG = list(itertools.product((1, -1), repeat=3))
DIRS = np.array([np.array(v, float) / np.linalg.norm(v) for v in P12 + AX + DG])
NAME = ['P'] * 12 + ['A'] * 6 + ['G'] * 8
if os.environ.get('TWOFOLD'):   # add the 24 two-fold directions not on the cube axes (icosahedron edge midpoints, cyclic (+-phi, +-1/phi, +-1))
    M = []
    for v in [(phi, 1 / phi, 1), (1, phi, 1 / phi), (1 / phi, 1, phi)]:
        for sg in itertools.product((1, -1), repeat=3):
            w = np.array([sg[i] * v[i] for i in range(3)]); w /= np.linalg.norm(w)
            if not any(np.allclose(w, d) for d in list(DIRS) + M): M.append(w)
    DIRS = np.r_[DIRS, np.array(M)]; NAME += ['E'] * len(M)
# symmetry of the direction set: the pyritohedral group (cyclic coordinate shifts x sign changes, order 24)
GROUP = []
for k in range(3):
    for sg in itertools.product((1, -1), repeat=3):
        Mx = np.zeros((3, 3))
        for i in range(3): Mx[i, (i + k) % 3] = sg[i]
        GROUP.append(np.array([int(np.argmin(np.linalg.norm(DIRS - Mx @ d, axis=1))) for d in DIRS]))
assert all(sorted(g) == list(range(len(DIRS))) for g in GROUP)
def canonical_chunk(C):
    C = np.asarray(C); best = np.ones(len(C), bool)
    for g in GROUP[1:]:
        I = np.sort(g[C], axis=1); d = I - C
        nz = d != 0; first = np.where(nz.any(1), d[np.arange(len(C)), nz.argmax(1)], 0)
        best &= first >= 0
    return C[best]
SAMPLES = int(os.environ.get('SAMPLES', '150'))
def dih_class(i, j):
    return CS.classify(np.pi - np.arccos(np.clip(DIRS[i] @ DIRS[j], -1, 1)))
def chamber(N, h):
    try: hs = HalfspaceIntersection(np.c_[N, -h], np.zeros(3))
    except Exception: return None
    V = hs.intersections; act = []
    for v in V:
        a = tuple(sorted(np.where(np.abs(N @ v - h) < 1e-9)[0]))
        if len(a) != 3: return None
        act.append(a)
    act = sorted(set(act))
    if len(act) != 10 or len({f for a in act for f in a}) != 7: return None
    return tuple(act)
def job(S):
    N = DIRS[list(S)]; rng = np.random.default_rng(hash(S) % 2**32); seen = {}; out = []
    for _ in range(SAMPLES):
        h = rng.uniform(0.3, 1.0, 7); ch = chamber(N, h)
        if ch and ch not in seen: seen[ch] = h
    for ch in seen:
        edges = [(set(a) & set(b), a, b) for a, b in itertools.combinations(ch, 2) if len(set(a) & set(b)) == 2]
        cls = [dih_class(S[min(f)], S[max(f)]) for f, _, _ in edges]
        if any(c is None for c in cls): continue
        if not all(any(c[t] for c in cls) for t in (1, 2, 3)): continue
        DEP = int(os.environ.get('DEPTH', '6'))
        reach = {(0, 0, 0, 0)}; front = {(0, 0, 0, 0)}; ang = set(cls)
        for _ in range(DEP):          # sums of at most DEP dihedral angles, kept only while below 2 pi (r <= 240)
            front = {(x[0] + c[0], x[1] + c[1], x[2] + c[2], x[3] + c[3]) for x in front for c in ang}
            front = {x for x in front if np.radians(x[0] * 1.5) + (x[1] * CS.A_ + x[2] * CS.B_ + x[3] * CS.C_) / 2 < 2 * np.pi + 1e-9}
            reach |= front
        def ok(t): return any((t[0] - 120 * m, t[1], t[2], t[3]) in reach and (m > 0 or t != (0, 0, 0, 0)) for m in range(3)) and any(((t[0] - 120 * m, t[1], t[2], t[3]) in reach) and (t[0] - 120 * m, t[1], t[2], t[3]) != (0, 0, 0, 0) for m in range(3))
        bad = [(n, t) for n, v in CS.BCO.items() for t in v if not ok(t)]
        if bad: out.append((S, 'F4', bad[0])); continue
        # lengths linear in h: vertex v_a = N_a^{-1} h_a; edge length = u . (v_b - v_a), u along the edge from a to b
        rows = []
        for f, a, b in edges:
            Ma, Mb = np.zeros((3, 7)), np.zeros((3, 7))
            Ma[:, list(a)] = np.linalg.inv(N[list(a)]); Mb[:, list(b)] = np.linalg.inv(N[list(b)])
            h0 = seen[ch]; d = (Mb - Ma) @ h0; u = d / np.linalg.norm(d); rows.append(u @ (Mb - Ma))
        R = np.array(rows); Aeq = np.array([[sum(R[e, x] * cls[e][t] for e in range(len(edges))) for x in range(7)] for t in (1, 2, 3)])
        # maximise t subject to R h >= t, Aeq h = 0, sum h = 7 (scale), 0.01 <= h <= 50
        res = linprog(np.r_[np.zeros(7), -1], A_ub=np.c_[-R, np.ones(len(R))], b_ub=np.zeros(len(R)), A_eq=np.r_[np.c_[Aeq, np.zeros(3)], [np.r_[np.ones(7), 0]]],
                      b_eq=np.r_[np.zeros(3), 7], bounds=[(0.01, 50)] * 7 + [(None, None)])
        if res.success and res.x[7] > 1e-7:
            fv = sorted(sum(1 for a in ch if k in a) for k in range(7))
            out.append((S, 'SURVIVOR', (''.join(NAME[i] for i in S), fv, list(np.round(res.x[:7], 6)), float(res.x[7]))))
        else: out.append((S, 'F3', None))
    return out
if __name__ == '__main__':
    import multiprocessing as mpc
    W = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    sets = []; buf = []
    if os.environ.get('PILOT'):
        rng = np.random.default_rng(1); R = np.sort(np.array([rng.choice(len(DIRS), 7, replace=False) for _ in range(20 * int(os.environ['PILOT']))]), axis=1)
        sets = sorted({tuple(int(x) for x in r) for r in canonical_chunk(R)})[:int(os.environ['PILOT'])]
    for S in ([] if os.environ.get('PILOT') else itertools.combinations(range(len(DIRS)), 7)):
        buf.append(S)
        if len(buf) == 1000000: sets += [tuple(int(x) for x in r) for r in canonical_chunk(buf)]; buf = []
    if buf: sets += [tuple(int(x) for x in r) for r in canonical_chunk(buf)]
    print(f'{len(DIRS)} directions, {len(sets)} sets of 7 normals up to the order-24 symmetry, {SAMPLES} offset samples each', flush=True)
    t0 = time.time(); cnt = {'F4': 0, 'F3': 0, 'SURVIVOR': 0}; done = 0; FB = {}
    with mpc.Pool(W) as pool:
        for res in pool.imap_unordered(job, sets, chunksize=200):
            done += 1
            for S, tag, info in res:
                cnt[tag] += 1
                if tag == 'F4': FB[str(info)] = FB.get(str(info), 0) + 1
                if tag == 'SURVIVOR': print('SURVIVOR', S, info, flush=True)
            if done % 50000 == 0: print(f'PROGRESS {done}/{len(sets)} {cnt} ({time.time()-t0:.0f} s)', flush=True)
    print('first failing body angle (body, r pi/120 + (i a + j b + k c)/2):', sorted(FB.items(), key=lambda x: -x[1])[:8])
    print(f'chambers using all three classes: failed F4 (body angles) {cnt["F4"]}, failed F3 (Dehn) {cnt["F3"]}, SURVIVORS {cnt["SURVIVOR"]} ({time.time()-t0:.0f} s)')
    print('FINAL ok' if done == len(sets) else 'FINAL FAIL (count mismatch)')
