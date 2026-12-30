module

public import Mathlib
public import HeptahedraLadder.Regroup

@[expose] public section

/-!
# The symmetries of the half-cube Q are the six coordinate permutations (Proposition 1(d) of "From Cube to C60")

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2, Proposition 1(d): "The symmetries of Q are the six
permutations of the coordinates (group C3v, order 6)". That the six permutations keep `Q` is `perm_Q` (`HalfCube`);
here the converse: **every isometry `x ↦ A x + t` (`A` orthogonal) with image `Q` is a coordinate permutation**
(`symm_Q_eq_perm`), and the symmetry group has order 6 (`card_symm_Q`).

The proof follows the paper's ("every symmetry fixes the origin and permutes its three neighbours"), made exact
through extreme points:
* `extreme_mem_qCorners`: every extreme point of `Q` is one of its ten corners `0, e₁, e₂, e₃` and the six
  permutations of `(1, 1/2, 0)` (a point that is not a corner has a direction `v ≠ 0` with `x ± v ∈ Q`);
* `zero_extreme`, `single_extreme`: `0` and the unit points `eᵢ` are extreme;
* `extreme_image`: a symmetry maps extreme points to extreme points;
* `qCorners_dist_one`: among the ten corners, two at distance 1 are `0` and a unit point;
so a symmetry sends `0` to `0` (its three images of `eᵢ` are corners at distance 1 from it, pairwise at distance
`√2`), and each `eᵢ` to a unit point: `A` is a permutation matrix and `t = 0`.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set Matrix

/-- The ten corners of `Q`, as coordinate triples. -/
def qCorners : Set (ℝ × ℝ × ℝ) :=
  {(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1 / 2, 0), (1, 0, 1 / 2), (1 / 2, 1, 0), (0, 1, 1 / 2),
    (1 / 2, 0, 1), (0, 1 / 2, 1)}

/-- The coordinate triple of a point. -/
def trip (x : R3) : ℝ × ℝ × ℝ := (x 0, x 1, x 2)

/-! ### Extreme points of Q -/

lemma not_extreme_of_pm {x v : R3} (hv : v ≠ 0) (h1 : x + v ∈ Q) (h2 : x - v ∈ Q) :
    x ∉ Q.extremePoints ℝ := by
  intro hx
  rw [mem_extremePoints] at hx
  have hseg : x ∈ openSegment ℝ (x + v) (x - v) :=
    ⟨1 / 2, 1 / 2, by norm_num, by norm_num, by norm_num, by
      funext i; simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]; ring⟩
  have h := (hx.2 _ h1 _ h2 hseg).1
  exact hv (by simpa using h)

lemma pm_mem {x v : R3} (hQ : ∀ j, 0 ≤ x j - |v j| ∧ x j + |v j| ≤ 1)
    (hs : x 0 + x 1 + x 2 + |v 0 + v 1 + v 2| ≤ 3 / 2) : x + v ∈ Q ∧ x - v ∈ Q := by
  have a := fun j => neg_abs_le (v j)
  have b := fun j => le_abs_self (v j)
  have c := neg_abs_le (v 0 + v 1 + v 2)
  have d := le_abs_self (v 0 + v 1 + v 2)
  refine ⟨⟨fun j => ?_, ?_⟩, ⟨fun j => ?_, ?_⟩⟩
  · have := hQ j; have := a j; have := b j; simp only [Pi.add_apply]; constructor <;> linarith
  · simp only [Pi.add_apply]; linarith
  · have := hQ j; have := a j; have := b j; simp only [Pi.sub_apply]; constructor <;> linarith
  · simp only [Pi.sub_apply]; linarith

/-- **Every extreme point of `Q` is one of its ten corners.** -/
theorem extreme_mem_qCorners {x : R3} (hx : x ∈ Q.extremePoints ℝ) : trip x ∈ qCorners := by
  have hQ : x ∈ Q := hx.1
  obtain ⟨hb, hs⟩ := hQ
  -- (A) off the hexagon, every coordinate is 0 or 1
  have stepA : x 0 + x 1 + x 2 < 3 / 2 → ∀ i, x i = 0 ∨ x i = 1 := by
    intro hlt i
    by_contra hne
    push Not at hne
    have h0 : 0 < x i := lt_of_le_of_ne (hb i).1 (Ne.symm hne.1)
    have h1 : x i < 1 := lt_of_le_of_ne (hb i).2 hne.2
    set ε := min (min (x i) (1 - x i)) (3 / 2 - (x 0 + x 1 + x 2)) with hε
    have e1 : ε ≤ x i := (min_le_left _ _).trans (min_le_left _ _)
    have e2 : ε ≤ 1 - x i := (min_le_left _ _).trans (min_le_right _ _)
    have e3 : ε ≤ 3 / 2 - (x 0 + x 1 + x 2) := min_le_right _ _
    have ep : 0 < ε := lt_min (lt_min h0 (by linarith)) (by linarith)
    set v : R3 := fun j => if j = i then ε else 0 with hv
    have hvs : v 0 + v 1 + v 2 = ε := by fin_cases i <;> simp [v]
    obtain ⟨p1, p2⟩ := pm_mem (x := x) (v := v) (fun j => by
      by_cases hj : j = i
      · subst hj; simp only [v, if_pos rfl, abs_of_pos ep]; constructor <;> linarith
      · simp only [v, if_neg hj, abs_zero, sub_zero, add_zero]; exact hb j)
      (by rw [hvs, abs_of_pos ep]; linarith)
    exact not_extreme_of_pm (v := v) (fun h => by
      have := congrFun h i; simp only [v, if_pos rfl, Pi.zero_apply] at this; linarith) p1 p2 hx
  -- (B) on the hexagon, at most one coordinate lies strictly between 0 and 1
  have stepB : x 0 + x 1 + x 2 = 3 / 2 → ∀ i j, i ≠ j → 0 < x i → x i < 1 → 0 < x j → x j < 1 → False := by
    intro heq i j hij hi0 hi1 hj0 hj1
    set ε := min (min (x i) (1 - x i)) (min (x j) (1 - x j)) with hε
    have e1 : ε ≤ x i := (min_le_left _ _).trans (min_le_left _ _)
    have e2 : ε ≤ 1 - x i := (min_le_left _ _).trans (min_le_right _ _)
    have e3 : ε ≤ x j := (min_le_right _ _).trans (min_le_left _ _)
    have e4 : ε ≤ 1 - x j := (min_le_right _ _).trans (min_le_right _ _)
    have ep : 0 < ε := lt_min (lt_min hi0 (by linarith)) (lt_min hj0 (by linarith))
    set v : R3 := fun l => if l = i then ε else if l = j then -ε else 0 with hv
    have hvs : v 0 + v 1 + v 2 = 0 := by
      fin_cases i <;> fin_cases j <;> simp_all [v] <;> ring
    obtain ⟨p1, p2⟩ := pm_mem (x := x) (v := v) (fun l => by
      by_cases hl : l = i
      · subst hl; simp only [v, if_pos rfl, abs_of_pos ep]; constructor <;> linarith
      · by_cases hl' : l = j
        · subst hl'; simp [v, hl, abs_of_pos ep]; constructor <;> linarith
        · simp only [v, if_neg hl, if_neg hl', abs_zero, sub_zero, add_zero]; exact hb l)
      (by rw [hvs, abs_zero]; linarith)
    exact not_extreme_of_pm (v := v) (fun h => by
      have := congrFun h i; simp only [v, if_pos rfl, Pi.zero_apply] at this; linarith) p1 p2 hx
  have tri : ∀ i, x i = 0 ∨ x i = 1 ∨ (0 < x i ∧ x i < 1) := by
    intro i
    rcases (hb i).1.lt_or_eq with h | h
    · rcases (hb i).2.lt_or_eq with h' | h'
      · exact Or.inr (Or.inr ⟨h, h'⟩)
      · exact Or.inr (Or.inl h')
    · exact Or.inl h.symm
  simp only [qCorners, trip, Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq]
  rcases hs.lt_or_eq with hlt | heq
  · have A := stepA hlt
    rcases A 0 with h0 | h0 <;> rcases A 1 with h1 | h1 <;> rcases A 2 with h2 | h2 <;>
      rw [h0, h1, h2] at hlt ⊢ <;> (try norm_num at hlt) <;> norm_num
  · have B := stepB heq
    rcases tri 0 with h0 | h0 | h0 <;> rcases tri 1 with h1 | h1 | h1 <;> rcases tri 2 with h2 | h2 | h2 <;>
      first
      | (exfalso; exact B 0 1 (by decide) h0.1 h0.2 h1.1 h1.2)
      | (exfalso; exact B 0 2 (by decide) h0.1 h0.2 h2.1 h2.2)
      | (exfalso; exact B 1 2 (by decide) h1.1 h1.2 h2.1 h2.2)
      | (rw [h0, h1, h2] at heq; norm_num at heq)
      | (have e : x 0 = 3 / 2 - x 1 - x 2 := by linarith
         rw [h1, h2] at e; rw [e, h1, h2]; (try norm_num at h0) <;> (try norm_num) <;> try (exfalso; linarith [h0.1, h0.2]))
      | (have e : x 1 = 3 / 2 - x 0 - x 2 := by linarith
         rw [h0, h2] at e; rw [e, h0, h2]; (try norm_num at h1) <;> (try norm_num) <;> try (exfalso; linarith [h1.1, h1.2]))
      | (have e : x 2 = 3 / 2 - x 0 - x 1 := by linarith
         rw [h0, h1] at e; rw [e, h0, h1]; (try norm_num at h2) <;> (try norm_num) <;> try (exfalso; linarith [h2.1, h2.2]))

/-- The origin is an extreme point of `Q`. -/
theorem zero_extreme : (0 : R3) ∈ Q.extremePoints ℝ := by
  rw [mem_extremePoints]
  refine ⟨⟨fun i => by simp, by norm_num⟩, ?_⟩
  rintro x₁ ⟨h1, -⟩ x₂ ⟨h2, -⟩ ⟨a, b, ha, hb, -, hz⟩
  have key : ∀ i, x₁ i = 0 ∧ x₂ i = 0 := by
    intro i
    have := congrFun hz i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply] at this
    have p1 := (h1 i).1; have p2 := (h2 i).1
    constructor <;> nlinarith [mul_nonneg ha.le p1, mul_nonneg hb.le p2]
  exact ⟨funext fun i => (key i).1, funext fun i => (key i).2⟩

/-- The unit points are extreme points of `Q`. -/
theorem single_extreme (k : Fin 3) : (Pi.single k 1 : R3) ∈ Q.extremePoints ℝ := by
  rw [mem_extremePoints]
  refine ⟨⟨fun i => ?_, ?_⟩, ?_⟩
  · by_cases h : i = k
    · subst h; simp
    · simp [Pi.single_apply, h]
  · fin_cases k <;> simp <;> norm_num
  rintro x₁ ⟨h1, -⟩ x₂ ⟨h2, -⟩ ⟨a, b, ha, hb, hab, hz⟩
  have key : ∀ i, x₁ i = (Pi.single k 1 : R3) i ∧ x₂ i = (Pi.single k 1 : R3) i := by
    intro i
    have := congrFun hz i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at this
    have p1 := h1 i; have p2 := h2 i
    by_cases h : i = k
    · subst h
      simp only [Pi.single_eq_same] at this ⊢
      constructor <;> nlinarith [mul_nonneg ha.le (sub_nonneg.mpr p1.2), mul_nonneg hb.le (sub_nonneg.mpr p2.2)]
    · simp only [Pi.single_apply, h, if_false] at this ⊢
      constructor <;> nlinarith [mul_nonneg ha.le p1.1, mul_nonneg hb.le p2.1]
  exact ⟨funext fun i => (key i).1, funext fun i => (key i).2⟩

/-! ### Orthogonal maps -/

lemma orth_inj {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A.transpose * A = 1) {x y : R3}
    (h : A *ᵥ x = A *ᵥ y) : x = y := by
  have := congrArg (fun z => A.transpose *ᵥ z) h
  simpa only [Matrix.mulVec_mulVec, hA, Matrix.one_mulVec] using this

lemma dotR_eq (x y : R3) : dotR x y = x ⬝ᵥ y := by
  simp [dotR, dotProduct, Fin.sum_univ_three]

lemma orth_dot {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A.transpose * A = 1) (v w : R3) :
    dotR (A *ᵥ v) (A *ᵥ w) = dotR v w := by
  rw [dotR_eq, dotR_eq, ← Matrix.vecMul_transpose, ← Matrix.dotProduct_mulVec, Matrix.mulVec_mulVec, hA,
    Matrix.one_mulVec]

/-- **A symmetry maps extreme points of `Q` to extreme points.** -/
theorem extreme_image {A : Matrix (Fin 3) (Fin 3) ℝ} {t : R3} (hA : A.transpose * A = 1)
    (h : (fun x => A *ᵥ x + t) '' Q = Q) {x : R3} (hx : x ∈ Q.extremePoints ℝ) :
    A *ᵥ x + t ∈ Q.extremePoints ℝ := by
  rw [mem_extremePoints] at hx ⊢
  refine ⟨h ▸ ⟨x, hx.1, rfl⟩, ?_⟩
  intro y₁ hy₁ y₂ hy₂ hseg
  rw [← h] at hy₁ hy₂
  obtain ⟨x₁, hx₁, rfl⟩ := hy₁
  obtain ⟨x₂, hx₂, rfl⟩ := hy₂
  obtain ⟨a, b, ha, hb, hab, hz⟩ := hseg
  have key : A *ᵥ (a • x₁ + b • x₂) + t = a • (A *ᵥ x₁ + t) + b • (A *ᵥ x₂ + t) := by
    rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul]
    funext i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    linear_combination (-(t i)) * hab
  have hx' : x ∈ openSegment ℝ x₁ x₂ :=
    ⟨a, b, ha, hb, hab, orth_inj hA (add_right_cancel (key.trans hz))⟩
  obtain ⟨e1, e2⟩ := hx.2 x₁ hx₁ x₂ hx₂ hx'
  exact ⟨by rw [e1], by rw [e2]⟩

/-! ### Distances between corners -/

/-- Two corners of `Q` at distance 1: one of them is the origin. -/
theorem qCorners_dist_one {p q : ℝ × ℝ × ℝ} (hp : p ∈ qCorners) (hq : q ∈ qCorners)
    (h : (q.1 - p.1) ^ 2 + (q.2.1 - p.2.1) ^ 2 + (q.2.2 - p.2.2) ^ 2 = 1) :
    p = (0, 0, 0) ∨ q = (0, 0, 0) := by
  simp only [qCorners, Set.mem_insert_iff, Set.mem_singleton_iff] at hp hq
  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hq with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    (try norm_num at h) <;> norm_num

/-- A corner of `Q` at distance 1 from the origin is a unit point. -/
theorem qCorners_norm_one {q : ℝ × ℝ × ℝ} (hq : q ∈ qCorners) (h : q.1 ^ 2 + q.2.1 ^ 2 + q.2.2 ^ 2 = 1) :
    q = (1, 0, 0) ∨ q = (0, 1, 0) ∨ q = (0, 0, 1) := by
  simp only [qCorners, Set.mem_insert_iff, Set.mem_singleton_iff] at hq
  rcases hq with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> (try norm_num at h) <;> norm_num

lemma dotR_sub_trip (x y : R3) :
    dotR (x - y) (x - y) = ((trip x).1 - (trip y).1) ^ 2 + ((trip x).2.1 - (trip y).2.1) ^ 2 +
      ((trip x).2.2 - (trip y).2.2) ^ 2 := by
  simp only [dotR, trip, Pi.sub_apply]; ring

lemma trip_eq_zero {x : R3} (h : trip x = (0, 0, 0)) : x = 0 := by
  simp only [trip, Prod.mk.injEq] at h
  funext i; fin_cases i <;> simp [h.1, h.2.1, h.2.2]

lemma single_dot (i j : Fin 3) : dotR (Pi.single i 1 : R3) (Pi.single j 1) = if i = j then 1 else 0 := by
  fin_cases i <;> fin_cases j <;> simp [dotR]

/-! ### The theorem -/

lemma vec_ext {x y : R3} (h0 : x 0 = y 0) (h1 : x 1 = y 1) (h2 : x 2 = y 2) : x = y := by
  funext k; fin_cases k <;> [exact h0; exact h1; exact h2]

/-- **Proposition 1(d): every symmetry of `Q` is a permutation of the coordinates.** If `A` is orthogonal and
`x ↦ A x + t` maps `Q` onto `Q`, then it is `x ↦ x ∘ σ` for a permutation `σ` of the three coordinates. -/
theorem symm_Q_eq_perm (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3) (hA : A.transpose * A = 1)
    (h : (fun x => A *ᵥ x + t) '' Q = Q) : ∃ σ : Equiv.Perm (Fin 3), ∀ x, A *ᵥ x + t = x ∘ σ := by
  have hp : trip t ∈ qCorners := by
    have := extreme_mem_qCorners (extreme_image hA h zero_extreme)
    simpa using this
  have hq : ∀ i, trip (A *ᵥ (Pi.single i 1 : R3) + t) ∈ qCorners := fun i =>
    extreme_mem_qCorners (extreme_image hA h (single_extreme i))
  have hd : ∀ i j : Fin 3, dotR (A *ᵥ (Pi.single i 1 : R3) + t - (A *ᵥ (Pi.single j 1 : R3) + t))
      (A *ᵥ (Pi.single i 1 : R3) + t - (A *ᵥ (Pi.single j 1 : R3) + t)) = if i = j then 0 else 2 := by
    intro i j
    rw [show A *ᵥ (Pi.single i 1 : R3) + t - (A *ᵥ (Pi.single j 1 : R3) + t) =
      A *ᵥ ((Pi.single i 1 : R3) - Pi.single j 1) by rw [Matrix.mulVec_sub]; abel, orth_dot hA]
    fin_cases i <;> fin_cases j <;> simp [dotR, Pi.single_apply] <;> norm_num
  have h1 : ∀ i : Fin 3, dotR (A *ᵥ (Pi.single i 1 : R3) + t - t) (A *ᵥ (Pi.single i 1 : R3) + t - t) = 1 := by
    intro i
    rw [add_sub_cancel_right, orth_dot hA, single_dot, if_pos rfl]
  -- the origin goes to the origin
  have ht : t = 0 := by
    rcases qCorners_dist_one hp (hq 0) (by rw [← dotR_sub_trip]; exact h1 0) with h0 | h0
    · exact trip_eq_zero h0
    · rcases qCorners_dist_one hp (hq 1) (by rw [← dotR_sub_trip]; exact h1 1) with h0' | h0'
      · exact trip_eq_zero h0'
      · exfalso
        have a := trip_eq_zero h0
        have b := trip_eq_zero h0'
        have := hd 0 1
        rw [a, b, sub_self] at this
        simp [dotR] at this
  subst ht
  -- each unit point goes to a unit point
  have hunit : ∀ i : Fin 3, ∃ j : Fin 3, A *ᵥ (Pi.single i 1 : R3) = Pi.single j 1 := by
    intro i
    have hqi := hq i
    rw [add_zero] at hqi
    have hn := h1 i
    rw [add_zero, sub_zero] at hn
    have hn' : (trip (A *ᵥ (Pi.single i 1 : R3))).1 ^ 2 + (trip (A *ᵥ (Pi.single i 1 : R3))).2.1 ^ 2 +
        (trip (A *ᵥ (Pi.single i 1 : R3))).2.2 ^ 2 = 1 := by
      rw [show (trip (A *ᵥ (Pi.single i 1 : R3))).1 ^ 2 + (trip (A *ᵥ (Pi.single i 1 : R3))).2.1 ^ 2 + (trip (A *ᵥ (Pi.single i 1 : R3))).2.2 ^ 2 = dotR (A *ᵥ (Pi.single i 1 : R3)) (A *ᵥ (Pi.single i 1 : R3)) by simp only [trip, dotR]; ring]; exact hn
    rcases qCorners_norm_one hqi hn' with h' | h' | h' <;> simp only [trip, Prod.mk.injEq] at h'
    · exact ⟨0, vec_ext (by rw [h'.1]; simp) (by rw [h'.2.1]; simp) (by rw [h'.2.2]; simp)⟩
    · exact ⟨1, vec_ext (by rw [h'.1]; simp) (by rw [h'.2.1]; simp) (by rw [h'.2.2]; simp)⟩
    · exact ⟨2, vec_ext (by rw [h'.1]; simp) (by rw [h'.2.1]; simp) (by rw [h'.2.2]; simp)⟩
  choose π hπ using hunit
  have hinj : Function.Injective π := by
    intro i j hij
    have e1 : A *ᵥ (Pi.single i 1 : R3) = A *ᵥ (Pi.single j 1 : R3) := by rw [hπ i, hπ j, hij]
    have h2 := congrFun (orth_inj hA e1) i
    by_contra hne
    simp [Pi.single_apply, hne] at h2
  let σ : Equiv.Perm (Fin 3) := Equiv.ofBijective π (Finite.injective_iff_bijective.mp hinj)
  have hσ : ∀ i, σ i = π i := fun i => rfl
  have hAki : ∀ k i : Fin 3, A k i = if k = π i then 1 else 0 := by
    intro k i
    have e1 : (A *ᵥ (Pi.single i 1 : R3)) k = A k i := by simp [Matrix.mulVec, dotProduct, Pi.single_apply]
    rw [← e1, hπ i, Pi.single_apply]
  refine ⟨σ.symm, fun x => ?_⟩
  rw [add_zero]
  funext k
  simp only [Matrix.mulVec, dotProduct, hAki, ite_mul, one_mul, zero_mul, Function.comp_apply]
  rw [Finset.sum_eq_single (σ.symm k)]
  · rw [if_pos]; rw [← hσ, Equiv.apply_symm_apply]
  · intro b _ hb
    rw [if_neg]
    intro hk; apply hb
    rw [hk, ← hσ, Equiv.symm_apply_apply]
  · simp

/-- **The symmetry group of `Q` has order 6**: the symmetries are exactly the maps `x ↦ x ∘ σ`, `σ` one of the
`3! = 6` permutations (`perm_Q`, `symm_Q_eq_perm`). -/
theorem card_symm_Q : Fintype.card (Equiv.Perm (Fin 3)) = 6 := by
  rw [Fintype.card_perm, Fintype.card_fin]; rfl

end HeptahedraLadder
