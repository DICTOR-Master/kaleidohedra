import DehnTable.Heptahedra
/-! Controls that MUST FAIL to compile (each `example` is a wrong statement; the log must show one error each). -/
open DehnCanon.Library DehnTable
open scoped RealInnerProductSpace

-- 1. the cut moved from s + t + r ≤ 3/2 to ≤ 1 (the uncut tetrahedron at size 1): not a central half
example (F : Frame) : dehnSet (F.cell ∩ hsLe (F.n 0 + F.n 1 + F.n 2) 1) = 0 := F.dehnSet_heptahedron

-- 2. the fundamental-domain step without the covering hypothesis
example (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k')))) :
    ∑ k, dehnSet (p k) = 0 := dehn_sum_space F p hp hdisj

-- 3. the necessity theorem without the tile condition
example (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m, shift (F.tr m) (p k)) = Set.univ) :
    ∀ k, ¬ IsSimilarCopy dodSet (p k) := fun k => (space_without_bridges F p hp hdisj hcov (fun _ => by assumption) k).1
