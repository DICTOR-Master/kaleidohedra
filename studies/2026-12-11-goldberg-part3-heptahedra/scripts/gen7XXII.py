# writes Hepta7XXII.lean: 7-XXII for every t, as TO ∩ (90-degree wedge) split by 8 symmetries of TO
import re, sys
tocert = open(sys.argv[1]).read(); OUT = sys.argv[2]
M = [[[1,0,0],[0,1,0],[0,0,1]], [[0,-1,0],[1,0,0],[0,0,1]], [[-1,0,0],[0,-1,0],[0,0,1]], [[0,1,0],[-1,0,0],[0,0,1]],
     [[0,-1,0],[-1,0,0],[0,0,-1]], [[-1,0,0],[0,1,0],[0,0,-1]], [[0,1,0],[1,0,0],[0,0,-1]], [[1,0,0],[0,-1,0],[0,0,-1]]]
T = lambda A: [[A[j][i] for j in range(3)] for i in range(3)]
inv = [M.index(T(A)) for A in M]
# vectors linear in t: each coordinate (const, tcoef)
def mv(A, v): return tuple((sum(A[i][j]*v[j][0] for j in range(3)), sum(A[i][j]*v[j][1] for j in range(3))) for i in range(3))
def neg(v): return tuple((-a, -b) for a, b in v)
G0 = [((0,0),(0,0),(1,0)), ((0,-1),(1,0),(0,0)), ((1,0),(0,1),(0,0))]   # e_z, -nU = (-t, 1, 0), nV = (1, t, 0)
def lean_vec(v):
    def c(a, b):
        s = []
        if a: s.append(str(a))
        if b: s.append(('t' if b == 1 else '-t' if b == -1 else f'{b} * t'))
        if not s: return '0'
        return ' + '.join(s).replace('+ -', '- ')
    return '!₂[' + ', '.join(c(a, b) for a, b in v) + ']'
def row_expr(r, z):
    j = [k for k in range(3) if r[k]][0]
    return (f'{z} {j}' if r[j] == 1 else f'-{z} {j}') if z == 'z' else (z[j] if r[j] == 1 else f'-{z[j]}')
names = [f'w22m{k}' for k in range(8)]
cor = re.findall(r'!\[([^\]]*)\]', [l for l in tocert.split('\n\n') if l.startswith('def toCorners')][0].split(':=', 1)[1])
L = []
L.append('''module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XXII (1/8 of the truncated octahedron): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table and text p. 182: the truncated octahedron
halved midway between two opposite squares, each half cut into four by two perpendicular planes through the axis.

* `truncOct`: the truncated octahedron `|x|, |y|, |z| ≤ 2`, `|x| + |y| + |z| ≤ 3` (corners the permutations of `(0, ±1, ±2)`);
  it tiles space by the body-centred cubic lattice (one-copy certificate, `decide +kernel`, `scripts/gen_to.py`).
* `fillsSpace_inter_of_cover` (general): if `Q` fills space, isometries `τⱼ` map `Q` into `Q`, every point of `Q` is
  `τⱼ c` for some `c ∈ Q ∩ C`, and the sets `τⱼ '' C` have pairwise disjoint interiors, then `Q ∩ C` fills space
  (`fillsSpace_of_split`).
* `goldberg7XXII t`: `truncOct ∩ C t`, `C t = {z ≥ 0, t x - y ≤ 0, x + t y ≥ 0}` (the quarter of the half `z ≥ 0` between the
  directions `(1, t)` and `(-t, 1)`). The four quarter-turns about the `z`-axis and their compositions with the half-turn
  about the `x`-axis map `truncOct` to itself. With `u = t x - y`, `v = x + t y` the four images in `z ≥ 0` are the four
  quadrants of `(u, v)`; with `u' = t x + y`, `v' = x - t y` the four in `z ≤ 0` are the quadrants of `(u', v')`. So they
  cover, and any two are separated by one of the planes `z = 0`, `u = 0`, `v = 0`, `u' = 0`, `v' = 0`
  (`scripts/gen7XXII.py` writes the case analysis). Every `t`; Goldberg's heptahedra are `1/2 < t < 2`, and `t = 1/2` is
  7-XXII-0 (`Hepta7XXI.lean`).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- **a piece cut from a space-filler by a set whose images under symmetries cover** -/
theorem fillsSpace_inter_of_cover {n : ℕ} {Q C : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q)
    (hQv : Convex ℝ Q) (hC : IsClosed C) (hCv : Convex ℝ C) (τ : Fin n → Space ≃ᵃⁱ[ℝ] Space)
    (hsub : ∀ j, τ j '' Q ⊆ Q) (hcov : ∀ z ∈ Q, ∃ j, ∃ c ∈ Q ∩ C, τ j c = z)
    (hdis : Pairwise fun j k => Disjoint (interior (τ j '' C)) (interior (τ k '' C))) : FillsSpace (Q ∩ C) := by
  refine fillsSpace_of_split hQ τ (hQc.inter_right hC) (hQv.inter hCv)
    (fun j => (image_mono inter_subset_left).trans (hsub j)) ?_ ?_
  · intro z hz
    obtain ⟨j, c, hc, rfl⟩ := hcov z hz
    exact mem_iUnion.mpr ⟨j, c, hc, rfl⟩
  · intro j k hjk
    exact (hdis hjk).mono (interior_mono (image_mono inter_subset_right))
      (interior_mono (image_mono inter_subset_right))
''')
L.append(tocert)
L.append('theorem toCert_check : toCert.check = true := by decide +kernel\n')
L.append('/-- the corners of the truncated octahedron -/\ndef toPts : Set Space :=\n  {' + ', '.join('!₂[%s]' % c for c in cor) + '}\n')
L.append('''/-- **the truncated octahedron** -/
def truncOct : Set Space := convexHull ℝ toPts

theorem toCert_piece : toCert.piece = truncOct := by
  rw [Cert.piece, hullL, truncOct, toPts]
  congr 1
  simp only [toCert, toCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem truncOct_fillsSpace : FillsSpace truncOct := toCert_piece ▸ Cert.fillsSpace toCert_check
''')
for k, A in enumerate(M):
    nm = names[k]
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in A)
    zs = ', '.join(row_expr(r, 'z') for r in A)
    ps = ', '.join(row_expr(r, ['a', 'b', 'c']) for r in A)
    L.append(f'''def {nm} : Fin 3 → Fin 3 → ℝ := ![{rows}]

theorem {nm}_ortho : OrthoR {nm} := by
  simp only [OrthoR, {nm}]; norm_num

theorem {nm}_apply (z : Space) : isoR {nm} {nm}_ortho 0 z = !₂[{zs}] := by
  ext i; fin_cases i <;> simp [isoR_coord, {nm}]

theorem {nm}_pt (a b c : ℝ) : isoR {nm} {nm}_ortho 0 !₂[a, b, c] = !₂[{ps}] := by
  rw [{nm}_apply]; ext i; fin_cases i <;> simp
''')
L.append('noncomputable def tau22 : Fin 8 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'isoR {nm} {nm}_ortho 0' for nm in names) + ']\n')
alts = ' | '.join(['rfl'] * 24)
for k in range(8):
    nm = names[k]
    L.append(f'''set_option maxHeartbeats 4000000 in
theorem {nm}_sub : isoR {nm} {nm}_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with {alts} <;> rw [{nm}_pt] <;> norm_num [toPts]
''')
L.append('theorem tau22_sub : ∀ j, tau22 j \'\' truncOct ⊆ truncOct := by\n  intro j; fin_cases j\n  exacts [' + ', '.join(f'{nm}_sub' for nm in names) + ']\n')
L.append('''/-- the wedge: `z ≥ 0`, between the directions `(1, t)` and `(-t, 1)` -/
def wedge22 (t : ℝ) : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[0, 0, 1] : Space) z} ∩ {z | 0 ≤ inner ℝ (!₂[-t, 1, 0] : Space) z} ∩
    {z | 0 ≤ inner ℝ (!₂[1, t, 0] : Space) z}

theorem isClosed_wedge22 (t : ℝ) : IsClosed (wedge22 t) :=
  ((isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))).inter
    (isClosed_le continuous_const (by fun_prop))

theorem convex_wedge22 (t : ℝ) : Convex ℝ (wedge22 t) :=
  ((convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)).inter
    (convex_halfSpace_ge (isLinearMap_inner _) 0)

variable (t : ℝ)

/-- **Goldberg's 7-XXII** (`1/2 < t < 2`; `t = 1/2` is 7-XXII-0): the part of the truncated octahedron in the wedge -/
def goldberg7XXII : Set Space := truncOct ∩ wedge22 t

variable {t}
''')
# separation proofs
seps = []
cones = [[mv(A, g) for g in G0] for A in M]
for j in range(8):
    for k in range(8):
        if j == k: continue
        found = None
        for i in range(3):
            for l in range(3):
                if cones[j][i] == neg(cones[k][l]): found = cones[k][l]; break
            if found: break
        assert found, (j, k)
        seps.append((j, k, found))
def nz_idx(v): return [i for i, (a, b) in enumerate(v) if a in (1, -1) and b == 0][0]
L.append('''theorem tau22_disj : Pairwise fun j k => Disjoint (interior (tau22 j '' wedge22 t)) (interior (tau22 k '' wedge22 t)) := by
  intro j k hjk
  fin_cases j <;> fin_cases k
''')
for j in range(8):
    for k in range(8):
        if j == k:
            L.append('  · exact absurd rfl hjk\n'); continue
        N = [s for s in seps if s[0] == j and s[1] == k][0][2]
        L.append(f'''  · refine disjoint_interior_of_sides (N := {lean_vec(N)}) (ne_zero_of_coord {nz_idx(N)} (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR {names[j]} {names[j]}_ortho 0 c) ≤ 0
      rw [{names[j]}_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR {names[k]} {names[k]}_ortho 0 c)
      rw [{names[k]}_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
''')
# cover: case split
def cone_of(j): return cones[j]
L.append('''theorem tau22_cover : ∀ z ∈ truncOct, ∃ j, ∃ c ∈ truncOct ∩ wedge22 t, tau22 j c = z := by
  intro z hz
  rcases le_total 0 (z 2) with hz2 | hz2
''')
cases = []
for up in (True, False):
    if up: U = ((0,1),(-1,0),(0,0)); V = ((1,0),(0,1),(0,0)); ez = ((0,0),(0,0),(1,0))   # u = t x - y, v = x + t y
    else: U = ((0,1),(1,0),(0,0)); V = ((1,0),(0,-1),(0,0)); ez = ((0,0),(0,0),(-1,0))   # u' = t x + y, v' = x - t y
    for su in (1, -1):
        for sv in (1, -1):
            want = {ez, U if su == 1 else neg(U), V if sv == 1 else neg(V)}
            j = [jj for jj in range(8) if set(cones[jj]) == want]
            assert len(j) == 1, (up, su, sv, j)
            cases.append((up, su, sv, j[0]))
def fexpr(v):
    return ' + '.join(f'({lean_vec(((a,b),))[4:-1]}) * z {i}' for i, ((a, b)) in enumerate(v) if (a, b) != (0, 0))
for up in (True, False):
    U = 't * z 0 - z 1' if up else 't * z 0 + z 1'; V = 'z 0 + t * z 1' if up else 'z 0 - t * z 1'
    L.append(f'  · rcases le_total 0 ({U}) with hu | hu <;> rcases le_total 0 ({V}) with hv | hv')
    for su in (1, -1):
        for sv in (1, -1):
            j = [c for c in cases if c[0] == up and c[1] == su and c[2] == sv][0][3]
            k = inv[j]
            L.append(f'''    · refine ⟨{j}, isoR {names[k]} {names[k]}_ortho 0 z, ⟨{names[k]}_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, {names[k]}_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR {names[j]} {names[j]}_ortho 0 (isoR {names[k]} {names[k]}_ortho 0 z) = z
        rw [{names[k]}_apply, {names[j]}_apply]; ext i; fin_cases i <;> simp
''')
L.append('''/-- **every member of 7-XXII fills space** (every `t`) -/
theorem goldberg7XXII_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXII t) :=
  fillsSpace_inter_of_cover truncOct_fillsSpace
    (by rw [truncOct, toPts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [truncOct]; exact convex_convexHull ℝ _) (isClosed_wedge22 t) (convex_wedge22 t) tau22 tau22_sub tau22_cover tau22_disj

end GoldbergRevisited
''')
txt = '\n'.join(s.rstrip('\n') if s.startswith(('  ·', '    ·')) else s for s in L)
open(OUT, 'w').write(txt)
print('written', OUT, 'cases', cases)
