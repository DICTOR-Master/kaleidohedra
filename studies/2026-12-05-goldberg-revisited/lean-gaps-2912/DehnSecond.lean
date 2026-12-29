module

public import GoldbergRevisited.DehnHexa
public import GoldbergRevisited.DehnSecondCerts

@[expose] public section

/-!
# The second rational point of Proposition 6 (paper #134)

Proposition 6 of the paper states the Dehn invariant of each entry "at the representative and at a second rational
point". For the eight chiral entries stated at a representative (6-I, 6-III-1, 6-III-0, 6-IV-1, 6-IV-0, 6-X,
6-XVIII, 6-XIX) this module proves, at the second point of the study (`scripts/gen_second_point.py`):

* the piece fills space by directly congruent copies (`goldberg6…_second_direct`), from the checked tiling
  certificate `s6…Cert` with proper motions;
* its Dehn invariant is zero (`goldberg6…_second_dehnSet`), by `Cert.dehnSet_piece'` (a convex polytope with a
  lattice-periodic tiling has Dehn invariant zero).

The other eighteen entries are proved for every member, or are single solids (module `DehnHexa`, `DehnHexa2`),
except 6-II-1, 6-V-1, 6-V-0, 6-VIII, 6-XI, 6-XIV, which are stated at the representative only.
-/

namespace GoldbergRevisited

open Set
open DehnCanon.Library (dehnSet)

/-! ## 6-I -/

theorem s6ICert_piece : s6ICert.piece = goldberg6I 3 4 4 (-1) 2 2 (-1) 4 := by
  rw [Cert.piece, hullL, g6I_hull _ _ _ _ _ _ _ _, range_eight]
  congr 1
  simp only [s6ICert, s6ICorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6I]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-I fills space by directly congruent copies at the second rational point** -/
theorem goldberg6I_second_direct : FillsSpaceDirect (goldberg6I 3 4 4 (-1) 2 2 (-1) 4) :=
  s6ICert_piece ▸ Cert.fillsSpaceDirect s6ICert_check s6ICert_proper

/-- **the Dehn invariant of 6-I is zero at the second rational point** -/
theorem goldberg6I_second_dehnSet : dehnSet (goldberg6I 3 4 4 (-1) 2 2 (-1) 4) = 0 :=
  s6ICert_piece ▸ s6ICert.dehnSet_piece' s6ICert_check pp_s6I pp_s6I_check (by decide +kernel)

/-! ## 6-III-1 -/

theorem s6III1Cert_piece : s6III1Cert.piece = goldberg6III1 4 3 3 1 1 := by
  rw [Cert.piece, hullL, g6III1_hull _ _ _ _ _, range_eight]
  congr 1
  simp only [s6III1Cert, s6III1Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6III1]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-III-1 fills space by directly congruent copies at the second rational point** -/
theorem goldberg6III1_second_direct : FillsSpaceDirect (goldberg6III1 4 3 3 1 1) :=
  s6III1Cert_piece ▸ Cert.fillsSpaceDirect s6III1Cert_check s6III1Cert_proper

/-- **the Dehn invariant of 6-III-1 is zero at the second rational point** -/
theorem goldberg6III1_second_dehnSet : dehnSet (goldberg6III1 4 3 3 1 1) = 0 :=
  s6III1Cert_piece ▸ s6III1Cert.dehnSet_piece' s6III1Cert_check pp_s6III1 pp_s6III1_check (by decide +kernel)

/-! ## 6-III-0 -/

theorem s6III0Cert_piece : s6III0Cert.piece = goldberg6III0 4 3 3 1 := by
  rw [Cert.piece, hullL, g6III0_hull _ _ _ _, range_seven]
  congr 1
  simp only [s6III0Cert, s6III0Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6III0]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-III-0 fills space by directly congruent copies at the second rational point** -/
theorem goldberg6III0_second_direct : FillsSpaceDirect (goldberg6III0 4 3 3 1) :=
  s6III0Cert_piece ▸ Cert.fillsSpaceDirect s6III0Cert_check s6III0Cert_proper

/-- **the Dehn invariant of 6-III-0 is zero at the second rational point** -/
theorem goldberg6III0_second_dehnSet : dehnSet (goldberg6III0 4 3 3 1) = 0 :=
  s6III0Cert_piece ▸ s6III0Cert.dehnSet_piece' s6III0Cert_check pp_s6III0 pp_s6III0_check (by decide +kernel)

/-! ## 6-IV-1 -/

theorem s6IV1Cert_piece : s6IV1Cert.piece = goldberg6IV1 (1 / 3) (1 / 5) (3 / 2) := by
  rw [Cert.piece, hullL, g6IV1_hull _ _ _, range_eight]
  congr 1
  simp only [s6IV1Cert, s6IV1Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6IV1]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-IV-1 fills space by directly congruent copies at the second rational point** -/
theorem goldberg6IV1_second_direct : FillsSpaceDirect (goldberg6IV1 (1 / 3) (1 / 5) (3 / 2)) :=
  s6IV1Cert_piece ▸ Cert.fillsSpaceDirect s6IV1Cert_check s6IV1Cert_proper

/-- **the Dehn invariant of 6-IV-1 is zero at the second rational point** -/
theorem goldberg6IV1_second_dehnSet : dehnSet (goldberg6IV1 (1 / 3) (1 / 5) (3 / 2)) = 0 :=
  s6IV1Cert_piece ▸ s6IV1Cert.dehnSet_piece' s6IV1Cert_check pp_s6IV1 pp_s6IV1_check (by decide +kernel)

/-! ## 6-IV-0 -/

theorem s6IV0Cert_piece : s6IV0Cert.piece = goldberg6IV0 (1 / 3) (1 / 5) := by
  rw [Cert.piece, hullL, g6IV0_hull _ _, range_seven]
  congr 1
  simp only [s6IV0Cert, s6IV0Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6IV0]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-IV-0 fills space by directly congruent copies at the second rational point** -/
theorem goldberg6IV0_second_direct : FillsSpaceDirect (goldberg6IV0 (1 / 3) (1 / 5)) :=
  s6IV0Cert_piece ▸ Cert.fillsSpaceDirect s6IV0Cert_check s6IV0Cert_proper

/-- **the Dehn invariant of 6-IV-0 is zero at the second rational point** -/
theorem goldberg6IV0_second_dehnSet : dehnSet (goldberg6IV0 (1 / 3) (1 / 5)) = 0 :=
  s6IV0Cert_piece ▸ s6IV0Cert.dehnSet_piece' s6IV0Cert_check pp_s6IV0 pp_s6IV0_check (by decide +kernel)

/-! ## 6-X -/

theorem s6XCert_piece : s6XCert.piece = goldberg6X 3 1 (1 / 4) := by
  rw [Cert.piece, hullL, g6X_hull _ _ _, range_six]
  congr 1
  simp only [s6XCert, s6XCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6X]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-X fills space by directly congruent copies at the second rational point** -/
theorem goldberg6X_second_direct : FillsSpaceDirect (goldberg6X 3 1 (1 / 4)) :=
  s6XCert_piece ▸ Cert.fillsSpaceDirect s6XCert_check s6XCert_proper

/-- **the Dehn invariant of 6-X is zero at the second rational point** -/
theorem goldberg6X_second_dehnSet : dehnSet (goldberg6X 3 1 (1 / 4)) = 0 :=
  s6XCert_piece ▸ s6XCert.dehnSet_piece' s6XCert_check pp_s6X pp_s6X_check (by decide +kernel)

/-! ## 6-XVIII -/

theorem s6XVIIICert_piece : s6XVIIICert.piece = goldberg6XVIII 2 1 3 2 1 := by
  rw [Cert.piece, hullL, g6XVIII_hull _ _ _ _ _, range_eight]
  congr 1
  simp only [s6XVIIICert, s6XVIIICorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6XVIII]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-XVIII fills space by directly congruent copies at the second rational point** -/
theorem goldberg6XVIII_second_direct : FillsSpaceDirect (goldberg6XVIII 2 1 3 2 1) :=
  s6XVIIICert_piece ▸ Cert.fillsSpaceDirect s6XVIIICert_check s6XVIIICert_proper

/-- **the Dehn invariant of 6-XVIII is zero at the second rational point** -/
theorem goldberg6XVIII_second_dehnSet : dehnSet (goldberg6XVIII 2 1 3 2 1) = 0 :=
  s6XVIIICert_piece ▸ s6XVIIICert.dehnSet_piece' s6XVIIICert_check pp_s6XVIII pp_s6XVIII_check (by decide +kernel)

/-! ## 6-XIX -/

theorem s6XIXCert_piece : s6XIXCert.piece = goldberg6XIX 2 1 3 1 1 := by
  rw [Cert.piece, hullL, g6XIX_hull _ _ _ _ _, range_eight]
  congr 1
  simp only [s6XIXCert, s6XIXCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, c6XIX]
  norm_num
  all_goals (ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto)

/-- **6-XIX fills space by directly congruent copies at the second rational point** -/
theorem goldberg6XIX_second_direct : FillsSpaceDirect (goldberg6XIX 2 1 3 1 1) :=
  s6XIXCert_piece ▸ Cert.fillsSpaceDirect s6XIXCert_check s6XIXCert_proper

/-- **the Dehn invariant of 6-XIX is zero at the second rational point** -/
theorem goldberg6XIX_second_dehnSet : dehnSet (goldberg6XIX 2 1 3 1 1) = 0 :=
  s6XIXCert_piece ▸ s6XIXCert.dehnSet_piece' s6XIXCert_check pp_s6XIX pp_s6XIX_check (by decide +kernel)

end GoldbergRevisited
