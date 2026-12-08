"""The complete Pacioli construction, exact in Q(sqrt 5) (DICTO 7 Dec 2026; for #8, The Euclid-Kepler-Pacioli Cell, next version).
pacioli.py checked the three coordinate planes; this script checks all fifteen, with the icosahedron and dodecahedron of the EKP cell
(#8: cube edge 2; icosahedron I = cyclic (0, +-1/phi, +-1/phi^2), edge 2/phi^2; dodecahedron D = (+-1, +-1, +-1) and cyclic
(0, +-1/phi, +-phi), edge 2/phi; the two are polar reciprocals in the unit sphere, study 2026-12-04-ekp-vacuus).
Claims checked:
  (1) the planes through the centre O and an edge of I are 15, and each is a mirror plane of I and of D;
  (2) each holds exactly two edges of I, opposite edges, and its 4 corners of I form a golden rectangle (sides 2/phi^2 and 2/phi,
      ratio phi) whose short sides are those two edges; every one of the 30 edges of I lies in exactly one plane;
  (3) the 15 planes fall into exactly 5 mutually perpendicular triples (a partition); the coordinate planes are one triple;
  (4) each plane holds exactly two edges of D, at right angles to the two edges of I in it, and 4 corners of D forming a
      rectangle of sides 2/phi and 2 phi (ratio phi^2) whose short sides are those two edges; every one of the 30 edges of D lies
      in exactly one plane. (With the dodecahedron of the other orientation, as in pacioli.py, only the 3 coordinate planes hold
      D edges, and there the edges are parallel to I's: control (b).)
Controls: (a) at edge 2 (icosahedron cyclic (0, +-1, +-phi)) the rectangles have sides 2 and 2 phi; (b) negative: paired with the
dodecahedron of the OTHER orientation (cyclic (0, +-phi, +-1/phi), not polar to I), fewer than 15 of I's planes hold D edges;
(c) negative: a plane through O and a corner of I in a generic direction is not a mirror of I.
Prints FINAL ok only if every check and control passes. With Claude (Anthropic)."""
import itertools, sympy as sp
phi = (1 + sp.sqrt(5)) / 2
ok = []
def chk(name, c): ok.append(bool(c)); print(('ok  ' if c else 'FAIL') + ' ' + name, flush=True)
S = lambda e: sp.nsimplify(sp.radsimp(sp.expand(e)))
def cyc(v): return [sp.Matrix(v), sp.Matrix([v[2], v[0], v[1]]), sp.Matrix([v[1], v[2], v[0]])]
def signs(v): return [sp.Matrix([s0 * v[0], s1 * v[1], s2 * v[2]]) for s0, s1, s2 in itertools.product((1, -1), repeat=3)]
def uniq(L):
    out = []
    for p in L:
        p = p.applyfunc(S)
        if not any(all(S(a - b) == 0 for a, b in zip(p, q)) for q in out): out.append(p)
    return out
d2 = lambda p, q: S((p - q).dot(p - q))
same = lambda p, q: all(S(a - b) == 0 for a, b in zip(p, q))
def edges(V):
    m = min((d2(p, q) for p, q in itertools.combinations(V, 2)), key=lambda x: float(x))
    return m, [(i, j) for i, j in itertools.combinations(range(len(V)), 2) if d2(V[i], V[j]) == m]
def reflect(p, n): return (p - 2 * p.dot(n) / n.dot(n) * n).applyfunc(S)
def mirror(V, n): return all(any(same(reflect(p, n), q) for q in V) for p in V)
on = lambda p, n: S(p.dot(n)) == 0
def parallel(n, m): return all(S(c) == 0 for c in n.cross(m))
def planes_of(V, E):
    P = []
    for i, j in E:
        n = V[i].cross(V[j]).applyfunc(S)
        if not any(parallel(n, m) for m in P): P.append(n)
    return P

def run(I, D, tag, short2, long2, dshort2, dlong2):
    eI, EI = edges(I); eD, ED = edges(D)
    chk(f'{tag}: I has 12 corners and 30 edges, D 20 corners and 30 edges', len(I) == 12 and len(EI) == 30 and len(D) == 20 and len(ED) == 30)
    P = planes_of(I, EI)
    chk(f'{tag} (1) 15 planes through O and an edge of I', len(P) == 15)
    chk(f'{tag} (1) each is a mirror plane of I', all(mirror(I, n) for n in P))
    chk(f'{tag} (1) each is a mirror plane of D', all(mirror(D, n) for n in P))
    good = True; cover = {e: 0 for e in EI}; dcover = {e: 0 for e in ED}
    for n in P:
        ein = [(i, j) for i, j in EI if on(I[i], n) and on(I[j], n)]
        R = [k for k in range(12) if on(I[k], n)]
        for e in ein: cover[e] += 1
        opp = len(ein) == 2 and any(same(I[ein[0][0]], -I[x]) for x in ein[1]) and any(same(I[ein[0][1]], -I[x]) for x in ein[1])
        ds = sorted({d2(I[R[0]], I[k]) for k in R[1:]}, key=float) if len(R) == 4 else []
        rect = len(ds) == 3 and S(ds[0] - short2) == 0 and S(ds[1] - long2) == 0 and S(ds[2] - ds[0] - ds[1]) == 0
        gold = rect and S(long2 / short2 - phi**2) == 0
        sh = rect and all(S(d2(I[i], I[j]) - short2) == 0 for i, j in ein)
        din = [(i, j) for i, j in ED if on(D[i], n) and on(D[j], n)]
        for e in din: dcover[e] += 1
        par = len(din) == 2 and all(S((D[i] - D[j]).dot(I[ein[0][0]] - I[ein[0][1]])) == 0 and S(d2(D[i], D[j]) - dshort2) == 0 for i, j in din) if len(ein) == 2 else False
        DR = [k for k in range(20) if on(D[k], n)]
        dd = sorted({d2(D[DR[0]], D[k]) for k in DR[1:]}, key=float) if len(DR) == 4 else []
        drect = len(dd) == 3 and S(dd[0] - dshort2) == 0 and S(dd[1] - dlong2) == 0 and S(dd[2] - dd[0] - dd[1]) == 0 and S(dlong2 / dshort2 - phi**4) == 0
        good &= opp and gold and sh and par and drect
        if not (opp and gold and sh and par and drect): print('   detail', tag, list(n), opp, rect, gold, sh, par, drect, ds, dd, flush=True)
    chk(f'{tag} (2) every plane: exactly 2 opposite edges of I, 4 corners of I a golden rectangle, short sides = those edges', good)
    chk(f'{tag} (2) every edge of I lies in exactly one plane (15 x 2 = 30)', all(v == 1 for v in cover.values()))
    trip = [t for t in itertools.combinations(range(15), 3) if all(S(P[a].dot(P[b])) == 0 for a, b in itertools.combinations(t, 2))]
    part = len(trip) == 5 and sorted(x for t in trip for x in t) == list(range(15))
    chk(f'{tag} (3) exactly 5 mutually perpendicular triples, a partition of the 15', part)
    ax = [sp.Matrix([1, 0, 0]), sp.Matrix([0, 1, 0]), sp.Matrix([0, 0, 1])]
    chk(f'{tag} (3) the coordinate planes are one of the triples', any(all(any(parallel(P[x], a) for x in t) for a in ax) for t in trip))
    chk(f'{tag} (4) every plane: exactly 2 edges of D, at right angles to the two I edges, the short sides of a rectangle of 4 D corners, ratio phi^2 (checked above)', good)
    chk(f'{tag} (4) every edge of D lies in exactly one plane', all(v == 1 for v in dcover.values()))
    return P

I = uniq([w for v in cyc([0, 1 / phi, 1 / phi**2]) for w in signs(v)])
D = uniq(signs([1, 1, 1]) + [w for v in cyc([0, 1 / phi, phi]) for w in signs(v)])
# EKP sizes: I rectangle 2/phi^2 x 2/phi; D rectangle 2/phi x 2 phi
P = run(I, D, 'EKP cell', S(4 / phi**4), S(4 / phi**2), S(4 / phi**2), S(4 * phi**2))
# control (a): edge 2, the icosahedron of pacioli.py with the dodecahedron in its dual position (cyclic (0, +-phi, +-1/phi))
I2 = uniq([w for v in cyc([0, 1, phi]) for w in signs(v)])
D2 = uniq(signs([1, 1, 1]) + [w for v in cyc([0, phi, 1 / phi]) for w in signs(v)])
run(I2, D2, 'edge 2', sp.Integer(4), S(4 * phi**2), S(4 / phi**2), S(4 * phi**2))
# control (b): wrong partner (other orientation)
eI, EI = edges(I); Dw = uniq(signs([1, 1, 1]) + [w for v in cyc([0, phi, 1 / phi]) for w in signs(v)])
eDw, EDw = edges(Dw)
hold = sum(1 for n in P if len([1 for i, j in EDw if on(Dw[i], n) and on(Dw[j], n)]) == 2)
chk(f'control (b) negative: with the dodecahedron of the other orientation only {hold} of the 15 planes hold two D edges (< 15)', hold < 15)
# control (c): a plane through O and a corner of I with a generic second direction is not one of the 15 and not a mirror
p = I[0]; n = p.cross(sp.Matrix([1, 2, 3])).applyfunc(S)
chk('control (c) negative: the plane through O, a corner of I and the direction (1, 2, 3) is not among the 15 and not a mirror of I',
    not any(parallel(n, m) for m in P) and not mirror(I, n))
print('FINAL ok' if all(ok) else 'FINAL FAIL')
