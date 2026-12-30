import CornerVariants.Counts
import CornerVariants.SolidT
import CornerVariants.SolidC
import CornerVariants.SolidO
import CornerVariants.SolidD
import CornerVariants.SolidI

/-!
# Check 4 from the theorems (every set, depth 3)

Check 4 of the paper checked exactly, to whole shell 3, that the pieces of each set do not overlap, that the solid scaled by
8/3 about the apex is covered, and the piece counts. Here the same statements follow from Theorem 1 and Corollary 2 applied to
the exact data of each set (`Solid*.lean`), for depth 3 (and, by the same theorems, for every depth): `check4` turns the
conclusions `Cor2` of a set into (i) no two different pieces share an open point, (ii) the filled build of depth 3 covers
`A + (8/3)(P - A)`, (iii) it has `30 N` pieces. The fifteen sets: `check4_<solid>_<apex>`, with the numbers 1350, 450, 360,
30, 120 (corner), 1500, 540, 480, 60, 180 (edge midpoint), 1650, 570, 600, 90, 210 (face centre).

With Claude (Anthropic).
-/

namespace CornerVariants

/-- The three statements of Check 4 at depth 3 for the cones `X` from `A` in `P`, with `n` pieces in the filled build. -/
def Check4 {ι : Type*} [Fintype ι] (P : Set R3) (A : R3) (X : ι → Fin 3 → R3) (n : ℕ) : Prop :=
  (∀ (p p' : Piece ι) (x : R3), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
  (∀ y ∈ P, ∃ q : Piece ι, q.shell ≤ 3 ∧ A + (8 / 3 : ℝ) • (y - A) ∈ pieceSet A X q) ∧
  (buildSet (Fintype.card ι) 3).card = n

theorem check4 {ι : Type*} [Fintype ι] {P : Set R3} {A : R3} {X : ι → Fin 3 → R3} (h : Cor2 P A X) {n : ℕ}
    (hn : 30 * Fintype.card ι = n) : Check4 P A X n :=
  ⟨h.2.2.2.1, fun y hy => h.2.2.2.2 3 y hy (8 / 3) (by norm_num) (by norm_num), by rw [card_build3, hn]⟩

theorem check4_T_corner : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 0) (triX SolidT.Z SolidT.Pt SolidT.fv 0) 30 :=
  check4 SolidT.corner_set (by rw [SolidT.corner_card])

theorem check4_T_edge : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 8) (triX SolidT.Z SolidT.Pt SolidT.fv 8) 60 :=
  check4 SolidT.edge_set (by rw [SolidT.edge_card])

theorem check4_T_face : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 4) (triX SolidT.Z SolidT.Pt SolidT.fv 4) 90 :=
  check4 SolidT.face_set (by rw [SolidT.face_card])

theorem check4_C_corner : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 0) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) 360 :=
  check4 SolidC.corner_set (by rw [SolidC.corner_card])

theorem check4_C_edge : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 14) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) 480 :=
  check4 SolidC.edge_set (by rw [SolidC.edge_card])

theorem check4_C_face : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 8) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) 600 :=
  check4 SolidC.face_set (by rw [SolidC.face_card])

theorem check4_O_corner : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 0) (triX SolidO.Z SolidO.Pt SolidO.fv 0) 120 :=
  check4 SolidO.corner_set (by rw [SolidO.corner_card])

theorem check4_O_edge : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 14) (triX SolidO.Z SolidO.Pt SolidO.fv 14) 180 :=
  check4 SolidO.edge_set (by rw [SolidO.edge_card])

theorem check4_O_face : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 6) (triX SolidO.Z SolidO.Pt SolidO.fv 6) 210 :=
  check4 SolidO.face_set (by rw [SolidO.face_card])

theorem check4_D_corner : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 0) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) 1350 :=
  check4 SolidD.corner_set (by rw [SolidD.corner_card])

theorem check4_D_edge : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 32) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) 1500 :=
  check4 SolidD.edge_set (by rw [SolidD.edge_card])

theorem check4_D_face : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 20) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) 1650 :=
  check4 SolidD.face_set (by rw [SolidD.face_card])

theorem check4_I_corner : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 0) (triX SolidI.Z SolidI.Pt SolidI.fv 0) 450 :=
  check4 SolidI.corner_set (by rw [SolidI.corner_card])

theorem check4_I_edge : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 32) (triX SolidI.Z SolidI.Pt SolidI.fv 32) 540 :=
  check4 SolidI.edge_set (by rw [SolidI.edge_card])

theorem check4_I_face : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 12) (triX SolidI.Z SolidI.Pt SolidI.fv 12) 570 :=
  check4 SolidI.face_set (by rw [SolidI.face_card])

end CornerVariants
