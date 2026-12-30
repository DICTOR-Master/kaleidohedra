/-
**Debrunner's theorem**: if congruent copies of a convex polytope `P` tile space (DICTO's `IsTiling`: copies by
isometries, mirror images allowed, covering space, pairwise disjoint interiors, locally finite; `P` a convex body,
so compact with non-empty interior), then the Dehn invariant of `P` vanishes.

Assembly: the cancellation in a patch reduces the theorem to the Følner property of the tiling
(`IsTiling.dehnSet_eq_zero_of_folner`, module `Debrunner.Cancel`), and the counting step supplies it
(`IsTiling.folner`, module `Debrunner.Counting`: the tiles meeting a large ball).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Counting

@[expose] public section

open DehnCanon.Library

namespace Debrunner

/-- **Debrunner's theorem (1980)**: a convex polytope whose congruent copies tile space has Dehn invariant
zero. -/
theorem debrunner {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}
    (h : IsTiling P g) (hP : IsPoly P) : dehnSet P = 0 :=
  h.dehnSet_eq_zero_of_folner hP fun ε hε => h.folner ε hε

end Debrunner
