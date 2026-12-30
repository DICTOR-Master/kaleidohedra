"""T1 tie, 8-XXX columns along another axis (30 Dec 2026). The faces of every copy in the strip tiling (and in the column
tiling) have normals among the lines N = {x} u {the three hexagon-side normals in the (y, z) plane} u {(m, 0, 1), (m, 0, -1)}
(the motions are diagonal sign changes and translations; m = -4 z9 / L > 0 is the tent slope). A regular hexagonal prism Z
made of copies has three lateral normal lines, pairwise at 60 degrees, all perpendicular to its axis, and each lateral face
(an unbounded strip) is covered by faces of copies in its plane, so each of the three lines is in N. This script lists, exactly
and for every m > 0, all triples of lines of N that are coplanar and pairwise at 60 degrees. Expected: the hexagon normals
(axis x), and {x, (m,0,1), (m,0,-1)} at m = 1/sqrt3 only (axis y). With Claude (Anthropic)."""
import itertools, sympy as sp
m = sp.symbols('m', positive=True); s3 = sp.sqrt(3)
N = {'x': sp.Matrix([1, 0, 0]), 'hex y': sp.Matrix([0, 1, 0]), 'hex leg+': sp.Matrix([0, sp.Rational(1, 2), s3 / 2]),
     'hex leg-': sp.Matrix([0, sp.Rational(1, 2), -s3 / 2]), 'tent+': sp.Matrix([m, 0, 1]), 'tent-': sp.Matrix([m, 0, -1])}
def c2(u, v): return sp.simplify(u.dot(v) ** 2 / (u.dot(u) * v.dot(v)))
def triples(N):
  found = []
  for a, b, c in itertools.combinations(N, 3):
      eqs = [sp.Eq(N[a].row_join(N[b]).row_join(N[c]).det(), 0)] + [sp.Eq(c2(N[p], N[q]), sp.Rational(1, 4)) for p, q in ((a, b), (b, c), (a, c))]
      eqs = [e for e in eqs if e is not sp.true]
      if any(e is sp.false for e in eqs): continue
      if not eqs: found.append((a, b, c, 'every m')); continue
      sol = sp.solve(eqs, m, dict=True)
      for so in sol: found.append((a, b, c, f'm = {so[m]}'))
  return found
found = triples(N)
for f in found: print('   coplanar, pairwise 60 degrees:', f)
ok = sorted(found) == sorted([('hex y', 'hex leg+', 'hex leg-', 'every m'), ('x', 'tent+', 'tent-', f'm = {s3 / 3}')])
# control that must fail: one extra face normal along z (no copy has one) must create a new triple (z, tent+, tent-) at m = sqrt3
N2 = dict(N); N2['z (control)'] = sp.Matrix([0, 0, 1]); extra = [t for t in triples(N2) if t not in found]
print('   CONTROL with a z face normal added, new triples (must be non-empty):', extra)
ok = ok and bool(extra)
print('FINAL ok' if ok else 'FINAL FAIL: unexpected triples')
