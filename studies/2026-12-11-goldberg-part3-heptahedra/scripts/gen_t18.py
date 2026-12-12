# 7-XVIII stage (a): the normalised unsymmetric rhombic dodecahedral cell fills space; generator of
# lean/t18/Hepta7XVIII.lean (base), Hepta7XVIIIp{k}{kk}.lean (pairs), Hepta7XVIIIT.lean (tiling).
# Normalised cell (rhombus semi-diagonals 1, 1; cap depth a = 1; the general cell is its image under diag(p, q, a)):
# the square |x| + |y| <= 1, corners at z = 0 and z = H (H >= 0); top apex (0,0,H+1), top side midpoints H+u at
# (1/2,1/2), (-1/2,-1/2) and H+1-u at (1/2,-1/2), (-1/2,1/2); bottom apex (0,0,-1), bottom midpoints u-1 at
# (+-(1/2,1/2)) and -u at (+-(1/2,-1/2)) (the top turned over by the half-turn about the x-axis at height H/2); 0 < u < 1.
# Two cells per lattice cell: the cell, and its mirror image x -> -x moved by (1, 0, H+1) (the next layer).
# Lattice (1,1,0), (-1,1,0), (0,0,2H+2). Construction of the 12 Dec pilot (scripts/t18_pilot.py).
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

H, u = sp.symbols('H u', positive=True)
R = sp.Rational
h2 = R(1, 2)
CELL = [sp.Matrix([0, 0, H + 1]), sp.Matrix([0, 0, -1])]
for (x, y) in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
    CELL += [sp.Matrix([x, y, 0]), sp.Matrix([x, y, H])]
for (x, y) in [(h2, h2), (-h2, -h2)]:
    CELL += [sp.Matrix([x, y, H + u]), sp.Matrix([x, y, u - 1])]
for (x, y) in [(h2, -h2), (-h2, h2)]:
    CELL += [sp.Matrix([x, y, H + 1 - u]), sp.Matrix([x, y, -u])]
PS = CELL
MOTS = [(sp.eye(3), sp.zeros(3, 1)), (sp.diag(-1, 1, 1), sp.Matrix([1, 0, H + 1]))]
NP = len(MOTS)
SAMPLES = [(Hv, uv) for Hv in (0.0, 0.3, 1.0, 4.0) for uv in (0.05, 0.3, 0.5, 0.8, 0.95)]
SAMPLES_POS = [s for s in SAMPLES if s[0] > 0]
REF = (1.0, 0.3)
def ev(e, p): return float(sp.sympify(e).subs({H: p[0], u: p[1]}))
def valid_le(exprs, S=SAMPLES): return all(ev(e, p) <= 1e-12 for e in exprs for p in S)
def lean(e):
    e = sp.expand(sp.sympify(e))
    return '(' + sp.sstr(e).replace('**', '^') + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('hH, hu.le, sub_nonneg.2 hu1.le, mul_nonneg hH hu.le, mul_nonneg hH (sub_nonneg.2 hu1.le), '
         'mul_pos hu (sub_pos.2 hu1), mul_nonneg hH hH')
def nzterm(N):
    for r in range(3):
        if N[r].is_number and N[r] != 0: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], p) for p in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
def facets(PL):
    P = np.array([[ev(x, REF) for x in p] for p in PL]); hull = ConvexHull(P); out = []; seen = set()
    for eq in hull.equations:
        key = tuple(np.round(eq, 9))
        if key in seen: continue
        seen.add(key)
        idx = [i for i, p in enumerate(P) if abs(eq[:3] @ p + eq[3]) < 1e-9]
        i, j, k = idx[:3]
        n = list((PL[j] - PL[i]).cross(PL[k] - PL[i]))
        if sum(ev(n[r], REF) * eq[r] for r in range(3)) < 0: n = [-x for x in n]
        out.append([sp.expand(x) for x in n])
    return out
def mk(S):
    arr = np.array(S)
    def num(e):
        f = sp.lambdify((H, u), sp.sympify(e), 'numpy')
        v = f(arr[:, 0], arr[:, 1])
        return np.broadcast_to(np.asarray(v, float), (len(S),))
    return num
num = mk(SAMPLES)
def numpts(A, nm=num): return np.stack([np.stack([nm(x) for x in p], 1) for p in A], 1)
def find_sep(cands, A, B, An=None, Bn=None, nm=num):
    An = numpts(A, nm) if An is None else An; Bn = numpts(B, nm) if Bn is None else Bn
    for n in cands:
        Nn0 = np.stack([nm(x) for x in n], 1)
        if np.any(np.max(np.abs(Nn0), 1) < 1e-9): continue
        for sgn in (1, -1):
            Nn = sgn * Nn0
            va = np.einsum('sk,spk->sp', Nn, An); vb = np.einsum('sk,spk->sp', Nn, Bn)
            ma = va.max(1); mb = vb.min(1)
            if np.any(ma > mb + 1e-9): continue
            N = [sp.expand(sgn * x) for x in n]
            for i in range(va.shape[1]):
                if np.all(np.abs(va[:, i] - ma) < 1e-9):
                    return N, sp.expand(sum(N[r] * A[i][r] for r in range(3)))
            for j in range(vb.shape[1]):
                if np.all(np.abs(vb[:, j] - mb) < 1e-9):
                    return N, sp.expand(sum(N[r] * B[j][r] for r in range(3)))
    return None
pieces = [[sp.expand(M * p + tt) for p in PS] for M, tt in MOTS]
FCELL = facets(CELL)
PN = [numpts(P) for P in pieces]
CANDS = []
for M, _ in MOTS:
    for n in FCELL: CANDS.append([sp.expand(x) for x in M * sp.Matrix(n)])
CANDS += [[0, 0, 1], [1, 1, 0], [1, -1, 0], [1, 0, 0], [0, 1, 0]]
def lat(x): return sp.Matrix([x[0] - x[1], x[0] + x[1], (2 * H + 2) * x[2]])
def is_far(x): return abs(x[0]) >= 2 or abs(x[1]) >= 2 or abs(x[2]) >= 2
def run():
    cases = {}; fail = []
    near = [x for x in itertools.product((-1, 0, 1), repeat=3)]
    for k in range(NP):
        for kk in range(NP):
            out = []
            for x in near:
                if k == kk and x == (0, 0, 0): continue
                B = [sp.expand(p + lat(x)) for p in pieces[kk]]
                f = find_sep(CANDS, pieces[k], B, PN[k])
                if f is None: fail.append((k, kk, x)); continue
                N, c = f
                # exact check of the separation at the samples is in find_sep; record
                out.append((x, f))
            cases[(k, kk)] = out
    return near, cases, fail

def volume_tets():
    P1 = np.array([[ev(x, REF) for x in p] for p in PS]); hull = ConvexHull(P1)
    tets = []
    for tri in hull.simplices:
        if 0 in tri: continue
        i, j, k = [int(x) for x in tri]
        Dt = sp.expand((PS[i] - PS[0]).dot((PS[j] - PS[i]).cross(PS[k] - PS[j])))
        if Dt == 0: continue
        vals = num(Dt)
        if np.all(vals <= 1e-12): sg = -1
        elif np.all(vals >= -1e-12): sg = 1
        else: raise AssertionError(('sign', tri, Dt))
        tets.append(([0, i, j, k], Dt, sg))
    total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
    return tets, total

if __name__ == '__main__' and sys.argv[1] == 'pilot':
    P1 = np.array([[ev(x, REF) for x in p] for p in CELL])
    print('cell volume', ConvexHull(P1).volume, 'expected 2H+2 =', 2 * REF[0] + 2, 'facets', len(FCELL))
    near, cases, fail = run()
    print('near', len(near), 'cases', sum(len(v) for v in cases.values()), 'fail', len(fail), fail[:6])
    tets, total = volume_tets()
    print('tets', len(tets), 'total', total)
    ok = not fail and abs(ConvexHull(P1).volume - (2 * REF[0] + 2)) < 1e-9 and sp.simplify(total - (2 * H + 2)) == 0
    print('FINAL ok' if ok else 'FINAL fail')

def lean_file(D):
    near, cases, fail = run()
    assert not fail, fail
    NC = len(PS); PT = [vec(p) for p in PS]; rc = ' | '.join(['rfl'] * NC)
    HY = '(hH : 0 ≤ H) (hu : 0 < u) (hu1 : u < 1)'
    HA = 'hH hu hu1'
    NLH = f'first | linarith [{HINTS}] | nlinarith [{HINTS}]'
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XVIII, stage (a): the normalised unsymmetric rhombic dodecahedral cell fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), sec. 5: "An unsymmetric rhombic dodecahedral
space-filler can be divided by two skew planes through the axis into four congruent heptahedra, shown as 7-XVIII and
7-XVIII-0." The cell is a honeycomb cell of M. Goldberg, "On the dodecahedral space-fillers", Geom. Dedicata 10 (1981):
a rhombic prism whose ends are the corrugated interfaces between layers.

**The normalised cell** `t18cell H u` (the general one is its image under `diag(p, q, a)`): the square `|x| + |y| ≤ 1`,
corners at heights `0` and `H` (`H ≥ 0`); top apex `(0, 0, H + 1)`, top side midpoints at `H + u` over `±(1/2, 1/2)`
and `H + 1 - u` over `±(1/2, -1/2)`; bottom apex `(0, 0, -1)`, bottom midpoints `u - 1` over `±(1/2, 1/2)` and `-u`
over `±(1/2, -1/2)`, the top turned over by the half-turn about the x-axis at height `H/2`; `0 < u < 1`.

* `t18_isTiling`: two cells per lattice cell, the cell and its mirror image `x ↦ -x` moved by `(1, 0, H + 1)` (the
  next layer, whose lower end interlocks with this cell's upper end); lattice `(1, 1, 0)`, `(-1, 1, 0)`,
  `(0, 0, 2H + 2)`. Far translates by the slabs of the box of the two cells; near ones by generated planes
  (`scripts/gen_t18.py`); the volume `2H + 2` by cones from the top apex.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section T18Cell

variable (H u : ℝ)
''')
    w('/-- the corners of the normalised unsymmetric rhombic dodecahedral cell -/')
    w('def t18Pts : Set Space :=')
    w('  {' + ', '.join(PT[:6]) + ',\n    ' + ', '.join(PT[6:12]) + ',\n    ' + ', '.join(PT[12:]) + '}')
    w('/-- **the normalised unsymmetric rhombic dodecahedral cell** -/')
    w('def t18cell : Set Space := convexHull ℝ (t18Pts H u)')
    w('theorem isCompact_t18cell : IsCompact (t18cell H u) := by')
    w('  have h : (t18Pts H u).Finite := by unfold t18Pts; exact Set.toFinite _')
    w('  exact h.isCompact_convexHull (𝕜 := ℝ)')
    w('theorem convex_t18cell : Convex ℝ (t18cell H u) := convex_convexHull ℝ _')
    w('')
    for k, (M, tt) in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        tv = vec(tt)
        if 'H' not in tv: tv = tv[:-1] + ' + 0 * H]'
        w(f'noncomputable def t18M{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem t18M{k}_ortho : OrthoR t18M{k} := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [t18M{k}]')
        w(f'noncomputable def t18m{k} : Space ≃ᵃⁱ[ℝ] Space := isoR t18M{k} t18M{k}_ortho {tv}')
    w('noncomputable def t18Fam : Fin 2 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f't18m{k} H' for k in range(NP)) + ']')
    w('''
/-- the lattice of the two-layer comb -/
noncomputable def t18B : Fin 3 → Space := ![!₂[1, 1, 0], !₂[-1, 1, 0], !₂[0, 0, 2 * H + 2]]

/-- the box of the cell -/
def InT18c (z : Space) : Prop :=
  z 0 + z 1 ≤ 1 ∧ -1 ≤ z 0 + z 1 ∧ z 0 - z 1 ≤ 1 ∧ -1 ≤ z 0 - z 1 ∧ -1 ≤ z 2 ∧ z 2 ≤ H + 1

/-- the box of the two cells of one lattice cell -/
def InT18 (z : Space) : Prop :=
  z 0 + z 1 ≤ 2 ∧ -1 ≤ z 0 + z 1 ∧ z 0 - z 1 ≤ 2 ∧ -1 ≤ z 0 - z 1 ∧ -1 ≤ z 2 ∧ z 2 ≤ 2 * H + 2

variable {H u}
''')
    for k, (M, tt) in enumerate(MOTS):
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs + tt
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem t18m{k}_apply (z : Space) : t18m{k} H z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [t18m{k}, isoR_coord, t18M{k}] <;> ring')
    w(f'''
theorem latR_t18B (x : Fin 3 → ℤ) :
    latR (t18B H) x = !₂[(x 0 : ℝ) - (x 1 : ℝ), (x 0 : ℝ) + (x 1 : ℝ), (2 * H + 2) * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, t18B, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 4000000 in
theorem t18_box {HY} : ∀ w ∈ t18cell H u, InT18c H w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ t18Pts H u, inner ℝ N v ≤ c) → ∀ z ∈ t18cell H u, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ t18Pts H u, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ t18cell H u, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ t18Pts H u, InT18c H v := by
    intro v hv
    simp only [t18Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with {rc} <;>
      simp only [InT18c] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> norm_num <;> linarith [{HINTS}]
  intro z hz
  have b1 := pts 1 1 0 1 (fun v hv => by obtain ⟨h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts (-1) (-1) 0 1 (fun v hv => by obtain ⟨_, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts 1 (-1) 0 1 (fun v hv => by obtain ⟨_, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts (-1) 1 0 1 (fun v hv => by obtain ⟨_, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts 0 0 (-1) 1 (fun v hv => by obtain ⟨_, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b6 := pts 0 0 1 (H + 1) (fun v hv => by obtain ⟨_, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
''')
    for k in range(NP):
        w('set_option maxHeartbeats 2000000 in')
        w(f'theorem t18m{k}_box {HY} : ∀ z ∈ t18m{k} H \'\' t18cell H u, InT18 H z := by')
        w(f'  rintro _ ⟨w, hw, rfl⟩')
        w(f'  obtain ⟨b1, b2, b3, b4, b5, b6⟩ := t18_box {HA} w hw')
        w(f'  simp only [InT18, t18m{k}_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> linarith')
    w(f'''
theorem t18Fam_box {HY} (k : Fin 2) : ∀ z ∈ t18Fam H k '' t18cell H u, InT18 H z := by
  fin_cases k
''' + '\n'.join(f'  · exact t18m{k}_box {HA}' for k in range(NP)) + '\n')
    FARD = '2 ≤ x 0 ∨ x 0 ≤ -2 ∨ 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ 2 ≤ x 2 ∨ x 2 ≤ -2'
    w(f'''set_option maxHeartbeats 2000000 in
/-- **far translates of the box of the two cells are separated** -/
theorem t18_far (hH : 0 ≤ H) {{A B : Set Space}} (hA : ∀ z ∈ A, InT18 H z) (hB : ∀ z ∈ B, InT18 H z)
    {{x : Fin 3 → ℤ}} (hfar : {FARD}) : volume (A ∩ (latR (t18B H) x +ᵥ B)) = 0 := by
  rcases hfar with h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 1, 0]) (c := 2) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; linarith
  · have hr : (x 0 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, -1, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; linarith
  · have hr : (2 : ℝ) ≤ (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 1, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; linarith
  · have hr : (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, -1, 0]) (c := 2) (ne_zero_of_coord 0 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; linarith
  · have hr : (2 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    have hc : (0 : ℝ) ≤ 2 * H + 2 := by linarith
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 2 * H + 2) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -2 := by exact_mod_cast h
    have hc : (0 : ℝ) ≤ 2 * H + 2 := by linarith
    refine null_of_sides (N := !₂[0, 0, -1]) (c := 1) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6⟩ := hB w hw
      simp [inner3, latR_t18B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
''')
    BASE = L; PAIRS = {(k, kk): [] for k in range(NP) for kk in range(NP)}
    for (k, kk), nr in cases.items():
        w = PAIRS[(k, kk)].append
        same = k == kk
        for q, ((X, Y, Z), (N, c)) in enumerate(nr):
            w('set_option maxHeartbeats 8000000 in')
            w(f'theorem t18_near_{k}_{kk}_{q} {HY} :')
            w(f'    volume (t18m{k} H \'\' t18cell H u ∩ (({vec(lat((X, Y, Z)))} : Space) +ᵥ t18m{kk} H \'\' t18cell H u)) = 0 := by')
            w('  simp only [t18cell, image_hull, ← convexHull_vadd]')
            w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c)} ?_ ?_')
            w('  · rintro _ ⟨v, hv, rfl⟩')
            w('    simp only [t18Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [t18m{k}_apply] <;> {NLH}')
            w('  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
            w('    simp only [t18Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [t18m{kk}_apply, vadd_eq_add] <;> {NLH}')
            w('')
        for q, ((X, Y, Z), _) in enumerate(nr):
            w(f'theorem t18_nearx_{k}_{kk}_{q} {HY} (x : Fin 3 → ℤ) (h0 : x 0 = {X}) (h1 : x 1 = {Y}) (h2 : x 2 = {Z}) :')
            w(f'    volume (t18m{k} H \'\' t18cell H u ∩ (latR (t18B H) x +ᵥ t18m{kk} H \'\' t18cell H u)) = 0 := by')
            w('  rw [show latR (t18B H) x = (' + vec(lat((X, Y, Z))) + ' : Space) by rw [latR_t18B, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]')
            w(f'  exact t18_near_{k}_{kk}_{q} {HA}')
            w('')
        w('set_option maxHeartbeats 8000000 in')
        w(f'theorem t18_null_{k}_{kk} {HY} (x : Fin 3 → ℤ)' + (' (hx : x ≠ 0)' if same else '') + ' :')
        w(f'    volume (t18m{k} H \'\' t18cell H u ∩ (latR (t18B H) x +ᵥ t18m{kk} H \'\' t18cell H u)) = 0 := by')
        if same:
            w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
        w(f'  by_cases hfar : {FARD}')
        w(f'  · exact t18_far hH (t18m{k}_box {HA}) (t18m{kk}_box {HA}) hfar')
        w('  obtain ⟨a, ha⟩ : ∃ a, x 0 = a := ⟨_, rfl⟩')
        w('  obtain ⟨b, hb⟩ : ∃ b, x 1 = b := ⟨_, rfl⟩')
        w('  obtain ⟨c, hc⟩ : ∃ c, x 2 = c := ⟨_, rfl⟩')
        w('  rw [ha, hb, hc] at hfar' + (' hx\'' if same else ''))
        w('  have ba0 : -1 ≤ a := by omega')
        w('  have ba1 : a ≤ 1 := by omega')
        w('  have bb0 : -1 ≤ b := by omega')
        w('  have bb1 : b ≤ 1 := by omega')
        w('  have bc0 : -1 ≤ c := by omega')
        w('  have bc1 : c ≤ 1 := by omega')
        tries = ' | '.join(f'exact t18_nearx_{k}_{kk}_{q} {HA} x ha hb hc' for q in range(len(nr)))
        w(f'  interval_cases c <;> interval_cases a <;> interval_cases b <;> first | omega | {tries}')
        w('')
    w = BASE.append
    QSIG = [(1, 1), (1, -1), (-1, 1), (-1, -1)]
    QPTS = [[i for i, pt in enumerate(PS) if sx * pt[0] >= 0 and sy * pt[1] >= 0] for sx, sy in QSIG]
    VOLQ = lean(sp.expand((H + 1) / 2))
    def tv(n): return ('(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with '
                       + ' | '.join(['rfl'] * n) + f' <;> rw [inner3] <;> simp <;> {NLH})')
    for qk, qi in enumerate(QPTS):
        QP = [PS[i] for i in qi]; assert qi[0] == 0
        P1 = np.array([[ev(x, REF) for x in pt] for pt in QP]); hull = ConvexHull(P1)
        tets = []
        for tri in hull.simplices:
            if 0 in tri: continue
            i, j, k = [int(x) for x in tri]
            Dt = sp.expand((QP[i] - QP[0]).dot((QP[j] - QP[i]).cross(QP[k] - QP[j])))
            if Dt == 0: continue
            vals = num(Dt)
            if np.all(vals <= 1e-12): sg = -1
            elif np.all(vals >= -1e-12): sg = 1
            else: raise AssertionError(('sign', tri, Dt))
            tets.append(([0, i, j, k], Dt, sg))
        total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
        assert sp.simplify(total - (H + 1) / 2) == 0, (qk, total)
        cpl = []
        for i, j in itertools.combinations(range(1, len(QP)), 2):
            n = [sp.expand(x) for x in (QP[i] - QP[0]).cross(QP[j] - QP[0])]
            if not all(x == 0 for x in n): cpl.append(n)
        tsep = {}
        for i, j in itertools.combinations(range(len(tets)), 2):
            A = [QP[q] for q in tets[i][0]]; B = [QP[q] for q in tets[j][0]]
            f = find_sep(cpl, A, B); assert f, ('tet', qk, i, j)
            tsep[(i, j)] = f
        QPT = [vec(pt) for pt in QP]
        w(f'def t18Q{qk} (H u : ℝ) : Set Space := convexHull ℝ {{{", ".join(QPT)}}}')
        for i, (tq, Dt, sg) in enumerate(tets):
            w(f'def t18Q{qk}T{i} (H u : ℝ) : Set Space := convexHull ℝ {{{", ".join(QPT[q] for q in tq)}}}')
        w('')
        TV = tv(4)
        w('set_option maxHeartbeats 8000000 in')
        w(f'theorem t18Q{qk}_volume {HY} : ENNReal.ofReal {VOLQ} ≤ volume (t18Q{qk} H u) := by')
        for i in range(len(tets)):
            w(f'  have tsub{i} : t18Q{qk}T{i} H u ⊆ t18Q{qk} H u := by')
            w(f'    unfold t18Q{qk}T{i}; apply convexHull_min _ (convex_convexHull ℝ _)')
            w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp)')
        expr = 'tsub0'
        for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
        w('  have hsub : ' + ' ∪ '.join(f't18Q{qk}T{i} H u' for i in range(len(tets))) + f' ⊆ t18Q{qk} H u :=')
        w('    ' + expr)
        for i, (tq, Dt, sg) in enumerate(tets):
            absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
            w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume (t18Q{qk}T{i} H u) := tet_vol (by')
            w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; ring)')
        for j in range(1, len(tets)):
            parts = []
            for i in range(j):
                N, c0 = tsep[(i, j)]
                parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {TV} {TV})')
            e = parts[0]
            for q in parts[1:]: e = f'(null_union {e} {q})'
            w(f'  have n{j} : volume ((' + ' ∪ '.join(f't18Q{qk}T{i} H u' for i in range(j)) + f') ∩ t18Q{qk}T{j} H u) = 0 := {e}')
        w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
        w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
        Vs = [lean(sg * Dt / 6) for _, Dt, sg in tets]
        w(f'  have hsum : ENNReal.ofReal {VOLQ} ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
        w(f'    rw [show {VOLQ} = ' + ' + '.join(Vs) + ' by ring]')
        e = 'le_rfl'
        for _ in range(len(tets) - 1): e = f'hs _ _ _ ({e})'
        w(f'    exact {e}')
        w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
        e = 'v0'
        for j in range(1, len(tets)): e = f'(union_ge (tet_meas _ _ _ _) n{j} {e} v{j})'
        w(f'  exact {e}')
        w('')
    # the four quarters inside the cell, separated by the coordinate planes
    VOL = lean(sp.expand(2 * H + 2))
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem t18_volume {HY} : ENNReal.ofReal {VOL} ≤ volume (t18cell H u) := by')
    for qk, qi in enumerate(QPTS):
        n = len(qi)
        w(f'  have s{qk} : t18Q{qk} H u ⊆ t18cell H u := by')
        w(f'    unfold t18Q{qk}; apply convexHull_min _ (convex_t18cell H u)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with ' + ' | '.join(['rfl'] * n) + ' <;> exact subset_convexHull ℝ _ (by simp [t18Pts])')
        w(f'  have m{qk} : MeasurableSet (t18Q{qk} H u) := ((Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)).isClosed.measurableSet')
        w(f'  have v{qk} := t18Q{qk}_volume {HA}')
    QP = [[PS[i] for i in qi] for qi in QPTS]
    for j in range(1, 4):
        parts = []
        for i in range(j):
            f = find_sep([[1, 0, 0], [0, 1, 0]], QP[i], QP[j]); assert f, ('quarter', i, j)
            N, c0 = f
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {tv(len(QP[i]))} {tv(len(QP[j]))})')
        e = parts[0]
        for q in parts[1:]: e = f'(null_union {e} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f't18Q{i} H u' for i in range(j)) + f') ∩ t18Q{j} H u) = 0 := by')
        w(f'    simp only [t18Q0, t18Q1, t18Q2, t18Q3]; exact {e}')
    w('  have hsub : t18Q0 H u ∪ t18Q1 H u ∪ t18Q2 H u ∪ t18Q3 H u ⊆ t18cell H u :=')
    w('    union_subset (union_subset (union_subset s0 s1) s2) s3')
    w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
    w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    w(f'  have hsum : ENNReal.ofReal {VOL} ≤ ENNReal.ofReal {VOLQ} + ENNReal.ofReal {VOLQ} + ENNReal.ofReal {VOLQ} + ENNReal.ofReal {VOLQ} := by')
    w(f'    rw [show {VOL} = {VOLQ} + {VOLQ} + {VOLQ} + {VOLQ} by ring]')
    w('    exact hs _ _ _ (hs _ _ _ (hs _ _ _ le_rfl))')
    w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    w('  exact union_ge m3 n3 (union_ge m2 n2 (union_ge m1 n1 v0 v1) v2) v3')
    w('')
    FIN = []; w = FIN.append
    w(f'''/-- **the tiling by the normalised unsymmetric rhombic dodecahedral cell** -/
theorem t18_isTiling {HY} :
    IsTiling (t18cell H u) (fun p : Fin 2 × (Fin 3 → ℤ) =>
      (t18Fam H p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (t18B H) p.2))) := by
  have hdet : rdet (t18B H 0) (t18B H 1) (t18B H 2) = 2 * {VOL} := by
    simp [t18B, rdet]; ring
  have hpos : 0 < 2 * {VOL} := by linarith
  refine tiling_of_cells (b := t18B H) (by rw [hdet]; exact hpos.ne') (isCompact_t18cell H u) (convex_t18cell H u) (t18Fam H) ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k\'''')
    for k in range(NP):
        for kk in range(NP):
            if k == kk: w(f'    · exact t18_null_{k}_{kk} {HA} x (fun h => hkx ⟨rfl, h⟩)')
            else: w(f'    · exact t18_null_{k}_{kk} {HA} x')
    w(f'''  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := t18_volume {HA}
    rw [show 2 * {VOL} = {VOL} + {VOL} by ring, add_zero]
    exact ENNReal.ofReal_add_le.trans (add_le_add hv hv)

theorem t18cell_fillsSpace {HY} : FillsSpace (t18cell H u) := ⟨_, _, t18_isTiling {HA}⟩''')
    HDR = lambda imps, doc: ('module\n\n' + ''.join(f'public import GoldbergRevisited.{m}\n' for m in imps) +
        '\n@[expose] public section\n\n/-! ' + doc + ' -/\n\nnamespace GoldbergRevisited\n\nopen Set MeasureTheory\nopen scoped Pointwise\n\n'
        'section T18Cell\n\nvariable {H u : ℝ}\n\n')
    END = '\nend T18Cell\n\nend GoldbergRevisited\n'
    open(f'{D}/Hepta7XVIII.lean', 'w').write('\n'.join(BASE) + '\n' + END)
    for (k, kk) in PAIRS:
        open(f'{D}/Hepta7XVIIIp{k}{kk}.lean', 'w').write(HDR(['Hepta7XVIII'], f'7-XVIII: cell {k} against the near translates of cell {kk} (generated by `scripts/gen_t18.py`)') + '\n'.join(PAIRS[(k, kk)]) + '\n' + END)
    open(f'{D}/Hepta7XVIIIT.lean', 'w').write(HDR([f'Hepta7XVIIIp{k}{kk}' for (k, kk) in PAIRS], '7-XVIII stage (a): the tiling by the normalised cell (generated by `scripts/gen_t18.py`)') + '\n'.join(FIN) + '\n' + END)
    print('near cases', sum(len(v) for v in cases.values()), 'tets', len(tets), file=sys.stderr)

if __name__ == '__main__' and sys.argv[1] == 'lean':
    lean_file(sys.argv[2])
