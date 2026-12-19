# Heptahedra angle formula: which coincidences occur (20 Dec 2026; with Claude (Anthropic)).
# PURPOSE: list, per shell, the angle classes of nodes OUTSIDE the axis cones that hold more than one node, split into
# same ray from O / different rays, in a plane through the axis and another corner ("mirror" label) or not, with the cone types
# (by the heights of the cone corners along the axis) and the coefficient triples (al, be, ga). Shows that the icosahedron has
# only same-ray coincidences (3 | n) and the dodecahedron has cross-cone ones. Usage: python3 coincidence_classes.py D 8
import sys, collections
from hgeom import *
from hgeom import _qkey
nm = sys.argv[1]; NMAX = int(sys.argv[2])
cones, V, A = solid(nm); mA = vsc(-1, A)
def ctype(T): return tuple(vdot(A, x) for x in T)
types = sorted({(ctype(T)[0],) + tuple(sorted(ctype(T)[1:], key=_qkey)) for T in cones}, key=lambda t: [-_qkey(x) for x in t]) if nm in 'CD' else sorted({tuple(sorted(ctype(T))) for T in cones})
def tid(T):
    t = ctype(T); t = (t[0],) + tuple(sorted(t[1:], key=_qkey)) if nm in 'CD' else tuple(sorted(t)); return types.index(t)
print('types', [(i, [round(_qkey(x), 3) for x in t], sum(1 for T in cones if tid(T) == i)) for i, t in enumerate(types)])
for n in range(NMAX + 1):
    cls = collections.defaultdict(dict)
    for ci, T in enumerate(cones):
        ax = (A in T) or (mA in T); t = tid(T); hs = ctype(T)
        for a in range(n + 1):
            for b in range(n + 1 - a):
                c = n - a - b
                for o in OFFS:
                    tr = (2 * a + o[0], 2 * b + o[1], 2 * c + o[2])
                    X = comb(T, tr); nn = vcross(A, X)
                    if nn == (Z0, Z0, Z0): continue
                    # order the two corner coefficients by height of the corner for a canonical label
                    lab = (t, tr[0]) + (tuple(tr[1:]) if _qkey(hs[1]) <= _qkey(hs[2]) else (tr[2], tr[1])) if nm in 'CD' else (t,) + tuple(x for _, x in sorted(zip([_qkey(h) for h in hs], tr)))
                    cls[qnorm_dir(nn)].setdefault(X, set()).add((lab, ax))
    out = collections.Counter(); exs = collections.defaultdict(list)
    for k, S in cls.items():
        if len(S) < 2: continue
        if any(ax for labs in S.values() for lab, ax in labs): continue
        Xs = list(S); 
        sameray = all(vcross(Xs[0], X) == (Z0, Z0, Z0) for X in Xs)
        mir = any(det3(A, Xs[0], v) == Z0 for v in V if v != A and v != mA)
        kind = ('mirror' if mir else 'other') + ('-sameray' if sameray else '-diffray')
        sig = tuple(sorted({min(l for l, ax in labs)[0] for labs in S.values()}))
        out[(kind, sig)] += 1
        if len(exs[(kind, sig)]) < 2: exs[(kind, sig)].append(sorted(sorted(l for l, ax in labs) for labs in S.values()))
    print('n', n, 'a', len(cls), dict(out), flush=True)
    for k2, e in exs.items():
        if 'diffray' in k2[0]:
            for x in e: print('    ', k2, x)
