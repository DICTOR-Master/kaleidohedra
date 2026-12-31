# Which convex tetrapak complexes (tetrapak-five study, up to 7 tetrapaks) are similar to a convex union of yangmas or
# bienao found by yenum.py?  Exact: a bijection of corners with all squared distances in one ratio (backtracking).
import sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, '.')

def d2(a, b): return sum((x - y) ** 2 for x, y in zip(a, b))
def similar(P, Q):
    if len(P) != len(Q): return None
    n = len(P)
    sP = sorted(d2(a, b) for a, b in itertools.combinations(P, 2)); sQ = sorted(d2(a, b) for a, b in itertools.combinations(Q, 2))
    r = Fr(sQ[0], sP[0])
    if any(Fr(q) != r * p for p, q in zip(sP, sQ)): return None
    def ext(m):
        k = len(m)
        if k == n: return m
        for j in range(n):
            if j in m: continue
            if all(Fr(d2(Q[j], Q[m[i]])) == r * d2(P[k], P[i]) for i in range(k)):
                res = ext(m + [j])
                if res: return res
        return None
    return r if ext([]) else None
TP = json.load(open(sys.argv[1]))
tp = [(int(n), row['corners']) for n, d in TP.items() for row in d['rows']]
print('tetrapak convex complexes', len(tp), 'sizes', sorted(n for n, _ in tp))
for f in sys.argv[2:]:
    R = json.load(open(f))
    for n, c in tp:
        P = [tuple(p) for p in c]
        for s in R['solids']:
            Q = [tuple(p) for p in s['corners']]
            r = similar(P, Q)
            if r is not None:
                print(f, ': tetrapak complex of', n, 'similar to a union of', s['n'], 'pieces, squared ratio', r, 'corners', s['corners'])

# Dihedral angles of the tetrapak complexes (exact, geom.info of the study): a union of yangmas has dihedral angles
# that are sums of 45, 90 and 120 degrees, a union of tetrapaks sums of 60 and 90; below 180 the common values are 90, 120.
sys.path.insert(0, '../work')
from geom import info
import sympy as sp
for n, c in tp:
    I = info([tuple(p) for p in c]); dset = {}
    for e, a in I['dih'].items():
        k = str(sp.deg(a * sp.pi)) if isinstance(a, sp.Rational) else str(a); dset[k] = dset.get(k, 0) + 1
    print('tetrapak complex', n, 'corners', I['nv'], 'faces', I['nf'], 'dihedrals', dset, 'only 90/120:', set(dset) <= {'90', '120'})
