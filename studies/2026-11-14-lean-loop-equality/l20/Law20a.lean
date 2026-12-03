module

public import Mathlib
public import LoopEquality.ShapeVal20
public import LoopEquality.LetterLocal20
public import LoopEquality.Complete20
public import LoopEquality.Val20
public import LoopEquality.Law18a

@[expose] public section

/-!
# The length-20 sum from the data

As `Law18a`, at length 20: every four crossing points that carry a non-zero length-20 term have their class in `Z20`
(`G20_complete`, from completeness of the far letters, `AfC20`), so for a stacking with `σ 0 = 0` and a site `v` below the cut the sum of the
length-20 terms is the sum over the class list `U20` of the (6, 10) + (8, 8) + (10, 6) shape values of the canonical
stacking (`sumG20_of_data`). Sites three or more bilayers below the cut contribute nothing (`shapeValRS_zero10`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- Sites three or more bilayers below the cut: no root atom of their kind (sides of 6, 8, 10 edges). -/
theorem wRL_zero10 (σ : ℤ → ZMod 3) {v : Atom} (hv : v.1 ≤ -3) {a b c d : ℤ × ℤ} (hab : a ≠ b) (hcd : c ≠ d)
    {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10) : wRL σ 0 v (a, b, c, d) n = 0 := by
  obtain ⟨hnd, hmem, -, hsub⟩ := Ls20_props hn
  have hn10 : n ≤ 10 := by omega
  unfold wRL
  rw [wRootL_eqG hab hcd hnd hmem]
  unfold wRootG
  apply List.sum_eq_zero
  intro s hs
  obtain ⟨i, hi, rfl⟩ := List.mem_map.mp hs
  have hi' := (hmem i).mp hi
  have hi8 : i ≤ 8 := by omega
  have hni8 : n - i ≤ 8 := by omega
  apply List.sum_eq_zero
  intro y hy
  obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hy
  obtain ⟨h1, h2⟩ := List.mem_product.mp (List.mem_filter.mp hx).1
  have lay : ∀ z ∈ x.1 ++ x.2, z.1 ≤ 2 := by
    intro z hz
    rcases List.mem_append.mp hz with hz | hz
    · have := arc_layer8 hi8 (mem_arcList.mp h1) hz; omega
    · have := arc_layer8 hni8 (mem_arcList.mp h2) hz; omega
  have : List.countP (typB (mirA v)) (x.1 ++ x.2) = 0 := by
    rw [List.countP_eq_zero]
    intro z hz
    have := lay z hz
    simp only [typB, mirA, Bool.and_eq_true, beq_iff_eq, not_and]
    intro h; omega
  simp [this]

theorem shapeValRS_zero10 (σ : ℤ → ZMod 3) (c : ℤ × ℤ) {v : Atom} (hv : v.1 ≤ -3) {r s : ℕ}
    (hr : r = 6 ∨ r = 8 ∨ r = 10) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) :
    shapeValRS σ 0 c v r s p₁ p₂ p₃ p₄ = 0 := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  unfold shapeValRS
  simp only [wRL_zero10 σ hv h12 h34 hr, wRL_zero10 σ hv h13 h24 hr, wRL_zero10 σ hv h14 h23 hr]; ring

theorem u20_props {q : Quad} (hq : q ∈ U20) :
    Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2 ∧ GoodPt q.1 ∧ GoodPt q.2.1 ∧ GoodPt q.2.2.1 ∧ GoodPt q.2.2.2 ∧
      nrm (toSet q) = toSet q := by
  have h := List.all_eq_true.mp U20_ok q hq
  simp only [u18ok, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨hd, g1⟩, g2⟩, g3⟩, g4⟩, hn⟩ := h
  exact ⟨dist4_of_B hd, g1, g2, g3, g4, hn⟩

/-- **Completeness of the class list at l = 20** for the length-20 terms, from completeness of the far letters. -/
theorem G20_complete {σ : ℤ → ZMod 3} (h00 : σ 0 = 0) {τ : ℤ → ZMod 3} (hτ0 : τ 0 = σ 0) (hτ1 : τ 1 = σ 1)
    (hτ2 : τ 2 = σ 2) (hC : AfC20 τ) (v : Atom) : ∀ P, G20 σ 0 (0, 0) v P ≠ 0 → nrm P ∈ Z20 := by
  intro P h
  unfold G20 at h
  obtain ⟨x, -, hne⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
  split_ifs at hne with hcond
  swap
  · exact absurd rfl hne
  have hW := left_ne_zero_of_mul hne
  have hA := right_ne_zero_of_mul hne
  obtain ⟨p₁, p₂, p₃, p₄, hD, rfl⟩ := exists_four hcond.1
  have hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0 := by
    intro p hp; rw [← h00]; exact bondS_vert_iff.mp (bonds_of_Wc hW p hp)
  have hn : x.2.2 = 6 ∨ x.2.2 = 8 ∨ x.2.2 = 10 := by
    rcases hcond.2 with ⟨-, hs⟩ | ⟨-, hs⟩ | ⟨-, hs⟩ <;> omega
  have hs : x.2.2 ≤ 10 := by omega
  rw [AfN_congr10 hτ0.symm hτ1.symm hτ2.symm hs (0, 0) hcond.1] at hA
  exact hC hn hD hV hA

/-- **The length-20 sum as a sum of shape values over `U20`** (bilayer 0, letter 0). -/
theorem sumG20_of_data {σ : ℤ → ZMod 3} (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    (hC : AfC20 (sg (σ 1) (σ 2))) :
    ∑ P ∈ famP σ v 20 0 (cDefault σ 0), G20 σ 0 (cDefault σ 0) v P =
      (U20.map (fun q => shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v 6 10 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v 8 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v 10 6 q.1 q.2.1 q.2.2.1 q.2.2.2)).sum := by
  have hc0 : cDefault σ 0 = (0, 0) := by unfold cDefault; rw [h0]; simp
  rw [hc0]
  have hc : GoodCentre σ 0 (0, 0) := by rw [← hc0]; exact goodCentre_cDefault σ 0
  set σ' := sab (σ (-1)) (σ (-2)) (σ 1) (σ 2) with hσ'
  have h00 : σ' 0 = 0 := by simp [hσ', sab]
  have hc' : GoodCentre σ' 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp
  have hagree : ∀ (w : Atom) (P : Finset (ℤ × ℤ)), G20 σ 0 (0, 0) w P = G20 σ' 0 (0, 0) w P := fun w P =>
    G20_congr (by simp [hσ', sab]) (by simp [hσ', sab]) (by rw [h0, h00]) (by simp [hσ', sab])
      (by simp [hσ', sab]) _ w P
  have hZ : ∀ P, G20 σ 0 (0, 0) v P ≠ 0 → nrm P ∈ Z20 := by
    intro P hP; rw [hagree] at hP
    exact G20_complete h00 (by simp [sg, hσ', sab]) (by simp [sg, hσ', sab]) (by simp [sg, hσ', sab]) hC v P hP
  have hZn : ∀ S ∈ Z20, nrm S = S := by
    intro S hS
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp (List.mem_toFinset.mp hS)
    exact (u20_props hq).2.2.2.2.2
  rw [sum20_regroup hc hv Z20 hZ hZn]
  unfold Z20
  rw [List.sum_toFinset _ U20_nodup, List.map_map]
  apply congrArg List.sum
  apply List.map_congr_left
  intro q hq
  obtain ⟨hD, g1, g2, g3, g4, -⟩ := u20_props hq
  simp only [Function.comp_apply, toSet]
  simp only [hagree]
  have hV : ∀ p ∈ ({q.1, q.2.1, q.2.2.1, q.2.2.2} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ' 0 ∧ (p.2 : ZMod 3) = σ' 0 := by
    intro p hp; rw [h00]
    simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl
    exacts [g1.1, g2.1, g3.1, g4.1]
  exact shape_sum20 hc' v hD hV

end LoopEqualityProof
