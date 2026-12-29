"""8-XXVII drawing invariants (30 Dec 2026). Purpose: decide which reading of Goldberg's row 341-1(10) his figure (1981, p. 333) can
show, by statements that hold in every parallel view and for every member, so that no fit can be bought with free parameters.
(1) His figure shows five edges of the piece drawn parallel (vertical, parallel to the drawn lateral edges of the dashed prism) on
five different lines. In any parallel view (orthographic or oblique) with view direction v, edges project parallel iff their 3D
directions lie in one plane containing v, and two such edges fall on one image line iff they lie in one plane parallel to it. For
each reading: over every plane spanned by two edge directions, the most edges in it on distinct parallel planes (= distinct
parallel image lines). Reading (a) = Part IV's Lean goldberg8XXVII (1/6 of the regular truncated octahedron, gen_lean_to.py);
reading (b) = Part V's V27 (gen_p5_tri.py: Part III's 7-XXIX cut by the regular hexagonal prism), in the frame of pinunions9.py
(an affine image of space: parallelism and coplanarity are kept). (2) Reading (b)'s vertical edges as fractions of the prism
height, for f across its range. Exact (Fractions). Run on the compute host from this folder. With Claude (Anthropic)."""
import os, itertools
from fractions import Fraction as Fr
ST = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
def ns_exec(path, stop):
    G = {'__file__': path, '__name__': 'ns'}; s = open(path).read(); exec(s[:s.index(stop)], G); return G
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def edges(V, F):
    Fl = [set(fc) for fc in F]
    return [(a, b) for a, b in itertools.combinations(V, 2) if sum(a in fc and b in fc for fc in Fl) >= 2]
def best(E):
    D = [tuple(b[i] - a[i] for i in range(3)) for a, b in E]; top = (0, None)
    for i, j in itertools.combinations(range(len(E)), 2):
        n = cross(D[i], D[j])
        if n == (0, 0, 0): continue
        ins = [k for k in range(len(E)) if dot(n, D[k]) == 0]
        lines = {dot(n, E[k][0]) for k in ins}
        if len(lines) > top[0]: top = (len(lines), n, len(ins))
    return top
G = ns_exec(ST + '/2026-12-23-goldberg-part5-enneahedra/scripts/pinunions9.py', 'allok = True\ndef target')
hexH = [((Fr(1), Fr(1, 2), Fr(0)), Fr(1, 2)), ((Fr(-1, 2), Fr(1, 2), Fr(0)), Fr(1, 2)), ((Fr(-1, 2), Fr(-1), Fr(0)), Fr(1, 2))]
for f in (Fr(1, 10), Fr(1, 6), Fr(1, 4), Fr(3, 10)):
    pcs, _ = G['tri_cluster'](f, Fr(0)); P = pcs[0]; H = G['hullH'](sorted(set(P))) + hexH; V = G['polyF'](H); F = G['faces'](V, H)
    E = edges(V, F); b = best(E)   # frame coordinates are an affine image of space: parallelism and coplanarity are kept
    print(f'(b) V27 f = {f}: {len(E)} edges; most parallel image lines in one view: {b[0]} (plane normal {b[1]}, {b[2]} edges)')
X = ns_exec(ST + '/2026-12-14-goldberg-part4-octahedra/scripts/exact_parts.py', 'h = Fr(1, 2)')
TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
cone_H = lambda forms: [(tuple(-x for x in f), 0) for f in forms]
planes = [(-3, -1, -2), (-2, -3, 1), (1, -2, 3)]
for sg in itertools.product((1, -1), repeat=3):
    C = [tuple(s * x for x in n) for s, n in zip(sg, planes)]; Hh = TO + cone_H(C); V = X['polytope'](Hh)
    if len(V) >= 4 and X['volume'](V, X['faces'](V, Hh)) > 0:
        F = X['faces'](V, Hh); E = edges(V, F); b = best(E)
        print(f'(a) TO sixth {X["signature"](V, F)} vol {X["volume"](V, F)}: {len(E)} edges; most parallel image lines in one view: {b[0]} (plane normal {b[1]}, {b[2]} edges)')
        A_OK = b[0] < 5; print('(a) can show five parallel edges on distinct lines in some parallel view:', not A_OK)
        break
# (2) the vertical edges of the hexagonal sixth (reading b) as fractions of the prism height (ratio of parallel segments: kept by every
# parallel view and every stretch along the axis), for f across the whole 341-1(10) range; Goldberg's drawn verticals for comparison
print("(b) vertical edges / prism lateral edge, by f (Goldberg's figure, page px at 400 dpi over the drawn lateral edge 398 px:"
      " 0.118 0.163 0.173 0.495 0.548)")
ok = True
for k in range(1, 34):
    f = Fr(k, 100)
    pcs, _ = G['tri_cluster'](f, Fr(0)); P = pcs[0]; H = G['hullH'](sorted(set(P))) + hexH
    V = G['polyF'](H); F = G['faces'](V, H); s = G['sig'](V, H)
    if s.split()[-1] != '341-1(10)': print(f'  f = {f}: {s} (not 8-XXVII)'); continue
    vert = sorted(abs(a[2] - b[2]) / 2 for a, b in edges(V, F) if a[0] == b[0] and a[1] == b[1])
    ok &= len(vert) == 5 and vert[3] == Fr(1, 2) and vert[2] + vert[4] == 1 and vert[0] == vert[1] and vert[4] > Fr(67, 100)
    print(f'  f = {f}: verticals ' + ' '.join(f'{float(x):.3f}' for x in vert) + f'  (medium + long = {vert[2] + vert[4]})')
print('every member: five verticals s, s, m, 1/2, 1 - m with the longest > 0.67:', ok)
print('FINAL ok' if ok and A_OK else 'FINAL FAIL')
