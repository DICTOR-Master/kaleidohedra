import GoldbergRevisited.DehnControls
/-! Negative controls: every declaration below must FAIL (every example gives an error). -/
open GoldbergRevisited DehnCanon.Library
-- 5-IX outside its range
example : dehnSet (goldberg5IX 3) = 0 := goldberg5IX_dehnSet 3 (by norm_num) (by norm_num)
-- 5-VIII-1 with the width changed below 3 h c
example : dehnSet (goldberg5VIII1 1 (1 / 2) 1) = 0 := goldberg5VIII1_dehnSet 1 (1 / 2) 1 (by norm_num) (by norm_num) (by norm_num)
-- the half-space certificate of 6-VI with a changed offset
example : ({ pp_hvi with fb := (pp_hvi.fb.getD 0 0 + 1) :: pp_hvi.fb.tail } : PCert).check = true := by decide +kernel
-- 6-I with a changed parameter does not match the certificate piece
example : dehnSet (goldberg6I 4 5 3 1 2 1 1 4) = 0 :=
  d6ICert_piece ▸ d6ICert.dehnSet_piece' d6ICert_check pp_d6I pp_d6I_check (by decide +kernel)
-- 6-II-1 with a changed parameter does not match the fraction certificate
example : dehnSet (goldberg6II1 2 1 (1 / 4) 4) = 0 := by
  have e : hullL fc6II1.corners = goldberg6II1 2 1 (1 / 4) 4 := by fill_piece g6II1_hull, c6II1, q6II1
  rw [← e]
  exact fc6II1.dehn_down fc6II1_check pq_6II1 pq_6II1_check (by decide +kernel) (by decide)
    (fc6II1.parent_dehn_of_cert fc6II1_check tr6II1Cert tr6II1Cert_check (by decide +kernel))
