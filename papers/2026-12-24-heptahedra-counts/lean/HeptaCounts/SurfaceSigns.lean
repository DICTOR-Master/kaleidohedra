/-
# Theorem 6, the columns "spikes" and "pits": the sign of the angle deficit at every corner, every depth n, five builds

Heptahedra counts paper, Theorem 6. 1 January 2027. With Claude (Anthropic).

A corner X of the surface of the filled build is a spike if `0 < deficit B n X` and a pit if `deficit B n X < 0`, where the
deficit is 2π less the sum of the angles at X of the surface cells there. `spikes_*`, `pits_*`: their numbers, every n ≥ 0;
`no_flat_*`: no corner has deficit 0. The angles are exact: rational multiples of π and α = ∠(face centre, corner),
β = ∠(corner, next corner) seen from the centre of the solid, given as arccosines of numbers in ℚ(√5) or of their roots; the
signs follow from comparisons of cosines.
-/
import HeptaCounts.SurfaceAngles
import HeptaCounts.SurfaceCount
open Finset HeptaAngles
open scoped Real

namespace HeptaCells

variable {B : List Tet} {k : ℕ}

/-! ### Angles from dot products -/

theorem angR_arccos (u v : R3) : angR u v = Real.arccos (pdot u v / (√(pdot u u) * √(pdot v v))) := by
  rw [angR, InnerProductGeometry.angle, e3_inner, norm_eq_sqrt_real_inner, norm_eq_sqrt_real_inner, e3_inner, e3_inner]
theorem angR_eq {u v : R3} {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ ≤ π) (h : pdot u v / (√(pdot u u) * √(pdot v v)) = Real.cos θ) :
    angR u v = θ := by rw [angR_arccos, h, Real.arccos_cos h0 h1]
theorem angR_comm (u v : R3) : angR u v = angR v u := InnerProductGeometry.angle_comm _ _
theorem angR_neg_left (u v : R3) : angR (-u) v = π - angR u v := by rw [angR, map_neg, InnerProductGeometry.angle_neg_left]; rfl
theorem angR_neg_right (u v : R3) : angR u (-v) = π - angR u v := by rw [angR, map_neg, InnerProductGeometry.angle_neg_right]; rfl
theorem angR_neg_neg (u v : R3) : angR (-u) (-v) = angR u v := by rw [angR_neg_left, angR_neg_right]; ring
theorem ne_of_pdot {u : R3} (h : 0 < pdot u u) : e3 u ≠ 0 := by
  rw [Ne, e3_eq_zero]; rintro rfl; simp [pdot] at h
/-- the angle sum of a triangle -/
theorem tri_sum (u : R3) {v : R3} (h : 0 < pdot v v) : angR u v + angR u (u - v) + angR v (v - u) = π := by
  have := InnerProductGeometry.angle_add_angle_sub_add_angle_sub_eq_pi (e3 u) (ne_of_pdot h)
  rw [angR, angR, angR, map_sub, map_sub]; exact this
theorem iso {u v : R3} (h : 0 < pdot v v) (e : pdot u u = pdot v v) : angR u (u - v) = (π - angR u v) / 2 := by
  have h1 := tri_sum u h
  have h2 : angR u (u - v) = angR v (v - u) := by
    rw [angR, angR, map_sub, map_sub]
    apply InnerProductGeometry.angle_sub_eq_angle_sub_rev_of_norm_eq
    rw [norm_eq_sqrt_real_inner, norm_eq_sqrt_real_inner, e3_inner, e3_inner, e]
  linarith
theorem pdot_sub_sub (a b c d : R3) : pdot (a - b) (c - d) = pdot a c - pdot a d - pdot b c + pdot b d := by
  simp [pdot]; ring
theorem pdot_symm (a b : R3) : pdot a b = pdot b a := by simp [pdot]; ring
theorem pdot_neg_left (a b : R3) : pdot (-a) b = - pdot a b := by simp [pdot]; ring
theorem ray_dot (T : Tet) (i j : Fin 3) : pdot (ray T i) (ray T j) = ev (zvDot (g3 T i) (g3 T j)) := by
  have h2 := Real.goldenRatio_sq
  simp only [ray, pdot, evV, ev, zvDot, zpMul, zpAdd]
  push_cast
  linear_combination (((g3 T i).1.2 : ℝ) * (g3 T j).1.2 + (g3 T i).2.1.2 * (g3 T j).2.1.2 + (g3 T i).2.2.2 * (g3 T j).2.2.2) * h2

/-- three vectors, all of the same length and all at the same angle -/
theorem ang_reg {T : Tet} {d e : ℝ} (hd : 0 < d) (hde : e < d) (h : ∀ i j, pdot (ray T i) (ray T j) = if i = j then d else e) :
    (∀ i, oA T i = Real.arccos (e / d)) ∧ (∀ i k, i ≠ k → bA T i k = (π - Real.arccos (e / d)) / 2) ∧
    ∀ i j k, i ≠ j → k ≠ i → k ≠ j → hA T i j k = 2 * π / 3 := by
  have ang : ∀ i j, i ≠ j → angR (ray T i) (ray T j) = Real.arccos (e / d) := fun i j hij => by
    rw [angR_arccos, h, h, h, ite_eq_right hij, ite_eq_left rfl, ite_eq_left rfl, Real.mul_self_sqrt hd.le]
  refine ⟨fun i => ang _ _ (by revert i; decide), fun i k hik => ?_, fun i j k hij hki hkj => ?_⟩
  · rw [bA, show ray T k - ray T i = -(ray T i - ray T k) by abel, angR_neg_neg, iso (by rw [h]; simpa using hd) (by rw [h, h]; simp),
      ang i k hik]
  · refine angR_eq (by positivity) (by linarith [Real.pi_pos]) ?_
    rw [show 2 * π / 3 = π - π / 3 by ring, Real.cos_pi_sub, Real.cos_pi_div_three, pdot_sub_sub, pdot_sub_sub, pdot_sub_sub]
    simp only [h, ite_eq_right hij, ite_eq_right (Ne.symm hij), ite_eq_right hki, ite_eq_right (Ne.symm hki),
      ite_eq_right (Ne.symm hkj), ite_true]
    rw [Real.mul_self_sqrt (by linarith)]
    rw [div_eq_iff (fun h0 => by linarith)]; ring

/-- a face centre (index 0) and two neighbouring corners of a face: p = c·c = c·v, r = v·v, s = v·v' -/
theorem ang_iso {T : Tet} {p r s θ : ℝ} (hp : 0 < p) (hpr : p < r) (h : ∀ i j, pdot (ray T i) (ray T j) =
    (if i = 0 ∨ j = 0 then p else if i = j then r else s)) (h0 : 0 ≤ θ) (h1 : θ ≤ π) (hθ : (p - s) / (r - p) = Real.cos θ) :
    (oA T 0 = Real.arccos (s / r) ∧ oA T 1 = Real.arccos √(p / r) ∧ oA T 2 = Real.arccos √(p / r)) ∧
    (bA T 0 1 = π / 2 ∧ bA T 0 2 = π / 2 ∧ bA T 1 0 = π / 2 - Real.arccos √(p / r) ∧ bA T 2 0 = π / 2 - Real.arccos √(p / r) ∧
      bA T 1 2 = (π - Real.arccos (s / r)) / 2 ∧ bA T 2 1 = (π - Real.arccos (s / r)) / 2) ∧
    (hA T 0 1 2 = θ ∧ hA T 0 2 1 = θ) ∧ hA T 1 0 2 = π - θ / 2 ∧ hA T 1 2 0 = π - θ / 2 ∧ hA T 2 0 1 = π - θ / 2 ∧ hA T 2 1 0 = π - θ / 2 := by
  have hr : 0 < r := hp.trans hpr
  have g00 : pdot (ray T 0) (ray T 0) = p := by rw [h]; simp
  have g0 : ∀ i, pdot (ray T 0) (ray T i) = p := fun i => by rw [h]; simp
  have g0' : ∀ i, pdot (ray T i) (ray T 0) = p := fun i => by rw [h]; simp
  have gr : ∀ i, i ≠ 0 → pdot (ray T i) (ray T i) = r := fun i hi => by rw [h]; simp [hi]
  have gs : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → pdot (ray T i) (ray T j) = s := fun i j hi hj hij => by rw [h]; simp [hi, hj, hij]
  have a12 : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → angR (ray T i) (ray T j) = Real.arccos (s / r) := fun i j hi hj hij => by
    rw [angR_arccos, gs i j hi hj hij, gr i hi, gr j hj, Real.mul_self_sqrt hr.le]
  have a0 : ∀ i, i ≠ 0 → angR (ray T 0) (ray T i) = Real.arccos √(p / r) := fun i hi => by
    rw [angR_arccos, g0, g00, gr i hi, Real.sqrt_div hp.le]
    congr 1
    have := Real.mul_self_sqrt hp.le
    have h3 : √p ≠ 0 := (Real.sqrt_pos.mpr hp).ne'
    have h4 : √r ≠ 0 := (Real.sqrt_pos.mpr hr).ne'
    field_simp
    linarith [Real.sq_sqrt hp.le]
  have b0 : ∀ i, i ≠ 0 → bA T 0 i = π / 2 := fun i hi => by
    refine angR_eq (by positivity) (by linarith [Real.pi_pos]) ?_
    rw [Real.cos_pi_div_two, show ray T i - ray T 0 = ray T i - ray T 0 from rfl,
      show pdot (-ray T 0) (ray T i - ray T 0) = pdot (ray T 0) (ray T 0) - pdot (ray T 0) (ray T i) by simp [pdot]; ring, g00, g0]
    simp
  have bi : ∀ i, i ≠ 0 → bA T i 0 = π / 2 - Real.arccos √(p / r) := fun i hi => by
    have h1 := tri_sum (ray T i) (v := ray T 0) (by rw [g00]; exact hp)
    have h2 := b0 i hi
    rw [bA, show ray T i - ray T 0 = -(ray T 0 - ray T i) by abel, angR_neg_neg] at h2
    rw [angR_comm (ray T i) (ray T 0), a0 i hi, h2] at h1
    rw [bA, show ray T 0 - ray T i = -(ray T i - ray T 0) by abel, angR_neg_neg]; linarith
  have bb : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → bA T i j = (π - Real.arccos (s / r)) / 2 := fun i j hi hj hij => by
    rw [bA, show ray T j - ray T i = -(ray T i - ray T j) by abel, angR_neg_neg, iso (by rw [gr j hj]; exact hr)
      (by rw [gr i hi, gr j hj]), a12 i j hi hj hij]
  have h0j : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → hA T 0 i j = θ := fun i j hi hj hij => by
    refine angR_eq h0 h1 ?_
    rw [← hθ, pdot_sub_sub, pdot_sub_sub, pdot_sub_sub]
    simp only [g00, g0, g0', gr i hi, gr j hj, gs i j hi hj hij]
    rw [show p - p - p + r = r - p by ring, show r - p - p + p = r - p by ring, Real.mul_self_sqrt (by linarith)]
    congr 1; ring
  have hxy : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → angR (ray T i - ray T 0) (ray T i - ray T j) = θ / 2 := fun i j hi hj hij => by
    have e1 := h0j i j hi hj hij
    rw [hA, show ray T 0 - ray T i = -(ray T i - ray T 0) by abel, angR_neg_left] at e1
    have e2 : ∀ l, l ≠ 0 → pdot (ray T l - ray T 0) (ray T l - ray T 0) = r - p := fun l hl => by
      rw [pdot_sub_sub, gr l hl, g0, g0', g00]; ring
    have := iso (u := ray T i - ray T 0) (v := ray T j - ray T 0) (by rw [e2 j hj]; linarith) (by rw [e2 i hi, e2 j hj])
    rw [show ray T i - ray T 0 - (ray T j - ray T 0) = ray T i - ray T j by abel] at this
    rw [this]; linarith
  have h1j : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → hA T i 0 j = π - θ / 2 ∧ hA T i j 0 = π - θ / 2 := fun i j hi hj hij => by
    constructor
    · rw [hA, show ray T j - ray T i = -(ray T i - ray T j) by abel, angR_neg_right, hxy i j hi hj hij]
    · rw [hA, show ray T 0 - ray T i = -(ray T i - ray T 0) by abel, angR_neg_right, angR_comm, hxy i j hi hj hij]
  have n1 : (1 : Fin 3) ≠ 0 := by decide
  have n2 : (2 : Fin 3) ≠ 0 := by decide
  have n12 : (1 : Fin 3) ≠ 2 := by decide
  refine ⟨⟨a12 1 2 n1 n2 n12, ?_, a0 1 n1⟩, ⟨b0 1 n1, b0 2 n2, bi 1 n1, bi 2 n2, bb 1 2 n1 n2 n12, bb 2 1 n2 n1 n12.symm⟩,
    ⟨h0j 1 2 n1 n2 n12, h0j 2 1 n2 n1 n12.symm⟩, (h1j 1 2 n1 n2 n12).1, (h1j 1 2 n1 n2 n12).2, (h1j 2 1 n2 n1 n12.symm).1,
    (h1j 2 1 n2 n1 n12.symm).2⟩
  rw [← a0 2 n2, angR_comm]; rfl

/-! ### The sums as whole combinations of π/60, α/60, β/60 -/

abbrev Z3 := ℤ × ℤ × ℤ
/-- (x, y, z) stands for (xπ + yα + zβ)/60 -/
noncomputable def val3 (α β : ℝ) : Z3 →+ ℝ where
  toFun x := (x.1 * π + x.2.1 * α + x.2.2 * β) / 60
  map_zero' := by simp
  map_add' x y := by simp; ring
/-- the sum in one cone at a point with pattern q, for angles o (tip), b, h (hexagon) -/
def co (o : Fin 3 → Z3) (b : Fin 3 → Fin 3 → Z3) (h : Fin 3 → Z3) (q : P3) : Z3 :=
  if ∃ i, g3 q i = 1 then
    ∑ i, if g3 q i = 1 then ∑ j, (if j ≠ i ∧ g3 q j = 2 then
      h i + b i (thd i j) + (if g3 q (thd i j) = 2 then b i (thd i j) else 0) else 0) else 0
  else ∑ i, if g3 q i = 2 then o i else 0

theorem angS_co {T : Tet} {α β : ℝ} {o : Fin 3 → Z3} {b : Fin 3 → Fin 3 → Z3} {h : Fin 3 → Z3}
    (ho : ∀ i, oA T i = val3 α β (o i)) (hb : ∀ i k, i ≠ k → bA T i k = val3 α β (b i k))
    (hh : ∀ i j k, i ≠ j → k ≠ i → k ≠ j → hA T i j k = val3 α β (h i)) (q : P3) : angS T q = val3 α β (co o b h q) := by
  unfold angS co
  rw [apply_ite (val3 α β), map_sum, map_sum]
  simp only [apply_ite (val3 α β), map_sum, map_add, map_zero, ho]
  congr 1
  refine sum_congr rfl (fun i _ => ?_)
  congr 1
  refine sum_congr rfl (fun j _ => ?_)
  by_cases e : j ≠ i ∧ g3 q j = 2
  · have hk := thd_spec i j (Ne.symm e.1)
    rw [ite_eq_left e, ite_eq_left e, hb _ _ hk.1.symm, hh _ _ _ (Ne.symm e.1) hk.1 hk.2.1]
  · rw [ite_eq_right e, ite_eq_right e]

/-- the sign of the deficit at every corner point, from finitely many checks -/
theorem sign_cand (hB : IsBuild B k) (hnd : B.Nodup) {α β : ℝ} {o : Fin 3 → Z3} {b : Fin 3 → Fin 3 → Z3} {h : Fin 3 → Z3}
    (ho : ∀ T ∈ B, ∀ i, oA T i = val3 α β (o i)) (hb : ∀ T ∈ B, ∀ i k, i ≠ k → bA T i k = val3 α β (b i k))
    (hh : ∀ T ∈ B, ∀ i j k, i ≠ j → k ≠ i → k ≠ j → hA T i j k = val3 α β (h i))
    (N : Fin 3 → ZP) (hN : ∀ T ∈ B, ∀ i, zvDot (g3 T i) (g3 T i) = N i)
    (hsym : ∀ q ∈ patsL, ∀ σ : Equiv.Perm (Fin 3), (∀ i, g3 q i ≠ 0 → N (σ i) = N i) → co o b h (act σ q) = co o b h q)
    (l : P3 → ℕ) (hl : ∀ T ∈ B, ∀ q ∈ patsL, (around B T q).length = l q) (sg : P3 → ℤ) (D : List (Z3 × ℤ))
    (hD : ∀ q ∈ patsL, ((120, 0, 0) - (l q : ℤ) • co o b h q, sg q) ∈ D)
    (hs : ∀ x ∈ D, (x.2 = 1 ∧ 0 < val3 α β x.1) ∨ (x.2 = -1 ∧ val3 α β x.1 < 0) ∨ (x.2 = 0 ∧ val3 α β x.1 = 0))
    {n : ℕ} {T : Tet} (hT : T ∈ B) {p : P3} (hp : isC n p) :
    (0 < deficit B n (L T (toR p)) ↔ sg (pat p) = 1) ∧ (deficit B n (L T (toR p)) < 0 ↔ sg (pat p) = -1) := by
  have hq := List.mem_toFinset.mp (pat_mem hp)
  have e := deficit_cand hB hnd (fun q => val3 α β (co o b h q)) (fun T hT q _ => angS_co (ho T hT) (hb T hT) (hh T hT) q)
    (fun T hT q hq T' hT' σ hσ => by
      rw [hsym q hq σ (fun i hi => by rw [← hN T' (mem_around.mp hT').1, ← hN T hT, hσ i hi])]) hT hp
  have e' : deficit B n (L T (toR p)) = val3 α β ((120, 0, 0) - (l (pat p) : ℤ) • co o b h (pat p)) := by
    rw [e, hl T hT _ hq, map_sub, map_zsmul]
    simp [val3]; ring
  rw [e']
  rcases hs _ (hD _ hq) with ⟨h1, h2⟩ | ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> simp only at h1 h2 <;> rw [h1]
  · exact ⟨⟨fun _ => rfl, fun _ => h2⟩, ⟨fun h => absurd h (not_lt.mpr h2.le), fun h => absurd h (by decide)⟩⟩
  · exact ⟨⟨fun h => absurd h (not_lt.mpr h2.le), fun h => absurd h (by decide)⟩, ⟨fun _ => rfl, fun _ => h2⟩⟩
  · rw [h2]; exact ⟨⟨fun h => absurd h (lt_irrefl _), fun h => absurd h (by decide)⟩, ⟨fun h => absurd h (lt_irrefl _), fun h => absurd h (by decide)⟩⟩

theorem Wq_sg (B : List Tet) (sg : P3 → ℤ) (z : ℤ) (q : P3) :
    Wq B (fun T q => Cnr B T q ∧ sg q = z) q = if sg q = z then Wq B (Cnr B) q else 0 := by
  unfold Wq
  split_ifs with h <;> simp [h]

/-- the number of corners with a given sign of the deficit, from the weights -/
theorem sign_count (hB : IsBuild B k) (hnd : B.Nodup) (hm : ∀ T ∈ B, ∀ q ∈ patsL, (around B T q).length ∣ 120) (sg : P3 → ℤ)
    (z : ℤ) (n : ℕ) (Q : ℝ → Prop) (hQ : ∀ T ∈ B, ∀ p, isC n p → (Q (deficit B n (L T (toR p))) ↔ sg (pat p) = z))
    (v : Fin 5 → ℕ) (hv : ∀ c, Wc B (fun T q => Cnr B T q ∧ sg q = z) c = 120 * v c) :
    2 * {X | IsCorner (filled B n) X ∧ Q (deficit B n X)}.ncard =
      v 0 * (2 * n ^ 2) + v 1 * (2 * n) + v 2 * 2 + v 3 * (n * (n + 1)) + v 4 * (2 * (n + 1)) := by
  rw [← count_classes hB hnd n (fun T q => Cnr B T q ∧ sg q = z) (fun T hT T' hT' p p' hp hp' e h =>
    ⟨(corner_iff hB hT' hp').mp (e ▸ (corner_iff hB hT hp).mpr h.1), (hQ T' hT' p' hp').mp (e ▸ (hQ T hT p hp).mpr h.2)⟩) hm v hv]
  congr 2
  ext X
  constructor
  · rintro ⟨h, h'⟩
    obtain ⟨T, hT, p, hp, rfl⟩ := corner_lattice hB h
    exact ⟨T, hT, p, hp, rfl, (corner_iff hB hT hp).mp h, (hQ T hT p hp).mp h'⟩
  · rintro ⟨T, hT, p, hp, rfl, h, h'⟩; exact ⟨(corner_iff hB hT hp).mpr h, (hQ T hT p hp).mpr h'⟩

theorem no_flat (hB : IsBuild B k) (sg : P3 → ℤ) (h1 : ∀ q ∈ patsL, sg q = 1 ∨ sg q = -1 ∨ sg q = 0)
    (h2 : ∀ T ∈ B, ∀ q ∈ patsL, sg q = 0 → ¬ Cnr B T q) {n : ℕ} (hs : ∀ T ∈ B, ∀ p, isC n p →
      (0 < deficit B n (L T (toR p)) ↔ sg (pat p) = 1) ∧ (deficit B n (L T (toR p)) < 0 ↔ sg (pat p) = -1)) {X : R3}
    (h : IsCorner (filled B n) X) : deficit B n X ≠ 0 := by
  obtain ⟨T, hT, p, hp, rfl⟩ := corner_lattice hB h
  have hq := List.mem_toFinset.mp (pat_mem hp)
  have hc := (corner_iff hB hT hp).mp h
  rcases h1 _ hq with e | e | e
  · exact ((hs T hT p hp).1.mpr e).ne'
  · exact ((hs T hT p hp).2.mpr e).ne
  · exact absurd hc (h2 T hT _ hq e)

end HeptaCells
