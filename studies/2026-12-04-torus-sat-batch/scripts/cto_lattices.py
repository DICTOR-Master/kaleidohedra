#!/usr/bin/env python3
"""Period lattices for the C + T + O search (with Claude (Anthropic)): Lambda spanned by three vectors of the translation module M
(spanned by the vertex differences of all C, T, O templates, kinds.cto) with 6D norm^2 <= NV, such that
det(Lambda) = 64 a + 32 b sqrt2 with a, b >= 1 and a + 3b <= NMAX (a cubes; the counting map of #44 forces n_T = 2 n_O in a
tiling by C, T, O of one edge, so the volume part sqrt2 * (16/3)(n_T + 4 n_O) = 32 n_O sqrt2; we list lattices by the volume only,
every count vector is tried by msat). One lattice per orbit of the 48 signed permutations and change of basis (HNF).
Usage: cto_lattices.py NV NMAX OUT.json"""
import sys, os, itertools, json
import numpy as np
os.environ['GEOM_RING'] = 'sqrt2'
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ring; ring.use_sqrt2()
import geom, kinds
from geom import to3, zdot, zcross, zsign, zf
NV, NMAX, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
spec = kinds.cto(); MB = spec['module_basis']; E = spec['E']
MBi = np.linalg.inv(MB.astype(float))
R = 4
cand = np.array([v for v in itertools.product(range(-R, R + 1), repeat=6) if 0 < sum(x*x for x in v) <= NV], dtype=np.int64)
inM = np.all(np.abs(cand @ MBi - np.rint(cand @ MBi)) < 1e-9, axis=1)
V = cand[inM]; V = V[[next(x for x in v if x != 0) > 0 for v in V]]
print('module vectors', len(V), flush=True)
X = to3(V, E)
SP = kinds.signed_perms()
def act(M, A):                                   # signed permutation on both triples of module coordinates
    return np.hstack([A[:, :3] @ M.T, A[:, 3:] @ M.T])
def hnf(A):                                       # row-style Hermite normal form of the 3 x 6 integer matrix (module coordinates)
    M = [list(map(int, r)) for r in np.rint(A @ MBi).astype(np.int64)]; rows, r = 3, 0
    for c in range(6):
        if r == rows: break
        while True:
            nz = [i for i in range(r, rows) if M[i][c] != 0]
            if not nz: break
            p = min(nz, key=lambda i: abs(M[i][c])); M[r], M[p] = M[p], M[r]
            if M[r][c] < 0: M[r] = [-x for x in M[r]]
            done = True
            for i in range(r + 1, rows):
                q = M[i][c] // M[r][c]; M[i] = [x - q*y for x, y in zip(M[i], M[r])]
                if M[i][c]: done = False
            if done: break
        if r < rows and M[r][c]:
            for i in range(r):
                q = M[i][c] // M[r][c]; M[i] = [x - q*y for x, y in zip(M[i], M[r])]
            r += 1
    return tuple(tuple(x) for x in M)
found = {}; n = len(V)
for i in range(n):
    for j in range(i + 1, n):
        cij = zcross(X[i], X[j]); d = zdot(cij[None], X[j + 1:])
        for kk in np.where(np.any(d != 0, axis=1))[0]:
            dd = d[kk] if zsign(d[kk]) > 0 else -d[kk]
            a, b = int(dd[0]), int(dd[1])
            if a % 64 or b % 32 or a <= 0 or b <= 0: continue
            if a//64 + 3*(b//32) > NMAX: continue
            A = V[[i, j, j + 1 + kk]]
            key = min(hnf(act(M, A)) for M in SP)
            if key not in found: found[key] = (a//64, b//32)
    if i % 50 == 0: print(f'PROGRESS {i/n:.3f} lattices {len(found)}', flush=True)
out = [{'basis_real': (np.array(k) @ MB).tolist(), 'a_cubes': ab[0], 'b_octahedra': ab[1]} for k, ab in sorted(found.items(), key=lambda kv: (kv[1][0] + 3*kv[1][1], kv[0]))]
json.dump(out, open(OUT, 'w'), indent=0)
from collections import Counter
print('lattices by (a, b):', dict(Counter((o['a_cubes'], o['b_octahedra']) for o in out)))
print('FINAL ok' if out and all(o['a_cubes'] >= 1 and o['b_octahedra'] >= 1 for o in out) else 'FINAL FAIL (no lattice or a bad volume)')
