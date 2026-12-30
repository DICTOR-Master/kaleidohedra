import CornerVariants.KTcornerb
import CornerVariants.KTedgeb
import CornerVariants.KTfaceb
import CornerVariants.KCcornerb
import CornerVariants.KCedgeb
import CornerVariants.KCfaceb
import CornerVariants.KOcornerb
import CornerVariants.KOedgeb
import CornerVariants.KOfaceb
import CornerVariants.KDcornerb
import CornerVariants.KDedgeb
import CornerVariants.KDfaceb
import CornerVariants.KIcornerb
import CornerVariants.KIedgeb
import CornerVariants.KIfaceb

/-!
# Proposition 3, the Section 4 table and Proposition 5: the kind counts of the fifteen sets

The cones of each set fall into exactly the listed numbers of classes under congruence apex to apex (`Kinds.lean`), mirror
images apart (`PC`) and together (`AC`):

| apex | D | I | C | T | O |
|---|---|---|---|---|---|
| corner | 9 (15) | 3 (3) | 2 (4) | 1 (1) | 1 (1) |
| edge midpoint | 14 (25) | 6 (9) | 5 (8) | 1 (1) | 2 (3) |
| face centre | 7 (11) | 5 (7) | 4 (5) | 1 (1) | 3 (3) |

`prop3` (corner row), `table4` (edge and face rows), `prop5`: of corner, edge midpoint and face centre, the corner gives one
kind for T and O only, the edge midpoint and the face centre for T only (the centre's one kind for every solid is #126's
symmetry argument, by hand). A kind of piece is a class of cones by Proposition 3's proof (`cutTet_map`; the converse, that
a piece fixes its cone and apex, by hand).

With Claude (Anthropic).
-/

namespace CornerVariants

/-- **Proposition 3**: the corner variants of D, I, C, T, O have 9, 3, 2, 1, 1 kinds (15, 3, 4, 1, 1 apart). -/
theorem prop3 :
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (PC (SolidD.Pt 0)) 15 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (AC (SolidD.Pt 0)) 9) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (PC (SolidI.Pt 0)) 3 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (AC (SolidI.Pt 0)) 3) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (PC (SolidC.Pt 0)) 4 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (AC (SolidC.Pt 0)) 2) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (PC (SolidT.Pt 0)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (AC (SolidT.Pt 0)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (PC (SolidO.Pt 0)) 1 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (AC (SolidO.Pt 0)) 1)
  := ⟨SolidD.corner_kinds, SolidI.corner_kinds, SolidC.corner_kinds, SolidT.corner_kinds, SolidO.corner_kinds⟩

/-- **The table of Section 4**: edge midpoint 14, 6, 5, 1, 2 kinds (25, 9, 8, 1, 3 apart); face centre 7, 5, 4, 1, 3 (11, 7, 5, 1, 3). -/
theorem table4 :
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (PC (SolidD.Pt 32)) 25 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (AC (SolidD.Pt 32)) 14) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (PC (SolidI.Pt 32)) 9 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (AC (SolidI.Pt 32)) 6) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (PC (SolidC.Pt 14)) 8 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (AC (SolidC.Pt 14)) 5) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (PC (SolidT.Pt 8)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (AC (SolidT.Pt 8)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (PC (SolidO.Pt 14)) 3 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (AC (SolidO.Pt 14)) 2) ∧
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (PC (SolidD.Pt 20)) 11 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (AC (SolidD.Pt 20)) 7) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (PC (SolidI.Pt 12)) 7 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (AC (SolidI.Pt 12)) 5) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (PC (SolidC.Pt 8)) 5 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (AC (SolidC.Pt 8)) 4) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (PC (SolidT.Pt 4)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (AC (SolidT.Pt 4)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (PC (SolidO.Pt 6)) 3 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (AC (SolidO.Pt 6)) 3)
  := ⟨SolidD.edge_kinds, SolidI.edge_kinds, SolidC.edge_kinds, SolidT.edge_kinds, SolidO.edge_kinds,
    SolidD.face_kinds, SolidI.face_kinds, SolidC.face_kinds, SolidT.face_kinds, SolidO.face_kinds⟩

/-- The number of classes is determined (a second count `k'` equals `k`), since `ACong` is an equivalence relation. -/
theorem classes_unique {ι : Type*} {X : ι → Fin 3 → R3} {A : R3} {k k' : ℕ} (h : Classes X (AC A) k)
    (h' : Classes X (AC A) k') : k = k' := by
  obtain ⟨r, hr, hd⟩ := h
  obtain ⟨r', hr', hd'⟩ := h'
  have f : ∀ j, ∃ j', AC A (X (r j)) (X (r' j')) := fun j => hr' (r j)
  have g : ∀ j', ∃ j, AC A (X (r' j')) (X (r j)) := fun j' => hr (r' j')
  choose f hf using f
  choose g hg using g
  have hgf : ∀ j, g (f j) = j := fun j => (hd _ _ (ACong.trans (hf j) (hg (f j)))).symm
  have hfg : ∀ j', f (g j') = j' := fun j' => (hd' _ _ (ACong.trans (hg j') (hf (g j')))).symm
  simpa using Fintype.card_congr (⟨f, g, hgf, hfg⟩ : Fin k ≃ Fin k')

/-- **Proposition 5** (corner, edge midpoint, face centre): one kind (mirror images together) exactly for T and O from a
corner and for T alone from an edge midpoint and from a face centre. -/
theorem prop5 :
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (AC (SolidT.Pt 0)) k → k = 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (AC (SolidO.Pt 0)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (AC (SolidD.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (AC (SolidI.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (AC (SolidC.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (AC (SolidT.Pt 8)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (AC (SolidD.Pt 32)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (AC (SolidI.Pt 32)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (AC (SolidC.Pt 14)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (AC (SolidO.Pt 14)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (AC (SolidT.Pt 4)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (AC (SolidD.Pt 20)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (AC (SolidI.Pt 12)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (AC (SolidC.Pt 8)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (AC (SolidO.Pt 6)) k → k ≠ 1) := by
  refine ⟨fun k h => (classes_unique SolidT.corner_kinds.2 h).symm, fun k h => (classes_unique SolidO.corner_kinds.2 h).symm,
    fun k h => ?_, fun k h => ?_, fun k h => ?_, fun k h => (classes_unique SolidT.edge_kinds.2 h).symm,
    fun k h => ?_, fun k h => ?_, fun k h => ?_, fun k h => ?_, fun k h => (classes_unique SolidT.face_kinds.2 h).symm,
    fun k h => ?_, fun k h => ?_, fun k h => ?_, fun k h => ?_⟩
  · rw [← classes_unique SolidD.corner_kinds.2 h]; norm_num
  · rw [← classes_unique SolidI.corner_kinds.2 h]; norm_num
  · rw [← classes_unique SolidC.corner_kinds.2 h]; norm_num
  · rw [← classes_unique SolidD.edge_kinds.2 h]; norm_num
  · rw [← classes_unique SolidI.edge_kinds.2 h]; norm_num
  · rw [← classes_unique SolidC.edge_kinds.2 h]; norm_num
  · rw [← classes_unique SolidO.edge_kinds.2 h]; norm_num
  · rw [← classes_unique SolidD.face_kinds.2 h]; norm_num
  · rw [← classes_unique SolidI.face_kinds.2 h]; norm_num
  · rw [← classes_unique SolidC.face_kinds.2 h]; norm_num
  · rw [← classes_unique SolidO.face_kinds.2 h]; norm_num

end CornerVariants
