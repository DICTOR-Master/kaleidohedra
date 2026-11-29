module

public import Mathlib
public import LoopEquality.Val18

@[expose] public section

/-!
# The length-18 completeness check in small pieces

`okZ Z q`: the class of the candidate `q` and of its half-turn are in `Z`. `pieceZ T n i f`: every candidate of
`candZ` with first arc of `i` edges and second arc starting at `f` is either not a meeting pair of four distinct points
or passes `okZ`. The pieces over all `i ∈ L` and all start points give the check over all of `candZ` (`check_of_piecesZ`),
and with `candQuadsN_sub` the hypothesis of `G18_complete`.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

def okZ (Z : Finset (Finset (ℤ × ℤ))) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : Bool :=
  decide (nrm (toSet q) ∈ Z) && decide (nrm (gP (0, 0) (toSet q)) ∈ Z)

def pieceZ (Z : Finset (Finset (ℤ × ℤ))) (T : ℕ → List (List ℤ)) (n i : ℕ) (f : ℤ × ℤ) : Bool :=
  ((T i).filter (headEndZ 0)).all (fun z₁ => ((((T (n - i)).filter (headEndZ 0)).map (List.map (shZ f)))).all
    (fun z₂ => disjZ z₁ z₂ || !dist4B (headPosZ z₁, (0, 0), headPosZ z₂, f) ||
      okZ Z (headPosZ z₁, (0, 0), headPosZ z₂, f)))

theorem check_of_piecesZ {Z : Finset (Finset (ℤ × ℤ))} {T : ℕ → List (List ℤ)} {L : List ℕ} {n : ℕ}
    (h : ∀ i ∈ L, ∀ f ∈ boxPtsN (0, 0), pieceZ Z T n i f = true) :
    ∀ q ∈ candZ T L n, nrm (toSet q) ∈ Z ∧ nrm (gP (0, 0) (toSet q)) ∈ Z := by
  intro q hq
  unfold candZ at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₂, hz₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hz₂, hm⟩ := List.mem_filter.mp hz₂
  have hp := h i hi f hf
  unfold pieceZ at hp
  rw [List.all_eq_true] at hp
  have hp := hp z₁ hz₁
  rw [List.all_eq_true] at hp
  have hp := hp z₂ hz₂
  simp only [Bool.not_eq_eq_eq_not, Bool.not_true] at hm
  rw [hm, Bool.false_or, hd, Bool.not_true, Bool.false_or] at hp
  unfold okZ at hp
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hp
  exact hp

end LoopEqualityProof
