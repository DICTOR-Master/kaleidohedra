# Generate LetterLocal18.lean from LetterLocal.lean: far linkages with n <= 8 edges on four points lie in bilayers k..k+2
# (arc_layer8), so the far counts see letters k..k+2, the root counts (mirror) k-2..k, and G18 the letters k-2..k+2.
L = open("LetterLocal.lean").read()
i = L.index("/-- Atoms of a far linkage with 6 edges on four points"); j = L.index("/-- **`G16` sees only")
b = L[i:j]
b = b.replace("/-- Atoms of a far linkage with 6 edges on four points lie in bilayers `k` and `k + 1`. -/",
              "/-- Atoms of a far linkage with at most 8 edges on four points lie in bilayers `k`, `k + 1`, `k + 2`. -/")
b = b.replace("theorem farSet6_layers {τ : ℤ → ZMod 3} {k : ℤ} {P : Finset (ℤ × ℤ)} {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))}\n    {F : Finset (Sym2 Atom)} (hF : F ∈ FarSet τ k P N 6) (hP : P.card = 4) :\n    ∀ e ∈ F, ∀ w ∈ e, k ≤ w.1 ∧ w.1 ≤ k + 1 := by",
              "theorem farSetN_layers {τ : ℤ → ZMod 3} {k : ℤ} {P : Finset (ℤ × ℤ)} {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} {n : ℕ}\n    (hn : n ≤ 8) {F : Finset (Sym2 Atom)} (hF : F ∈ FarSet τ k P N n) (hP : P.card = 4) :\n    ∀ e ∈ F, ∀ w ∈ e, k ≤ w.1 ∧ w.1 ≤ k + 2 := by")
b = b.replace("have hF' : F ∈ FarSet τ k {a, b, c, d} (pr2 a b ∪ pr2 c d) 6 := by", "have hF' : F ∈ FarSet τ k {a, b, c, d} (pr2 a b ∪ pr2 c d) n := by")
b = b.replace("exact arc_layer (by omega) hl₁ (atom_of_pathEdges he w hw)", "exact arc_layer8 (by omega) hl₁ (atom_of_pathEdges he w hw)")
b = b.replace("exact arc_layer (by omega) hl₂ (atom_of_pathEdges he w hw)", "exact arc_layer8 (by omega) hl₂ (atom_of_pathEdges he w hw)")
b = b.replace("theorem bond_letters", "theorem bond_letters'")   # drop: reuse the original
k0 = b.index("theorem bond_letters'"); k1 = b.index("theorem farSet6_congr")
b = b[:k0] + b[k1:]
b = b.replace("theorem farSet6_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} {F : Finset (Sym2 Atom)}\n    (hF : F ∈ FarSet σ k P N 6) : F ∈ FarSet σ' k P N 6 := by\n  have hl := farSet6_layers hF hP",
              "theorem farSetN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))\n    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} {F : Finset (Sym2 Atom)}\n    (hF : F ∈ FarSet σ k P N n) : F ∈ FarSet σ' k P N n := by\n  have hl := farSetN_layers hn hF hP")
for v in ("x", "y"):
    b = b.replace(f"      rcases (show {v}.1 = k ∨ {v}.1 = k + 1 by omega) with e | e <;> rw [e] <;> assumption",
                  f"      rcases (show {v}.1 = k ∨ {v}.1 = k + 1 ∨ {v}.1 = k + 2 by omega) with e | e | e <;> rw [e] <;> assumption")
b = b.replace("theorem Fc6_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Fc σ k P N 6 = Fc σ' k P N 6 := by\n  unfold Fc; congr 2; ext F\n  exact ⟨farSet6_congr h0 h1 hP, farSet6_congr h0.symm h1.symm hP⟩",
              "theorem FcN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))\n    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Fc σ k P N n = Fc σ' k P N n := by\n  unfold Fc; congr 2; ext F\n  exact ⟨farSetN_congr h0 h1 h2 hn hP, farSetN_congr h0.symm h1.symm h2.symm hn hP⟩")
b = b.replace("theorem Af6_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1)) (c : ℤ × ℤ)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Af σ k c P N 6 = Af σ' k c P N 6 := by\n  unfold Af; rw [Fc6_congr h0 h1 hP, Fc6_congr h0 h1 (by rw [card_gP]; exact hP)]",
              "theorem AfN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (h1 : σ (k + 1) = σ' (k + 1))\n    (h2 : σ (k + 2) = σ' (k + 2)) {n : ℕ} (hn : n ≤ 8) (c : ℤ × ℤ)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Af σ k c P N n = Af σ' k c P N n := by\n  unfold Af; rw [FcN_congr h0 h1 h2 hn hP, FcN_congr h0 h1 h2 hn (by rw [card_gP]; exact hP)]")
b = b.replace("theorem Wc6_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (hm : σ (k - 1) = σ' (k - 1)) (v : Atom)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Wc σ v k P M 6 = Wc σ' v k P M 6 := by",
              "theorem WcN_congr {σ σ' : ℤ → ZMod 3} {k : ℤ} (h0 : σ k = σ' k) (hm : σ (k - 1) = σ' (k - 1))\n    (hm2 : σ (k - 2) = σ' (k - 2)) {n : ℕ} (hn : n ≤ 8) (v : Atom)\n    {P : Finset (ℤ × ℤ)} (hP : P.card = 4) (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Wc σ v k P M n = Wc σ' v k P M n := by")
b = b.replace("    simp only [mirS, neg_add, neg_neg]; rw [show k + -1 = k - 1 by ring]; exact hm\n",
              "    simp only [mirS, neg_add, neg_neg]; rw [show k + -1 = k - 1 by ring]; exact hm\n  have e2 : mirS σ (-k + 2) = mirS σ' (-k + 2) := by\n    simp only [mirS, neg_add, neg_neg]; rw [show k + -2 = k - 2 by ring]; exact hm2\n")
b = b.replace("exact ⟨fun ⟨hF, hv⟩ => ⟨farSet6_congr e0 e1 hP hF, hv⟩, fun ⟨hF, hv⟩ => ⟨farSet6_congr e0.symm e1.symm hP hF, hv⟩⟩",
              "exact ⟨fun ⟨hF, hv⟩ => ⟨farSetN_congr e0 e1 e2 hn hP hF, hv⟩, fun ⟨hF, hv⟩ => ⟨farSetN_congr e0.symm e1.symm e2.symm hn hP hF, hv⟩⟩")
assert "6_congr" not in b and "farSet6" not in b, [l for l in b.splitlines() if "6_congr" in l or "farSet6" in l]
g = """/-- **`G18` sees only the letters of bilayers `k - 2` to `k + 2`.** -/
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

"""
hdr = """module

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

"""
out = hdr + b + g + "end LoopEqualityProof\n"
open("LetterLocal18.lean", "w").write(out)
print("FINAL ok" if out.count("theorem ") == 6 else "FINAL FAIL (theorem count %d)" % out.count("theorem "))
