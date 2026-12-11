# 7-IV and 7-IV-s: prisms on Reinhardt's type-4 pentagon (right angles at A and C, EA = AB, BC = CD).
# Normal form (a rotation-dilation about A commutes with the quarter-turns): A = 0, C = (1, 0), B = (b1, b2),
# D = C + R(-90)(B - C) = (1 + b2, 1 - b1), E = R(90) B = (-b2, b1); area 1/2 for every B. Convex exactly for
# b2 <= 0, b1 + b2 >= 0, b1 - b2 <= 1 (a triangle). Tiling: the quarter-turns about A and the lattice (1,-1), (1,1).
# Space: the prism of height h, the 4 quarter-turns about the z-axis, lattice (1,-1,0), (1,1,0), (0,0,h).
import sys, itertools
import sympy as sp

b1, b2, h = sp.symbols('b1 b2 h', real=True)
PENT = [(0, 0), (b1, b2), (1, 0), (1 + b2, 1 - b1), (-b2, b1)]
PS = [sp.Matrix([p[0], p[1], 0]) for p in PENT] + [sp.Matrix([p[0], p[1], h]) for p in PENT]
R = sp.Matrix([[0, -1, 0], [1, 0, 0], [0, 0, 1]])
MOTS = [R ** k for k in range(4)]
BASIS = [(1, -1, 0), (1, 1, 0), (0, 0, 'h')]
tri = [(sp.Rational(0), sp.Rational(0)), (sp.Rational(1), sp.Rational(0)), (sp.Rational(1, 2), sp.Rational(-1, 2))]
SAMPLES = []
for i in range(0, 9):
    for j in range(0, 9 - i):
        l1, l2 = sp.Rational(i, 8), sp.Rational(j, 8); l3 = 1 - l1 - l2
        pt = (l1 * tri[0][0] + l2 * tri[1][0] + l3 * tri[2][0], l1 * tri[0][1] + l2 * tri[1][1] + l3 * tri[2][1])
        if pt[0] + pt[1] != 0 and pt[0] - pt[1] != 1: SAMPLES.append(pt)
def ev(e, p): return sp.sympify(e).subs({b1: p[0], b2: p[1], h: 1})
def valid_le(exprs): return all(ev(e, p) <= 0 for e in exprs for p in SAMPLES)
def nonzero_everywhere(n): return all(any(ev(x, p) != 0 for x in n) for p in SAMPLES)
# lateral facets of the pentagon (counter-clockwise): outward normal of edge P_i P_{i+1} is (dy, -dx)
LAT = []
for i in range(5):
    p, q = PENT[i], PENT[(i + 1) % 5]
    n = sp.Matrix([q[1] - p[1], -(q[0] - p[0]), 0])
    LAT.append((n, sp.expand(n.dot(sp.Matrix([p[0], p[1], 0])))))
for n, c in LAT:
    assert valid_le([sp.expand(n.dot(P) - c) for P in PS]), (n, c)
pieces = [[M * p for p in PS] for M in MOTS]
def shift(P, t): return [p + t for p in P]
def latv(X, Y): return sp.Matrix([X + Y, Y - X, 0])
def lean(e): return '(' + sp.sstr(sp.expand(e)).replace('**', '^') + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, '
         'mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1')
def nzterm(N):
    for r in range(3):
        if N[r].is_number and N[r] != 0: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], p) for p in SAMPLES]
        if all(v > 0 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < 0 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
def sepfind(A, B, normals):
    for n in normals:
        for sgn in (1, -1):
            N = [sgn * x for x in n]
            if not nonzero_everywhere(N): continue
            va = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in A]
            vb = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in B]
            for cc in sorted(set(va) | set(vb), key=str):
                if valid_le([x - cc for x in va]) and valid_le([cc - sum(N[r] * p[r] for r in range(3)) for p in B]):
                    return N, cc
    return None
NEAR = [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]
cases = {}
FAIL = []
for k in range(4):
    for kk in range(4):
        normals = [list(MOTS[k] * n) for n, _ in LAT] + [list(MOTS[kk] * n) for n, _ in LAT]
        near = []
        for X, Y in NEAR:
            if k == kk and (X, Y) == (0, 0): continue
            Bp = shift(pieces[kk], latv(X, Y))
            s = sepfind(pieces[k], Bp, normals)
            if s is None:
                ext = [[1, 0, 0], [0, 1, 0], [1, 1, 0], [1, -1, 0]]
                xy = [p for p in pieces[k][:5]] + [p for p in Bp[:5]]
                for p1, p2 in itertools.combinations(xy, 2):
                    d = p2 - p1
                    ext.append([sp.expand(d[1]), sp.expand(-d[0]), 0])
                s = sepfind(pieces[k], Bp, ext)
            if s is None:
                FAIL.append((k, kk, X, Y)); continue
            near.append(((X, Y), s))
        cases[(k, kk)] = near
print('cases', sum(len(v) for v in cases.values()), 'failed', FAIL, file=sys.stderr)

if sys.argv[1:2] == ['lean']:
    assert not FAIL, FAIL
    L = []; w = L.append
    PT = [vec(p) for p in PS]
    w('''module

public import GoldbergRevisited.HeptaCell
public import GoldbergRevisited.HexaHexagon

@[expose] public section

/-!
# Goldberg's 7-IV and 7-IV-s (prisms on Reinhardt's type-4 pentagon): every right prism fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-IV ("pentagonal prism (right or
inclined), type 4; A = C = pi/2, a = b, c = d") and 7-IV-s ("symmetric type 4, 1/2 of pentagonal prism").

**Normal form.** A rotation-dilation about `A` commutes with the quarter-turns, so a type-4 pentagon may be taken with
`A = 0`, `C = (1, 0)`, `B = (b1, b2)`; then `D = (1 + b2, 1 - b1)`, `E = (-b2, b1)` (right angles at `A` and `C`,
`|EA| = |AB|`, `|BC| = |CD|`), area `1/2`. It is convex exactly when `b2 <= 0`, `b1 + b2 >= 0`, `b1 - b2 <= 1`.

* `t4_isTiling`: the right prism of height `h` (`t4 b1 b2 h`), its quarter-turns about the `z`-axis and the lattice
  `(1, -1, 0)`, `(1, 1, 0)`, `(0, 0, h)`: every two pieces are separated by a plane (a layer plane, or the plane of a
  lateral face of one of them; generated and checked by `scripts/gen_t4.py`), and the volume `h/2` (three triangular
  prisms) is a quarter of the covolume `2h`.
* `t4C_fillsSpace`: every type-4 pentagon with `A = 0` and any `C != 0` (the rotation-dilation `C`, `tiles_map`).
* 7-IV-s: the symmetric pentagons are `b1 = 1/2` (mirror `x = 1/2` through `B` and the midpoint of `DE`); the half-turn
  about the line `x = 1/2`, `z = h/2` maps the prism to itself, so every plane through that line halves it
  (`goldberg7IVs_fillsSpace`).
* Inclined prisms are not covered (the quarter-turns do not lift to an inclined column).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeFour

variable (b1 b2 h : ℝ)

/-- the ten corners of the right prism on the type-4 pentagon -/
def t4Pts : Set Space :=
  {''' + ', '.join(PT[:5]) + ',\n    ' + ', '.join(PT[5:]) + '''}

/-- **the right prism on the type-4 pentagon** -/
def t4 : Set Space := convexHull ℝ (t4Pts b1 b2 h)

theorem t4Pts_finite : (t4Pts b1 b2 h).Finite := by unfold t4Pts; exact Set.toFinite _
theorem isCompact_t4 : IsCompact (t4 b1 b2 h) := (t4Pts_finite b1 b2 h).isCompact_convexHull (𝕜 := ℝ)
theorem convex_t4 : Convex ℝ (t4 b1 b2 h) := convex_convexHull ℝ _

/-- the lattice -/
def t4B : Fin 3 → Space := ![!₂[1, -1, 0], !₂[1, 1, 0], !₂[0, 0, h]]

variable {b1 b2 h}
''')
    for k, M in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(str(x) for x in M.row(r)) + ']' for r in range(3))
        w(f'def t4M{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem t4M{k}_ortho : OrthoR t4M{k} := by simp only [OrthoR, t4M{k}]; norm_num')
        w(f'noncomputable def tm{k} : Space ≃ᵃⁱ[ℝ] Space := isoR t4M{k} t4M{k}_ortho 0')
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs
        rs = ', '.join(sp.sstr(img[r]).replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem tm{k}_apply (z : Space) : tm{k} z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [tm{k}, isoR_coord, t4M{k}]')
        w('')
    w('noncomputable def t4Fam : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![tm0, tm1, tm2, tm3]')
    w('''
theorem latR_t4B (x : Fin 3 → ℤ) :
    latR (t4B h) x = !₂[(x 0 : ℝ) + (x 1 : ℝ), -(x 0 : ℝ) + (x 1 : ℝ), h * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, t4B, Fin.sum_univ_three] <;> ring
''')
    def branch(N, c, k, kk, extra, hint=None, nzt=None):
        out = []
        out.append(f'    refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzt or nzterm(N)} {lean(c)} ?_ ?_')
        out.append('    · rintro _ ⟨v, hv, rfl⟩')
        out.append('      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv')
        out.append('      rcases hv with ' + ' | '.join(['rfl'] * 10) + f' <;> rw [inner3] <;> simp [tm{k}_apply] <;> nlinarith [{HINTS}]')
        out.append('    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
        out.append('      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv')
        ex = ''.join(', ' + e for e in extra)
        hs = HINTS + (', ' + hint if hint else '')
        out.append('      rcases hv with ' + ' | '.join(['rfl'] * 10) +
                   f' <;> rw [inner3] <;> simp [tm{kk}_apply, latR_t4B, vadd_eq_add{ex}] <;> nlinarith [{hs}]')
        return out
    for (k, kk), near in cases.items():
        same = k == kk
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem t4_null_{k}_{kk} (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ)'
          + (' (hx : x ≠ 0)' if same else '') + ' :')
        w(f'    volume (tm{k} \'\' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm{kk} \'\' t4 b1 b2 h)) = 0 := by')
        if same:
            w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
        w('  simp only [t4, image_hull, ← convexHull_vadd]')
        disj = ['1 ≤ x 2', 'x 2 ≤ -1', '2 ≤ x 0 + x 1', 'x 0 + x 1 ≤ -2', '2 ≤ -x 0 + x 1', '-x 0 + x 1 ≤ -2']
        for (X, Y), _ in near: disj.append(f'(x 0 = {X} ∧ x 1 = {Y} ∧ x 2 = 0)')
        w('  rcases (by omega : ' + ' ∨\n      '.join(disj) + ') with ' + ' | '.join(['hc'] * len(disj)))
        far = [('(1 : ℝ) ≤ (x 2 : ℝ)', [0, 0, 1], h, 'mul_le_mul_of_nonneg_left hr hh.le'),
               ('(x 2 : ℝ) ≤ -1', [0, 0, -1], 0, 'mul_le_mul_of_nonneg_left hr hh.le'),
               ('(2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ)', [1, 0, 0], 1, None),
               ('(x 0 : ℝ) + (x 1 : ℝ) ≤ -2', [-1, 0, 0], 1, None),
               ('(2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ)', [0, 1, 0], 1, None),
               ('-(x 0 : ℝ) + (x 1 : ℝ) ≤ -2', [0, -1, 0], 1, None)]
        for stmt, N, c, hint in far:
            w(f'  · have hr : {stmt} := by exact_mod_cast hc')
            L.extend(branch([sp.Integer(x) for x in N], sp.sympify(c), k, kk, [], hint))
        for (X, Y), (N, c) in near:
            w('  · obtain ⟨h0, h1, h2⟩ := hc')
            w(f'    have r0 : (x 0 : ℝ) = ({X} : ℝ) := by exact_mod_cast h0')
            w(f'    have r1 : (x 1 : ℝ) = ({Y} : ℝ) := by exact_mod_cast h1')
            w(f'    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2')
            L.extend(branch(N, c, k, kk, ['r0', 'r1', 'r2']))
        w('')
    open(sys.argv[2], 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), file=sys.stderr)

if sys.argv[1:2] == ['diag']:
    k, kk, X, Y = [int(a) for a in sys.argv[2:6]]
    A = pieces[k]; Bp = shift(pieces[kk], latv(X, Y))
    cands = [list(MOTS[k] * n) for n, _ in LAT] + [list(MOTS[kk] * n) for n, _ in LAT] + [[1, 0, 0], [0, 1, 0], [1, 1, 0], [1, -1, 0]]
    xy = A[:5] + Bp[:5]
    for p1, p2 in itertools.combinations(xy, 2):
        d = p2 - p1; cands.append([sp.expand(d[1]), sp.expand(-d[0]), 0])
    table = {}
    for p in SAMPLES:
        ok = []
        for ci, n in enumerate(cands):
            for sgn in (1, -1):
                N = [sgn * sp.sympify(x) for x in n]
                va = [ev(sum(N[r] * q[r] for r in range(3)), p) for q in A]
                vb = [ev(sum(N[r] * q[r] for r in range(3)), p) for q in Bp]
                if any(ev(x, p) != 0 for x in N) and max(va) <= min(vb): ok.append((ci, sgn))
        table[p] = ok
    allc = set.intersection(*[set(v) for v in table.values()])
    print('common', allc)
    from collections import Counter
    cnt = Counter(c for v in table.values() for c in v)
    for c, m in cnt.most_common(6):
        n = cands[c[0]]
        miss = [p for p in SAMPLES if c not in table[p]]
        print(c, [c[1] * sp.sympify(x) for x in n], 'valid at', m, '/', len(SAMPLES), 'missing e.g.', miss[:4])
