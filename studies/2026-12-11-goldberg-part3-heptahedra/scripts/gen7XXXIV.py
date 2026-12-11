# writes Hepta7XXXIV.lean: 7-XXXIV, 7-XXXIV-1, 7-XXXIV-2 for every t: the capped prism CP(L) (L = 1, 2, 4) cut into
# four by two perpendicular planes through its axis (quarter-turns about the axis; quadrants of (t x - y, x + t y))
import re, sys
SP = sys.argv[1]; OUT = sys.argv[2]
M = [[[1,0,0],[0,1,0],[0,0,1]], [[0,-1,0],[1,0,0],[0,0,1]], [[-1,0,0],[0,-1,0],[0,0,1]], [[0,1,0],[-1,0,0],[0,0,1]]]
T = lambda A: [[A[j][i] for j in range(3)] for i in range(3)]
inv = [M.index(T(A)) for A in M]
def mv(A, v): return tuple((sum(A[i][j]*v[j][0] for j in range(3)), sum(A[i][j]*v[j][1] for j in range(3))) for i in range(3))
def neg(v): return tuple((-a, -b) for a, b in v)
G0 = [((0,-1),(1,0),(0,0)), ((1,0),(0,1),(0,0))]     # -nU = (-t, 1, 0), nV = (1, t, 0)
cones = [[mv(A, g) for g in G0] for A in M]
def lean_vec(v):
    def c(a, b):
        s = []
        if a: s.append(str(a))
        if b: s.append('t' if b == 1 else '-t' if b == -1 else f'{b} * t')
        return ' + '.join(s).replace('+ -', '- ') if s else '0'
    return '!₂[' + ', '.join(c(a, b) for a, b in v) + ']'
def row_expr(r, z):
    j = [k for k in range(3) if r[k]][0]
    return (f'z {j}' if r[j] == 1 else f'-z {j}') if z == 'z' else (z[j] if r[j] == 1 else f'-{z[j]}')
def nz_idx(v): return [i for i, (a, b) in enumerate(v) if a in (1, -1) and b == 0][0]
names = [f'w34m{k}' for k in range(4)]
def check(c, m, reach):
    if m <= 12 and reach <= 2: return f"theorem {c}_check : {c}.check = true := by decide +kernel\n"
    parts = [f"theorem {c}_rest : ({c}.orthoOK && {c}.normalsOK && {c}.detOK && {c}.tetsIdxOK &&\n    {c}.tetSepOK && {c}.volOK) = true := by decide +kernel\n"]
    for r in range(3):
        parts.append(f"theorem {c}_reach{r} : ({c}.allCorners.all fun u => {c}.allCorners.all fun w =>\n    decide (dotQ ({c}.dual {r}) u - dotQ ({c}.dual {r}) w < (({c}.reach : ℚ) + 1) * {c}.delta)) = true := by\n  decide +kernel\n")
    for i in range(m): parts.append(f"theorem {c}_row{i} : {c}.sepRow ⟨{i}, by decide⟩ = true := by decide +kernel\n")
    rows = ', '.join(f'{c}_row{i}' for i in range(m))
    parts.append(f"theorem {c}_check : {c}.check = true :=\n  Cert.check_of_parts {c}_rest\n    (Cert.reachOK_of fun r => by fin_cases r; exacts [{c}_reach0, {c}_reach1, {c}_reach2])\n    (fun ⟨i, hi⟩ => by\n      have hi' : i < {m} := hi\n      interval_cases i\n      exacts [{rows}])\n")
    return "\n".join(parts)
L = ['''module

public import GoldbergRevisited.Hepta7XXII

@[expose] public section

/-!
# Goldberg's 7-XXXIV, 7-XXXIV-1 and 7-XXXIV-2 (quarters of capped square prisms): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table: 7-XXXIV "1/8 of pencil cube", 7-XXXIV-1 and
7-XXXIV-2 "1/4 of capped quadrilateral prism".

* `capPrism L` (`L = 1, 2, 4`): the square prism `[-1, 1]² × [0, L]` with the apex `(0, 0, L + 1)`. For `L = 1` two of them
  make Goldberg's pencil cube (the cube `[-1, 1]³` with apexes `(0, 0, ±2)`), and six pencil cubes per period of `4ℤ³` tile
  space; for `L = 2` (`4`) six of them are the arms of Stein's 7-cube (13-cube) cross, which tiles by the lattice
  `x + 2y + 3z ≡ 0 mod 7` (`x + 3y + 4z ≡ 0 mod 13`) of cube centres (`scripts/gen_cp.py`, as in the 5 Dec study). Each is a
  certificate checked by `decide +kernel`.
* The piece: `capPrism L` in the wedge between the directions `(1, t)` and `(-t, 1)`. The four quarter-turns about the
  axis map the capped prism to itself, and with `u = t x - y`, `v = x + t y` they carry the wedge onto the four quadrants
  of `(u, v)`: they cover, and any two are separated by `u = 0` or `v = 0` (`fillsSpace_inter_of_cover`,
  `Hepta7XXII.lean`; `scripts/gen7XXXIV.py`). Every `t`.
* 7-XXXIV is `L = 1`, 7-XXXIV-1 is `L = 2`, 7-XXXIV-2 is `L = 4`.
-/

namespace GoldbergRevisited

open Set MeasureTheory
''']
for k, A in enumerate(M):
    nm = names[k]
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in A)
    zs = ', '.join(row_expr(r, 'z') for r in A); ps = ', '.join(row_expr(r, ['a', 'b', 'c']) for r in A)
    L.append(f'''def {nm} : Fin 3 → Fin 3 → ℝ := ![{rows}]

theorem {nm}_ortho : OrthoR {nm} := by
  simp only [OrthoR, {nm}]; norm_num

theorem {nm}_apply (z : Space) : isoR {nm} {nm}_ortho 0 z = !₂[{zs}] := by
  ext i; fin_cases i <;> simp [isoR_coord, {nm}]

theorem {nm}_pt (a b c : ℝ) : isoR {nm} {nm}_ortho 0 !₂[a, b, c] = !₂[{ps}] := by
  rw [{nm}_apply]; ext i; fin_cases i <;> simp
''')
L.append('noncomputable def tau34 : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'isoR {nm} {nm}_ortho 0' for nm in names) + ']\n')
L.append('''/-- the wedge between the directions `(1, t)` and `(-t, 1)` -/
def wedge34 (t : ℝ) : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[-t, 1, 0] : Space) z} ∩ {z | 0 ≤ inner ℝ (!₂[1, t, 0] : Space) z}

theorem isClosed_wedge34 (t : ℝ) : IsClosed (wedge34 t) :=
  (isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))

theorem convex_wedge34 (t : ℝ) : Convex ℝ (wedge34 t) :=
  (convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)
''')
# disjointness and cover are independent of L
L.append('''theorem tau34_disj (t : ℝ) :
    Pairwise fun j k => Disjoint (interior (tau34 j '' wedge34 t)) (interior (tau34 k '' wedge34 t)) := by
  intro j k hjk
  fin_cases j <;> fin_cases k''')
for j in range(4):
    for k in range(4):
        if j == k: L.append('  · exact absurd rfl hjk'); continue
        N = None
        for i in range(2):
            for l in range(2):
                if cones[j][i] == neg(cones[k][l]): N = cones[k][l]
        assert N
        L.append(f'''  · refine disjoint_interior_of_sides (N := {lean_vec(N)}) (ne_zero_of_coord {nz_idx(N)} (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR {names[j]} {names[j]}_ortho 0 c) ≤ 0
      rw [{names[j]}_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR {names[k]} {names[k]}_ortho 0 c)
      rw [{names[k]}_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith''')
U = ((0,1),(-1,0),(0,0)); V = ((1,0),(0,1),(0,0))
cases = []
for su in (1, -1):
    for sv in (1, -1):
        want = {U if su == 1 else neg(U), V if sv == 1 else neg(V)}
        j = [jj for jj in range(4) if set(cones[jj]) == want]
        assert len(j) == 1; cases.append(j[0])
for Lv, sym, nmQ in [(1, '7XXXIV', 'goldberg7XXXIV'), (2, '7XXXIV1', 'goldberg7XXXIV1'), (4, '7XXXIV2', 'goldberg7XXXIV2')]:
    pfx = f'cp{Lv}'; c = pfx + 'Cert'
    txt = open(f'{SP}/{pfx}cert.lean').read()
    m = int(re.search(r'm := (\d+)', txt).group(1)); reach = int(re.search(r'reach := (\d+)', txt).group(1))
    cor = re.findall(r'!\[([^\]]*)\]', [l for l in txt.split('\n\n') if l.startswith(f'def {pfx}Corners')][0].split(':=', 1)[1])
    L.append(txt); L.append(check(c, m, reach))
    Q = f'capPrism{Lv}'
    L.append(f'''/-- the corners of the capped square prism with `L = {Lv}` -/
def {Q}Pts : Set Space :=
  {{{', '.join('!₂[%s]' % s for s in cor)}}}

/-- **the capped square prism**, `L = {Lv}` -/
def {Q} : Set Space := convexHull ℝ {Q}Pts

theorem {c}_piece : {c}.piece = {Q} := by
  rw [Cert.piece, hullL, {Q}, {Q}Pts]
  congr 1
  simp only [{c}, {pfx}Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem {Q}_fillsSpace : FillsSpace {Q} := {c}_piece ▸ Cert.fillsSpace {c}_check
''')
    alts = ' | '.join(['rfl'] * len(cor))
    for kk in range(4):
        nm = names[kk]
        L.append(f'''theorem {nm}_sub{Lv} : isoR {nm} {nm}_ortho 0 '' {Q} ⊆ {Q} := by
  rw [{Q}, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [{Q}Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with {alts} <;> rw [{nm}_pt] <;> norm_num [{Q}Pts]
''')
    L.append(f"theorem tau34_sub{Lv} : ∀ j, tau34 j '' {Q} ⊆ {Q} := by\n  intro j; fin_cases j\n  exacts [" + ', '.join(f'{nm}_sub{Lv}' for nm in names) + ']\n')
    cov = [f'''theorem tau34_cover{Lv} (t : ℝ) : ∀ z ∈ {Q}, ∃ j, ∃ c ∈ {Q} ∩ wedge34 t, tau34 j c = z := by
  intro z hz
  rcases le_total 0 (t * z 0 - z 1) with hu | hu <;> rcases le_total 0 (z 0 + t * z 1) with hv | hv''']
    for j in cases:
        k = inv[j]
        cov.append(f'''  · refine ⟨{j}, isoR {names[k]} {names[k]}_ortho 0 z, ⟨{names[k]}_sub{Lv} ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, {names[k]}_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR {names[j]} {names[j]}_ortho 0 (isoR {names[k]} {names[k]}_ortho 0 z) = z
      rw [{names[k]}_apply, {names[j]}_apply]; ext i; fin_cases i <;> simp''')
    L.append('\n'.join(cov) + '\n')
    gname = {1: "7-XXXIV", 2: "7-XXXIV-1", 4: "7-XXXIV-2"}[Lv]
    L.append(f'''/-- **Goldberg's {gname}**: the capped prism (`L = {Lv}`) in the wedge between `(1, t)` and `(-t, 1)` -/
def {nmQ} (t : ℝ) : Set Space := {Q} ∩ wedge34 t

/-- **every member of {gname} fills space** (every `t`) -/
theorem {nmQ}_fillsSpace (t : ℝ) : FillsSpace ({nmQ} t) :=
  fillsSpace_inter_of_cover {Q}_fillsSpace
    (by rw [{Q}, {Q}Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [{Q}]; exact convex_convexHull ℝ _) (isClosed_wedge34 t) (convex_wedge34 t) tau34 tau34_sub{Lv}
    (tau34_cover{Lv} t) (tau34_disj t)
''')
L.append('end GoldbergRevisited\n')
open(OUT, 'w').write('\n'.join(L))
print('cases', cases)
