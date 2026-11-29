module

public import Mathlib
public import LoopEquality.CandTable

@[expose] public section

/-!
# Preparing the length-18 data

The enumerator `ext` from far atoms reads only the letters of the far bilayers (`ext_congr`), so far arcs need tables
for the far letters only and root arcs (read through the mirror) for the root letters only. The full sums over all arc
lengths of `meetCountL`, `wRootL` are the sums over the even lengths `2, …, n - 2` (`meetCountL_eqG`, `wRootL_eqG`) for
`n = 6` and `n = 8`.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

theorem isFar_le {k : ℤ} {x : Atom} (h : IsFar k x) : k ≤ x.1 := by
  unfold IsFar at h; rcases h with h | ⟨h, -⟩ <;> omega

theorem flatMap_filter_eq {α β : Type*} (p : α → Bool) (F : α → List β) :
    ∀ l : List α, (l.filter p).flatMap F = l.flatMap (fun x => if p x then F x else [])
  | [] => rfl
  | x :: l => by
    by_cases hx : p x = true
    · simp [List.filter_cons, hx, flatMap_filter_eq p F l]
    · simp [List.filter_cons, hx, flatMap_filter_eq p F l]

/-- **`ext` from far atoms reads only the letters of the far bilayers.** -/
theorem ext_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h : ∀ j, k ≤ j → σ j = σ' j) :
    ∀ (n : ℕ) (p : List Atom), (∀ x ∈ p, IsFar k x) → ext σ k n p = ext σ' k n p
  | 0, p, _ => rfl
  | n + 1, [], _ => rfl
  | n + 1, w :: r, hp => by
    simp only [ext, nbrs]
    rw [flatMap_filter_eq, flatMap_filter_eq]
    congr 1; funext x
    by_cases hx : IsFar k x
    · have hb : Bond σ w x ↔ Bond σ' w x :=
        bond_letters (h _ (isFar_le (hp w (by simp)))) (h _ (isFar_le hx))
      by_cases hm : x ∈ w :: r
      · simp [hm]
      · have ih := ext_congr h n (x :: w :: r) (by
          intro y hy
          rcases List.mem_cons.mp hy with rfl | hy
          · exact hx
          · exact hp y hy)
        simp only [hb, hx, hm, not_false_eq_true, and_self, if_true, ih]
    · simp [hx]

theorem arcList_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h : ∀ j, k ≤ j → σ j = σ' j) (a b : ℤ × ℤ) (i : ℕ) :
    arcList σ k a b i = arcList σ' k a b i := by
  unfold arcList
  rw [ext_congr h i [upA k b] (by intro x hx; simp at hx; rw [hx]; right; exact ⟨rfl, rfl⟩)]

/-- The full sum over arc lengths of a function of the two arc lists, for distinct endpoints, is the sum over the
lengths in `L`, when `L` lists exactly the even `i` with `2 ≤ i ≤ n - 2`. -/
theorem sum_range_eqG {τ : ℤ → ZMod 3} {k : ℤ} {a b c d : ℤ × ℤ} (hab : a ≠ b) (hcd : c ≠ d) {n : ℕ} {L : List ℕ}
    (hL : L.Nodup) (hmem : ∀ i, i ∈ L ↔ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0))
    (F : List (List Atom) → List (List Atom) → ℤ) (hF : ∀ X, F [] X = 0 ∧ F X [] = 0) :
    ∑ i ∈ Finset.range (n + 1), F (arcList τ k a b i) (arcList τ k c d (n - i)) =
      (L.map (fun i => F (arcList τ k a b i) (arcList τ k c d (n - i)))).sum := by
  classical
  rw [← List.sum_toFinset _ hL]
  symm
  apply Finset.sum_subset
  · intro i hi
    have := (hmem i).mp (List.mem_toFinset.mp hi)
    exact Finset.mem_range.mpr (by omega)
  · intro i hi hn
    have hr : i ≤ n := by simpa [Nat.lt_succ_iff] using hi
    have hnot : ¬ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0) := fun h => hn (List.mem_toFinset.mpr ((hmem i).mpr h))
    by_cases h1 : i % 2 = 1 ∨ i = 0
    · rw [arcList_nil hab h1]; exact (hF _).1
    · have h2 : (n - i) % 2 = 1 ∨ n - i = 0 := by omega
      rw [arcList_nil hcd h2]; exact (hF _).2

theorem meetCountL_eqG {τ : ℤ → ZMod 3} {k : ℤ} {a b c d : ℤ × ℤ} (hab : a ≠ b) (hcd : c ≠ d) {n : ℕ} {L : List ℕ}
    (hL : L.Nodup) (hmem : ∀ i, i ∈ L ↔ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0)) :
    meetCountL τ k a b c d n = meetG τ k L n a b c d := by
  unfold meetCountL meetG
  exact sum_range_eqG hab hcd hL hmem (fun X Y => (((X ×ˢ Y).filter (fun x => !disjB x.1 x.2)).length : ℤ))
    (fun X => by simp [SProd.sprod, List.product])

theorem wRootL_eqG {τ : ℤ → ZMod 3} {k : ℤ} {a b c d : ℤ × ℤ} (hab : a ≠ b) (hcd : c ≠ d) {n : ℕ} {L : List ℕ}
    (hL : L.Nodup) (hmem : ∀ i, i ∈ L ↔ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0)) (w : Atom) :
    wRootL τ k a b c d n w = wRootG τ k L n a b c d w := by
  unfold wRootL wRootG
  exact sum_range_eqG hab hcd hL hmem
    (fun X Y => (((X ×ˢ Y).filter (fun x => disjB x.1 x.2)).map (fun x => ((x.1 ++ x.2).countP (typB w) : ℤ))).sum)
    (fun X => ⟨by simp [SProd.sprod, List.product], by
      have e : ∀ Y : List (List Atom), Y.flatMap (fun _ => ([] : List (List Atom × List Atom))) = [] := by
        intro Y; induction Y <;> simp_all
      simp [SProd.sprod, List.product, e]⟩)

theorem mem_L6 (i : ℕ) : i ∈ [2, 4] ↔ (i ≤ 6 ∧ 2 ≤ i ∧ 2 ≤ 6 - i ∧ i % 2 = 0) := by
  constructor
  · intro h; simp at h; omega
  · intro h; simp; omega

theorem mem_L8 (i : ℕ) : i ∈ [2, 4, 6] ↔ (i ≤ 8 ∧ 2 ≤ i ∧ 2 ≤ 8 - i ∧ i % 2 = 0) := by
  constructor
  · intro h; simp at h; omega
  · intro h; simp; omega

end LoopEqualityProof
