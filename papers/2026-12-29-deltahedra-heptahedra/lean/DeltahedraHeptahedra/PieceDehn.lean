/-
The heptahedra of the deltahedra: the Dehn invariant of the piece (30 Dec 2026).

For every tetrahedron `O, X₁, X₂, X₃` in a Euclidean space of dimension 3, the piece `cutTet` (the three outer corners
cut off a third of the way along the edges, by planes parallel to the opposite faces) has Dehn invariant zero
(`piece_dehn_zero`); with equal cuts at `c` the invariant is `(1 − 3c) D(T)` (`equal_cut_dehn`), and when `D(T) ≠ 0`
it is zero exactly at `c = 1/3` (`equal_cut_zero_iff`). These are the paper's Proposition 6 (a) for one piece and
Proposition 6 (d).

Reused, not reproved: `dehn_cut`, `cutTetC_third` of DICTO's #126 Lean (DICTOR-Master/heptahedra-carbon-cages-lean,
commit 91f9b8f, module `DictoHeptahedra.DehnCut`, vendored verbatim in `DictoHeptahedra/` with its imports of the
Dehn Canon renamed from `DictoHeptahedra.Canon.*` to `DehnCanon.*`), and `dehnSet` of DICTO's Dehn Canon
(DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003), vendored in `DehnCanon/`.
With Claude (Anthropic).
-/
import DictoHeptahedra.DehnCut

open Module DehnCanon.Library DictoHeptahedraProof DictoHeptahedraProof.DehnCut

namespace DeltaHepta

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [Fact (finrank ℝ E = 3)]

/-- **Every piece has Dehn invariant zero**: for every tetrahedron `O, X₁, X₂, X₃` (edges from `O` independent),
the piece cut at a third at the three outer corners. -/
theorem piece_dehn_zero (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) :
    dehnSet (cutTet O X₁ X₂ X₃) = 0 := by
  rw [← cutTetC_third, dehn_cut O X₁ X₂ X₃ h (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num)]
  norm_num

/-- **Equal cuts at `c`** (0 ≤ c ≤ 1/2): the Dehn invariant of the piece is `(1 − 3c)` times that of the tetrahedron. -/
theorem equal_cut_dehn (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c : ℝ}
    (h0 : 0 ≤ c) (h1 : c ≤ 1 / 2) :
    dehnSet (cutTetC O X₁ X₂ X₃ c c c) = (1 - 3 * c) • dehnSet (tetra O X₁ X₂ X₃) := by
  rw [dehn_cut O X₁ X₂ X₃ h h0 h0 h0 (by linarith) (by linarith) (by linarith)]
  congr 1; ring

/-- **Equal cuts give zero only at a third**, when the tetrahedron's own Dehn invariant is not zero. -/
theorem equal_cut_zero_iff (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c : ℝ}
    (h0 : 0 ≤ c) (h1 : c ≤ 1 / 2) (hT : dehnSet (tetra O X₁ X₂ X₃) ≠ 0) :
    dehnSet (cutTetC O X₁ X₂ X₃ c c c) = 0 ↔ c = 1 / 3 := by
  rw [dehn_cut_zero_iff O X₁ X₂ X₃ h h0 h0 h0 (by linarith) (by linarith) (by linarith) hT]
  constructor <;> intro hc <;> linarith

end DeltaHepta
