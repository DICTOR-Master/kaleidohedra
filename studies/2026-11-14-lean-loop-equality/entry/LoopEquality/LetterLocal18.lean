module

public import Mathlib
public import LoopEquality.LetterLocal
public import LoopEquality.Eighteen

@[expose] public section

/-!
# Letter locality at length 18

Far linkages with at most eight edges on four crossing points lie in bilayers `k`, `k + 1`, `k + 2` (`arc_layer8`), so
far counts see the letters of these bilayers and root counts (through the mirror) those of `k - 2`, `k - 1`, `k`; the
length-18 terms see only the letters of bilayers `k - 2` to `k + 2` (`G18_congr`). As `LetterLocal` at length 16.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- Atoms of a far linkage with at most 8 edges on four points lie in bilayers `k`, `k + 1`, `k + 2`. -/
theorem farSetN_layers {τ : ℤ → ZMod 3} {k : ℤ} {P : Finset (ℤ × ℤ)} {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} {n : ℕ}
    (hn : n ≤ 8) {F : Finset (Sym2 Atom)} (hF : F ∈ FarSet τ k P N n) (hP : P.card = 4) :
    ∀ e ∈ F, ∀ w ∈ e, k ≤ w.1 ∧ w.1 ≤ k + 2 := by
  obtain ⟨a, ha⟩ : P.Nonempty := Finset.card_pos.mp (by omega)
  obtain ⟨b, c, d, hPe, hdis, hab, hcd, hN⟩ := pairF_four hF.1 hP ha
  have hF' : F ∈ FarSet τ k {a, b, c, d} (pr2 a b ∪ pr2 c d) n := by
    rw [← hPe, ← hN]; exact ⟨hF.1, hF.2.1, rfl⟩
  obtain ⟨h1, hp1, h2, hp2, hs, -⟩ := split_farSet hdis hF'
  set F₁ := compPart F (upA k a); set F₂ := restPart F (upA k a)
  obtain ⟨l₁, hl₁, e1⟩ := arc_to_farPath hab ⟨h1, rfl, hp1⟩
  obtain ⟨l₂, hl₂, e2⟩ := arc_to_farPath hcd ⟨h2, rfl, hp2⟩
  have g1 := arc_len_ge2 hab hl₁
  have g2 := arc_len_ge2 hcd hl₂
  intro e he w hw
  have hu : F₁ ∪ F₂ = F := compPart_union_restPart F (upA k a)
  rw [← hu] at he
  rcases Finset.mem_union.mp he with he | he
  · have e1' : pathEdges l₁ = F₁ := e1
    rw [← e1'] at he
    exact arc_layer8 (by omega) hl₁ (atom_of_pathEdges he w hw)
  · have e2' : pathEdges l₂ = F₂ := e2
    rw [← e2'] at he
    exact arc_layer8 (by omega) hl₂ (atom_of_pathEdges he w hw)

theorem farSetN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))
    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8)
    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} {F : Finset (Sym2 Atom)}
    (hF : F ∈ FarSet σ k P N n) : F ∈ FarSet σ' k P N n := by
  have hl := farSetN_layers hn hF hP
  refine ⟨⟨hF.1.1, hF.1.2.1, ?_⟩, hF.2.1, hF.2.2⟩
  intro e he
  have hb := hF.1.2.2 e he
  induction e using Sym2.ind with
  | _ x y =>
    rw [bondS_mk] at hb ⊢
    have lx := hl _ he x (Sym2.mem_mk_left _ _)
    have ly := hl _ he y (Sym2.mem_mk_right _ _)
    have ex : σ x.1 = σ' x.1 := by
      rcases (show x.1 = k ∨ x.1 = k + 1 ∨ x.1 = k + 2 by omega) with e | e | e <;> rw [e] <;> assumption
    have ey : σ y.1 = σ' y.1 := by
      rcases (show y.1 = k ∨ y.1 = k + 1 ∨ y.1 = k + 2 by omega) with e | e | e <;> rw [e] <;> assumption
    exact (bond_letters ex ey).mp hb

theorem FcN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))
    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8)
    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Fc σ k P N n = Fc σ' k P N n := by
  unfold Fc; congr 2; ext F
  exact ⟨farSetN_congr h0 h1 h2 hn hP, farSetN_congr h0.symm h1.symm h2.symm hn hP⟩

theorem AfN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))
    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8) (c : ℤ × ℤ)
    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Af σ k c P N n = Af σ' k c P N n := by
  unfold Af; rw [FcN_congr h0 h1 h2 hn hP, FcN_congr h0 h1 h2 hn (by rw [card_gP]; exact hP)]

theorem WcN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (hm : σ (k - 1) = σ' (k - 1))
    (hm2 : σ (k - 2) = σ' (k - 2)) {n : ℕ} (hn : n ≤ 8) (v : Atom)
    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Wc σ v k P M n = Wc σ' v k P M n := by
  rw [Wc_mir, Wc_mir]
  have e0 : mirS σ (-k) = mirS σ' (-k) := by simp [mirS, h0]
  have e1 : mirS σ (-k + 1) = mirS σ' (-k + 1) := by
    simp only [mirS, neg_add, neg_neg]; rw [show k + -1 = k - 1 by ring]; exact hm
  have e2 : mirS σ (-k + 2) = mirS σ' (-k + 2) := by
    simp only [mirS, neg_add, neg_neg]; rw [show k + -2 = k - 2 by ring]; exact hm2
  congr 2; ext F
  exact ⟨fun ⟨hF, hv⟩ => ⟨farSetN_congr e0 e1 e2 hn hP hF, hv⟩, fun ⟨hF, hv⟩ => ⟨farSetN_congr e0.symm e1.symm e2.symm hn hP hF, hv⟩⟩

/-- **`G18` sees only the letters of bilayers `k - 2` to `k + 2`.** -/
theorem G18_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (hm2 : σ (k - 2) = σ' (k - 2)) (hm : σ (k - 1) = σ' (k - 1))
    (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1)) (h2 : σ (k + 2) = σ' (k + 2)) (c : ℤ × ℤ) (a : Atom)
    (P : Finset (ℤ × ℤ)) : G18 σ k c a P = G18 σ' k c a P := by
  unfold G18
  apply Finset.sum_congr rfl; intro x _
  split_ifs with hcond
  · have hr : x.2.1 ≤ 8 := by rcases hcond.2 with ⟨h, -⟩ | ⟨h, -⟩ <;> omega
    have hs : x.2.2 ≤ 8 := by rcases hcond.2 with ⟨-, h⟩ | ⟨-, h⟩ <;> omega
    rw [WcN_congr h0 hm hm2 hr a hcond.1, AfN_congr h0 h1 h2 hs c hcond.1]
  · rfl

end LoopEqualityProof
