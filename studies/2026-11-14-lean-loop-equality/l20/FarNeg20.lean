module

public import Mathlib
public import LoopEquality.Val20
public import LoopEquality.Orbits20
public import LoopEquality.Equivariance20

@[expose] public section

/-!
# The half-turn and the far letters at length 20

The half-turn `p ↦ -p` carries the network of a stacking `τ` onto that of the negated stacking `negS τ` (`isSym_neg`), so
meeting counts satisfy `meetCountL (negS τ) k (-a) (-b) (-c) (-d) = meetCountL τ k a b c d` (`meetCountL_neg`). The far
asymmetry of a matching about the centre `(0, 0)` then changes sign (`aFL_neg`): far letters `(2, 0)` and `(2, 1)` are the
negations of `(1, 0)` and `(1, 2)`, so their far asymmetries are those of `(1, 0)` and `(1, 2)` with the opposite sign.
Hence completeness for far letters `(2, 0)`, `(2, 1)` follows from completeness for `(1, 0)`, `(1, 2)` (`afc_neg`), and the
far rows of the 96 orbit representatives for `(2, 0)`, `(2, 1)` are the negated rows of `(1, 0)`, `(1, 2)`
(`rows_RA20_neg`), with no kernel computation.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

theorem meetCountL_neg (τ : ℤ → ZMod 3) (k : ℤ) (a b c d : ℤ × ℤ) (s : ℕ) :
    meetCountL (negS τ) k (-a) (-b) (-c) (-d) s = meetCountL τ k a b c d s :=
  meetCountL_sym (isSym_neg τ k) a b c d s

theorem meetCountL_neg' (τ : ℤ → ZMod 3) (k : ℤ) (a b c d : ℤ × ℤ) (s : ℕ) :
    meetCountL (negS τ) k a b c d s = meetCountL τ k (-a) (-b) (-c) (-d) s := by
  have h := meetCountL_neg τ k (-a) (-b) (-c) (-d) s
  simp only [neg_neg] at h
  exact h

/-- **The far asymmetry about `(0, 0)` changes sign under the half-turn.** -/
theorem aFL_neg (τ : ℤ → ZMod 3) (k : ℤ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) :
    aFL (negS τ) k (0, 0) m n = -aFL τ k (0, 0) m n := by
  have z : ∀ p : ℤ × ℤ, ((0, 0) : ℤ × ℤ) - p = -p := fun p => by ext <;> simp
  unfold aFL
  simp only [z]
  rw [meetCountL_neg, meetCountL_neg']
  ring

theorem aFL_far {σ σ' : ℤ → ZMod 3} {k : ℤ} (h : ∀ j, k ≤ j → σ j = σ' j) (c : ℤ × ℤ)
    (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : aFL σ k c m n = aFL σ' k c m n := by
  unfold aFL; rw [meetCountL_congr h, meetCountL_congr h]

/-- Table form: the far asymmetries read from the tables of negated far letters are the negated ones. -/
theorem aZ20_neg {x y x' y' : ZMod 3} (he : ∀ j, sg x' y' j = negS (sg x y) j) {T T' : ℕ → List (List ℤ)}
    (hT : TabOK (sg x y) 0 [2, 4, 6, 8] T) (hT' : TabOK (sg x' y') 0 [2, 4, 6, 8] T') {n : ℕ}
    (hn : n = 6 ∨ n = 8 ∨ n = 10) {a b c d : ℤ × ℤ} (hab : a ≠ b) (hcd : c ≠ d)
    (ga : GoodPt a) (gb : GoodPt b) (gc : GoodPt c) (gd : GoodPt d) :
    aZ20 T' (a, b, c, d) n = -aZ20 T (a, b, c, d) n := by
  rw [← aFL_eq20 (a₁ := 1) (a₂ := 0) hT' hn hab hcd ga gb gc gd, ← aFL_eq20 (a₁ := 1) (a₂ := 0) hT hn hab hcd ga gb gc gd,
    aFL_far (fun j hj => sab_far 1 0 x' y' j hj), aFL_far (fun j hj => sab_far 1 0 x y j hj),
    show sg x' y' = negS (sg x y) from funext he, aFL_neg]

/-- **The far row of a shape for negated far letters is the negated row.** -/
theorem rowA20_neg {x y x' y' : ZMod 3} (he : ∀ j, sg x' y' j = negS (sg x y) j) {T T' : ℕ → List (List ℤ)}
    (hT : TabOK (sg x y) 0 [2, 4, 6, 8] T) (hT' : TabOK (sg x' y') 0 [2, 4, 6, 8] T')
    {q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)} (hD : Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2) (g₁ : GoodPt q.1)
    (g₂ : GoodPt q.2.1) (g₃ : GoodPt q.2.2.1) (g₄ : GoodPt q.2.2.2) :
    rowA20 T' q = (rowA20 T q).map (fun z => -z) := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  have s6 : (6 : ℕ) = 6 ∨ (6 : ℕ) = 8 ∨ (6 : ℕ) = 10 := Or.inl rfl
  have s8 : (8 : ℕ) = 6 ∨ (8 : ℕ) = 8 ∨ (8 : ℕ) = 10 := Or.inr (Or.inl rfl)
  have s10 : (10 : ℕ) = 6 ∨ (10 : ℕ) = 8 ∨ (10 : ℕ) = 10 := Or.inr (Or.inr rfl)
  unfold rowA20
  simp only [List.map_cons, List.map_nil]
  rw [aZ20_neg he hT hT' s6 h12 h34 g₁ g₂ g₃ g₄, aZ20_neg he hT hT' s6 h13 h24 g₁ g₃ g₂ g₄,
    aZ20_neg he hT hT' s6 h14 h23 g₁ g₄ g₂ g₃, aZ20_neg he hT hT' s8 h12 h34 g₁ g₂ g₃ g₄,
    aZ20_neg he hT hT' s8 h13 h24 g₁ g₃ g₂ g₄, aZ20_neg he hT hT' s8 h14 h23 g₁ g₄ g₂ g₃,
    aZ20_neg he hT hT' s10 h12 h34 g₁ g₂ g₃ g₄, aZ20_neg he hT hT' s10 h13 h24 g₁ g₃ g₂ g₄,
    aZ20_neg he hT hT' s10 h14 h23 g₁ g₄ g₂ g₃]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem orb20_reps_in : orb20.all (fun x => U20.contains x.1) = true := by decide +kernel

/-- **Far rows of the orbit representatives for negated far letters**, from the rows of the original letters. -/
theorem rows_RA20_neg {x y x' y' : ZMod 3} (he : ∀ j, sg x' y' j = negS (sg x y) j) {T T' : ℕ → List (List ℤ)}
    (hT : TabOK (sg x y) 0 [2, 4, 6, 8] T) (hT' : TabOK (sg x' y') 0 [2, 4, 6, 8] T') {R : List (List ℤ)}
    (hR : orb20.map (fun x => rowA20 T x.1) = R) :
    orb20.map (fun x => rowA20 T' x.1) = R.map (List.map (fun z => -z)) := by
  rw [← hR, List.map_map]
  refine List.map_congr_left fun r hr => ?_
  have hq : r.1 ∈ U20 := by simpa using List.all_eq_true.mp orb20_reps_in r hr
  have h := List.all_eq_true.mp U20_ok r.1 hq
  simp only [u18ok, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨hd, g1⟩, g2⟩, g3⟩, g4⟩, -⟩ := h
  exact rowA20_neg he hT hT' (dist4_of_B hd) g1 g2 g3 g4

/-! ## Completeness -/

/-- Completeness for the far letters of `τ` at length 20: a non-zero far count of 6, 8 or 10 edges on four crossing
points puts their class in `Z20`. -/
def AfC20 (τ : ℤ → ZMod 3) : Prop :=
  ∀ {n : ℕ}, (n = 6 ∨ n = 8 ∨ n = 10) → ∀ {p₁ p₂ p₃ p₄ : ℤ × ℤ}, Dist4 p₁ p₂ p₃ p₄ →
    (∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0) →
    ∀ {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))}, Af τ 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0 → nrm {p₁, p₂, p₃, p₄} ∈ Z20

theorem Af_neg_pair {τ : ℤ → ZMod 3} (h00 : τ 0 = 0) {a b e f : ℤ × ℤ}
    (hV : ∀ p ∈ ({a, b, e, f} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0)
    (hdis : ∀ p ∈ ({a, b} : Finset (ℤ × ℤ)), ∀ q ∈ ({e, f} : Finset (ℤ × ℤ)), p ≠ q) (hab : a ≠ b) (hef : e ≠ f)
    (s : ℕ) : Af (negS τ) 0 (0, 0) {a, b, e, f} (pr2 a b ∪ pr2 e f) s = -Af τ 0 (0, 0) {a, b, e, f} (pr2 a b ∪ pr2 e f) s := by
  have n00 : negS τ 0 = 0 := by show -τ 0 = 0; rw [h00]; rfl
  have hc : GoodCentre τ 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp
  have hc' : GoodCentre (negS τ) 0 (0, 0) := by unfold GoodCentre; rw [n00]; simp
  have hV1 : ∀ p ∈ ({a, b, e, f} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = τ 0 ∧ (p.2 : ZMod 3) = τ 0 := by
    rw [h00]; exact hV
  have hV2 : ∀ p ∈ ({a, b, e, f} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = negS τ 0 ∧ (p.2 : ZMod 3) = negS τ 0 := by
    rw [n00]; exact hV
  have z : ∀ p : ℤ × ℤ, ((0, 0) : ℤ × ℤ) - p = -p := fun p => by ext <;> simp
  rw [Af_four_enum hc' hV2 hdis hab hef, Af_four_enum hc hV1 hdis hab hef]
  simp only [z]
  rw [meetCountL_neg, meetCountL_neg']
  ring

lemma four_swap (a b c d : ℤ × ℤ) : ({a, b, c, d} : Finset (ℤ × ℤ)) = {a, c, b, d} := by
  ext x; simp only [Finset.mem_insert, Finset.mem_singleton]; tauto

lemma four_rot (a b c d : ℤ × ℤ) : ({a, b, c, d} : Finset (ℤ × ℤ)) = {a, d, b, c} := by
  ext x; simp only [Finset.mem_insert, Finset.mem_singleton]; tauto

/-- **Completeness for the negated far letters.** -/
theorem afc_neg {τ : ℤ → ZMod 3} (h00 : τ 0 = 0) (h : AfC20 τ) : AfC20 (negS τ) := by
  intro n hn p₁ p₂ p₃ p₄ hD hV N hA
  have hN := Af_ne_zero_mem hD hA
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  have hD' : Dist4 p₁ p₂ p₃ p₄ := ⟨h12, h13, h14, h23, h24, h34⟩
  have hS2 := four_swap p₁ p₂ p₃ p₄
  have hS3 := four_rot p₁ p₂ p₃ p₄
  have dis : ∀ {a b e f : ℤ × ℤ}, a ≠ e → a ≠ f → b ≠ e → b ≠ f →
      ∀ p ∈ ({a, b} : Finset (ℤ × ℤ)), ∀ q ∈ ({e, f} : Finset (ℤ × ℤ)), p ≠ q := by
    intro a b e f h1 h2 h3 h4 p hp q hq
    simp only [Finset.mem_insert, Finset.mem_singleton] at hp hq
    rcases hp with rfl | rfl <;> rcases hq with rfl | rfl <;> assumption
  refine h hn hD' hV (N := N) ?_
  unfold Mt at hN
  simp only [Finset.mem_insert, Finset.mem_singleton] at hN
  rcases hN with rfl | rfl | rfl
  · rw [Af_neg_pair h00 hV (dis h13 h14 h23 h24) h12 h34] at hA
    exact fun h0 => hA (by rw [h0, neg_zero])
  · rw [hS2] at hA hV ⊢
    rw [Af_neg_pair h00 hV (dis h12 h14 h23.symm h34) h13 h24] at hA
    exact fun h0 => hA (by rw [h0, neg_zero])
  · rw [hS3] at hA hV ⊢
    rw [Af_neg_pair h00 hV (dis h12 h13 h24.symm h34.symm) h14 h23] at hA
    exact fun h0 => hA (by rw [h0, neg_zero])

theorem sg_neg_2_0 : ∀ j, sg 2 0 j = negS (sg 1 0) j := by
  intro j; simp only [sg, negS]; split_ifs <;> decide

theorem sg_neg_2_1 : ∀ j, sg 2 1 j = negS (sg 1 2) j := by
  intro j; simp only [sg, negS]; split_ifs <;> decide

end LoopEqualityProof
