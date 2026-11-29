# Generate ShapeVal18.lean from Weighted.lean (sum_through_eq_weighted) and ShapeVal.lean (wsum, asum, shape_sum):
# side lengths as parameters, window T18 (radius 16). Run in the entry's LoopEquality folder.
W = open("Weighted.lean").read(); S = open("ShapeVal.lean").read()
i = W.index("theorem sum_through_eq_weighted"); j = W.index("end LoopEqualityProof", i)
st = W[i:j]
st = st.replace("theorem sum_through_eq_weighted (τ : ℤ → ZMod 3) (k : ℤ) (v : Atom) {p q r t : ℤ × ℤ} (S : Finset (ℤ × ℤ))\n    (hq : q ∈ S) (ht : t ∈ S) :",
                "theorem sum_through_eq_weightedL (τ : ℤ → ZMod 3) (k : ℤ) (v : Atom) {p q r t : ℤ × ℤ} (S : Finset (ℤ × ℤ))\n    (hq : q ∈ S) (ht : t ∈ S) {n : ℕ} (hn : n ≤ 8) :")
st = st.replace("∑ f ∈ T16 v S, throughCountL τ k p q r t 6 (mirA (posA (sc f) v)) = wRootL τ k p q r t 6 (mirA v)",
                "∑ f ∈ T18 v S, throughCountL τ k p q r t n (mirA (posA (sc f) v)) = wRootL τ k p q r t n (mirA v)")
st = st.replace("have hi6 : i ≤ 6 := by simpa [Nat.lt_succ_iff] using hi", "have hi6 : i ≤ n := by simpa [Nat.lt_succ_iff] using hi")
st = st.replace("(arcList τ k r t (6 - i))", "(arcList τ k r t (n - i))")
st = st.replace("|y.2.1.1 - z.1| ≤ 12 ∧ |y.2.1.2 - z.2| ≤ 12", "|y.2.1.1 - z.1| ≤ 16 ∧ |y.2.1.2 - z.2| ≤ 16")
assert "T16" not in st and " 6 " not in st.replace("16", ""), st[:200]
k0 = S.index("theorem wsum"); k1 = S.index("end\n", k0)
ws = S[k0:k1]
ws = ws.replace("theorem wsum {σ : ℤ → ZMod 3} {k : ℤ} (v : Atom) {x y z t : ℤ × ℤ} (hD : Dist4 x y z t) :",
                "theorem wsumL {σ : ℤ → ZMod 3} {k : ℤ} (v : Atom) {x y z t : ℤ × ℤ} (hD : Dist4 x y z t) {n : ℕ} (hn : n ≤ 8) :")
ws = ws.replace("∑ f ∈ T16 v {x, y, z, t}, Wc σ (posA (sc f) v) k {x, y, z, t} (pr2 x y ∪ pr2 z t) 6 = wR σ k v (x, y, z, t)",
                "∑ f ∈ T18 v {x, y, z, t}, Wc σ (posA (sc f) v) k {x, y, z, t} (pr2 x y ∪ pr2 z t) n = wRL σ k v (x, y, z, t) n")
ws = ws.replace("exact sum_through_eq_weighted _ _ v _ (by simp) (by simp)", "exact sum_through_eq_weightedL _ _ v _ (by simp) (by simp) hn")
ws = ws.replace("theorem asum {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {x y z t : ℤ × ℤ} (hD : Dist4 x y z t)",
                "theorem asumL {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {x y z t : ℤ × ℤ} (hD : Dist4 x y z t) (n : ℕ)")
ws = ws.replace("Af σ k c {x, y, z, t} (pr2 x y ∪ pr2 z t) 6 = aF σ k c (x, y, z, t)", "Af σ k c {x, y, z, t} (pr2 x y ∪ pr2 z t) n = aFL σ k c (x, y, z, t) n")
ws = ws.replace("exact Af_four_enum hc hV hdis hxy hzt 6", "exact Af_four_enum hc hV hdis hxy hzt n")
# shape_sum for one part (r, s): Grs 18 r s
m0 = S.index("/-- **The (6, 6) terms of one shape"); m1 = S.index("end\n", m0)
sh = S[m0:m1]
sh = sh.replace("/-- **The (6, 6) terms of one shape, summed over the translates of `v`, from the enumeration.** -/",
                "/-- **The (r, s) terms of one shape at length 18, summed over the translates of `v`, from the enumeration.** -/")
sh = sh.replace("theorem shape_sum {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}\n    (hD : Dist4 p₁ p₂ p₃ p₄)",
                "theorem shape_sumRS {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}\n    (hD : Dist4 p₁ p₂ p₃ p₄) {r s : ℕ} (hrs : r + 4 + s = 18) (hr : r ≤ 8)")
sh = sh.replace("∑ f ∈ T16 v {p₁, p₂, p₃, p₄}, G16 σ k c (posA (sc f) v) {p₁, p₂, p₃, p₄} = shapeVal σ k c v p₁ p₂ p₃ p₄",
                "∑ f ∈ T18 v {p₁, p₂, p₃, p₄}, Grs 18 r s σ k c (posA (sc f) v) {p₁, p₂, p₃, p₄} = shapeValRS σ k c v r s p₁ p₂ p₃ p₄")
for a, b in (("wsum v hD1", "wsumL v hD1 hr"), ("wsum v hD2", "wsumL v hD2 hr"), ("wsum v hD3", "wsumL v hD3 hr"),
             ("asum hc hD1 hV", "asumL hc hD1 s hV"), ("asum hc hD2 (by", "asumL hc hD2 s (by"), ("asum hc hD3 (by", "asumL hc hD3 s (by")):
    assert a in sh, a; sh = sh.replace(a, b)
sh = sh.replace("T16 v S", "T18 v S")
sh = sh.replace("Wc σ (posA (sc f) v) k S m₁ 6 = wR σ k v", "Wc σ (posA (sc f) v) k S m₁ r = wRL σ k v")
sh = sh.replace("Wc σ (posA (sc f) v) k S m₂ 6 = wR σ k v", "Wc σ (posA (sc f) v) k S m₂ r = wRL σ k v")
sh = sh.replace("Wc σ (posA (sc f) v) k S m₃ 6 = wR σ k v", "Wc σ (posA (sc f) v) k S m₃ r = wRL σ k v")
for t in ("(p₁, p₂, p₃, p₄)", "(p₁, p₃, p₂, p₄)", "(p₁, p₄, p₂, p₃)"):
    sh = sh.replace(f"= wRL σ k v {t} :=", f"= wRL σ k v {t} r :=")
for mi, t in (("m₁", "(p₁, p₂, p₃, p₄)"), ("m₂", "(p₁, p₃, p₂, p₄)"), ("m₃", "(p₁, p₄, p₂, p₃)")):
    sh = sh.replace(f"Af σ k c S {mi} 6 = aF σ k c {t}", f"Af σ k c S {mi} s = aFL σ k c {t} s")
sh = sh.replace("have hG : ∀ f, G16 σ k c (posA (sc f) v) S =", "have hG : ∀ f, Grs 18 r s σ k c (posA (sc f) v) S =")
sh = sh.replace("Wc σ (posA (sc f) v) k S y.1 6 * Af σ k c S y.2 6", "Wc σ (posA (sc f) v) k S y.1 r * Af σ k c S y.2 s")
sh = sh.replace("(∑ f ∈ T18 v S, Wc σ (posA (sc f) v) k S y.1 6) * Af σ k c S y.2 6", "(∑ f ∈ T18 v S, Wc σ (posA (sc f) v) k S y.1 r) * Af σ k c S y.2 s")
sh = sh.replace("fun f => G16_mt _ hD1", "fun f => Grs_mt hrs _ hD1")
sh = sh.replace("unfold shapeVal; ring", "unfold shapeValRS; ring")
assert "G16" not in sh and "T16" not in sh, [l for l in sh.splitlines() if "G16" in l or "T16" in l][:3]
hdr = """module

public import Mathlib
public import LoopEquality.Mt18
public import LoopEquality.ShapeVal

@[expose] public section

/-!
# Shape values at length 18

As `ShapeVal` (length 16), with the side lengths as parameters and the shift window `T18`: the weighted root count of a
matching with `n ≤ 8` edges (`sum_through_eq_weightedL`, `wsumL`), the far asymmetry (`asumL`), and the (r, s) terms of
one shape summed over the translates of `v` (`shape_sumRS`); the length-18 value is the (6, 8) part plus the (8, 6) part.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- Weighted root count (`n` edges) and far asymmetry (`n` edges) of one matching `x y | z t`, from the enumeration. -/
def wRL (σ : ℤ → ZMod 3) (k : ℤ) (v : Atom) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  wRootL (mirS σ) (-k) m.1 m.2.1 m.2.2.1 m.2.2.2 n (mirA v)

def aFL (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  meetCountL σ k (c - m.1) (c - m.2.1) (c - m.2.2.1) (c - m.2.2.2) n - meetCountL σ k m.1 m.2.1 m.2.2.1 m.2.2.2 n

/-- The (r, s) value of the shape `{p₁, p₂, p₃, p₄}`: over ordered pairs of different matchings. -/
def shapeValRS (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (v : Atom) (r s : ℕ) (p₁ p₂ p₃ p₄ : ℤ × ℤ) : ℤ :=
  let m₁ := (p₁, p₂, p₃, p₄); let m₂ := (p₁, p₃, p₂, p₄); let m₃ := (p₁, p₄, p₂, p₃)
  wRL σ k v m₁ r * (aFL σ k c m₂ s + aFL σ k c m₃ s) + wRL σ k v m₂ r * (aFL σ k c m₁ s + aFL σ k c m₃ s) +
    wRL σ k v m₃ r * (aFL σ k c m₁ s + aFL σ k c m₂ s)

"""
out = hdr + st + "section\nopen Classical\n\n" + ws + "end\n\nsection\nopen Classical\n\n" + sh + "end\n\n" + """/-- **The length-18 terms of one shape, summed over the translates of `v`.** -/
theorem shape_sum18 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k) :
    ∑ f ∈ T18 v {p₁, p₂, p₃, p₄}, G18 σ k c (posA (sc f) v) {p₁, p₂, p₃, p₄} =
      shapeValRS σ k c v 6 8 p₁ p₂ p₃ p₄ + shapeValRS σ k c v 8 6 p₁ p₂ p₃ p₄ := by
  simp only [G18_split, Finset.sum_add_distrib]
  rw [shape_sumRS hc v hD (by norm_num) (by norm_num) hV, shape_sumRS hc v hD (by norm_num) (by norm_num) hV]

end LoopEqualityProof
"""
open("ShapeVal18.lean", "w").write(out)
ok = out.count("theorem ") >= 5 and "T16" not in out.replace("T16 v S", "")
print("FINAL ok" if ok else "FINAL FAIL (unexpected output)")
