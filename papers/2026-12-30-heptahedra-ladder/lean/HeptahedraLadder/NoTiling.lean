module

public import Mathlib
public import HeptahedraLadder.C60Edges
public import HeptahedraLadder.FlatEdgesD
public import HeptahedraLadder.FlatEdgesDeep
public import HeptahedraLadder.DehnPeriodic

@[expose] public section

/-!
# No lattice-periodic tiling for the C60 Heptahedron and the flat T, C and D pieces (C and D at both depths)

Each of the six pieces is a convex polytope (`isPoly_…`) of non-zero Dehn invariant as a set (`dehnSet_…_ne_zero`,
in `C60Edges`, `FlatEdges`, `FlatEdgesD`, `FlatEdgesDeep`). By the theorem of the Goldberg Revisited II entry
(`GoldbergRevisited.periodicTiling_dehnSet`, vendored in `DehnPeriodic`), a convex polytope with a lattice-periodic
tiling of space by congruent copies has Dehn invariant zero. So none of the six pieces, at any size and in any
position, tiles space lattice-periodically by congruent copies (mirror images allowed): for no lattice (basis `v`,
dual vectors `d`) and no finitely many isometries `G (k, 0)`, `k < m`, do the copies `G (k, x) '' P`, with
`G (k, x)` = (translation by `∑ x r • v r`) ∘ `G (k, 0)`, form a tiling in the sense of `IsTiling` (convex body;
copies covering space, with pairwise disjoint interiors, locally finite).

Not proved here: that the pieces fill space in no way at all, periodic or not. For that the paper relies on
Debrunner's theorem (a polytope that tiles space, periodically or not, has Dehn invariant zero; H. E. Debrunner,
1980), which is not formalised.

With Claude (Anthropic). No `sorry`.
-/

open DehnCanon.Library (dehnSet IsPoly dehnSet_image dehnSet_smul_set)
open GoldbergRevisited (Space IsTiling)
open scoped Pointwise

namespace HeptahedraLadder.NoTiling

open HeptahedraLadder.FlatEdges

/-- A convex polytope of non-zero Dehn invariant, scaled by any `a > 0` and moved by any isometry `g`, has no
lattice-periodic tiling of space by congruent copies. -/
theorem no_periodicTiling_copy {P : Set Space} (hP : IsPoly P) (hD : dehnSet P ≠ 0) {a : ℝ} (ha : 0 < a)
    (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • P)) G :=
  GoldbergRevisited.no_periodicTiling ((hP.smul_set ha).image g)
    (by rw [dehnSet_image, dehnSet_smul_set ha]; exact smul_ne_zero ha.ne' hD) v d hvd G hG

/-- **The C60 Heptahedron has no lattice-periodic tiling of space by congruent copies** (any size, any position,
mirror images allowed). The piece is `C60Cover.c60Heptahedron 0`, the solid whose 20 directly congruent copies fill
the truncated icosahedron. -/
theorem c60Heptahedron_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) :
    ¬ IsTiling (g '' (a • {x : Space | (fun i => x i) ∈ C60Cover.c60Heptahedron 0})) G := by
  rw [← c60Set_eq_c60Heptahedron]
  exact no_periodicTiling_copy isPoly_c60 dehnSet_c60_ne_zero ha g v d hvd G hG

/-- **The flat T piece has no lattice-periodic tiling of space by congruent copies** (any size, any position,
mirror images allowed). -/
theorem flatT_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fTSet)) G :=
  no_periodicTiling_copy isPoly_fT dehnSet_fT_ne_zero ha g v d hvd G hG

/-- **The flat C piece has no lattice-periodic tiling of space by congruent copies** (any size, any position,
mirror images allowed). -/
theorem flatC_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fCSet)) G :=
  no_periodicTiling_copy isPoly_fC dehnSet_fC_ne_zero ha g v d hvd G hG

/-- **The flat D piece has no lattice-periodic tiling of space by congruent copies** (any size, any position,
mirror images allowed). -/
theorem flatD_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fDSet)) G :=
  no_periodicTiling_copy isPoly_fD dehnSet_fD_ne_zero ha g v d hvd G hG

/-- **The deep flat C piece (cut at `1 − √2/2`, the truncated cube) has no lattice-periodic tiling of space by
congruent copies** (any size, any position, mirror images allowed). -/
theorem flatCDeep_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fC2Set)) G :=
  no_periodicTiling_copy isPoly_fC2 dehnSet_fC2_ne_zero ha g v d hvd G hG

/-- **The deep flat D piece (cut at `(5 − √5)/10`, the truncated dodecahedron) has no lattice-periodic tiling of
space by congruent copies** (any size, any position, mirror images allowed). -/
theorem flatDDeep_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fD2Set)) G :=
  no_periodicTiling_copy isPoly_fD2 dehnSet_fD2_ne_zero ha g v d hvd G hG

end HeptahedraLadder.NoTiling
