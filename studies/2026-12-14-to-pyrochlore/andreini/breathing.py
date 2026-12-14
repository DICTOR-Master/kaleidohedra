"""Breathing ratio of every diamond split of the 28 uniform honeycombs (DICTO 14 Dec 2026: "yes make it so"; with Claude (Anthropic)).
In a uniform honeycomb a shared face is perpendicular to the line joining the two cell centres and its centre lies on that line, so
the face centres round a cell are at the cell's centre-to-face distance d along its 4 tetrahedral link directions: a regular
tetrahedron of edge proportional to d. Breathing ratio of a split = d(cell A)/d(cell B) for the shared face kind (1 = uniform
pyrochlore). Exact (sympy, sqrt 2): d from standard exact coordinates, normalised by edge length; face kind checked by the number of
corners on the supporting plane. Control: the truncated-octet values found directly from its cells (tt_to_net geometry) must agree
(TO-TT hexagons 2, CO-TT triangles 4/5)."""
import itertools, sympy as sp
r2 = sp.sqrt(2)
def signs(p): return {tuple(s * x for s, x in zip(sg, p)) for sg in itertools.product((1, -1), repeat=3)}
def allperm(ps): return {q for p in ps for q in itertools.permutations(p)}
def evensign(p): return {q for q in signs(p) if sum(1 for x in q if x < 0) % 2 == 0}
P = {
 'T': {(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)},
 'O': allperm(signs((1, 0, 0))), 'CO': allperm(signs((1, 1, 0))), 'TO': allperm(signs((0, 1, 2))),
 'TT': allperm(evensign((3, 1, 1))), 'tC': allperm(signs((r2 - 1, 1, 1))), 'rCO': allperm(signs((1, 1, 1 + r2))),
 'tCO': allperm(signs((1, 1 + r2, 1 + 2 * r2))),
}
def edge(V):
    V = list(V); return min(sp.sqrt(sp.nsimplify(sum((a[i] - b[i])**2 for i in range(3)))) for a, b in itertools.combinations(V, 2))
E = {k: sp.simplify(edge(V)) for k, V in P.items()}
def dist(k, gon):
    """centre-to-face distance (edge 1) for a face of `gon` corners normal to a body diagonal (either sign)"""
    out = set()
    for n in itertools.product((1, -1), repeat=3):
        vals = [sp.simplify(sum(v[i] * n[i] for i in range(3))) for v in P[k]]
        m = max(vals, key=lambda x: float(x))                     # float only to pick the candidate; confirmed exactly below
        assert all(sp.simplify(m - x).is_nonnegative for x in vals), (k, n)
        on = sum(1 for x in vals if sp.simplify(x - m) == 0)
        if on == gon: out.add(sp.simplify(m / sp.sqrt(3) / E[k]))
    assert len(out) == 1, (k, gon, out); return out.pop()
SPLITS = [('G28 bitruncated cubic (Kelvin)', 'TO', 'TO', 6), ('G27 omnitruncated cubic', 'tCO', 'tCO', 6),
          ('G7 rectified cubic', 'CO', 'O', 3), ('G8 truncated cubic', 'tC', 'O', 3), ('G9 cantellated cubic', 'rCO', 'CO', 3),
          ('G25 cantitruncated cubic', 'tCO', 'TO', 6), ('G20 runcitruncated cubic', 'tC', 'rCO', 3), ('G1 octet', 'O', 'T', 3),
          ('G10 truncated octet', 'TO', 'TT', 6), ('G10 truncated octet', 'TT', 'CO', 3), ('G5 runcic cubic', 'rCO', 'T', 3),
          ('G21 runcicantic cubic', 'tCO', 'TT', 6), ('G21 runcicantic cubic', 'tC', 'TT', 3), ('G6 quarter cubic', 'TT', 'T', 3),
          ('G6 quarter cubic', 'TT', 'TT', 6)]
ok = True
for name, a, b, g in SPLITS:
    da, db = dist(a, g), dist(b, g); r = sp.radsimp(sp.nsimplify(sp.simplify(da / db)))
    if r < 1: r = sp.radsimp(1 / r); a, b = b, a
    print(f'{name:32s} {a:>3s}-{b:<3s} {"hexagons" if g == 6 else "triangles":9s} ratio {str(r):18s} = {float(r):.4f}  {"uniform" if r == 1 else "breathing"}')
    ok &= (r == 1) == (a == b)
ctl = sp.simplify(dist('TO', 6) / dist('TT', 6)) == 2 and sp.simplify(dist('CO', 3) / dist('TT', 3)) == sp.Rational(4, 5)
print('rule: uniform exactly when the two cells are the same kind:', ok, '; control (truncated octet direct: 2, 4/5):', ctl)
print('FINAL ok' if ok and ctl else 'FINAL FAIL')
