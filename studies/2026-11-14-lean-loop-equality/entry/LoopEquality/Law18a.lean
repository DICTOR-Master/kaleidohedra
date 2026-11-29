module

public import Mathlib
public import LoopEquality.Data18C
public import LoopEquality.Data18V
public import LoopEquality.Law16

@[expose] public section

/-!
# The length-18 sum from the data

For a stacking with `σ 0 = 0` and a site `v` below the cut, the sum of the length-18 terms is the sum over the shape
list `U18` of the shape values of the canonical stacking (`sumG18_of_data`), given the tables of the root letters
`σ (-1), σ (-2)` and the far letters `σ 1, σ 2` and the two completeness checks of the far letters. Sites three or more
bilayers below the cut contribute nothing (`shapeValRS_zero`); the value depends on `v` only through its bilayer,
sublayer and residues (`shapeValRS_congr`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

theorem upA_far (k : ℤ) (p : ℤ × ℤ) : IsFar k (upA k p) := Or.inr ⟨rfl, rfl⟩

theorem TabOK.congr {τ τ' : ℤ → ZMod 3} {k : ℤ} {L : List ℕ} {T : ℕ → List (List ℤ)}
    (h : ∀ j, k ≤ j → τ j = τ' j) (hT : TabOK τ k L T) : TabOK τ' k L T := by
  have e : ∀ i, ext τ' k i [upA k (0, 0)] = ext τ k i [upA k (0, 0)] := fun i =>
    (ext_congr h i _ (by intro x hx; rw [List.mem_singleton.mp hx]; exact upA_far k _)).symm
  exact ⟨fun i hi => by rw [e]; exact hT.eq i hi, fun i hi => by rw [e]; exact hT.near i hi⟩

/-- Sites three or more bilayers below the cut: no root atom of their kind. -/
theorem wRL_zero (σ : ℤ → ZMod 3) {v : Atom} (hv : v.1 ≤ -3) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ))
    {n : ℕ} (hn : n ≤ 8) : wRL σ 0 v m n = 0 := by
  unfold wRL wRootL
  apply Finset.sum_eq_zero
  intro i hi
  have hin : i ≤ n := by simpa [Nat.lt_succ_iff] using hi
  apply List.sum_eq_zero
  intro y hy
  obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hy
  obtain ⟨h1, h2⟩ := List.mem_product.mp (List.mem_filter.mp hx).1
  have lay : ∀ z ∈ x.1 ++ x.2, z.1 ≤ 2 := by
    intro z hz
    rcases List.mem_append.mp hz with hz | hz
    · have := arc_layer8 (by omega) (mem_arcList.mp h1) hz; omega
    · have := arc_layer8 (by omega) (mem_arcList.mp h2) hz; omega
  have : List.countP (typB (mirA v)) (x.1 ++ x.2) = 0 := by
    rw [List.countP_eq_zero]
    intro z hz
    have := lay z hz
    simp only [typB, mirA, Bool.and_eq_true, beq_iff_eq, not_and]
    intro h; omega
  simp [this]

theorem shapeValRS_zero (σ : ℤ → ZMod 3) (c : ℤ × ℤ) {v : Atom} (hv : v.1 ≤ -3) {r s : ℕ} (hr : r ≤ 8)
    (p₁ p₂ p₃ p₄ : ℤ × ℤ) : shapeValRS σ 0 c v r s p₁ p₂ p₃ p₄ = 0 := by
  unfold shapeValRS
  simp only [wRL_zero σ hv _ hr]; ring

theorem wRL_congr (σ : ℤ → ZMod 3) (k : ℤ) {v v' : Atom} (h1 : v.1 = v'.1) (h2 : v.2.2 = v'.2.2)
    (h3 : (v.2.1.1 - v'.2.1.1) % 3 = 0) (h4 : (v.2.1.2 - v'.2.1.2) % 3 = 0)
    (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : wRL σ k v m n = wRL σ k v' m n := by
  have e : typB (mirA v) = typB (mirA v') := funext (typB_congr (by simp [mirA, h1]) (by simp [mirA, h2])
    (by simpa [mirA] using h3) (by simpa [mirA] using h4))
  unfold wRL wRootL; rw [e]

theorem shapeValRS_congr (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) {v v' : Atom} (h1 : v.1 = v'.1) (h2 : v.2.2 = v'.2.2)
    (h3 : (v.2.1.1 - v'.2.1.1) % 3 = 0) (h4 : (v.2.1.2 - v'.2.1.2) % 3 = 0) (r s : ℕ) (p₁ p₂ p₃ p₄ : ℤ × ℤ) :
    shapeValRS σ k c v r s p₁ p₂ p₃ p₄ = shapeValRS σ k c v' r s p₁ p₂ p₃ p₄ := by
  unfold shapeValRS
  simp only [wRL_congr σ k h1 h2 h3 h4]

theorem u18_props {q : Quad} (hq : q ∈ U18) :
    Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2 ∧ GoodPt q.1 ∧ GoodPt q.2.1 ∧ GoodPt q.2.2.1 ∧ GoodPt q.2.2.2 ∧
      nrm (toSet q) = toSet q := by
  have h := List.all_eq_true.mp U18_ok q hq
  simp only [u18ok, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨hd, g1⟩, g2⟩, g3⟩, g4⟩, hn⟩ := h
  exact ⟨dist4_of_B hd, g1, g2, g3, g4, hn⟩

/-- **The length-18 sum as a sum of shape values over `U18`** (bilayer 0, letter 0). -/
theorem sumG18_of_data {σ : ℤ → ZMod 3} (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    {TF : ℕ → List (List ℤ)} (hF : TabOK (sg (σ 1) (σ 2)) 0 [2, 4, 6] TF)
    (hc6 : ∀ q ∈ candZ TF [2, 4] 6, nrm (toSet q) ∈ Z18 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z18)
    (hc8 : ∀ q ∈ candZ TF [2, 4, 6] 8, nrm (toSet q) ∈ Z18 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z18) :
    ∑ P ∈ famP σ v 18 0 (cDefault σ 0), G18 σ 0 (cDefault σ 0) v P =
      (U18.map (fun q => shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v 6 8 q.1 q.2.1 q.2.2.1 q.2.2.2 +
        shapeValRS (sab (σ (-1)) (σ (-2)) (σ 1) (σ 2)) 0 (0, 0) v 8 6 q.1 q.2.1 q.2.2.1 q.2.2.2)).sum := by
  have hc0 : cDefault σ 0 = (0, 0) := by unfold cDefault; rw [h0]; simp
  rw [hc0]
  have hc : GoodCentre σ 0 (0, 0) := by rw [← hc0]; exact goodCentre_cDefault σ 0
  set σ' := sab (σ (-1)) (σ (-2)) (σ 1) (σ 2) with hσ'
  have h00 : σ' 0 = 0 := by simp [hσ', sab]
  have hc' : GoodCentre σ' 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp
  have hagree : ∀ (w : Atom) (P : Finset (ℤ × ℤ)), G18 σ 0 (0, 0) w P = G18 σ' 0 (0, 0) w P := fun w P =>
    G18_congr (by simp [hσ', sab]) (by simp [hσ', sab]) (by rw [h0, h00]) (by simp [hσ', sab])
      (by simp [hσ', sab]) _ w P
  -- completeness for the canonical stacking
  have hF' : TabOK σ' 0 [2, 4, 6] TF := hF.congr (fun j hj => (sab_far _ _ _ _ j hj).symm)
  have hZ : ∀ P, G18 σ 0 (0, 0) v P ≠ 0 → nrm P ∈ Z18 := by
    intro P hP; rw [hagree] at hP
    exact G18_complete hc' v (b₀ := (0, 0)) (by rw [h00]; simp)
      (fun q hq => hc6 q (candQuadsN_sub hF' (by decide) q hq))
      (fun q hq => hc8 q (candQuadsN_sub hF' (by decide) q hq)) P hP
  have hZn : ∀ S ∈ Z18, nrm S = S := by
    intro S hS
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp (List.mem_toFinset.mp hS)
    exact (u18_props hq).2.2.2.2.2
  rw [sum18_regroup hc hv Z18 hZ hZn]
  unfold Z18
  rw [List.sum_toFinset _ U18_nodup, List.map_map]
  apply congrArg List.sum
  apply List.map_congr_left
  intro q hq
  obtain ⟨hD, g1, g2, g3, g4, -⟩ := u18_props hq
  simp only [Function.comp_apply, toSet]
  simp only [hagree]
  have hV : ∀ p ∈ ({q.1, q.2.1, q.2.2.1, q.2.2.2} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ' 0 ∧ (p.2 : ZMod 3) = σ' 0 := by
    intro p hp; rw [h00]
    simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl
    exacts [g1.1, g2.1, g3.1, g4.1]
  exact shape_sum18 hc' v hD hV

end LoopEqualityProof
