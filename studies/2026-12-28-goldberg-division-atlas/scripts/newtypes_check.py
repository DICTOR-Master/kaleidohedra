"""Independent exact check of the eight division types first seen in atlas run 1 (28 Dec 2026). Only the parents' face planes are
taken from the Part V engine (fractions9.PAR, Part IV exact builds); everything else is fresh code: each part is rebuilt as the
parent's half-spaces plus the cut's, its corners by exact triple-plane intersection (Fractions), faces, edges, Euler, polygon counts
and corner degrees; all parts of the division are rebuilt and compared (equal volume, equal sorted squared-distance lists, volumes
summing to the parent's); the counts are printed beside the engine's signature. FINAL ok when every type agrees with the engine,
every part closes (V - E + F = 2) and the parts pass the congruence test. With Claude (Anthropic)."""
import os, itertools
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); P5 = os.path.join(HERE, '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts')
src = open(os.path.join(P5, 'fractions9.py')).read(); src = src[:src.index('for name in which:')]
G = {'__file__': os.path.join(P5, 'fractions9.py'), '__name__': 'f9'}; exec(src, G); PAR = G['PAR']; engine_sig = G['sig']
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def norm_plane(n, d):        # n.x <= d, scaled so the first nonzero entry of n is +-1 (keeps the side)
    k = next(abs(x) for x in n if x); return (tuple(Fr(x) / k for x in n), Fr(d) / k)
def solve3(P):
    (a, d1), (b, d2), (c, d3) = P; D = dot(a, cross(b, c))
    if D == 0: return None
    return tuple((d1 * cross(b, c)[i] + d2 * cross(c, a)[i] + d3 * cross(a, b)[i]) / D for i in range(3))
def poly(H):
    H = list(dict.fromkeys(norm_plane(n, d) for n, d in H)); V = set()
    for P in itertools.combinations(H, 3):
        x = solve3(P)
        if x is not None and all(dot(n, x) <= d for n, d in H): V.add(x)
    V = sorted(V); Fc = [(n, d, [i for i, v in enumerate(V) if dot(n, v) == d]) for n, d in H]
    Fc = [f for f in Fc if len(f[2]) >= 3]
    E = {tuple(sorted((i, j))) for i, j in itertools.combinations(range(len(V)), 2) if sum(1 for f in Fc if i in f[2] and j in f[2]) >= 2}
    return V, Fc, E
def vol(V, Fc):
    c = tuple(sum(v[k] for v in V) / len(V) for k in range(3)); tot = Fr(0)
    for n, d, idx in Fc:
        Q = [V[i] for i in idx]; q0 = tuple(sum(q[k] for q in Q) / len(Q) for k in range(3))
        e1 = sub(Q[0], q0); e2 = cross(n, e1)
        import math
        Q.sort(key=lambda q: math.atan2(float(dot(sub(q, q0), e2)), float(dot(sub(q, q0), e1))))
        for i in range(len(Q)):
            tot += abs(dot(sub(Q[i], c), cross(sub(Q[(i + 1) % len(Q)], c), sub(q0, c)))) / 6
    return tot
def counts(V, Fc, E):
    deg = sorted((sum(1 for e in E if i in e) for i in range(len(V))), reverse=True)
    pg = sorted((len(f[2]) for f in Fc), reverse=True)
    return len(V), len(E), len(Fc), pg, deg
def dists(V): return sorted(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(V, 2))
ax = (1, 1, 1); R = lambda v: (v[2], v[0], v[1])
def wedge(d):                # the 120-degree wedge from the half-plane through (1,1,1) and d to its turn R d (engine's convention)
    d2 = R(d); n1, n2 = cross(ax, d), cross(d2, ax)
    if dot(n1, d2) < 0: n1, n2 = tuple(-x for x in n1), tuple(-x for x in n2)
    return [(tuple(-x for x in n1), 0), (tuple(-x for x in n2), 0)]
def halves(n):  return [[(n, 0)], [(tuple(-x for x in n), 0)]]
def quarters(a, b): return [[(tuple(s * x for x in a), 0), (tuple(t * x for x in b), 0)] for s in (1, -1) for t in (1, -1)]
def thirds(d): return [wedge(d), wedge(R(d)), wedge(R(R(d)))]
CASES = [('12-II', '10020315-1(18)', halves((3, -3, -2))), ('12-II', '2161-2(12)', halves((3, -1, -1))), ('12-II', '3151-1(14)', halves((1, -2, -3))),
         ('12-V', '2341-1(14)', halves((2, 0, -1))), ('14-I', '1531-1(14)', thirds((Fr(-2, 3), Fr(-8, 3), Fr(10, 3)))),
         ('16-I', '145-145', thirds((0, -2, 2))), ('16-I', '325-56', thirds((1, 1, -2))), ('16-I', '424-48', quarters((0, 1, -2), (0, 2, 1)))]
ok = True
for par, form, cuts in CASES:
    H = PAR[par](); Vp, Fp, Ep = poly(H); c = tuple(sum(v[k] for v in Vp) / len(Vp) for k in range(3))
    through = (0, 0, 0) if len(cuts) == 3 else c      # as the engine: thirds about the axis through 0, halves/quarters through c
    parts = [poly(H + [(n, dot(n, through)) for n, _ in cut]) for cut in cuts]
    vp = vol(Vp, Fp); vs = [vol(V, Fc) for V, Fc, E in parts]; d0 = dists(parts[0][0])
    V, Fc, E = parts[0]; nv, ne, nf, pg, deg = counts(V, Fc, E)
    es = engine_sig(V, [(n, d) for n, d, _ in Fc])
    good = (nv - ne + nf == 2 and all(v == vs[0] for v in vs) and sum(vs) == vp and all(dists(P[0]) == d0 for P in parts) and es.split()[-1] == form)
    ok &= good
    print(f'{par:6s} {form:16s} parts {len(parts)}: V {nv} E {ne} F {nf} faces {pg} degrees {deg}; part volume {vs[0]} of {vp}; engine "{es}"  {"ok" if good else "DIFFERS"}', flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
