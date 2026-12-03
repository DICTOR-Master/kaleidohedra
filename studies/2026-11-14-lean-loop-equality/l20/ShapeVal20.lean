module

public import Mathlib
public import LoopEquality.Twenty
public import LoopEquality.ShapeVal18

@[expose] public section

/-!
# Shape values at length 20

As `ShapeVal18`, with sides of up to 10 edges and the shift window `T20`: the weighted root count of a matching with
`n ≤ 10` edges summed over the translates of `v` (`sum_through_eq_weightedL20`, `wsumL20`), and the (r, s) terms of one
shape summed over the translates of `v` (`shape_sumRS20`). The length-20 terms split into the (6, 10), (8, 8) and (10, 6)
parts (`G20_split`), so the length-20 value of a shape is the sum of the three `shapeValRS` values (`shape_sum20`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

theorem G20_split (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (a : Atom) (P : Finset (ℤ × ℤ)) :
    G20 σ k c a P = Grs 20 6 10 σ k c a P + Grs 20 8 8 σ k c a P + Grs 20 10 6 σ k c a P := by
  unfold G20 Grs
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro x _
  split_ifs <;> first | (exfalso; omega) | ring1

theorem sum_through_eq_weightedL20 (τ : ℤ → ZMod 3) (k : ℤ) (v : Atom) {p q r t : ℤ × ℤ} (S : Finset (ℤ × ℤ))
    (hq : q ∈ S) (ht : t ∈ S) {n : ℕ} (hn : n ≤ 10) :
    ∑ f ∈ T20 v S, throughCountL τ k p q r t n (mirA (posA (sc f) v)) = wRootL τ k p q r t n (mirA v) := by
  classical
  unfold throughCountL wRootL
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl; intro i hi
  have hi6 : i ≤ n := by simpa [Nat.lt_succ_iff] using hi
  set L := (arcList τ k p q i) ×ˢ (arcList τ k r t (n - i))
  simp only [len_filter_eq_sum]
  rw [sum_list_map_comm, filter_map_sum]
  apply congrArg List.sum
  apply List.map_congr_left
  rintro ⟨x₁, x₂⟩ hx
  obtain ⟨h1, h2⟩ := List.mem_product.mp hx
  simp only
  by_cases hd : disjB x₁ x₂ = true
  swap
  · simp [hd]
  simp only [hd, Bool.true_and, if_true]
  have hn1 : x₁.Nodup := (mem_arcList.mp h1).2.2.1
  have hn2 : x₂.Nodup := (mem_arcList.mp h2).2.2.1
  have hnd : (x₁ ++ x₂).Nodup := List.nodup_append.mpr ⟨hn1, hn2, fun a ha b hb hab => (disjB_iff.mp hd) a ha (hab ▸ hb)⟩
  rw [countP_eq_card hnd, Finset.sum_boole]
  have hb : ∀ f, ((x₁.contains (mirA (posA (sc f) v)) || x₂.contains (mirA (posA (sc f) v))) = true) ↔
      mirA (posA (sc f) v) ∈ x₁ ++ x₂ := by intro f; simp [List.contains_iff_mem]
  rw [Finset.filter_congr (fun f _ => hb f)]
  congr 1
  apply Finset.card_bij (fun f _ => mirA (posA (sc f) v))
  · intro f hf
    obtain ⟨-, hmem⟩ := Finset.mem_filter.mp hf
    refine Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr hmem, ?_⟩
    simp [typB, mirA, posA, sc]
  · intro f _ g _ hfg
    have h := congrArg (fun a : Atom => a.2.1) hfg
    simp only [mirA, posA, sc] at h
    have h1 := congrArg Prod.fst h; have h2 := congrArg Prod.snd h
    simp only [Prod.fst_add, Prod.snd_add] at h1 h2
    ext <;> omega
  · intro y hy
    obtain ⟨hy, htyp⟩ := Finset.mem_filter.mp hy
    have hyl := List.mem_toFinset.mp hy
    simp only [typB, mirA, Bool.and_eq_true, beq_iff_eq] at htyp
    obtain ⟨⟨⟨e1, e2⟩, e3⟩, e4⟩ := htyp
    refine ⟨((y.2.1.1 - v.2.1.1) / 3, (y.2.1.2 - v.2.1.2) / 3), ?_, ?_⟩
    · refine Finset.mem_filter.mpr ⟨?_, ?_⟩
      · -- the bound
        have hbnd : ∃ z ∈ S, |y.2.1.1 - z.1| ≤ 20 ∧ |y.2.1.2 - z.2| ≤ 20 := by
          rcases List.mem_append.mp hyl with hy1 | hy2
          · obtain ⟨b1, b2⟩ := farPath_bound h1 hy1
            exact ⟨q, hq, by push_cast at b1; omega, by push_cast at b2; omega⟩
          · obtain ⟨b1, b2⟩ := farPath_bound h2 hy2
            exact ⟨t, ht, by push_cast at b1; omega, by push_cast at b2; omega⟩
        obtain ⟨z, hz, b1, b2⟩ := hbnd
        rw [abs_le] at b1 b2
        refine Finset.mem_biUnion.mpr ⟨z, hz, Finset.mem_product.mpr ⟨Finset.mem_Icc.mpr ⟨?_, ?_⟩,
          Finset.mem_Icc.mpr ⟨?_, ?_⟩⟩⟩ <;> simp only <;> omega
      · have : mirA (posA (sc ((y.2.1.1 - v.2.1.1) / 3, (y.2.1.2 - v.2.1.2) / 3)) v) = y := by
          obtain ⟨y0, ⟨y1, y2⟩, y3⟩ := y
          simp only at e1 e2 e3 e4 ⊢
          simp only [mirA, posA, sc]
          refine Prod.ext (by simp; omega) (Prod.ext (Prod.ext (by simp; omega) (by simp; omega)) ?_)
          simp only; rw [e2]
        rw [this]; exact hyl
    · obtain ⟨y0, ⟨y1, y2⟩, y3⟩ := y
      simp only at e1 e2 e3 e4 ⊢
      simp only [mirA, posA, sc]
      refine Prod.ext (by simp; omega) (Prod.ext (Prod.ext (by simp; omega) (by simp; omega)) ?_)
      simp only; rw [e2]

section
open Classical

theorem wsumL20 {σ : ℤ → ZMod 3} {k : ℤ} (v : Atom) {x y z t : ℤ × ℤ} (hD : Dist4 x y z t) {n : ℕ} (hn : n ≤ 10) :
    ∑ f ∈ T20 v {x, y, z, t}, Wc σ (posA (sc f) v) k {x, y, z, t} (pr2 x y ∪ pr2 z t) n = wRL σ k v (x, y, z, t) n := by
  obtain ⟨hxy, hxz, hxt, hyz, hyt, hzt⟩ := hD
  have hdis : ∀ p ∈ ({x, y} : Finset (ℤ × ℤ)), ∀ q ∈ ({z, t} : Finset (ℤ × ℤ)), p ≠ q := by
    intro p hp q hq; simp only [Finset.mem_insert, Finset.mem_singleton] at hp hq
    rcases hp with rfl | rfl <;> rcases hq with rfl | rfl <;> assumption
  simp only [Wc_four hdis hxy hzt]
  exact sum_through_eq_weightedL20 _ _ v _ (by simp) (by simp) hn

end

section
open Classical

/-- **The (r, s) terms of one shape at length 20, summed over the translates of `v`, from the enumeration.** -/
theorem shape_sumRS20 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄) {r s : ℕ} (hrs : r + 4 + s = 20) (hr : r ≤ 10)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k) :
    ∑ f ∈ T20 v {p₁, p₂, p₃, p₄}, Grs 20 r s σ k c (posA (sc f) v) {p₁, p₂, p₃, p₄} = shapeValRS σ k c v r s p₁ p₂ p₃ p₄ := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  set S : Finset (ℤ × ℤ) := {p₁, p₂, p₃, p₄} with hSdef
  have hS2 : S = {p₁, p₃, p₂, p₄} := by ext x; simp only [S, Finset.mem_insert, Finset.mem_singleton]; tauto
  have hS3 : S = {p₁, p₄, p₂, p₃} := by ext x; simp only [S, Finset.mem_insert, Finset.mem_singleton]; tauto
  have hS4 : S = {p₁, p₂, p₄, p₃} := by ext x; simp only [S, Finset.mem_insert, Finset.mem_singleton]; tauto
  have hS5 : S = {p₁, p₃, p₄, p₂} := by ext x; simp only [S, Finset.mem_insert, Finset.mem_singleton]; tauto
  have hD1 : Dist4 p₁ p₂ p₃ p₄ := ⟨h12, h13, h14, h23, h24, h34⟩
  have hD2 : Dist4 p₁ p₃ p₂ p₄ := ⟨h13, h12, h14, h23.symm, h34, h24⟩
  have hD3 : Dist4 p₁ p₄ p₂ p₃ := ⟨h14, h12, h13, h24.symm, h34.symm, h23⟩
  set m₁ := pr2 p₁ p₂ ∪ pr2 p₃ p₄
  set m₂ := pr2 p₁ p₃ ∪ pr2 p₂ p₄
  set m₃ := pr2 p₁ p₄ ∪ pr2 p₂ p₃
  -- weighted root counts and asymmetries of the three matchings
  have W1 : ∑ f ∈ T20 v S, Wc σ (posA (sc f) v) k S m₁ r = wRL σ k v (p₁, p₂, p₃, p₄) r := wsumL20 v hD1 hr
  have W2 : ∑ f ∈ T20 v S, Wc σ (posA (sc f) v) k S m₂ r = wRL σ k v (p₁, p₃, p₂, p₄) r := by
    rw [hS2]; exact wsumL20 v hD2 hr
  have W3 : ∑ f ∈ T20 v S, Wc σ (posA (sc f) v) k S m₃ r = wRL σ k v (p₁, p₄, p₂, p₃) r := by
    rw [hS3]; exact wsumL20 v hD3 hr
  have A1 : Af σ k c S m₁ s = aFL σ k c (p₁, p₂, p₃, p₄) s := asumL hc hD1 s hV
  have A2 : Af σ k c S m₂ s = aFL σ k c (p₁, p₃, p₂, p₄) s := by
    rw [hS2]; exact asumL hc hD2 s (by rw [← hS2]; exact hV)
  have A3 : Af σ k c S m₃ s = aFL σ k c (p₁, p₄, p₂, p₃) s := by
    rw [hS3]; exact asumL hc hD3 s (by rw [← hS3]; exact hV)
  -- which pairs close into one cycle
  have o12 : OneCycleRel S m₁ m₂ := oneCycle_two
  have o13 : OneCycleRel S m₁ m₃ := by
    have := oneCycle_two (a := p₁) (b := p₂) (c := p₄) (d := p₃)
    rwa [← hS4, pr2_comm p₄ p₃] at this
  have o23 : OneCycleRel S m₂ m₃ := by
    have := oneCycle_two (a := p₁) (b := p₃) (c := p₄) (d := p₂)
    rwa [← hS5, pr2_comm p₄ p₂, pr2_comm p₃ p₂] at this
  have n11 : ¬ OneCycleRel S m₁ m₁ := not_oneCycle_self hD1
  have n22 : ¬ OneCycleRel S m₂ m₂ := by rw [hS2]; exact not_oneCycle_self hD2
  have n33 : ¬ OneCycleRel S m₃ m₃ := by rw [hS3]; exact not_oneCycle_self hD3
  -- the three matchings are different
  have memc : ∀ {a b x y z w : ℤ × ℤ}, (a, b) ∈ pr2 x y ∪ pr2 z w ↔
      ((a = x ∨ a = y) ∧ (b = x ∨ b = y)) ∨ ((a = z ∨ a = w) ∧ (b = z ∨ b = w)) := by
    intros; simp only [pr2, Finset.mem_union, Finset.mem_product, Finset.mem_insert, Finset.mem_singleton]
  have d12 : m₁ ≠ m₂ := by
    intro h
    have hm : (p₁, p₂) ∈ m₁ := memc.mpr (Or.inl ⟨Or.inl rfl, Or.inr rfl⟩)
    rw [h, memc] at hm
    rcases hm with ⟨-, h1 | h1⟩ | ⟨h1 | h1, -⟩
    · exact h12 h1.symm
    · exact h23 h1
    · exact h12 h1
    · exact h14 h1
  have d13 : m₁ ≠ m₃ := by
    intro h
    have hm : (p₁, p₂) ∈ m₁ := memc.mpr (Or.inl ⟨Or.inl rfl, Or.inr rfl⟩)
    rw [h, memc] at hm
    rcases hm with ⟨-, h1 | h1⟩ | ⟨h1 | h1, -⟩
    · exact h12 h1.symm
    · exact h24 h1
    · exact h12 h1
    · exact h13 h1
  have d23 : m₂ ≠ m₃ := by
    intro h
    have hm : (p₁, p₃) ∈ m₂ := memc.mpr (Or.inl ⟨Or.inl rfl, Or.inr rfl⟩)
    rw [h, memc] at hm
    rcases hm with ⟨-, h1 | h1⟩ | ⟨h1 | h1, -⟩
    · exact h13 h1.symm
    · exact h34 h1
    · exact h12 h1
    · exact h13 h1
  -- assemble
  have hG : ∀ f, Grs 20 r s σ k c (posA (sc f) v) S = ∑ y ∈ Mt p₁ p₂ p₃ p₄ ×ˢ Mt p₁ p₂ p₃ p₄,
      (if OneCycleRel S y.1 y.2 then Wc σ (posA (sc f) v) k S y.1 r * Af σ k c S y.2 s else 0) :=
    fun f => Grs_mt hrs _ hD1
  rw [Finset.sum_congr rfl (fun f _ => hG f), Finset.sum_comm]
  have hpull : ∀ y ∈ Mt p₁ p₂ p₃ p₄ ×ˢ Mt p₁ p₂ p₃ p₄,
      ∑ f ∈ T20 v S, (if OneCycleRel S y.1 y.2 then Wc σ (posA (sc f) v) k S y.1 r * Af σ k c S y.2 s else 0) =
      if OneCycleRel S y.1 y.2 then (∑ f ∈ T20 v S, Wc σ (posA (sc f) v) k S y.1 r) * Af σ k c S y.2 s else 0 := by
    intro y _; split_ifs
    · rw [Finset.sum_mul]
    · simp
  rw [Finset.sum_congr rfl hpull, Finset.sum_product]
  have hMt : Mt p₁ p₂ p₃ p₄ = {m₁, m₂, m₃} := rfl
  rw [hMt]
  have nm1 : m₁ ∉ ({m₂, m₃} : Finset _) := by simp [d12, d13]
  have nm2 : m₂ ∉ ({m₃} : Finset _) := by simp [d23]
  simp only [Finset.sum_insert nm1, Finset.sum_insert nm2, Finset.sum_singleton]
  rw [if_neg n11, if_pos o12, if_pos o13, if_pos (oneCycle_symm o12), if_neg n22, if_pos o23,
    if_pos (oneCycle_symm o13), if_pos (oneCycle_symm o23), if_neg n33, W1, W2, W3, A1, A2, A3]
  unfold shapeValRS; ring

end

/-- **The length-20 terms of one shape, summed over the translates of `v`.** -/
theorem shape_sum20 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k) :
    ∑ f ∈ T20 v {p₁, p₂, p₃, p₄}, G20 σ k c (posA (sc f) v) {p₁, p₂, p₃, p₄} =
      shapeValRS σ k c v 6 10 p₁ p₂ p₃ p₄ + shapeValRS σ k c v 8 8 p₁ p₂ p₃ p₄ + shapeValRS σ k c v 10 6 p₁ p₂ p₃ p₄ := by
  simp only [G20_split, Finset.sum_add_distrib]
  rw [shape_sumRS20 hc v hD (by norm_num) (by norm_num) hV, shape_sumRS20 hc v hD (by norm_num) (by norm_num) hV,
    shape_sumRS20 hc v hD (by norm_num) (by norm_num) hV]

end LoopEqualityProof
