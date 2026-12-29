import GoldbergRevisited.HeptaHalf
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the hull-cut lemmas, for use with the Part VI library

The Part VI library used for 13-I does not hold the Part IV modules `P4CutHull` and `P4CutCert` (they were added to
Part IV later). Their text is copied here unchanged (`convexHull_inter_halfSpace`, `hull_cut`, `hull_cut_le`), followed by
`ratHull` and `ratHull_cut` of `Gaps36FaceRat` and `Gaps36CutRat`. Do not import this file together with those.
With Claude (Anthropic).
-/
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

/-!
# A convex hull cut by a half-space

For a finite set `s` of points and a linear form `f`, the part `f ≤ d` of the convex hull of `s` is the convex hull of the
points of `s` with `f ≤ d` together with the points where the segments from a point of `s` with `f ≤ d` to a point of `s`
with `f > d` cross the plane `f = d` (`convexHull_inter_halfSpace`). The weights are explicit: with
`D = ∑ w_b (d - f b)` over the kept points and `E = ∑ w_a (f a - d)` over the others, `E ≤ D`, a kept point `b` keeps the
weight `w_b (1 - E / D)` and the crossing point of `[b, a]` gets `w_a w_b (f a - f b) / D`.
-/

namespace GoldbergRevisited

open Finset

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- the point of the segment `[b, a]` on the plane `f = d` -/
noncomputable def cutPt (f : V →ₗ[ℝ] ℝ) (d : ℝ) (b a : V) : V := ((f a - d) / (f a - f b)) • b + ((d - f b) / (f a - f b)) • a

/-- the corners of the cut: the kept points and the crossing points -/
def cutSet (s : Finset V) (f : V →ₗ[ℝ] ℝ) (d : ℝ) : Set V :=
  {b | b ∈ s ∧ f b ≤ d} ∪ {c | ∃ b ∈ s, ∃ a ∈ s, f b ≤ d ∧ d < f a ∧ c = cutPt f d b a}

theorem cutPt_mem (f : V →ₗ[ℝ] ℝ) (d : ℝ) {b a : V} (hb : f b ≤ d) (ha : d < f a) :
    cutPt f d b a ∈ segment ℝ b a ∧ f (cutPt f d b a) = d := by
  have hne : f a - f b ≠ 0 := by linarith
  have hpos : 0 < f a - f b := by linarith
  refine ⟨⟨_, _, div_nonneg (by linarith) hpos.le, div_nonneg (by linarith) hpos.le, ?_, rfl⟩, ?_⟩
  · field_simp; ring
  · simp only [cutPt, map_add, map_smul, smul_eq_mul]
    field_simp; ring

theorem convexHull_inter_halfSpace (s : Finset V) (f : V →ₗ[ℝ] ℝ) (d : ℝ) :
    convexHull ℝ (s : Set V) ∩ {z | f z ≤ d} = convexHull ℝ (cutSet s f d) := by
  classical
  apply Set.Subset.antisymm
  · rintro x ⟨hx, hfx⟩
    rw [Finset.mem_convexHull'] at hx
    obtain ⟨w, hw0, hw1, rfl⟩ := hx
    change f (∑ y ∈ s, w y • y) ≤ d at hfx
    simp only [map_sum, map_smul, smul_eq_mul] at hfx
    have hsplit : ∀ g : V → ℝ, ∑ y ∈ s.filter (fun y => f y ≤ d), g y + ∑ y ∈ s.filter (fun y => ¬ f y ≤ d), g y = ∑ y ∈ s, g y :=
      fun g => Finset.sum_filter_add_sum_filter_not s _ g
    have hsplitV : ∑ y ∈ s.filter (fun y => f y ≤ d), w y • y + ∑ y ∈ s.filter (fun y => ¬ f y ≤ d), w y • y = ∑ y ∈ s, w y • y :=
      Finset.sum_filter_add_sum_filter_not s _ _
    have hBm : ∀ b ∈ s.filter (fun y => f y ≤ d), b ∈ s ∧ f b ≤ d := fun b hb => Finset.mem_filter.1 hb
    have hAm : ∀ a ∈ s.filter (fun y => ¬ f y ≤ d), a ∈ s ∧ d < f a := fun a ha =>
      ⟨(Finset.mem_filter.1 ha).1, not_le.1 (Finset.mem_filter.1 ha).2⟩
    have hD0 : 0 ≤ ∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b) :=
      Finset.sum_nonneg fun b hb => mul_nonneg (hw0 b (hBm b hb).1) (by linarith [(hBm b hb).2])
    have hE0 : ∀ a ∈ s.filter (fun y => ¬ f y ≤ d), 0 ≤ w a * (f a - d) :=
      fun a ha => mul_nonneg (hw0 a (hAm a ha).1) (by linarith [(hAm a ha).2])
    have hED : ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d) ≤ ∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b) := by
      have h1 := hsplit (fun y => w y * (d - f y))
      have h2 : ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (d - f a) = -∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d) := by
        rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl fun a _ => by ring
      have h3 : ∑ y ∈ s, w y * (d - f y) = d - ∑ y ∈ s, w y * f y := by
        simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hw1, one_mul]
      linarith
    have hT : Convex ℝ (convexHull ℝ (cutSet s f d)) := convex_convexHull ℝ _
    have hBT : ∀ b ∈ s.filter (fun y => f y ≤ d), b ∈ convexHull ℝ (cutSet s f d) :=
      fun b hb => subset_convexHull ℝ _ (Or.inl (hBm b hb))
    rcases hD0.eq_or_lt with hD | hD
    · -- no weight above the plane
      have hA0 : ∀ a ∈ s.filter (fun y => ¬ f y ≤ d), w a = 0 := by
        intro a ha
        have hz : ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d) = 0 :=
          le_antisymm (by linarith) (Finset.sum_nonneg hE0)
        have := (Finset.sum_eq_zero_iff_of_nonneg hE0).1 hz a ha
        rcases mul_eq_zero.1 this with h | h
        · exact h
        · linarith [(hAm a ha).2]
      have hAv : ∑ y ∈ s.filter (fun y => ¬ f y ≤ d), w y • y = 0 :=
        Finset.sum_eq_zero fun a ha => by rw [hA0 a ha, zero_smul]
      have hAw : ∑ y ∈ s.filter (fun y => ¬ f y ≤ d), w y = 0 := Finset.sum_eq_zero hA0
      rw [← hsplitV, hAv, add_zero]
      exact hT.sum_mem (fun b hb => hw0 b (hBm b hb).1) (by have := hsplit w; linarith) hBT
    · -- the general case
      have hDne : (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b)) ≠ 0 := hD.ne'
      have hW := hsplit w
      have key : ∑ b ∈ s.filter (fun y => f y ≤ d), ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * w b * (f a - f b) =
          (∑ b ∈ s.filter (fun y => f y ≤ d), w b) * (∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d)) +
          (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b)) * (∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a) := by
        rw [Finset.sum_mul_sum, Finset.sum_mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun b _ => ?_
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun a _ => by ring
      have keyV : ∑ b ∈ s.filter (fun y => f y ≤ d), ∑ a ∈ s.filter (fun y => ¬ f y ≤ d),
          (w a * w b * (f a - f b) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))) • cutPt f d b a =
          ((∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d)) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))) •
            ∑ b ∈ s.filter (fun y => f y ≤ d), w b • b + ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a • a := by
        have e1 : ∀ b ∈ s.filter (fun y => f y ≤ d), ∑ a ∈ s.filter (fun y => ¬ f y ≤ d),
            (w a * w b * (f a - f b) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))) • cutPt f d b a =
            (((∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d)) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))) * w b) • b +
            (w b * (d - f b) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))) • ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a • a := by
          intro b hb
          rw [Finset.sum_div, Finset.sum_mul, Finset.sum_smul, Finset.smul_sum, ← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun a ha => ?_
          have hne : f a - f b ≠ 0 := by linarith [(hAm a ha).2, (hBm b hb).2]
          rw [cutPt, smul_add, smul_smul, smul_smul, smul_smul]
          congr 1 <;> congr 1 <;> field_simp
        rw [Finset.sum_congr rfl e1, Finset.sum_add_distrib, ← Finset.sum_smul, ← Finset.sum_div, div_self hDne, one_smul,
          Finset.smul_sum]
        congr 1
        exact Finset.sum_congr rfl fun b _ => by rw [smul_smul]
      have hmem := hT.sum_mem (t := (s.filter (fun y => f y ≤ d)).disjSum
          ((s.filter (fun y => f y ≤ d)) ×ˢ (s.filter (fun y => ¬ f y ≤ d))))
        (w := Sum.elim (fun b => w b * (1 - (∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * (f a - d)) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))))
          (fun ba : V × V => w ba.2 * w ba.1 * (f ba.2 - f ba.1) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b))))
        (z := Sum.elim id (fun ba : V × V => cutPt f d ba.1 ba.2)) ?_ ?_ ?_
      · rw [Finset.sum_disjSum, Finset.sum_product] at hmem
        simp only [Sum.elim_inl, Sum.elim_inr, id] at hmem
        rw [keyV] at hmem
        rw [← hsplitV]
        convert hmem using 1
        rw [← add_assoc]
        congr 1
        rw [Finset.smul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun b _ => ?_
        rw [smul_smul, ← add_smul]
        congr 1; ring
      · intro i hi
        rcases Finset.mem_disjSum.1 hi with ⟨b, hb, rfl⟩ | ⟨ba, hba, rfl⟩
        · simp only [Sum.elim_inl]
          exact mul_nonneg (hw0 b (hBm b hb).1) (sub_nonneg.2 ((div_le_one hD).2 hED))
        · simp only [Sum.elim_inr]
          obtain ⟨h1, h2⟩ := Finset.mem_product.1 hba
          exact div_nonneg (mul_nonneg (mul_nonneg (hw0 _ (hAm _ h2).1) (hw0 _ (hBm _ h1).1))
            (by linarith [(hAm _ h2).2, (hBm _ h1).2])) hD.le
      · rw [Finset.sum_disjSum, Finset.sum_product]
        simp only [Sum.elim_inl, Sum.elim_inr]
        rw [← Finset.sum_mul]
        have : ∑ b ∈ s.filter (fun y => f y ≤ d), ∑ a ∈ s.filter (fun y => ¬ f y ≤ d),
            w a * w b * (f a - f b) / (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b)) =
            (∑ b ∈ s.filter (fun y => f y ≤ d), ∑ a ∈ s.filter (fun y => ¬ f y ≤ d), w a * w b * (f a - f b)) /
              (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b)) := by
          rw [Finset.sum_div]; exact Finset.sum_congr rfl fun b _ => by rw [Finset.sum_div]
        rw [this, key]
        have h1 := hW.trans hw1
        field_simp
        linear_combination (∑ b ∈ s.filter (fun y => f y ≤ d), w b * (d - f b)) * h1
      · intro i hi
        rcases Finset.mem_disjSum.1 hi with ⟨b, hb, rfl⟩ | ⟨ba, hba, rfl⟩
        · exact hBT b hb
        · obtain ⟨h1, h2⟩ := Finset.mem_product.1 hba
          exact subset_convexHull ℝ _ (Or.inr ⟨_, (hBm _ h1).1, _, (hAm _ h2).1, (hBm _ h1).2, (hAm _ h2).2, rfl⟩)
  · refine convexHull_min ?_ ((convex_convexHull ℝ _).inter (convex_halfSpace_le f.isLinear d))
    rintro x (⟨hx, hfx⟩ | ⟨b, hb, a, ha, hfb, hfa, rfl⟩)
    · exact ⟨subset_convexHull ℝ _ hx, hfx⟩
    · obtain ⟨hseg, hf⟩ := cutPt_mem f d hfb hfa
      exact ⟨segment_subset_convexHull hb ha hseg, hf.le⟩

end GoldbergRevisited

namespace GoldbergRevisited

open Set

/-- the linear form `z ↦ n · z` -/
def lin3 (n : Space) : Space →ₗ[ℝ] ℝ where
  toFun z := n 0 * z 0 + n 1 * z 1 + n 2 * z 2
  map_add' x y := by simp; ring
  map_smul' c x := by simp; ring

theorem lin3_apply (n z : Space) : lin3 n z = n 0 * z 0 + n 1 * z 1 + n 2 * z 2 := rfl

theorem lin3_neg (n z : Space) : lin3 (-n) z = -(n 0 * z 0 + n 1 * z 1 + n 2 * z 2) := by
  rw [lin3_apply]; simp; ring

theorem mem_hull_two {n : ℕ} (V : Fin n → Space) (i j : Fin n) (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) {x : Space}
    (hx : x = (1 - t) • V i + t • V j) : x ∈ convexHull ℝ (Set.range V) := by
  rw [hx]
  exact (convex_convexHull ℝ _) (subset_convexHull ℝ _ (Set.mem_range_self i)) (subset_convexHull ℝ _ (Set.mem_range_self j)) (by linarith) h0 (by ring)

theorem mem_hull_three {m : ℕ} (U : Fin m → Space) (k1 k2 k3 : Fin m) (w1 w2 w3 : ℝ) (h1 : 0 ≤ w1) (h2 : 0 ≤ w2)
    (h3 : 0 ≤ w3) (hs : w1 + w2 + w3 = 1) {x : Space} (hx : x = w1 • U k1 + w2 • U k2 + w3 • U k3) :
    x ∈ convexHull ℝ (Set.range U) := by
  have hT := convex_convexHull ℝ (Set.range U)
  have a1 : U k1 ∈ convexHull ℝ (Set.range U) := subset_convexHull ℝ _ ⟨k1, rfl⟩
  have a2 : U k2 ∈ convexHull ℝ (Set.range U) := subset_convexHull ℝ _ ⟨k2, rfl⟩
  have a3 : U k3 ∈ convexHull ℝ (Set.range U) := subset_convexHull ℝ _ ⟨k3, rfl⟩
  rcases (add_nonneg h1 h2).eq_or_lt with h | h
  · have e1 : w1 = 0 := by linarith
    have e2 : w2 = 0 := by linarith
    have e3 : w3 = 1 := by linarith
    rw [hx, e1, e2, e3]; simpa using a3
  · have h12 := hT a1 a2 (div_nonneg h1 h.le) (div_nonneg h2 h.le) (by field_simp)
    have := hT h12 a3 h.le h3 hs
    rw [hx]
    convert this using 1
    rw [smul_add, smul_smul, smul_smul]
    congr 2 <;> field_simp

theorem cross_mem {n m : ℕ} (V : Fin n → Space) (U : Fin m → Space) (nr : Space) (d : ℝ) (i j : Fin n) (k1 k2 k3 : Fin m)
    (w1 w2 w3 t : ℝ) (h1 : 0 ≤ w1) (h2 : 0 ≤ w2) (h3 : 0 ≤ w3) (hs : w1 + w2 + w3 = 1)
    (hne : lin3 nr (V j) - lin3 nr (V i) ≠ 0) (ht : t * (lin3 nr (V j) - lin3 nr (V i)) = d - lin3 nr (V i))
    (hx : (1 - t) • V i + t • V j = w1 • U k1 + w2 • U k2 + w3 • U k3) :
    cutPt (lin3 nr) d (V i) (V j) ∈ convexHull ℝ (Set.range U) := by
  refine mem_hull_three U k1 k2 k3 w1 w2 w3 h1 h2 h3 hs ?_
  rw [← hx, cutPt]
  have e : t = (d - lin3 nr (V i)) / (lin3 nr (V j) - lin3 nr (V i)) := by rw [eq_div_iff hne]; exact ht
  rw [e]
  congr 2
  field_simp
  ring

theorem hull_cut {n m : ℕ} (V : Fin n → Space) (U : Fin m → Space) (nr : Space) (d : ℝ) (below : Fin n → Bool)
    (hb : ∀ i, below i = true → lin3 nr (V i) ≤ d) (ha : ∀ i, below i = false → d < lin3 nr (V i))
    (hU : ∀ k, U k ∈ convexHull ℝ (Set.range V) ∧ lin3 nr (U k) ≤ d)
    (hkeep : ∀ i, below i = true → V i ∈ convexHull ℝ (Set.range U))
    (hcross : ∀ i j, below i = true → below j = false → cutPt (lin3 nr) d (V i) (V j) ∈ convexHull ℝ (Set.range U)) :
    convexHull ℝ (Set.range V) ∩ {z | lin3 nr z ≤ d} = convexHull ℝ (Set.range U) := by
  classical
  have hs : ((Finset.univ.image V : Finset Space) : Set Space) = Set.range V := by simp
  have key := convexHull_inter_halfSpace (Finset.univ.image V) (lin3 nr) d
  rw [hs] at key
  apply Set.Subset.antisymm
  · rw [key]
    apply convexHull_min _ (convex_convexHull ℝ _)
    rintro x (⟨hx, hfx⟩ | ⟨b, hb', a, ha', hfb, hfa, rfl⟩)
    · obtain ⟨i, rfl⟩ : ∃ i, V i = x := by simpa using hx
      cases hbi : below i with
      | true => exact hkeep i hbi
      | false => exact absurd hfx (not_le.2 (ha i hbi))
    · obtain ⟨i, rfl⟩ : ∃ i, V i = b := by simpa using hb'
      obtain ⟨j, rfl⟩ : ∃ j, V j = a := by simpa using ha'
      have hi : below i = true := by
        cases h : below i with
        | true => rfl
        | false => exact absurd hfb (not_le.2 (ha i h))
      have hj : below j = false := by
        cases h : below j with
        | false => rfl
        | true => exact absurd (hb j h) (not_le.2 hfa)
      exact hcross i j hi hj
  · refine convexHull_min ?_ ((convex_convexHull ℝ _).inter (convex_halfSpace_le (lin3 nr).isLinear d))
    rintro _ ⟨k, rfl⟩
    exact hU k

/-- the cut by `n · z ≤ d` -/
theorem hull_cut_le {n m : ℕ} (V : Fin n → Space) (U : Fin m → Space) (nr : Space) (d : ℝ)
    (h : convexHull ℝ (Set.range V) ∩ {z | lin3 nr z ≤ d} = convexHull ℝ (Set.range U)) :
    convexHull ℝ (Set.range V) ∩ {z | inner ℝ nr z ≤ d} = convexHull ℝ (Set.range U) := by
  rw [← h]; congr 1; ext z; simp only [Set.mem_ofPred_eq, inner3]; rfl

/-- the cut by `0 ≤ n · z` -/
theorem hull_cut_ge {n m : ℕ} (V : Fin n → Space) (U : Fin m → Space) (nr : Space)
    (h : convexHull ℝ (Set.range V) ∩ {z | lin3 (-nr) z ≤ 0} = convexHull ℝ (Set.range U)) :
    convexHull ℝ (Set.range V) ∩ {z | 0 ≤ inner ℝ nr z} = convexHull ℝ (Set.range U) := by
  rw [← h]; congr 1; ext z; simp only [Set.mem_ofPred_eq, inner3, lin3_neg]
  constructor <;> intro h <;> linarith



/-- the hull of rational corners -/
def ratHull {n : ℕ} (V : Fin n → Q3) : Set Space := convexHull ℝ (Set.range fun i => toSp (V i))

theorem lin3_toSp (n v : Q3) : lin3 (toSp n) (toSp v) = (dotQ n v : ℝ) := by
  rw [lin3_apply]; simp only [toSp_apply, dotQ]; push_cast; ring

theorem toSp_vec (a b c : ℚ) : toSp ![a, b, c] = !₂[(a : ℝ), (b : ℝ), (c : ℝ)] := by
  ext i; fin_cases i <;> simp [toSp]

/-- **a rational hull cut by a half-space** -/
theorem ratHull_cut {n m : ℕ} (V : Fin n → Q3) (U : Fin m → Q3) (nr : Q3) (d : ℚ)
    (src : Fin m → Fin n × Fin n × ℚ) (kp : Fin n → Fin m) (cw : Fin n → Fin n → Fin m × Fin m × Fin m × ℚ × ℚ)
    (hsrc : ∀ k, 0 ≤ (src k).2.2 ∧ (src k).2.2 ≤ 1 ∧ dotQ nr (U k) ≤ d ∧
      ∀ c, U k c = (1 - (src k).2.2) * V (src k).1 c + (src k).2.2 * V (src k).2.1 c)
    (hkeep : ∀ i, dotQ nr (V i) ≤ d → V i = U (kp i))
    (hcross : ∀ i j, dotQ nr (V i) ≤ d → d < dotQ nr (V j) →
      0 ≤ (cw i j).2.2.2.1 ∧ 0 ≤ (cw i j).2.2.2.2 ∧ 0 ≤ 1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2 ∧
      ∀ c, (1 - (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i))) * V i c +
          (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) * V j c =
        (cw i j).2.2.2.1 * U (cw i j).1 c + (cw i j).2.2.2.2 * U (cw i j).2.1 c +
          (1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2) * U (cw i j).2.2.1 c) :
    ratHull V ∩ {z | inner ℝ (toSp nr) z ≤ (d : ℝ)} = ratHull U := by
  unfold ratHull
  refine hull_cut_le (fun i => toSp (V i)) (fun k => toSp (U k)) _ _
    (hull_cut (fun i => toSp (V i)) (fun k => toSp (U k)) (toSp nr) (d : ℝ) (fun i => decide (dotQ nr (V i) ≤ d))
      ?_ ?_ ?_ ?_ ?_)
  · intro i hi
    rw [lin3_toSp]; exact_mod_cast of_decide_eq_true hi
  · intro i hi
    rw [lin3_toSp]
    have h := of_decide_eq_false hi
    push Not at h
    exact_mod_cast h
  · intro k
    obtain ⟨h0, h1, hd, hc⟩ := hsrc k
    refine ⟨mem_hull_two (fun i => toSp (V i)) (src k).1 (src k).2.1 (((src k).2.2 : ℚ) : ℝ) (by exact_mod_cast h0) (by exact_mod_cast h1) ?_, ?_⟩
    · ext c
      simp only [toSp_apply, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
      rw [hc c]; push_cast; ring
    · rw [lin3_toSp]; exact_mod_cast hd
  · intro i hi
    have h := hkeep i (of_decide_eq_true hi)
    show toSp (V i) ∈ _
    rw [h]; exact subset_convexHull ℝ _ ⟨kp i, rfl⟩
  · intro i j hi hj
    have hi' := of_decide_eq_true hi
    have hj' : d < dotQ nr (V j) := by
      have h := of_decide_eq_false hj
      push Not at h
      exact h
    obtain ⟨h1, h2, h3, hc⟩ := hcross i j hi' hj'
    have hne : dotQ nr (V j) - dotQ nr (V i) ≠ 0 := by
      have : 0 < dotQ nr (V j) - dotQ nr (V i) := by linarith
      exact this.ne'
    refine cross_mem (fun i => toSp (V i)) (fun k => toSp (U k)) (toSp nr) (d : ℝ) i j (cw i j).1 (cw i j).2.1 (cw i j).2.2.1 (((cw i j).2.2.2.1 : ℚ) : ℝ)
      (((cw i j).2.2.2.2 : ℚ) : ℝ) ((1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2 : ℚ) : ℝ)
      (((d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) : ℚ) : ℝ)
      (by exact_mod_cast h1) (by exact_mod_cast h2) (by exact_mod_cast h3) (by push_cast; ring) ?_ ?_ ?_
    · rw [lin3_toSp, lin3_toSp]; exact_mod_cast hne
    · rw [lin3_toSp, lin3_toSp]
      have : (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) * (dotQ nr (V j) - dotQ nr (V i)) = d - dotQ nr (V i) :=
        div_mul_cancel₀ _ hne
      exact_mod_cast this
    · ext c
      simp only [toSp_apply, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
      exact_mod_cast hc c

end GoldbergRevisited
