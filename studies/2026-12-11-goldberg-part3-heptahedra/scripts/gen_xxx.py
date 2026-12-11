# 7-XXX and 7-XXXI (Goldberg's screw tetrahedra trimmed to the regular hexagonal column): generator of
# lean/Hepta7XXX.lean. Construction of the 5 Dec study (heptahedra.py, c_7XXX, c_7XXXI), here in Euclidean coordinates
# (frame point (x, y) -> (x + y/2, s y/2), s = sqrt 3 exact; in Lean sq3 from Hepta7XXVIII), for every a > 0.
#   7-XXX: the tetrahedron (0,0,0), (1,0,a), (0,1,2a), (0,0,3a) (frame) cut by the regular hexagonal column (corners of
#   the triangle (0,0), (1,0), (0,1) cut at 1/3). Three pieces per period: the screw S (120 degrees about the column
#   axis, up a) and S^2; lattice (0, -s/3, 0), (1/2, -s/6, 0), (0, 0, 3a) (S^3 is the third vector).
#   7-XXXI: 7-XXX halved by the plane through its 2-fold axis (frame direction (1,1,0) through (1/2, 1/2, 3a/2)) and
#   the edge (1,0,a)-(0,1,2a); six pieces per period: S^k and S^k followed by the half-turn about that axis.
# Far translates: the hexagonal slabs and |x2| >= 2; the translates by (0, 0, +-3a) and the pairs inside one period by
# generated planes; the volume by cones from a corner.
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

a = sp.symbols('a', positive=True)
S3 = sp.sqrt(3)
def euc(p): return sp.Matrix([sp.expand(p[0] + p[1] / 2), sp.expand(S3 * p[1] / 2), sp.expand(p[2])])

def vertices(planes):
    V = []
    for tr in itertools.combinations(planes, 3):
        A = sp.Matrix([list(n) for n, _ in tr]); b = sp.Matrix([c for _, c in tr])
        if sp.simplify(A.det()) == 0: continue
        p = sp.simplify(A.LUsolve(b))
        ok = all(all(float((sp.Matrix(n).dot(p) - c).subs(a, av)) <= 1e-12 for n, c in planes) for av in (1, sp.Rational(1, 2), 3))
        if ok and not any(sp.simplify(p - q) == sp.zeros(3, 1) for q in V): V.append(p)
    return V
T = [sp.Matrix(p) for p in [(0, 0, 0), (1, 0, a), (0, 1, 2 * a), (0, 0, 3 * a)]]
TPL = []
for i, j, k in itertools.combinations(range(4), 3):
    l = ({0, 1, 2, 3} - {i, j, k}).pop()
    n = (T[j] - T[i]).cross(T[k] - T[i]); c = n.dot(T[i])
    if (n.dot(T[l]) - c).subs(a, 1) > 0: n, c = -n, -c
    TPL.append((tuple(n), c))
R3 = sp.Rational
HEXC = [((0, -1, 0), 0), ((-1, 0, 0), 0), ((1, 1, 0), 1), ((-1, -1, 0), R3(-1, 3)), ((1, 0, 0), R3(2, 3)), ((0, 1, 0), R3(2, 3))]
PL30 = TPL + [(n, sp.sympify(c)) for n, c in HEXC]
Bf = sp.Matrix([1, 0, a]); Cf = sp.Matrix([0, 1, 2 * a]); nx = (Cf - Bf).cross(sp.Matrix([1, 1, 0])); cx = nx.dot(Bf)
PL31 = PL30 + [(tuple(-x for x in nx), -cx)]
def order(V):  # a fixed order: by z at a = 1, then x, y
    return sorted(V, key=lambda p: tuple(float(x.subs(a, 1)) for x in (p[2], p[0], p[1])))

Rz = sp.Matrix([[-R3(1, 2), -S3 / 2, 0], [S3 / 2, -R3(1, 2), 0], [0, 0, 1]])
SCR = [(sp.eye(3), sp.zeros(3, 1)), (Rz, sp.Matrix([1, 0, a])), (sp.simplify(Rz * Rz), sp.Matrix([R3(1, 2), S3 / 2, 2 * a]))]
Lh = sp.Matrix([[R3(1, 2), S3 / 2, 0], [S3 / 2, -R3(1, 2), 0], [0, 0, -1]]); th = sp.Matrix([0, 0, 3 * a])
SCR31 = SCR + [(sp.simplify(M * Lh), sp.expand(M * th + t)) for M, t in SCR]

SAMPLES = [0.05, 0.2, 0.5, 1.0, 2.0, 7.0]
def ev(e, av): return float(sp.sympify(e).subs(a, av))
def valid_le(exprs): return all(ev(e, av) <= 1e-12 for e in exprs for av in SAMPLES)
def nonzero_everywhere(n): return all(any(abs(ev(x, av)) > 1e-9 for x in n) for av in SAMPLES)
def dropa(n):
    n = [sp.expand(x) for x in n]
    while all(sp.expand(x.subs(a, 0)) == 0 for x in n) and any(x != 0 for x in n):
        n = [sp.expand(sp.cancel(x / a)) for x in n]
    return n
def lean(e):
    e = sp.expand(sp.sympify(e))
    t = sp.sstr(e).replace('**', '^').replace('sqrt(3)', 'sq3')
    return '(' + t + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, '
         'congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul')
def sepcheck(N, c, A, B):
    return (nonzero_everywhere(N) and valid_le([sp.expand(sum(N[r] * p[r] for r in range(3)) - c) for p in A])
            and valid_le([sp.expand(c - sum(N[r] * p[r] for r in range(3))) for p in B]))
def nzterm(N):
    for r in range(3):
        if N[r].is_number and N[r] != 0 and N[r].is_rational: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], av) for av in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
def facets(PS):
    P = np.array([[ev(x, 1.0) for x in p] for p in PS]); hull = ConvexHull(P); out = []; seen = set()
    for eq in hull.equations:
        key = tuple(np.round(eq, 9))
        if key in seen: continue
        seen.add(key)
        idx = [i for i, p in enumerate(P) if abs(eq[:3] @ p + eq[3]) < 1e-9]
        i, j, k = idx[:3]
        n = list((PS[j] - PS[i]).cross(PS[k] - PS[i]))
        if sum(ev(n[r], 1.0) * eq[r] for r in range(3)) < 0: n = [-x for x in n]
        out.append(dropa(n))
    return out
def find_sep(cands, A, B):
    for n in cands:
        for sgn in (1, -1):
            N = [sp.expand(sgn * x) for x in n]
            va = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in A]
            vb = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in B]
            for cc in sorted(set(va) | set(vb), key=str):
                if sepcheck(N, cc, A, B): return N, cc
    return None

def emit(w, X, PS, MOTS, ncopies, desc):
    """X: name prefix (xxx or xxxi); PS: corners; MOTS: list of (M, t)"""
    NC = len(PS); NP = len(MOTS); PT = [vec(p) for p in PS]
    pieces = [[sp.expand(M * p + t) for p in PS] for M, t in MOTS]
    rc = ' | '.join(['rfl'] * NC)
    w(f'/-- the corners of the {desc} -/')
    w(f'def {X}Pts : Set Space :=')
    w('  {' + ', '.join(PT[:4]) + ',\n    ' + ', '.join(PT[4:8]) + (',\n    ' + ', '.join(PT[8:]) if NC > 8 else '') + '}')
    w(f'/-- **the {desc}** -/')
    w(f'def {X} : Set Space := convexHull ℝ ({X}Pts a)')
    w(f'theorem isCompact_{X} : IsCompact ({X} a) := by')
    w(f'  have h : ({X}Pts a).Finite := by unfold {X}Pts; exact Set.toFinite _')
    w(f'  exact h.isCompact_convexHull (𝕜 := ℝ)')
    w(f'theorem convex_{X} : Convex ℝ ({X} a) := convex_convexHull ℝ _')
    w('')
    for k, (M, t) in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        nm = f'{X}m{k}'
        tv = vec(t)
        if 'a' not in tv: tv = tv[:-1] + ' + 0 * a]'
        w(f'noncomputable def {nm}M : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem {nm}M_ortho : OrthoR {nm}M := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [{nm}M] <;> ring_nf <;> nlinarith [sq3_mul]')
        w(f'noncomputable def {nm} : Space ≃ᵃⁱ[ℝ] Space := isoR {nm}M {nm}M_ortho {tv}')
        w('')
    w(f'noncomputable def {X}Fam : Fin {NP} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'{X}m{k} a' for k in range(NP)) + ']')
    w('')
    w('variable {a}')
    w('')
    for k, (M, t) in enumerate(MOTS):
        nm = f'{X}m{k}'
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs + t
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem {nm}_apply (z : Space) : {nm} a z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [{nm}, isoR_coord, {nm}M] <;> ring')
        w('')
    # the piece lies in the column, z in [a/3, 8a/3]; its images in the column, z in [a/3, 14a/3]
    w('set_option maxHeartbeats 4000000 in')
    w(f'theorem {X}_box (ha : 0 < a) : ∀ w ∈ {X} a, InCol0 a w := by')
    w(f'''  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ {X}Pts a, inner ℝ N v ≤ c) → ∀ z ∈ {X} a, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ {X}Pts a, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ {X} a, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ {X}Pts a, InCol0 a v := by
    intro v hv
    simp only [{X}Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with {rc} <;>
      simp only [InCol0] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [{HINTS}]
  intro z hz
  have b1 := pts 0 (-1) 0 0 (fun v hv => by obtain ⟨h, _, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 0 1 0 (sq3 / 3) (fun v hv => by obtain ⟨_, h, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts (-sq3) 1 0 0 (fun v hv => by obtain ⟨_, _, h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts sq3 (-1) 0 (2 * sq3 / 3) (fun v hv => by obtain ⟨_, _, _, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts (-sq3) (-1) 0 (-(sq3 / 3)) (fun v hv => by obtain ⟨_, _, _, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b6 := pts sq3 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b7 := pts 0 0 (-1) (-(a / 3)) (fun v hv => by obtain ⟨_, _, _, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b8 := pts 0 0 1 (8 * a / 3) (fun v hv => by obtain ⟨_, _, _, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
''')
    for k in range(NP):
        w('set_option maxHeartbeats 2000000 in')
        w(f'theorem {X}m{k}_box (ha : 0 < a) : ∀ z ∈ {X}m{k} a \'\' {X} a, InCol a z := by')
        w(f'  rintro _ ⟨w, hw, rfl⟩')
        w(f'  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := {X}_box ha w hw')
        w(f'  simp only [InCol, {X}m{k}_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>')
        w(f'    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,')
        w(f'      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,')
        w(f'      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,')
        w(f'      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]')
    w(f'''
theorem {X}Fam_box (ha : 0 < a) (k : Fin {NP}) : ∀ z ∈ {X}Fam a k '' {X} a, InCol a z := by
  fin_cases k
''' + '\n'.join(f'  · exact {X}m{k}_box ha' for k in range(NP)) + '\n')
    w('set_option hygiene false in')
    w(f'macro "{X}_cases" : tactic => `(tactic| (')
    w(f'  rintro _ ⟨v, hv, rfl⟩')
    w(f'  simp only [{X}Pts, mem_insert_iff, mem_singleton_iff] at hv')
    w(f'  rcases hv with {rc}))')
    w('set_option hygiene false in')
    w(f'macro "{X}_vcases" : tactic => `(tactic| (')
    w(f'  rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
    w(f'  simp only [{X}Pts, mem_insert_iff, mem_singleton_iff] at hv')
    w(f'  rcases hv with {rc}))')
    w('')
    Fc = facets(PS)
    cand = []
    for M, _ in MOTS:
        for n in Fc: cand.append(dropa(list(M * sp.Matrix(n))))
    cand += [[0, 0, 1]]
    npairs = 0
    for i, j in itertools.combinations(range(NP), 2):
        f = find_sep(cand, pieces[i], pieces[j]); assert f, ('int', i, j)
        N, cc = f; npairs += 1
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem {X}_int_{i}_{j} (ha : 0 < a) : volume ({X}m{i} a \'\' {X} a ∩ {X}m{j} a \'\' {X} a) = 0 := by')
        w(f'  simp only [{X}, image_hull]')
        w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(cc)} ?_ ?_ <;>')
        w(f'  · {X}_cases <;> rw [inner3] <;> simp [{X}m{i}_apply, {X}m{j}_apply] <;> nlinarith [{HINTS}]')
        w('')
    for sg, sn in ((1, 'up'), (-1, 'dn')):
        sh = sp.Matrix([0, 0, sg * 3 * a])
        for i in range(NP):
            for j in range(NP):
                B = [sp.expand(p + sh) for p in pieces[j]]
                f = find_sep(cand, pieces[i], B); assert f, (sn, i, j)
                N, cc = f; npairs += 1
                w('set_option maxHeartbeats 4000000 in')
                w(f'theorem {X}_{sn}_{i}_{j} (ha : 0 < a) :')
                w(f'    volume ({X}m{i} a \'\' {X} a ∩ ({vec(sh)} +ᵥ {X}m{j} a \'\' {X} a)) = 0 := by')
                w(f'  simp only [{X}, image_hull, ← convexHull_vadd]')
                w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(cc)} ?_ ?_')
                w(f'  · {X}_cases <;> rw [inner3] <;> simp [{X}m{i}_apply] <;> nlinarith [{HINTS}]')
                w(f'  · {X}_vcases <;> rw [inner3] <;> simp [{X}m{j}_apply, vadd_eq_add] <;> nlinarith [{HINTS}]')
                w('')
    # volume: cones from corner 0
    P1 = np.array([[ev(x, 1.0) for x in p] for p in PS]); hull = ConvexHull(P1)
    tets = []
    for t in hull.simplices:
        if 0 in t: continue
        i, j, k = [int(x) for x in t]
        Dt = sp.expand((PS[i] - PS[0]).dot((PS[j] - PS[i]).cross(PS[k] - PS[j])))
        if Dt == 0: continue
        vals = [ev(Dt, av) for av in SAMPLES]
        if all(v < 0 for v in vals): sg = -1
        elif all(v > 0 for v in vals): sg = 1
        else: raise AssertionError(('sign', t, Dt))
        tets.append(([0, i, j, k], Dt, sg))
    total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
    target = sp.expand(S3 * a / 2 / ncopies)
    assert sp.simplify(total - target) == 0, (total, target)
    cpl = []
    for i, j in itertools.combinations(range(1, NC), 2):
        n = list((PS[i] - PS[0]).cross(PS[j] - PS[0]))
        if all(sp.expand(x) == 0 for x in n): continue
        n = dropa(n); cpl.append((n, sp.expand(sum(n[r] * PS[0][r] for r in range(3)))))
    def tp(t): return [PS[i] for i in t[0]]
    tsep = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        found = None
        for n, c0 in cpl:
            for s_ in (1, -1):
                N = [sp.expand(s_ * x) for x in n]
                if sepcheck(N, s_ * c0, tp(tets[i]), tp(tets[j])): found = (N, sp.expand(s_ * c0)); break
            if found: break
        assert found, ('tet', i, j)
        tsep[(i, j)] = found
    for i, (t, Dt, sg) in enumerate(tets):
        w(f'def {X}T{i} (a : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[k] for k in t)}}}')
    w('')
    VOL = lean(target)
    TV = f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [{HINTS}])'
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem {X}_volume (ha : 0 < a) : ENNReal.ofReal {VOL} ≤ volume ({X} a) := by')
    for i in range(len(tets)):
        w(f'  have tsub{i} : {X}T{i} a ⊆ {X} a := by')
        w(f'    unfold {X}T{i}; apply convexHull_min _ (convex_{X} a)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [{X}Pts])')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('  have hsub : ' + ' ∪ '.join(f'{X}T{i} a' for i in range(len(tets))) + f' ⊆ {X} a :=')
    w('    ' + expr)
    for i, (t, Dt, sg) in enumerate(tets):
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume ({X}T{i} a) := tet_vol (by')
        w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N, c0 = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {TV} {TV})')
        e = parts[0]
        for q in parts[1:]: e = f'(null_union {e} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f'{X}T{i} a' for i in range(j)) + f') ∩ {X}T{j} a) = 0 := {e}')
    w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
    w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    Vs = [lean(sg * Dt / 6) for _, Dt, sg in tets]
    w(f'  have hsum : ENNReal.ofReal {VOL} ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
    w(f'    rw [show {VOL} = ' + ' + '.join(Vs) + ' by ring]')
    e = 'le_rfl'
    for _ in range(len(tets) - 1): e = f'hs _ _ _ ({e})'
    w(f'    exact {e}')
    w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    e = 'v0'
    for j in range(1, len(tets)): e = f'(union_ge (tet_meas _ _ _ _) n{j} {e} v{j})'
    w(f'  exact {e}')
    w('')
    # the tiling
    sumexpr = ''.join(f'{VOL} + (' for _ in range(NP)) + '0' + ')' * NP
    chain = 'hv0'
    for _ in range(NP): chain = f'(hs _ _ _ _ hv {chain})'
    w(f'''/-- **the tiling of the {desc}**: {NP} copies per period of the hexagonal column, columns by the lattice -/
theorem {X}_isTiling (ha : 0 < a) :
    IsTiling ({X} a) (fun p : Fin {NP} × (Fin 3 → ℤ) =>
      ({X}Fam a p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (xxxB a) p.2))) := by
  have hdet : rdet (xxxB a 0) (xxxB a 1) (xxxB a 2) = {NP} * {VOL} := by
    simp [xxxB, rdet]; ring
  have hpos : 0 < {NP} * {VOL} := by nlinarith [sq3_pos, mul_pos ha sq3_pos]
  refine tiling_of_cells (b := xxxB a) (by rw [hdet]; exact hpos.ne') (isCompact_{X} a) (convex_{X} a) ({X}Fam a) ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k\'''')
    for i in range(NP):
        for j in range(NP):
            if i == j: w('      · exact absurd ⟨rfl, rfl⟩ hkx')
            elif i < j: w(f'      · exact {X}_int_{i}_{j} ha')
            else: w(f'      · rw [inter_comm]; exact {X}_int_{j}_{i} ha')
    for sn, val, vv in (('up', '1', lean(3 * a)[1:-1]), ('dn', '-1', lean(-3 * a)[1:-1])):
        hn = 'hu' if sn == 'up' else 'hd'
        w(f'    by_cases {hn} : x 0 = 0 ∧ x 1 = 0 ∧ x 2 = {val}')
        w(f'    · obtain ⟨h0, h1, h2⟩ := {hn}')
        w(f'      rw [show latR (xxxB a) x = !₂[0, 0, {vv}] by rw [latR_xxxB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]')
        w(f'      fin_cases k <;> fin_cases k\'')
        for i in range(NP):
            for j in range(NP):
                w(f'      · exact {X}_{sn}_{i}_{j} ha')
    w(f'''    · exact xxx_far ha ({X}Fam_box ha k) ({X}Fam_box ha k') hx hu hd
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := {X}_volume ha
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show {NP} * {VOL} = {sumexpr} by ring]
    exact {chain[1:-1] if chain.startswith('(') else chain}

/-- **the {desc} fills space** -/
theorem {X}_fillsSpace (ha : 0 < a) : FillsSpace ({X} a) := ⟨_, _, {X}_isTiling ha⟩
''')
    return npairs, len(tets)

if __name__ == '__main__' and sys.argv[1:2] == ['lean']:
    OUT = sys.argv[2]
    V30 = order([euc(p) for p in vertices(PL30)]); V31 = order([euc(p) for p in vertices(PL31)])
    print('corners', len(V30), len(V31), file=sys.stderr)
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XXX and 7-XXXI (screw tetrahedra in the regular hexagonal column): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XXX ("1/3 of inclined prism of
regular hexagonal section", F11, 15 edges) and 7-XXXI ("1/2 of 7-XXX"). Construction of the 5 Dec study: Goldberg's
screw tetrahedron `(0,0,0), (1,0,a), (0,1,2a), (0,0,3a)` (in the frame `e1, e2` at 60 degrees) cut by the regular
hexagonal column (the corners of the triangle `(0,0), (1,0), (0,1)` cut at 1/3). Here in Euclidean coordinates
(frame point `(x, y)` is `(x + y/2, sq3 y/2)`), `sq3 = Real.sqrt 3` exact, for every `a > 0`.

* `xxx_isTiling`: the screw `S` (120 degrees about the column axis, up `a`) gives 3 pieces per period; the lattice
  `(0, -sq3/3, 0)`, `(1/2, -sq3/6, 0)`, `(0, 0, 3a)` (`S^3` is the third vector). Far translates by the slabs of the
  hexagon and by height (`xxx_far`); the translates by `(0, 0, +-3a)` and the pairs in one period by planes (generated
  by `scripts/gen_xxx.py`); the volume by cones from a corner.
* `xxxi_isTiling`: 7-XXXI, the half of 7-XXX cut by the plane through its 2-fold axis and the opposite edge; 6 pieces
  per period (`S^k` and `S^k` after the half-turn about that axis).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section ScrewHex

variable (a : ℝ)

/-- the regular hexagonal column (side 1/3), heights `[a/3, 8a/3]` -/
def InCol0 (a : ℝ) (z : Space) : Prop :=
  0 ≤ z 1 ∧ z 1 ≤ sq3 / 3 ∧ 0 ≤ sq3 * z 0 - z 1 ∧ sq3 * z 0 - z 1 ≤ 2 * sq3 / 3 ∧ sq3 / 3 ≤ sq3 * z 0 + z 1 ∧
    sq3 * z 0 + z 1 ≤ sq3 ∧ a / 3 ≤ z 2 ∧ z 2 ≤ 8 * a / 3

/-- the regular hexagonal column (side 1/3), heights `[a/3, 14a/3]` -/
def InCol (a : ℝ) (z : Space) : Prop :=
  0 ≤ z 1 ∧ z 1 ≤ sq3 / 3 ∧ 0 ≤ sq3 * z 0 - z 1 ∧ sq3 * z 0 - z 1 ≤ 2 * sq3 / 3 ∧ sq3 / 3 ≤ sq3 * z 0 + z 1 ∧
    sq3 * z 0 + z 1 ≤ sq3 ∧ a / 3 ≤ z 2 ∧ z 2 ≤ 14 * a / 3

/-- the lattice of the hexagonal columns, one screw period high -/
noncomputable def xxxB : Fin 3 → Space := ![!₂[0, -(sq3 / 3), 0], !₂[1 / 2, -(sq3 / 6), 0], !₂[0, 0, 3 * a]]

variable {a}

theorem latR_xxxB (x : Fin 3 → ℤ) :
    latR (xxxB a) x = !₂[(x 1 : ℝ) / 2, -(sq3 / 3) * (x 0 : ℝ) - sq3 / 6 * (x 1 : ℝ), 3 * a * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, xxxB, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 2000000 in
/-- **translates of the column by the lattice, other than `(0, 0, +-3a)`, are separated** -/
theorem xxx_far (ha : 0 < a) {A B : Set Space} (hA : ∀ z ∈ A, InCol a z) (hB : ∀ z ∈ B, InCol a z)
    {x : Fin 3 → ℤ} (hx : x ≠ 0) (hu : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1)) (hd : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1)) :
    volume (A ∩ (latR (xxxB a) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 3 * a := by linarith
  have hs := sq3_pos
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨p, q, r⟩ => hx (funext fun i => by fin_cases i <;> simp [p, q, r])
  rcases (by omega : 2 ≤ x 2 ∨ x 2 ≤ -2 ∨ 2 ≤ 2 * x 0 + x 1 ∨ 2 * x 0 + x 1 ≤ -2 ∨ 2 ≤ x 0 + 2 * x 1 ∨
      x 0 + 2 * x 1 ≤ -2 ∨ 2 ≤ x 1 - x 0 ∨ x 1 - x 0 ≤ -2) with h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 14 * a / 3) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := -(a / 3)) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (2 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := sq3 / 3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, -1, 0]) (c := 2 * sq3 / 3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, 1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (2 : ℝ) ≤ (x 1 : ℝ) - (x 0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 1 : ℝ) - (x 0 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := -(sq3 / 3)) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
''')
    w('variable (a)\n')
    r30 = emit(w, 'xxx', V30, SCR, 3, 'screw heptahedron 7-XXX')
    w('variable (a)\n')
    r31 = emit(w, 'xxxi', V31, SCR31, 6, 'half screw heptahedron 7-XXXI')
    w('''variable (a) in
/-- **Goldberg's 7-XXX**: a third of the inclined prism of regular hexagonal section (screw rise `a` per third) -/
def goldberg7XXX : Set Space := xxx a

variable (a) in
/-- **Goldberg's 7-XXXI**: half of 7-XXX -/
def goldberg7XXXI : Set Space := xxxi a

theorem goldberg7XXX_fillsSpace (ha : 0 < a) : FillsSpace (goldberg7XXX a) := xxx_fillsSpace ha
theorem goldberg7XXXI_fillsSpace (ha : 0 < a) : FillsSpace (goldberg7XXXI a) := xxxi_fillsSpace ha

end ScrewHex

end GoldbergRevisited''')
    open(OUT, 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), 'xxx', r30, 'xxxi', r31, file=sys.stderr)
