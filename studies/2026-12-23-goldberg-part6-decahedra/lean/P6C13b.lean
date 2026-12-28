module

public import GoldbergRevisited.P6C13a

@[expose] public section

/-!
# Goldberg's 13-I fills space, and so do 10-X and 10-XI (part 2)

The second half of the separation check of `p5c13Cert` and its assembly, copied unchanged from the Part V entry (module
`P5C13b`; the definition `goldberg13I` now sits in `P6C13Cut`, and Part V's mirror halves 9-XV, 9-XVI are left to Part V).
Then the Part VI results: every half of 13-I by a plane through its 2-fold axis fills space, among them Goldberg's 10-XI
(640-1(14), 23 edges) and 10-X as we read it (541-2(12), 22 edges).

DICTO, with Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

section P5C13b


theorem p5c13Cert_c2_0 : p5c13Cert.sepCell ⟨2, by decide⟩ ⟨0, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c2_1 : p5c13Cert.sepCell ⟨2, by decide⟩ ⟨1, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c2_2 : p5c13Cert.sepCell ⟨2, by decide⟩ ⟨2, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c2_3 : p5c13Cert.sepCell ⟨2, by decide⟩ ⟨3, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_row2 : p5c13Cert.sepRow ⟨2, by decide⟩ = true := Cert.sepRow_of fun ⟨j, hj⟩ => by
  have hj' : j < 4 := hj
  interval_cases j
  exacts [p5c13Cert_c2_0, p5c13Cert_c2_1, p5c13Cert_c2_2, p5c13Cert_c2_3]

theorem p5c13Cert_tet2 : p5c13Cert.tetRow ⟨2, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c3_0 : p5c13Cert.sepCell ⟨3, by decide⟩ ⟨0, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c3_1 : p5c13Cert.sepCell ⟨3, by decide⟩ ⟨1, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c3_2 : p5c13Cert.sepCell ⟨3, by decide⟩ ⟨2, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c3_3 : p5c13Cert.sepCell ⟨3, by decide⟩ ⟨3, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_row3 : p5c13Cert.sepRow ⟨3, by decide⟩ = true := Cert.sepRow_of fun ⟨j, hj⟩ => by
  have hj' : j < 4 := hj
  interval_cases j
  exacts [p5c13Cert_c3_0, p5c13Cert_c3_1, p5c13Cert_c3_2, p5c13Cert_c3_3]

theorem p5c13Cert_tet3 : p5c13Cert.tetRow ⟨3, by decide⟩ = true := by decide +kernel

theorem p5c13_rest_of {c : Cert} (h : (c.orthoOK && c.normalsOK && c.detOK && c.tetsIdxOK && c.volOK) = true)
    (ht : c.tetSepOK = true) : (c.orthoOK && c.normalsOK && c.detOK && c.tetsIdxOK && c.tetSepOK && c.volOK) = true := by
  simp only [Bool.and_eq_true] at h ⊢
  tauto

theorem p5c13Cert_rest : (p5c13Cert.orthoOK && p5c13Cert.normalsOK && p5c13Cert.detOK && p5c13Cert.tetsIdxOK &&
    p5c13Cert.tetSepOK && p5c13Cert.volOK) = true :=
  p5c13_rest_of p5c13Cert_rest0 (Cert.tetSepOK_of fun ⟨i, hi⟩ => by
    have hi' : i < 4 := hi
    interval_cases i
    exacts [p5c13Cert_tet0, p5c13Cert_tet1, p5c13Cert_tet2, p5c13Cert_tet3])

/-- **the certificate checks** (assembled from its parts, so that each kernel evaluation stays small) -/
theorem p5c13Cert_check : p5c13Cert.check = true :=
  Cert.check_of_parts p5c13Cert_rest
    (Cert.reachOK_of fun r => by fin_cases r; exacts [p5c13Cert_reach0, p5c13Cert_reach1, p5c13Cert_reach2])
    (fun ⟨i, hi⟩ => by
      have hi' : i < 4 := hi
      interval_cases i
      exacts [p5c13Cert_row0, p5c13Cert_row1, p5c13Cert_row2, p5c13Cert_row3])

theorem p5c13Cert_piece : p5c13Cert.piece = goldberg13I := by
  rw [Cert.piece, hullL, goldberg13I]
  congr 1
  simp only [p5c13Cert, p5c13Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

/-- **13-I fills space** -/
theorem goldberg13I_fillsSpace : FillsSpace goldberg13I := p5c13Cert_piece ▸ Cert.fillsSpace p5c13Cert_check

/-- **every half of 13-I by a plane through its 2-fold axis fills space** (the plane `x + y + s z = 1/2`, every real `s`) -/
theorem p6c13_halfAxis (s : ℝ) : FillsSpace (p6c13Half s) := p6c13_halfAxis_of goldberg13I_fillsSpace s

/-- **10-XI fills space** (Goldberg 1982: 640-1(14), 23 edges, 1/2 of 13-I) -/
theorem goldberg10XI_fillsSpace : FillsSpace goldberg10XI := p6c13_halfAxis _

/-- **10-X, as we read it, fills space** (541-2(12), 22 edges: the half of 13-I through two opposite corners of the rhombs) -/
theorem goldberg10XRead_fillsSpace : FillsSpace goldberg10XRead := p6c13_halfAxis _

end P5C13b

end GoldbergRevisited
