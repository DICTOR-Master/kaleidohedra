# Part IV, 8-XXXVI, DICTO's reading 'a diagonal bottom to top slice of a sloping hexagonal prism' (27 Dec 2026). EXHAUSTIVE over planes through two or more corners of a hexagonal prism (any slope = affine image): for each pair of
# corners, every critical plane of the pencil (through a third corner) and one plane strictly between consecutive critical ones;
# both sides. Exact Fractions (Part VI's exact_cuts). 8-XXXVI = 2024-28 needs its two degree-4 corners on the cut.
import sys, os, itertools, math
from fractions import Fraction as R
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '2026-12-23-goldberg-part6-decahedra', 'scripts'))
from exact_cuts import hullH, piece, signature
from collections import Counter
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
BASES = {'affine-regular': [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)],
         'centro-symmetric (3,0),(2,2),(-1,2)': [(3, 0), (2, 2), (-1, 2), (-3, 0), (-2, -2), (1, -2)],
         'centro-symmetric (2,0),(1,3),(-2,1)': [(2, 0), (1, 3), (-2, 1), (-2, 0), (-1, -3), (2, -1)],
         'type-1 non-symmetric (0,0),(4,0),(5,2),(3,4),(0,4),(-1,2)': [(0, 0), (4, 0), (5, 2), (3, 4), (0, 4), (-1, 2)]}
ran = []; anyhit = False
for name, HEX in BASES.items():
    C = [(R(x), R(y), R(0)) for x, y in HEX] + [(R(x), R(y), R(1)) for x, y in HEX]
    PR = hullH(C); seen = Counter(); hits = []; n_planes = 0
    for P, Q in itertools.combinations(C, 2):
        w = sub(Q, P); a = (R(1), R(0), R(0)) if (w[1] or w[2]) else (R(0), R(1), R(0))
        e1 = cr(w, a); e2 = cr(w, e1)
        crit = []
        for V in C:
            r = sub(V, P); al, be = dot(e2, r), -dot(e1, r)
            if al == 0 and be == 0: continue        # V on the line PQ
            for s in (1, -1): crit.append((math.atan2(float(s * be), float(s * al)), (s * al, s * be)))
        crit.sort(); cand = []
        for k, (th, ab) in enumerate(crit):
            cand.append(ab); th2 = crit[(k + 1) % len(crit)][0] + (2 * math.pi if k + 1 == len(crit) else 0)
            m = (th + th2) / 2
            if th2 - th > 1e-9: cand.append((R(math.cos(m)).limit_denominator(10 ** 6), R(math.sin(m)).limit_denominator(10 ** 6)))
        for al, be in cand:
            n = tuple(al * x + be * y for x, y in zip(e1, e2)); d = dot(n, P); n_planes += 1
            try: V, F = piece(PR + [(n, d)])
            except Exception: continue
            if len(V) < 4: continue
            try: nf, ne, fv = signature(V, F)
            except Exception: continue
            seen[fv] += 1
            if fv == '2024-28': hits.append((P, Q, n))
    ran.append(n_planes > 0); anyhit |= bool(hits)
    e16 = sorted(k for k in seen if k.endswith('-28') or k.endswith('-46'))
    print(f'{name}: {n_planes} planes, {len(seen)} codes; 2024-28 hits {len(hits)}; codes with two corners of degree 4: {e16}', flush=True)
print('2024-28 found' if anyhit else 'no 2024-28 on any base')
print('FINAL ok' if ran and all(ran) else 'FINAL FAIL')   # ok = every base searched (result above either way)
