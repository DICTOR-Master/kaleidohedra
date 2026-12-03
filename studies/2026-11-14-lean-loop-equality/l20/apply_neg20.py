# Applied once (3 Dec) to the law20 working copy: the half-turn reduction of far letters (2, 0), (2, 1) to (1, 0), (1, 2) (FarNeg20).
import re, os
import sys
os.chdir(os.path.expanduser(sys.argv[1] if len(sys.argv) > 1 else "~/lean/l20-assembly/LoopEquality"))
def rd(f): return open(f).read()
def wr(f, s): open(f, "w").write(s)
def sub(s, a, b, f):
    assert s.count(a) == 1, (f, a[:80]); return s.replace(a, b)

# Complete20: data for (1, 0), (1, 2) only; (2, 0), (2, 1) by the half-turn
f = "Complete20.lean"; s = rd(f)
s = sub(s, "public import LoopEquality.Data20C_2_0\npublic import LoopEquality.Data20C_2_1\n", "public import LoopEquality.FarNeg20\n", f)
s, k = re.subn(r"theorem hcheck20_2_[01]_\d+ : .*?\n  check_of_candZ2C20 .*?\n\n", "", s, flags=re.S); assert k == 6, k
for x, y, base in (("2", "0", "1_0"), ("2", "1", "1_2")):
    old = (f"  have h00 : sg {x} {y} 0 = 0 := by simp [sg]\n  have hc : GoodCentre (sg {x} {y}) 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp\n"
           f"  exact Af20_complete h00 hc tabOK20_{x}_{y} hcheck20_{x}_{y}_6 hcheck20_{x}_{y}_8 hcheck20_{x}_{y}_10 hn hD (by rw [h00]; exact hV) hA\n")
    new = (f"  rw [show sg {x} {y} = negS (sg {base.replace('_', ' ')}) from funext sg_neg_{x}_{y}] at hA\n"
           f"  exact afc_neg (by simp [sg]) (by intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_{base} hn hD hV hA) hn hD hV hA\n")
    s = sub(s, old, new, f)
    s = sub(s, f"/-- Completeness at l = 20 for the far letter pattern `({x}, {y})`. -/",
            f"/-- Completeness at l = 20 for the far letter pattern `({x}, {y})`, from `({base.replace('_', ', ')})` by the half-turn (`afc_neg`). -/", f)
s = s.replace("namespace LoopEqualityProof\n", "namespace LoopEqualityProof\n\nopen Sym20\n", 1)
wr(f, s)

# chain: Rows20A_1_0 after Data20C_1_2; the (2, x) completeness data files are no longer used
f = "Rows20A_1_0.lean"; s = rd(f); s = sub(s, "public import LoopEquality.Data20C_2_1\n", "public import LoopEquality.Data20C_1_2\n", f); wr(f, s)
os.remove("Data20C_2_0.lean"); os.remove("Data20C_2_1.lean")

# Rows20A_2_0, Rows20A_2_1: far rows by the half-turn
for x, y, base, prev in (("2", "0", "1_0", "Rows20W_1_2"), ("2", "1", "1_2", "Rows20W_2_0")):
    p = f"{x}_{y}"
    wr(f"Rows20A_{p}.lean", f"""module

public import Mathlib
public import LoopEquality.FarNeg20
public import LoopEquality.{prev}
@[expose] public section

/-!
# Far rows at length 20, pattern ({x}, {y})

The far letters ({x}, {y}) are the negations of ({base.replace('_', ', ')}), so the far rows of the 96 orbit representatives are those of
pattern ({base.replace('_', ', ')}) with the opposite sign (`rows_RA20_neg`, from the half-turn); no kernel computation.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

def RA20_{p} : List (List ℤ) := RA20_{base}.map (List.map (fun z => -z))

theorem rows_RA20_{p} : orb20.map (fun x => rowA20 T20_{p} x.1) = RA20_{p} :=
  rows_RA20_neg sg_neg_{p} tabOK20_{base} tabOK20_{p} rows_RA20_{base}

end LoopEqualityProof
""")

# Law20a: completeness at the level of far counts (AfC20) instead of the candidate checks
f = "Law20a.lean"; s = rd(f)
i = s.index("/-- **Completeness of the class list at l = 20** for the length-20 terms"); j = s.index("/-- **The length-20 sum as a sum of shape values over `U20`**")
s = s[:i] + """/-- **Completeness of the class list at l = 20** for the length-20 terms, from completeness of the far letters. -/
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

""" + s[j:]
s = sub(s, """    {TF : ℕ → List (List ℤ)} (hF : TabOK (sg (σ 1) (σ 2)) 0 [2, 4, 6, 8] TF)
    (hc6 : ∀ q ∈ candZ20 TF [2, 4] 6, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20)
    (hc8 : ∀ q ∈ candZ20 TF [2, 4, 6] 8, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20)
    (hc10 : ∀ q ∈ candZ20 TF [2, 4, 6, 8] 10, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20) :""",
"""    (hC : AfC20 (sg (σ 1) (σ 2))) :""", f)
s = sub(s, """  have hF' : TabOK σ' 0 [2, 4, 6, 8] TF := hF.congr (fun j hj => (sab_far _ _ _ _ j hj).symm)
""", "", f)
s = sub(s, "    exact G20_complete h00 hc' hF' hc6 hc8 hc10 v P hP\n",
        "    exact G20_complete h00 (by simp [sg, hσ', sab]) (by simp [sg, hσ', sab]) (by simp [sg, hσ', sab]) hC v P hP\n", f)
s = sub(s, "(`G20_complete`, from `Af20_complete`)", "(`G20_complete`, from completeness of the far letters, `AfC20`)", f)
wr(f, s)

# Assembly20: far completeness by letters
f = "Assembly20.lean"; s = rd(f)
i = s.index("theorem hc20_6_of"); j = s.index("/-- The length-20 value of a four-point set. -/")
s = s[:i] + """theorem afc20_of (x y : ZMod 3) (hx : x ≠ 0) (hy : y ≠ x) : AfC20 (sg x y) := by
  rcases (pats x y hx hy) with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_0 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_2 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_2_0 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_2_1 hn hD hV hA

""" + s[j:]
wr(f, s)

f = "Law20c.lean"; s = rd(f)
s = sub(s, "rw [sumG20_of_data h0 hv (tabOK20_of _ _ hb hb₂) (hc20_6_of _ _ hb hb₂) (hc20_8_of _ _ hb hb₂) (hc20_10_of _ _ hb hb₂)]",
        "rw [sumG20_of_data h0 hv (afc20_of _ _ hb hb₂)]", f)
wr(f, s)
print("applied")
