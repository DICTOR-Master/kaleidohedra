# 7-XIV (augmented diamond-seven) and 7-XXVI: generator of lean/Hepta7XIV.lean.
# The diamond-seven tiling (gen_ds.py: 4 motions, lattice basis b) has every copy cut by a plane y = l (l = the y part of
# its translation) and every motion fixes the y-direction. Inserting a slab of width g along every plane y = l gives the
# augmented tiling: copy k becomes A_k AUG + t_k + g l_k e_y, the lattice vector v becomes v + g v_y e_y.
# For every pair of copies and every lattice vector the script finds a separating plane whose normal does not depend on g
# and whose offset is affine in g, valid for every g >= 0 (checked exactly: at g = 0 and on the slopes). Far vectors are
# separated by a coordinate plane. Lean then proves every inequality by linarith from the facets of AUG.
import itertools, sys
from fractions import Fraction as F

# affine values a + b g as pairs
def A(a, b=0): return (F(a), F(b))
def aadd(p, q): return (p[0] + q[0], p[1] + q[1])
def asc(c, p): return (c * p[0], c * p[1])
h = F(1, 2)
AUG = [(A(-1), A(0, -h), A(0)), (A(1), A(0, -h), A(0)), (A(-1), A(0, h), A(0)), (A(1), A(0, h), A(0)),
       (A(0), A(h, h), A(0)), (A(0), A(-h, -h), A(0)), (A(0), A(1, h), A(1)), (A(0), A(-1, -h), A(1))]
mots = [(((1,0,0),(0,1,0),(0,0,1)),(0,0,0)), (((1,0,0),(0,1,0),(0,0,-1)),(1,1,1)),
        (((0,0,-1),(0,1,0),(1,0,0)),(2,1,0)), (((0,0,1),(0,1,0),(-1,0,0)),(0,1,0))]
basis = [(-1,-1,1),(-2,0,0),(-1,-1,-1)]

def at(p, g): return tuple(c[0] + c[1] * g for c in p)
def dot(n, p): return sum(F(a) * b for a, b in zip(n, p))
def adot(n, p):  # n numeric, p affine
    r = A(0)
    for a, c in zip(n, p): r = aadd(r, asc(F(a), c))
    return r
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def normalize(n):
    from math import gcd
    den = 1
    for x in n: den = den * x.denominator // gcd(den, x.denominator)
    m = [int(x * den) for x in n]
    gg = 0
    for x in m: gg = gcd(gg, abs(x))
    return tuple(x // gg for x in m)

# facets of AUG at g = 1, offsets affine in g
P1 = [at(p, 1) for p in AUG]
facets = []
for i, j, k in itertools.combinations(range(8), 3):
    n = cross(sub(P1[j], P1[i]), sub(P1[k], P1[i]))
    if not any(n): continue
    vals = [dot(n, q) for q in P1]; l = dot(n, P1[i])
    if all(v <= l for v in vals): pass
    elif all(v >= l for v in vals): n = tuple(-x for x in n)
    else: continue
    n = normalize(n)
    c = adot(n, AUG[i])
    if any(f[0] == n for f in facets): continue
    facets.append((n, c))
# validity for every g >= 0: for all corners, value <= c at g = 0 and slope <= slope of c
for n, c in facets:
    for p in AUG:
        v = adot(n, p)
        assert v[0] <= c[0] and v[1] <= c[1], (n, c, p)
print('facets', len(facets), facets, file=sys.stderr)

def matvec(M, p): return tuple(sum(F(M[r][s]) * p[s] for s in range(3)) for r in range(3))
def amatvec(M, p):
    return tuple(aadd(aadd(asc(F(M[r][0]), p[0]), asc(F(M[r][1]), p[1])), asc(F(M[r][2]), p[2])) for r in range(3))
def piece(k):
    M, t = mots[k]
    l = t[1]
    return [tuple(aadd(c, A(t[r], l if r == 1 else 0)) for r, c in enumerate(amatvec(M, p))) for p in AUG]
def transpose(M): return tuple(tuple(M[s][r] for s in range(3)) for r in range(3))
pieces = [piece(k) for k in range(4)]
def latv(x):  # (X, Y, Z) integers -> affine vector (X, (1+g) Y, Z)
    X, Y, Z = x
    return (A(X), A(Y, Y), A(Z))
def shift(P, v): return [tuple(aadd(c, d) for c, d in zip(p, v)) for p in P]

def sep(PA, PB, normals):
    """an affine c with n.p <= c on PA and >= c on PB for all g >= 0 (sufficient test)"""
    for n in normals:
        a = [adot(n, p) for p in PA]; b = [adot(n, p) for p in PB]
        c = (max(x[0] for x in a), max(x[1] for x in a))
        if all(y[0] >= c[0] and y[1] >= c[1] for y in b): return n, c
        c = (min(y[0] for y in b), min(y[1] for y in b))
        if all(x[0] <= c[0] and x[1] <= c[1] for x in a): return n, c
    return None

def box(P, r):
    lo = (min(p[r][0] for p in P), min(p[r][1] for p in P)); hi = (max(p[r][0] for p in P), max(p[r][1] for p in P))
    return lo, hi

def ceil(q): return -((-q.numerator) // q.denominator)
cases = {}
for k in range(4):
    for kk in range(4):
        PA, PB = pieces[k], pieces[kk]
        nA = [matvec(mots[k][0], n) for n, _ in facets]; nB = [tuple(-x for x in matvec(mots[kk][0], n)) for n, _ in facets]
        axes = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
        normals = axes + nA + nB
        # far thresholds: translate PB by (X, (1+g)Y, Z)
        thr = {}
        for r in range(3):
            (loA, hiA), (loB, hiB) = box(PA, r), box(PB, r)
            if r == 1:
                up = max(hiA[0] - loB[0], hiA[1] - loB[1]); dn = max(hiB[0] - loA[0], hiB[1] - loA[1])
            else:
                assert loA[1] == hiA[1] == loB[1] == hiB[1] == 0
                up = hiA[0] - loB[0]; dn = hiB[0] - loA[0]
            thr[r] = (ceil(up), ceil(dn))   # Y >= up separates by e, Y <= -dn separates by -e
        near = []
        for X in range(-thr[0][1] + 1, thr[0][0]):
            for Y in range(-thr[1][1] + 1, thr[1][0]):
                for Z in range(-thr[2][1] + 1, thr[2][0]):
                    if (Y - Z) % 2 or (X - Y) % 2: continue
                    if k == kk and (X, Y, Z) == (0, 0, 0): continue
                    s = sep(PA, shift(PB, latv((X, Y, Z))), normals)
                    if s is None:
                        print('NO PLANE', k, kk, (X, Y, Z), file=sys.stderr); sys.exit(1)
                    near.append(((X, Y, Z), s))
        cases[(k, kk)] = (thr, near)
print('cases', {key: len(v[1]) for key, v in cases.items()}, file=sys.stderr)
import pickle
pickle.dump(dict(facets=facets, mots=mots, basis=basis, pieces=pieces, cases=cases, AUG=AUG),
            open(sys.argv[1] if len(sys.argv) > 1 else '/tmp/aug.pkl', 'wb'))

# ---------------------------------------------------------------- Lean output
def fr(q):
    q = F(q)
    if q.denominator == 1: return f"({q.numerator} : ℝ)"
    return f"(({q.numerator} : ℝ) / {q.denominator})"
def aff(c):
    c0, c1 = F(c[0]), F(c[1])
    if c1 == 0: return fr(c0)
    if c0 == 0: return f"{fr(c1)} * g"
    return f"({fr(c0)} + {fr(c1)} * g)"
PT = ['!₂[-1, -(g / 2), 0]', '!₂[1, -(g / 2), 0]', '!₂[-1, g / 2, 0]', '!₂[1, g / 2, 0]', '!₂[0, (1 + g) / 2, 0]',
      '!₂[0, -((1 + g) / 2), 0]', '!₂[0, 1 + g / 2, 1]', '!₂[0, -(1 + g / 2), 1]']
PTC = [('(-1 : ℝ)', '(-(g / 2))', '(0 : ℝ)'), ('(1 : ℝ)', '(-(g / 2))', '(0 : ℝ)'), ('(-1 : ℝ)', '(g / 2)', '(0 : ℝ)'),
       ('(1 : ℝ)', '(g / 2)', '(0 : ℝ)'), ('(0 : ℝ)', '((1 + g) / 2)', '(0 : ℝ)'), ('(0 : ℝ)', '(-((1 + g) / 2))', '(0 : ℝ)'),
       ('(0 : ℝ)', '(1 + g / 2)', '(1 : ℝ)'), ('(0 : ℝ)', '(-(1 + g / 2))', '(1 : ℝ)')]
for p, q in zip(AUG, [(F(-1), F(0), F(-1, 2), F(0)),]): pass
L = []
w = L.append
fac = facets
nf = len(fac)
FN = ', '.join(f'f{i+1}' for i in range(nf))
def matname(k): return f'augM{k}'
def rowexpr(M, t, l, r, var):
    terms = []
    for s in range(3):
        m = M[r][s]
        if m == 1: terms.append(f'{var} {s}')
        elif m == -1: terms.append(f'-{var} {s}')
        elif m != 0: terms.append(f'{m} * {var} {s}')
    e = ' + '.join(terms).replace('+ -', '- ')
    if t[r]: e += f' + {t[r]}'
    if r == 1 and l: e += f' + {l} * g'
    return e

w('''module

public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XIV (augmented diamond-seven) and 7-XXVI: every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XIV ("1/4 of double rhombic
dodecahedron", F18, 13 edges) and 7-XXVI ("1/2 of 7-XIV"). The augmented diamond-seven `augDS g` (`g >= 0`) is the
diamond-seven of `Hepta7XIV0.lean` (corners `(±1, 0, 0)`, `(0, ±1/2, 0)`, `(0, ±1, 1)`) with its halves `y <= 0` and
`y >= 0` moved apart by `g` and the triangular prism of length `g` inserted between them: eight corners, seven faces.

* `augDS_isTiling`: four copies tile with the lattice `(-1, -1 - g, 1)`, `(-2, 0, 0)`, `(-1, -1 - g, -1)`. In the
  diamond-seven tiling (`Hepta7XIV0.lean`) every copy is cut by a plane `y = l` and every motion fixes the
  `y`-direction; inserting a slab of width `g` along every such plane moves copy `k` by `g l_k` and stretches the lattice
  along `y` by `1 + g`. Every two pieces are separated by a plane whose normal does not depend on `g` (a coordinate
  plane for far lattice vectors; for the near ones the plane is listed, generated and checked by
  `scripts/gen_aug.py`), and the volume `1 + g` (five tetrahedra) is a quarter of the covolume `4 (1 + g)`.
* `augHalf_fillsSpace`: the half-turn about the `z`-axis maps `augDS g` to itself, so every plane through the axis
  halves it into space-fillers: 7-XXVI (`goldberg7XXVI`, the planes `x + t y = 0`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Augmented

variable (g : ℝ)

/-- the eight corners of the augmented diamond-seven -/
def augPts : Set Space :=
  {''' + ', '.join(PT[:4]) + ',\n    ' + ', '.join(PT[4:]) + '''}

/-- **the augmented diamond-seven** (Goldberg's 7-XIV; `g = 0` is the diamond-seven 7-XIV-0) -/
def augDS : Set Space := convexHull ℝ (augPts g)

theorem augPts_finite : (augPts g).Finite := by unfold augPts; exact Set.toFinite _

theorem isCompact_augDS : IsCompact (augDS g) := (augPts_finite g).isCompact_convexHull (𝕜 := ℝ)

theorem convex_augDS : Convex ℝ (augDS g) := convex_convexHull ℝ _

variable {g}
''')
# facet lemma
hyps = []
for i, (a, b, c) in enumerate(PTC):
    hyps.append(f'n₀ * {a} + n₁ * {b} + n₂ * {c} ≤ c')
w('/-- **the seven half-spaces holding the augmented diamond-seven** -/')
w('theorem augDS_ineq (hg : 0 ≤ g) : ∀ z ∈ augDS g,')
concl = []
for n, c in fac:
    concl.append(f'{n[0]} * z 0 + {n[1]} * z 1 + {n[2]} * z 2 ≤ {aff(c)}')
w('    ' + ' ∧\n    '.join(concl) + ' := by')
w('  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ augPts g, inner ℝ N v ≤ c) → ∀ z ∈ augDS g, inner ℝ N z ≤ c :=')
w('    fun N c h => hull_inner_le h')
w('  have pts : ∀ (n₀ n₁ n₂ c : ℝ), ' + ' → '.join(hyps) + ' → ∀ z ∈ augDS g, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by')
w('    intro n₀ n₁ n₂ c ' + ' '.join(f'h{i+1}' for i in range(8)) + ' z hz')
w('    have := key !₂[n₀, n₁, n₂] c ?_ z hz')
w('    · simpa [inner3] using this')
w('    intro v hv')
w('    simp only [augPts, mem_insert_iff, mem_singleton_iff] at hv')
w('    rcases hv with ' + ' | '.join(['rfl'] * 8) + ' <;> simp [inner3] <;> linarith')
w('  intro z hz')
for i, (n, c) in enumerate(fac):
    w(f'  have f{i+1} := pts ({n[0]}) ({n[1]}) ({n[2]}) {aff(c)} ' + ' '.join(['(by linarith)'] * 8) + ' z hz')
w('  exact ⟨' + ', '.join(['by linarith'] * nf) + '⟩')
w('')
# motions
for k, (M, t) in enumerate(mots):
    l = t[1]
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in M)
    w(f'def {matname(k)} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
    w(f'theorem {matname(k)}_ortho : OrthoR {matname(k)} := by simp only [OrthoR, {matname(k)}]; norm_num')
    tv = f'!₂[{t[0]}, {t[1]} + {l} * g, {t[2]}]'
    w(f'/-- copy {k} of the augmented tiling -/')
    w(f'noncomputable def am{k} (g : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR {matname(k)} {matname(k)}_ortho {tv}')
    rs = ', '.join(rowexpr(M, t, l, r, 'z') for r in range(3))
    w(f'theorem am{k}_apply (z : Space) : am{k} g z = !₂[{rs}] := by')
    w(f'  ext i; fin_cases i <;> simp [am{k}, isoR_coord, {matname(k)}] <;> ring')
    w('')
w('variable (g)')
w('/-- the lattice: the diamond-seven lattice stretched along `y` by `1 + g` -/')
bb = ', '.join(f'!₂[{b[0]}, {b[1]} + {b[1]} * g, {b[2]}]' for b in basis)
w(f'def augB : Fin 3 → Space := ![{bb}]')
w('noncomputable def augFam : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![am0 g, am1 g, am2 g, am3 g]')
w('variable {g}')
w('')
# latR: X = sum x_i b_i0 etc.
def comb(r):
    terms = []
    for i in range(3):
        cf = basis[i][r]
        if cf == 0: continue
        terms.append(f'{cf} * (x {i} : ℝ)')
    return ' + '.join(terms).replace('+ -', '- ')
w('theorem latR_augB (x : Fin 3 → ℤ) :')
w(f'    latR (augB g) x = !₂[{comb(0)}, (1 + g) * ({comb(1)}), {comb(2)}] := by')
w('  ext i; fin_cases i <;> simp [latR, augB, Fin.sum_univ_three] <;> ring')
w('')
w('''theorem nz3' {n₀ n₁ n₂ : ℝ} (h : n₀ ≠ 0 ∨ n₁ ≠ 0 ∨ n₂ ≠ 0) : (!₂[n₀, n₁, n₂] : Space) ≠ 0 := by
  rcases h with h | h | h
  · exact ne_zero_of_coord 0 (by simpa using h)
  · exact ne_zero_of_coord 1 (by simpa using h)
  · exact ne_zero_of_coord 2 (by simpa using h)
''')
def icomb(r):
    terms = []
    for i in range(3):
        cf = basis[i][r]
        if cf == 0: continue
        terms.append(f'{cf} * x {i}')
    return ' + '.join(terms).replace('+ -', '- ')
def branch(N, c, k, kk, extra, hint=None):
    out = []
    out.append(f'    refine null_of_sides (N := !₂[{N[0]}, {N[1]}, {N[2]}]) (c := {aff(c)}) (nz3\' (by norm_num)) ?_ ?_')
    out.append('    · rintro _ ⟨w, hw, rfl⟩')
    out.append(f'      obtain ⟨{FN}⟩ := augDS_ineq hg w hw')
    out.append(f'      simp [inner3, am{k}_apply] <;> linarith')
    out.append('    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩')
    out.append(f'      obtain ⟨{FN}⟩ := augDS_ineq hg w hw')
    ex = ''.join(', ' + e for e in extra)
    tac = f'nlinarith [{hint}]' if hint else 'linarith'
    out.append(f'      simp [inner3, am{kk}_apply, latR_augB, vadd_eq_add{ex}] <;> {tac}')
    return out
for (k, kk), (thr, near) in cases.items():
    PA, PB = pieces[k], pieces[kk]
    same = k == kk
    w(f'theorem aug_null_{k}_{kk} (hg : 0 ≤ g) (x : Fin 3 → ℤ)' + (' (hx : x ≠ 0)' if same else '') + ' :')
    w(f'    volume (am{k} g \'\' augDS g ∩ (latR (augB g) x +ᵥ am{kk} g \'\' augDS g)) = 0 := by')
    if same:
        w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
    disj = []
    for r in range(3):
        up, dn = thr[r]
        disj.append(f'{up} ≤ {icomb(r)}'); disj.append(f'{icomb(r)} ≤ {-dn}')
    for (X, Y, Z), _ in near:
        x0 = (Z - Y) // 2; x2 = (-Y - Z) // 2; x1 = (Y - X) // 2
        disj.append(f'(x 0 = {x0} ∧ x 1 = {x1} ∧ x 2 = {x2})')
    w('  rcases (by omega : ' + ' ∨\n      '.join(disj) + ') with ' + ' | '.join(['h'] * len(disj)))
    for r in range(3):
        (loA, hiA), (loB, hiB) = box(PA, r), box(PB, r)
        up, dn = thr[r]
        e = [0, 0, 0]; e[r] = 1; me = [0, 0, 0]; me[r] = -1
        for sgn in (1, -1):
            w('  · have hr : ' + (f'({up} : ℝ) ≤ {comb(r)}' if sgn == 1 else f'{comb(r)} ≤ ({-dn} : ℝ)') + ' := by exact_mod_cast h')
            hint = None
            if r == 1: hint = 'mul_le_mul_of_nonneg_left hr hg'
            if sgn == 1:
                L.extend(branch(e, hiA, k, kk, [], hint))
            else:
                L.extend(branch(me, (-loA[0], -loA[1]), k, kk, [], hint))
    for (X, Y, Z), (N, c) in near:
        x0 = (Z - Y) // 2; x2 = (-Y - Z) // 2; x1 = (Y - X) // 2
        w('  · obtain ⟨h0, h1, h2⟩ := h')
        w(f'    have r0 : (x 0 : ℝ) = ({x0} : ℝ) := by exact_mod_cast h0')
        w(f'    have r1 : (x 1 : ℝ) = ({x1} : ℝ) := by exact_mod_cast h1')
        w(f'    have r2 : (x 2 : ℝ) = ({x2} : ℝ) := by exact_mod_cast h2')
        L.extend(branch(N, c, k, kk, ['r0', 'r1', 'r2']))
    w('')
open(sys.argv[2] if len(sys.argv) > 2 else '/tmp/Hepta7XIV.part1.lean', 'w').write('\n'.join(L) + '\n')
print('lines', len(L), file=sys.stderr)
