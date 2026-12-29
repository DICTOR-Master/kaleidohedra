"""Lean gaps Parts III-VI (29 Dec 2026): exact face data of a convex hull given by rational corners (method of Part IV's
gen_facedata.py): planes through three corners with every corner on one side, incidences, edges, face and vertex counts,
and for each face a witness (three corners not on a line, a second face through the first two and not the third, a third
face through the first and not the second) as used by faceData_of_slack. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as R
from collections import Counter
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
def data(P):
    planes = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cr(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); sd = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(x / g for x in n), d / g)
        planes[key] = frozenset(i for i, p in enumerate(P) if dot(key[0], p) == key[1])
    N = sorted(planes); I = [[i in planes[k] for k in N] for i in range(len(P))]
    return N, I
def counts(P):
    N, I = data(P); nv, nf = len(P), len(N)
    assert all(sum(I[i]) >= 3 for i in range(nv)), 'a point is not a vertex'
    E = sum(1 for j, k in itertools.combinations(range(nf), 2) if sum(1 for i in range(nv) if I[i][j] and I[i][k]) >= 2)
    fs = Counter(sum(I[i][j] for i in range(nv)) for j in range(nf)); vs = Counter(sum(I[i]) for i in range(nv))
    fsl = [(k, fs[k]) for k in range(max(fs), 2, -1)]; vsl = [(k, vs[k]) for k in range(max(vs), 2, -1)]
    assert nv - E + nf == 2
    W = []
    for j in range(nf):
        on = [i for i in range(nv) if I[i][j]]
        ok = None
        for a, b, c in itertools.permutations(on, 3):
            k1 = next((k for k in range(nf) if I[a][k] and I[b][k] and not I[c][k]), None)
            k2 = next((k for k in range(nf) if I[a][k] and not I[b][k]), None)
            if k1 is not None and k2 is not None: ok = (a, b, c, k1, k2); break
        assert ok, 'no witness'
        W.append(ok)
    return N, I, nv, nf, E, fsl, vsl, W
def fmt(l): return ''.join(str(c) if c < 10 else f'({c})' for k, c in l)
def lean_piece(name, P, doc, ns='Octahedra'):
    N, I, nv, nf, E, fsl, vsl, W = counts(P)
    q3 = lambda v: '![' + ', '.join(fr(x) for x in v) + ']'
    Vs = '![' + ', '.join(q3(p) for p in P) + ']'
    Ns = '![' + ', '.join(f'({q3(n)}, {fr(d)})' for n, d in N) + ']'
    Is = '![' + ', '.join('![' + ', '.join('true' if x else 'false' for x in r) + ']' for r in I) + ']'
    Ws = '![' + ', '.join(f'({a}, {b}, {c}, {k1}, {k2})' for a, b, c, k1, k2 in W) + ']'
    s = f'''/-- corners of {doc} -/
def {name}V : Fin {nv} → Q3 := {Vs}
/-- {doc}: {nv} corners, {nf} faces, {E} edges, formula {fmt(fsl)}-{fmt(vsl)} -/
theorem {name}_faces : {ns}.FaceData (ratHull {name}V) {nv} {nf} {E} {fsl} {vsl} :=
  faceData_of_rat {name}V {Ns}
    {Is}
    {Ws}
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
'''
    return s, (nv, nf, E, fsl, vsl)
