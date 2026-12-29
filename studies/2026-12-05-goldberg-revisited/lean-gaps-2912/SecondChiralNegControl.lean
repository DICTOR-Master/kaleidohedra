import GoldbergRevisited.DehnSecondControls
import GoldbergRevisited.ChiralMultiControls
/-! Negative controls: every declaration below must FAIL (every example gives an error). -/
open GoldbergRevisited DehnCanon.Library Multi
-- 6-I at the second point with one parameter changed does not match the certificate piece
example : dehnSet (goldberg6I 3 4 4 (-1) 2 2 (-1) 5) = 0 :=
  s6ICert_piece ▸ s6ICert.dehnSet_piece' s6ICert_check pp_s6I pp_s6I_check (by decide +kernel)
-- the first point is not the piece of the second-point certificate
example : FillsSpaceDirect (goldberg6X 2 0 (1 / 3)) := s6XCert_piece ▸ Cert.fillsSpaceDirect s6XCert_check s6XCert_proper
-- the certificate of 6-X at the second point with a changed period vector, claimed true
example : ({ s6XCert with basis := ![![-3, -1, -1], ![-1, -3, -1], ![1, 1, 4]] } : Cert).check = true := by decide +kernel
-- the second-point piece of 6-IV-1 against the half-space certificate of the first point
example : dehnSet (goldberg6IV1 (1 / 3) (1 / 5) (3 / 2)) = 0 :=
  s6IV1Cert_piece ▸ s6IV1Cert.dehnSet_piece' s6IV1Cert_check pp_d6IV1 pp_d6IV1_check (by decide +kernel)
-- 5-XII at a = 0 (a right prism) is outside the chirality theorem
example : ¬ Achiral (goldberg5XII 0 1) := goldberg5XII_chiral 0 1 (by norm_num) (by norm_num)
-- 5-VIII-1 with the width below 3 h c
example : ¬ Achiral (goldberg5VIII1 1 (1 / 2) 1) := goldberg5VIII1_chiral 1 (1 / 2) 1 (by norm_num) (by norm_num) (by norm_num)
-- the achiral member of 5-XIII-0 is excluded
example : ¬ Achiral (goldberg5XIII0 (√2 / 4) (3 * √2 / 4)) :=
  goldberg5XIII0_chiral _ _ (by positivity) (by positivity) (by simp)
-- the right prism of 5-XIII-1 is excluded
example : ¬ Achiral (goldberg5XIII1 0 2 1) := goldberg5XIII1_chiral 0 2 1 le_rfl (by norm_num) (by norm_num) (by norm_num)
-- the sign test on a box with a zero, claimed true
example : nzB ![.gt 0, .gt 0, .pt 0] [[[], [-1]], [[1]]] = true := by decide +kernel
-- the search of 5-XIV-1 without its combination, claimed true
example : chkT gH cpM5XIV1 wM5XIV1 bxM5XIV1 (.leaf []) = true := by decide +kernel
-- 5-XII on a box that contains the right prisms, claimed true
example : chkT gH cpM5XII wM5XII ![.pt 0, .gt 0, .pt 0] (.leaf []) = true := by decide +kernel
