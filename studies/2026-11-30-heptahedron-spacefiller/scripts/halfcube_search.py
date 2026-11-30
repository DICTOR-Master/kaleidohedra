# Convex unions of whole and half cubes, pruned search (1 Dec 2026, DICTO "yes run the bigger search as a job"; with Claude
# (Anthropic)). Same objects as halfcube_convex.py (integer box cut by the 8 diagonal halfspaces at centre-plane values). Per box,
# each cube's 216 sample points are packed as bits (padded to 256); the combinations of the last four directions form one array,
# the first four are looped; a cube is admissible iff its bit pattern is one of 10 (empty, whole, the 8 half cubes), tested by a
# 64-bit hash lookup. Candidates are then checked exactly (vertices from the halfspaces, hull volume = number of half cubes / 2)
# and classified up to the 48 symmetries. Usage: halfcube_search.py LMIN LMAX
import sys, itertools, time, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
LMIN, LMAX = int(sys.argv[1]), int(sys.argv[2])
DIRS = [np.array(s) for s in itertools.product((1, -1), repeat=3)]
g = (np.arange(6) + 0.5) / 6 + 0.0137
U = np.stack(np.meshgrid(g, g, g, indexing='ij'), -1).reshape(-1, 3)
def pack(m):                                       # (..., 216) bool -> (..., 4) uint64
    m = np.concatenate([m, np.zeros(m.shape[:-1] + (40,), bool)], -1)
    return np.packbits(m, axis=-1).view(np.uint64)
K = np.array([1, 0x9E3779B97F4A7C15, 0xC2B2AE3D27D4EB4F, 0x165667B19E3779F9], dtype=np.uint64)
def hsh(x): return (x * K).sum(-1, dtype=np.uint64)
masks = [np.zeros(216, bool), np.ones(216, bool)]
for n in DIRS[:4]:
    c = n @ np.full(3, 0.5); masks += [U @ n < c, U @ n > c]
OKH = hsh(pack(np.array(masks)))
EMPTY, FULL = OKH[0], OKH[1]
OPS = [np.array([[s[i] * P[i][j] for j in range(3)] for i in range(3)]) for P in itertools.permutations([[1, 0, 0], [0, 1, 0], [0, 0, 1]]) for s in itertools.product((1, -1), repeat=3)]
def canon(V):
    best = None
    for M in OPS:
        W = np.round(2 * (V @ M.T)).astype(int); W = W - W.min(0); k = tuple(sorted(map(tuple, W)))
        best = k if best is None or k < best else best
    return best
found = {}; t0 = time.time()
boxes = [L for L in itertools.product(range(1, LMAX + 1), repeat=3) if list(L) == sorted(L) and max(L) >= LMIN]
for bi, L in enumerate(boxes):
    cubes = [np.array(c) for c in itertools.product(*[range(l) for l in L])]
    P = np.stack([c + U for c in cubes])                                       # (ncube, 216, 3)
    corners = [np.array(v) for v in itertools.product(*[(0, l) for l in L])]
    opts = []
    for n in DIRS:
        lo, hi = min(n @ v for v in corners), max(n @ v for v in corners)
        hs = sorted({float(n @ (c + 0.5)) for c in cubes if lo < n @ (c + 0.5) < hi})
        opts.append([None] + hs)
    B = [[pack(np.ones(P.shape[:2], bool)) if h is None else pack(P @ n < h) for h in o] for n, o in zip(DIRS, opts)]   # (ncube, 4)
    inner = list(itertools.product(*[range(len(o)) for o in opts[4:]]))
    IN = np.stack([B[4][a] & B[5][b] & B[6][c] & B[7][d] for a, b, c, d in inner])                        # (ninner, ncube, 4)
    ncand = 0
    for outer in itertools.product(*[range(len(o)) for o in opts[:4]]):
        A = B[0][outer[0]] & B[1][outer[1]] & B[2][outer[2]] & B[3][outer[3]]
        X = IN & A[None]; Hh = hsh(X)                                                                         # (ninner, ncube)
        good = np.isin(Hh, OKH).all(1) & ~(Hh == EMPTY).all(1)
        for idx in np.nonzero(good)[0]:
            ncand += 1
            choice = [opts[d][outer[d]] for d in range(4)] + [opts[4 + d][inner[idx][d]] for d in range(4)]
            npieces = int(sum(2 if h == FULL else (0 if h == EMPTY else 1) for h in Hh[idx]))
            H = [np.r_[-np.eye(3)[a], 0.0] for a in range(3)] + [np.r_[np.eye(3)[a], -L[a]] for a in range(3)]
            H += [np.r_[n, -h] for n, h in zip(DIRS, choice) if h is not None]
            ip = None
            for ci, h in enumerate(Hh[idx]):
                if h != EMPTY:
                    pts = P[ci]; m = np.ones(216, bool)
                    for n, hv in zip(DIRS, choice):
                        if hv is not None: m &= pts @ n < hv
                    ip = pts[m].mean(0); break
            try: V = HalfspaceIntersection(np.array(H, float), ip).intersections
            except Exception: continue
            V = np.unique(np.round(V, 9), axis=0)
            hull = ConvexHull(V)
            if abs(hull.volume - npieces / 2) > 1e-6: continue
            key = canon(V)
            if key not in found:
                fac = {}
                for s_, e in zip(hull.simplices, hull.equations): fac.setdefault(tuple(np.round(e, 7)), set()).update(s_)
                kinds = sorted(len(v) for v in fac.values())
                found[key] = (npieces, len(V), {k: kinds.count(k) for k in sorted(set(kinds))}, L)
    print(f"PROGRESS {(bi + 1) / len(boxes):.2f} box {L}: {ncand} candidates, {len(found)} shapes so far ({time.time() - t0:.0f} s)", flush=True)
print(f"convex unions of whole and half cubes, boxes {LMIN}..{LMAX}: {len(found)} shapes up to symmetry")
for key, (n, nv, kinds, L) in sorted(found.items(), key=lambda x: (x[1][0], x[1][1])):
    print(f"  {n:3d} half cubes, {nv:3d} vertices, faces by sides {kinds}  (first in box {L})")
print("FINAL ok" if found else "FINAL FAIL")
