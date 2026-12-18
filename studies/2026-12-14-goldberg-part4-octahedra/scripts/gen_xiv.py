"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Cell13Third.lean: 8-XIV = one third of 13-III (P4Cell13.lean, k = 1, h = 2),
cut by half-planes from the 3-fold axis of the up piece (exact_xiv.py: half-planes through corners of the flat hexagon, 30 or 90
degrees, give F8 E16 1052-28). Done in the triangular frame (u, v, z), x = u + v/2, y = sqrt3/2 v, where the cell, the 120-degree
turn R' = [[-1,-1,0],[1,0,0],[0,0,1]] and the half-planes are rational; moved into space by fillsSpace_frame_inter_of_cover (in this
module): the real turn by 120 degrees about the z-axis satisfies R (E z) = E (R' z). Every check exact (Fractions) and asserted
before Lean is written: R' keeps the cell, the three wedges cover the cell's sign cells, separating planes, the formula of the
third, and a CONTROL direction (0 degrees, a corner of the triangle) giving another formula. With Claude (Anthropic)."""
import itertools, math
from fractions import Fraction as R
from exact_parts import polytope, faces, signature, volume
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a_, b_): return (a_[1]*b_[2]-a_[2]*b_[1], a_[2]*b_[0]-a_[0]*b_[2], a_[0]*b_[1]-a_[1]*b_[0])
_src = open('exact_xiv.py').read(); _g = {'__file__': 'exact_xiv.py', '__name__': 'xiv'}; exec(_src[:_src.index('allok = True; area')], _g)
Q3, Z, q, piece, A, B, C = _g['Q3'], _g['Z'], _g['q'], _g['piece'], _g['A'], _g['B'], _g['C']
HH = 2
Vq, Fq, Hq = piece((Z, Z), C + A, B + C, q(1), q(HH), True)
def to_frame(p):
    assert p[0].b == 0 and p[1].a == 0 and p[2].b == 0; v_ = 2 * p[1].b; return (p[0].a - v_ / 2, v_, p[2].a)
V = sorted(to_frame(p) for p in Vq)
def hullH(P0):
    H = []
    for a_, b_, c_ in itertools.combinations(P0, 3):
        n = cross([b_[i] - a_[i] for i in range(3)], [c_[i] - a_[i] for i in range(3)])
        if not any(n): continue
        d = dot(n, a_); sd = [dot(n, p_) - d for p_ in P0]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        gm = max(abs(x) for x in n); key = (tuple(R(x) / gm for x in n), R(d) / gm)
        if key not in H: H.append(key)
    return H
H = hullH(V); F0 = faces(V, H); VOL = volume(V, F0)
Rp = [[-1, -1, 0], [1, 0, 0], [0, 0, 1]]
def mul(M1, M2): return [[sum(M1[i][l] * M2[l][j] for l in range(3)) for j in range(3)] for i in range(3)]
def app(M, v): return tuple(sum(M[i][j] * v[j] for j in range(3)) for i in range(3))
I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]; R2 = mul(Rp, Rp); assert mul(R2, Rp) == I3
TAU = [I3, Rp, R2]; INV = [I3, R2, Rp]
assert {app(Rp, v) for v in V} == set(V), "R' keeps the cell"
def n_of(w): return (-w[1], w[0], R(0))            # inner(n_of(w), z) = det2(w, z)
def wedge(w0):   # z between w0 and R'w0 (120 degrees counterclockwise; E keeps orientation): det2(w0, z) >= 0, det2(z, w1) >= 0
    w1 = app(Rp, (w0[0], w0[1], 0))
    return [n_of(w0), tuple(-x for x in n_of(w1))]
def third(w0):
    Hw = H + [(tuple(-x for x in f), R(0)) for f in wedge(w0)]
    Vw = polytope(Hw); Fw = faces(Vw, Hw); return Vw, signature(Vw, Fw), volume(Vw, Fw)
res = {}
for nm, w0 in (('30', (R(1), R(1), 0)), ('90', (R(-1), R(2), 0)), ('0 (control)', (R(1), R(0), 0))):
    Vw, sg, vw = third(w0); res[nm] = (w0, sg, vw == VOL / 3); print(f'half-planes at {nm} deg (frame direction {w0[:2]}): {sg}, volume a third: {vw == VOL / 3}')
pick = next(nm for nm in ('90', '30') if res[nm][1].endswith('1052-28') and res[nm][2])
ctrl_ok = not res['0 (control)'][1].endswith('1052-28')
W0 = res[pick][0]; CF = wedge(W0)
# sign cells of the three boundary lines, and which wedge image holds each cell (cones in the plane: test on unit directions)
lines = [n_of(app(M, (W0[0], W0[1], 0))) for M in TAU]
imgs = [[app([[M[j][i] for j in range(3)] for i in range(3)], f) if False else None for f in CF] for M in TAU]
def in_img(k, d):   # d (a plane direction) in TAU[k] C' <=> INV[k] d in C'
    e = app(INV[k], d); return all(dot(f, e) >= 0 for f in CF)
dirs = [(R(math.cos(2 * math.pi * i / 72)).limit_denominator(1000), R(math.sin(2 * math.pi * i / 72)).limit_denominator(1000), R(0)) for i in range(72)]
cells = {}
for sg in itertools.product((1, -1), repeat=3):
    ds = [d for d in dirs if all(s * dot(l, d) > 0 for s, l in zip(sg, lines))]
    if not ds: cells[sg] = 0; continue          # only the axis (the three forms sum to zero): the wedge itself
    k = next((k for k in range(3) if all(in_img(k, d) for d in ds)), None); assert k is not None, sg; cells[sg] = k
print('sign cells -> wedge', cells)
# separating planes between the wedge images (a boundary line, through the axis)
seps = {}
for a, b in itertools.permutations(range(3), 2):
    for l in lines:
        for s in (1, -1):
            N = tuple(s * x for x in l)
            if all(dot(N, app(TAU[a], d)) <= 0 for d in dirs if all(dot(f, d) >= 0 for f in CF)) and \
               all(dot(N, app(TAU[b], d)) >= 0 for d in dirs if all(dot(f, d) >= 0 for f in CF)):
                seps[(a, b)] = N; break
        if (a, b) in seps: break
    assert (a, b) in seps, (a, b)
# ---------------- Lean
def fr(x):
    x = R(x)
    if x.denominator == 1: return f'{x.numerator}' if x >= 0 else f'({x.numerator})'
    return f'({x.numerator}/{x.denominator})' if x >= 0 else f'(-{-x.numerator}/{x.denominator})'
vec = lambda v: '!₂[' + ', '.join(fr(x) for x in v) + ']'
num = lambda x: fr(x)
NV = len(V); RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
L = []; Wr = L.append
Wr(f'''module

public import GoldbergRevisited.P4Cell13
public import GoldbergRevisited.Hepta7XXII

@[expose] public section

/-!
# Goldberg's 8-XIV (a third of 13-III) fills space

M. Goldberg, "On the space-filling octahedra" (1981), Section 5: 8-XIV (F136, 16 edges, 1052-28) is one third of the 13-faced
triangular prism honeycomb cell 13-III. Here (exact check `exact_xiv.py`): 13-III of `P4Cell13.lean` (`k = 1`, `h = 2`) cut by
the half-planes from its 3-fold axis through the corners of its flat hexagon at {pick} and {int(pick) + 120} degrees (F8 E16 1052-28).

The cut is made in the triangular frame `hexF`, where the turn by 120 degrees is the rational map `(u, v, z) ↦ (-u - v, u, z)`;
`fillsSpace_frame_inter_of_cover` moves the split into space, where it is the turn by 120 degrees about the z-axis.
Generated by `scripts/gen_xiv.py` of the Part IV study (exact: the turn keeps the cell, the cover cells, the separating planes).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- **a split found in a frame**: `fillsSpace_inter_of_cover` for `E '' Q`, the maps given in the frame -/
theorem fillsSpace_frame_inter_of_cover {{n : ℕ}} (E : Space ≃ₗ[ℝ] Space) {{Q C : Set Space}} (hQ : FillsSpace (E '' Q))
    (hQc : IsCompact Q) (hQv : Convex ℝ Q) (hC : IsClosed C) (hCv : Convex ℝ C) (τ' : Fin n → Space ≃ᵃ[ℝ] Space)
    (τ : Fin n → Space ≃ᵃⁱ[ℝ] Space) (hconj : ∀ j z, τ j (E z) = E (τ' j z)) (hsub : ∀ j, τ' j '' Q ⊆ Q)
    (hcov : ∀ z ∈ Q, ∃ j, ∃ c ∈ Q ∩ C, τ' j c = z)
    (hdis : Pairwise fun j k => Disjoint (interior (τ' j '' C)) (interior (τ' k '' C))) : FillsSpace (E '' (Q ∩ C)) := by
  let Eh : Space ≃ₜ Space := E.toContinuousLinearEquiv.toHomeomorph
  have hEh : ∀ z, Eh z = E z := fun z => rfl
  have hEc : Continuous (E : Space → Space) := Eh.continuous
  have himg : ∀ (S : Set Space), Eh '' S = E '' S := fun S => rfl
  have hτ : ∀ j (S : Set Space), τ j '' (E '' S) = E '' (τ' j '' S) := by
    intro j S; rw [Set.image_image, Set.image_image]; congr 1; funext z; exact hconj j z
  rw [Set.image_inter E.injective]
  refine fillsSpace_inter_of_cover hQ (hQc.image hEc) (hQv.linear_image (E : Space →ₗ[ℝ] Space)) ?_
    (hCv.linear_image (E : Space →ₗ[ℝ] Space)) τ ?_ ?_ ?_
  · rw [← himg]; exact Eh.isClosedMap C hC
  · intro j; rw [hτ]; exact Set.image_mono (hsub j)
  · rintro _ ⟨w, hw, rfl⟩
    obtain ⟨j, c, ⟨hcQ, hcC⟩, hc⟩ := hcov w hw
    exact ⟨j, E c, ⟨⟨c, hcQ, rfl⟩, ⟨c, hcC, rfl⟩⟩, by rw [hconj, hc]⟩
  · intro j k hjk
    rw [hτ, hτ, ← himg, ← himg, ← Eh.image_interior, ← Eh.image_interior]
    exact (Set.disjoint_image_iff Eh.injective).mpr (hdis hjk)

section Cell13Third

def t13R1 : Fin 3 → Fin 3 → ℝ := ![![-1, -1, 0], ![1, 0, 0], ![0, 0, 1]]
def t13R2 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![-1, -1, 0], ![0, 0, 1]]
def t13I : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

theorem t13R1_h1 (z : Space) : matL t13R1 (matL t13R2 z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, t13R1, t13R2] <;> ring
theorem t13R1_h2 (z : Space) : matL t13R2 (matL t13R1 z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, t13R1, t13R2] <;> ring
theorem t13I_h (z : Space) : matL t13I (matL t13I z) = z := by
  ext i; fin_cases i <;> simp [matL_apply, t13I]

/-- the turns by 0, 120 and 240 degrees in the frame -/
noncomputable def t13T0 : Space ≃ᵃ[ℝ] Space := affR t13I t13I t13I_h t13I_h 0
noncomputable def t13T1 : Space ≃ᵃ[ℝ] Space := affR t13R1 t13R2 t13R1_h1 t13R1_h2 0
noncomputable def t13T2 : Space ≃ᵃ[ℝ] Space := affR t13R2 t13R1 t13R1_h2 t13R1_h1 0

theorem t13T0_apply (z : Space) : t13T0 z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [t13T0, affR_coord, t13I]
theorem t13T1_apply (z : Space) : t13T1 z = !₂[-z 0 - z 1, z 0, z 2] := by
  ext i; fin_cases i <;> simp [t13T1, affR_coord, t13R1] <;> ring
theorem t13T2_apply (z : Space) : t13T2 z = !₂[z 1, -z 0 - z 1, z 2] := by
  ext i; fin_cases i <;> simp [t13T2, affR_coord, t13R2] <;> ring

/-- the turn by 120 degrees about the z-axis, in space -/
noncomputable def t13S1 : Fin 3 → Fin 3 → ℝ := ![![-1/2, -(√3/2), 0], ![√3/2, -1/2, 0], ![0, 0, 1]]
noncomputable def t13S2 : Fin 3 → Fin 3 → ℝ := ![![-1/2, √3/2, 0], ![-(√3/2), -1/2, 0], ![0, 0, 1]]

theorem t13S1_ortho : OrthoR t13S1 := by
  have h3 : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  simp only [OrthoR, t13S1, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> first | ring1 | linear_combination (1/4 : ℝ) * h3
theorem t13S2_ortho : OrthoR t13S2 := by
  have h3 : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  simp only [OrthoR, t13S2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> first | ring1 | linear_combination (1/4 : ℝ) * h3
theorem t13I_ortho : OrthoR t13I := by simp only [OrthoR, t13I]; norm_num

noncomputable def t13tau' : Fin 3 → Space ≃ᵃ[ℝ] Space := ![t13T0, t13T1, t13T2]
noncomputable def t13tau : Fin 3 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR t13I t13I_ortho 0, isoR t13S1 t13S1_ortho 0, isoR t13S2 t13S2_ortho 0]

theorem t13_conj : ∀ j z, t13tau j (hexF z) = hexF (t13tau' j z) := by
  have h3' : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  intro j z
  fin_cases j <;> (ext i; fin_cases i <;> simp [t13tau, t13tau', isoR_coord, t13I, t13S1, t13S2, hexF_apply, t13T0_apply,
    t13T1_apply, t13T2_apply] <;> ring_nf <;> (try simp only [h3']) <;> (try ring))

set_option maxHeartbeats 4000000 in
theorem t13_sub : ∀ j, t13tau' j '' c13 ⊆ c13 := by
  intro j
  rw [c13, image_hullA]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [c13Pts, mem_insert_iff, mem_singleton_iff] at hv
  fin_cases j <;> ({RC} <;> simp [t13tau', t13T0_apply, t13T1_apply, t13T2_apply, c13Pts] <;> norm_num)

/-- the wedge of 120 degrees about the z-axis (in the frame) -/
def t13cone : Set Space :=
  {{z | 0 ≤ inner ℝ ({vec(CF[0])} : Space) z}} ∩ {{z | 0 ≤ inner ℝ ({vec(CF[1])} : Space) z}}

theorem isClosed_t13cone : IsClosed t13cone :=
  (isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))
theorem convex_t13cone : Convex ℝ t13cone :=
  (convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)
''')
apply = ['t13T0_apply', 't13T1_apply', 't13T2_apply']
Wr('theorem t13_disj : Pairwise fun j k => Disjoint (interior (t13tau\' j \'\' t13cone)) (interior (t13tau\' k \'\' t13cone)) := by\n  intro j k hjk\n  fin_cases j <;> fin_cases k')
for a in range(3):
    for b in range(3):
        if a == b: Wr('  · exact absurd rfl hjk'); continue
        N = seps[(a, b)]; i0 = next(i for i in range(3) if N[i] != 0)
        Wr(f'  · refine disjoint_interior_of_sides (N := {vec(N)}) (ne_zero_of_coord {i0} (by simp)) (c := 0) ?_ ?_')
        for side, k in (('le', a), ('ge', b)):
            Wr(f'    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩\n      simp only [mem_ofPred_eq, inner3] at h1 h2')
            Wr(f'      change {"inner ℝ _ (t13tau' " + str(k) + " c) ≤ 0" if side == "le" else "0 ≤ inner ℝ _ (t13tau' " + str(k) + " c)"}')
            Wr(f'      simp only [t13tau\', Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]\n      rw [{apply[k]}]\n      simp [inner3] at h1 h2 ⊢; nlinarith')
Wr('')
Wr('set_option maxHeartbeats 8000000 in\ntheorem t13_cover : ∀ z ∈ c13, ∃ j, ∃ c ∈ c13 ∩ t13cone, t13tau\' j c = z := by\n  intro z hz')
Wr('  ' + ' <;> '.join(f'rcases le_total 0 ({num(l[0])} * z 0 + {num(l[1])} * z 1) with h{i} | h{i}' for i, l in enumerate(lines)))
for sg in itertools.product((1, -1), repeat=3):
    k = cells[sg]
    if k is None:
        Wr(f'  · exfalso; nlinarith'); continue
    ki = [0, 2, 1][k]
    Wr(f'  · refine ⟨{k}, t13tau\' {ki} z, ⟨t13_sub {ki} ⟨z, hz, rfl⟩, ?_⟩, ?_⟩')
    Wr(f'    · simp only [t13cone, mem_inter_iff, mem_ofPred_eq, t13tau\', Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, {apply[ki]}]\n      simp [inner3]; refine ⟨?_, ?_⟩ <;> nlinarith')
    Wr(f'    · simp only [t13tau\', Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]\n      rw [{apply[ki]}, {apply[k]}]; ext i; fin_cases i <;> simp <;> ring')
Wr('')
Wr(f'''/-- **Goldberg's 8-XIV**: a third of 13-III ({res[pick][1].split()[-1]}), cut in the frame and placed in space by `hexF` -/
def goldberg8XIV : Set Space := hexF '' (c13 ∩ t13cone)

/-- **8-XIV fills space** -/
theorem goldberg8XIV_fillsSpace : FillsSpace goldberg8XIV :=
  fillsSpace_frame_inter_of_cover hexF goldberg13III_fillsSpace isCompact_c13 convex_c13 isClosed_t13cone convex_t13cone
    t13tau' t13tau t13_conj t13_sub t13_cover t13_disj

end Cell13Third

end GoldbergRevisited
''')
ok = res[pick][1].endswith('1052-28') and res[pick][2] and ctrl_ok
open('P4Cell13Third.lean', 'w').write('\n'.join(L))
print('picked', pick, res[pick][1], '| control', res['0 (control)'][1])
print('written P4Cell13Third.lean,', sum(x.count('\n') + 1 for x in L), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (third formula or control)')
