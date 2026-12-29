module

public import GoldbergRevisited.DehnHexa
public import GoldbergRevisited.DehnHexaCerts2
public import GoldbergRevisited.HexaFillCerts

@[expose] public section

/-!
# The Dehn invariant of the remaining hexahedra is zero (paper #134, Proposition 6)

6-II-1, 6-V-1, 6-V-0, 6-VIII, 6-XI, 6-XII, 6-XIV at the representatives of the paper's Table, through the parents of
`goldberg_fractions`: `n` copies of the piece make up the parent (the checked `FracCert`), so the piece has Dehn
invariant zero as soon as the parent has (`dehnSet_eq_zero_of_parts`). The parents:

* 6-II-1, 6-V-0: a parallelepiped, which tiles space by translations (certificates `tr6II1Cert`, `tr6V0Cert`);
* 6-XII: the truncated octahedron, which tiles space by the body-centred cubic translations (`tr6XIICert`);
* 6-XI: the octahedron of two cube-centre pyramids, with the tiling certificate `octCert` of the library;
* 6-V-1: the parent of 6-IV-1; 6-VIII: the parent of 6-VII; 6-XIV: the parent of 6-XIII. These parents have Dehn
  invariant zero because the other piece, of Dehn invariant zero (`DehnHexa`), fills them (additivity).
-/

namespace GoldbergRevisited

open Set
open DehnCanon.Library (dehnSet IsPoly dehnSet_image)

/-- the parent of a checked fraction certificate is a convex polytope -/
theorem FracCert.isPoly_parent (fc : FracCert) (h : fc.check = true) : IsPoly (hullL fc.reg.rc) :=
  fc.reg.isPoly (FracCert.reg_ok (FracCert.check0_of_check h))

/-- **down**: if the parent has Dehn invariant zero, so has the piece -/
theorem FracCert.dehn_down (fc : FracCert) (h : fc.check = true) (pc : PCert) (hpc : pc.check = true)
    (hm : sameQ fc.corners pc.rc = true) (hn : fc.mots.length ≠ 0) (h0 : dehnSet (hullL fc.reg.rc) = 0) :
    dehnSet (hullL fc.corners) = 0 := by
  obtain ⟨g, hU, hd⟩ := fc.filledBy h rfl rfl
  have hP : IsPoly (hullL fc.corners) := by rw [hullL_congr hm]; exact pc.isPoly hpc
  exact dehnSet_eq_zero_of_parts hn hP (fc.isPoly_parent h) g hU hd h0

/-- **up**: if the piece (a convex polytope) has Dehn invariant zero, so has the parent -/
theorem FracCert.dehn_up (fc : FracCert) (h : fc.check = true) (hP : IsPoly (hullL fc.corners))
    (h0 : dehnSet (hullL fc.corners) = 0) : dehnSet (hullL fc.reg.rc) = 0 := by
  obtain ⟨g, hU, hd⟩ := fc.filledBy h rfl rfl
  have hs := DehnCanon.Library.dehnSet_dissection (fc.isPoly_parent h)
    (fun i => DehnCanon.Library.IsPoly.image hP (g i)) hU hd
  rw [hs]
  exact Finset.sum_eq_zero fun i _ => by rw [dehnSet_image, h0]

/-- the parent has Dehn invariant zero when it is the piece of a checked tiling certificate -/
theorem FracCert.parent_dehn_of_cert (fc : FracCert) (h : fc.check = true) (c : Cert) (hc : c.check = true)
    (hm : sameQ fc.reg.rc c.corners = true) : dehnSet (hullL fc.reg.rc) = 0 := by
  have hR := fc.isPoly_parent h
  have e : hullL fc.reg.rc = c.piece := hullL_congr hm
  rw [e] at hR ⊢
  exact Cert.dehnSet_piece hc hR

/-! ## Parents that tile by translations, and the octahedron -/

/-- **6-II-1 (representative) has Dehn invariant zero** -/
theorem goldberg6II1_dehnSet : dehnSet (goldberg6II1 2 1 (1 / 4) 3) = 0 := by
  have e : hullL fc6II1.corners = goldberg6II1 2 1 (1 / 4) 3 := by fill_piece g6II1_hull, c6II1, q6II1
  rw [← e]
  exact fc6II1.dehn_down fc6II1_check pq_6II1 pq_6II1_check (by decide +kernel) (by decide)
    (fc6II1.parent_dehn_of_cert fc6II1_check tr6II1Cert tr6II1Cert_check (by decide +kernel))

/-- **6-V-0 (representative) has Dehn invariant zero** -/
theorem goldberg6V0_dehnSet : dehnSet (goldberg6V0 (1 / 2) (1 / 4)) = 0 := by
  have e : hullL fc6V0.corners = goldberg6V0 (1 / 2) (1 / 4) := by fill_piece g6V0_hull, c6V0, q6V0
  rw [← e]
  exact fc6V0.dehn_down fc6V0_check pq_6V0 pq_6V0_check (by decide +kernel) (by decide)
    (fc6V0.parent_dehn_of_cert fc6V0_check tr6V0Cert tr6V0Cert_check (by decide +kernel))

/-- the truncated octahedron has Dehn invariant zero -/
theorem truncOct_dehnSet : dehnSet truncOct = 0 := by
  rw [← fc6XII_parent]
  exact fc6XII.parent_dehn_of_cert fc6XII_check tr6XIICert tr6XIICert_check (by decide +kernel)

/-- **6-XII has Dehn invariant zero** -/
theorem goldberg6XII_dehnSet : dehnSet goldberg6XII = 0 := by
  have e : hullL fc6XII.corners = goldberg6XII := by fill_piece g6XII_hull, c6XII, q6XII
  rw [← e]
  exact fc6XII.dehn_down fc6XII_check pq_6XII pq_6XII_check (by decide +kernel) (by decide)
    (fc6XII.parent_dehn_of_cert fc6XII_check tr6XIICert tr6XIICert_check (by decide +kernel))

/-- **6-XI (representative) has Dehn invariant zero** -/
theorem goldberg6XI_dehnSet : dehnSet (goldberg6XI (1 / 3)) = 0 := by
  have e : hullL fc6XI.corners = goldberg6XI (1 / 3) := by fill_piece g6XI_hull, c6XI, q6XI
  rw [← e]
  exact fc6XI.dehn_down fc6XI_check pq_6XI pq_6XI_check (by decide +kernel) (by decide)
    (fc6XI.parent_dehn_of_cert fc6XI_check octCert octCert_check (by decide +kernel))

/-! ## Parents filled by another piece of Dehn invariant zero -/

/-- **6-V-1 (representative) has Dehn invariant zero** (its parent is the parent of 6-IV-1) -/
theorem goldberg6V1_dehnSet : dehnSet (goldberg6V1 (1 / 2) (1 / 4) 2) = 0 := by
  have e : hullL fc6V1.corners = goldberg6V1 (1 / 2) (1 / 4) 2 := by fill_piece g6V1_hull, c6V1, q6V1
  have e' : hullL fc6IV1.corners = goldberg6IV1 (1 / 2) (1 / 4) 2 := by fill_piece g6IV1_hull, c6IV1, q6IV1
  have hP : IsPoly (hullL fc6IV1.corners) := by
    rw [e', ← d6IV1Cert_piece]; exact d6IV1Cert.isPoly_piece pp_d6IV1 pp_d6IV1_check (by decide +kernel)
  have hR := fc6IV1.dehn_up fc6IV1_check hP (by rw [e']; exact goldberg6IV1_dehnSet)
  rw [← e]
  refine fc6V1.dehn_down fc6V1_check pq_6V1 pq_6V1_check (by decide +kernel) (by decide) ?_
  rwa [hullL_congr (l₂ := fc6IV1.reg.rc) (by decide +kernel)]

/-- **6-VIII (representative) has Dehn invariant zero** (its parent is the parent of 6-VII) -/
theorem goldberg6VIII_dehnSet : dehnSet (goldberg6VIII 3 1 1) = 0 := by
  have e : hullL fc6VIII.corners = goldberg6VIII 3 1 1 := by fill_piece g6VIII_hull, c6VIII, q6VIII
  have e' : hullL fc6VII.corners = goldberg6VII 3 1 := by fill_piece g6VII_hull, c6VII, q6VII
  have hP : IsPoly (hullL fc6VII.corners) := by
    rw [e', ← hviiMap_piece 3 1 (by norm_num) (by norm_num)]
    exact isPoly_linear_image _ (hviiCert.isPoly_piece pp_hvii pp_hvii_check (by decide +kernel))
  have hR := fc6VII.dehn_up fc6VII_check hP
    (by rw [e']; exact goldberg6VII_dehnSet 3 1 (by norm_num) (by norm_num))
  rw [← e]
  refine fc6VIII.dehn_down fc6VIII_check pq_6VIII pq_6VIII_check (by decide +kernel) (by decide) ?_
  rwa [hullL_congr (l₂ := fc6VII.reg.rc) (by decide +kernel)]

/-- **6-XIV (representative) has Dehn invariant zero** (its parent is the parent of 6-XIII) -/
theorem goldberg6XIV_dehnSet : dehnSet (goldberg6XIV (-1 / 2)) = 0 := by
  have e : hullL fc6XIV.corners = goldberg6XIV (-1 / 2) := by fill_piece g6XIV_hull, c6XIV, q6XIV
  have e' : hullL fc6XIII.corners = goldberg6XIII := by fill_piece g6XIII_hull, c6XIII, q6XIII
  have hP : IsPoly (hullL fc6XIII.corners) := by
    rw [e', goldberg6XIII_eq, ← hviiMap_piece (-1) 1 (by norm_num) (by norm_num)]
    exact DehnCanon.Library.IsPoly.image
      (isPoly_linear_image _ (hviiCert.isPoly_piece pp_hvii pp_hvii_check (by decide +kernel))) _
  have hR := fc6XIII.dehn_up fc6XIII_check hP (by rw [e']; exact goldberg6XIII_dehnSet)
  rw [← e]
  refine fc6XIV.dehn_down fc6XIV_check pq_6XIV pq_6XIV_check (by decide +kernel) (by decide) ?_
  rwa [hullL_congr (l₂ := fc6XIII.reg.rc) (by decide +kernel)]

end GoldbergRevisited
