module

public import Mathlib
public import DehnCanon.Dehn4Simplex

@[expose] public section

/-!
# A convex polytope that tiles space periodically has Dehn invariant zero (vendored from Goldberg Revisited II)

Copied word for word, with the definitions it needs, from the Lean entry of *Goldberg Revisited, Part II* (DICTO,
https://github.com/DICTOR-Master/goldberg-revisited-part2-lean, commit f4618b0):

* from `GoldbergRevisited/Statement.lean`: `Space`, `IsConvexBody`, `IsTiling`;
* from `GoldbergRevisited/Basic.lean`: `plane`, `volume_plane`, `interior_eq_empty_of_null`;
* from `GoldbergRevisited/DehnPeriodic.lean`: everything up to `dehnSet_eq_zero_of_parts` (the section on tiling
  certificates, `Cert`, is left out: it is not needed here);
* from `Solution.lean`: `periodicTiling_dehnSet`, with its proof.

Nothing in these blocks is changed; only the imports are cut down to the two that the copied blocks need. The
docstring of `DehnPeriodic.lean` follows unchanged.

New here: `no_periodicTiling`, the contrapositive: a convex polytope of non-zero Dehn invariant has no
lattice-periodic tiling of space by congruent copies (mirror images allowed).
-/

/-!
# A convex polytope that tiles space periodically has Dehn invariant zero

The Dehn invariant is the one of the DehnCanon library (`DehnCanon.Library.dehnSet`, in `ℝ ⊗[ℚ] (ℝ / ℚπ)`), and
the proof uses only its dissection theorem (`dehnSet_dissection`), its invariance under isometries
(`dehnSet_image`) and its behaviour under scaling (`dehnSet_smul_set`). No theorem of Debrunner is used: for a
periodic tiling the statement is elementary.

* `Frame`: three vectors `v` with dual vectors `d` (`⟪d r, v s⟫ = δ r s`); the lattice `lat x = ∑ x r • v r`;
  the boxes `box lo hi` (coordinates between `lo` and `hi`) and the unit cells `cell x`.
* `Frame.dehnSet_cell`: the Dehn invariant of the parallelepiped `cell 0` is zero. The parallelepiped scaled by `2`
  is cut into eight translates of itself, so `2 D = 8 D`.
* `dehnSet_eq_zero_of_periodic`: let `P` be a convex polytope and let the copies `G (k, x) '' P` (`k < m`, `x` an
  integer vector, `G (k, x) = (translation by lat x) ∘ G (k, 0)`) cover space, with pairwise disjoint interiors,
  locally finitely. Then `dehnSet P = 0`. Proof: the tiles cut the parallelepiped `cell 0` into polytopes, and the
  cells `cell x` cut each tile `G (k, 0) '' P` into polytopes; the translation by `lat x` carries the second
  family of pieces onto the first. So `m · D(P) = D(cell 0) = 0`.
* `Cert.dehnSet_piece`, `Cert.dehnSet_conj`: the piece of a checked tiling certificate, and its image under a
  linear equivalence commuting with the linear parts of the motions, have Dehn invariant zero, once they are
  convex polytopes in the sense of the DehnCanon library (`IsPoly`: a bounded intersection of finitely many
  half-spaces).
* `dehnSet_eq_zero_of_parts`: if `n ≥ 1` isometric copies of the polytope `P`, with pairwise disjoint interiors,
  make up a polytope `R` of Dehn invariant zero, then `dehnSet P = 0`.
-/

namespace GoldbergRevisited

section statementDefs

open Set

abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- `P` is a convex body: compact, convex, with non-empty interior -/
def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

/-- **the isometric copies `g i '' P` tile space**: (d) `P` is a convex body (compact, convex, non-empty
interior), the index type is countable, and the copies (a) cover space, (b) have pairwise disjoint interiors, and
(c) are locally finite: every bounded set meets only finitely many of them -/
def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite


end statementDefs

section basicDefs

open Set MeasureTheory
open scoped Pointwise

/-! ## Thin sets (as in the Grünbaum k = 10 entry) -/

/-- a plane `{z | N · z = c}` -/
def plane (N : Space) (c : ℝ) : Set Space := {z | inner ℝ N z = c}

theorem volume_plane {N : Space} (hN : N ≠ 0) (c : ℝ) : volume (plane N c) = 0 := by
  let A : AffineSubspace ℝ Space := AffineSubspace.mk' ((c / ‖N‖ ^ 2) • N) (LinearMap.ker (innerₛₗ ℝ N))
  have hNN : inner ℝ N N = ‖N‖ ^ 2 := real_inner_self_eq_norm_sq N
  have hN2 : ‖N‖ ^ 2 ≠ 0 := by positivity
  have hsub : plane N c ⊆ A := by
    intro z hz
    simp only [plane, mem_ofPred_eq] at hz
    rw [SetLike.mem_coe, AffineSubspace.mem_mk', LinearMap.mem_ker, innerₛₗ_apply_apply, vsub_eq_sub,
      inner_sub_right, inner_smul_right, hNN, hz, div_mul_cancel₀ _ hN2, sub_self]
  have hA : A ≠ ⊤ := by
    intro htop
    have : (c / ‖N‖ ^ 2) • N + N ∈ A := by rw [htop]; exact AffineSubspace.mem_top ℝ Space _
    rw [AffineSubspace.mem_mk', LinearMap.mem_ker, innerₛₗ_apply_apply, vsub_eq_sub, add_sub_cancel_left,
      hNN] at this
    exact hN2 this
  exact measure_mono_null hsub (Measure.addHaar_affineSubspace volume A hA)

theorem interior_eq_empty_of_null {S : Set Space} (h : volume S = 0) : interior S = ∅ := by
  by_contra hne
  have := Measure.measure_pos_of_nonempty_interior volume (Set.nonempty_iff_ne_empty.mpr hne)
  rw [h] at this
  exact lt_irrefl _ this

end basicDefs

open Set MeasureTheory
open scoped RealInnerProductSpace Pointwise
open DehnCanon.Library (dehnSet IsPoly sol dehnSet_dissection dehnSet_image dehnSet_smul_set DehnSpace)

/-- in the Dehn space (a vector space over `ℚ`) a non-zero multiple vanishes only for the zero vector -/
theorem dehn_nsmul_eq_zero {n : ℕ} (hn : n ≠ 0) {x : DehnSpace} (h : n • x = 0) : x = 0 := by
  have h' : ((n : ℕ) : ℚ) • x = 0 := by rw [Nat.cast_smul_eq_nsmul]; exact h
  have hq : ((n : ℕ) : ℚ) ≠ 0 := by exact_mod_cast hn
  have : x = ((n : ℕ) : ℚ)⁻¹ • (((n : ℕ) : ℚ) • x) := by rw [smul_smul, inv_mul_cancel₀ hq, one_smul]
  rw [this, h', smul_zero]

/-- three vectors `v` with their dual vectors `d` -/
structure Frame where
  /-- the edge vectors -/
  v : Fin 3 → Space
  /-- the dual vectors -/
  d : Fin 3 → Space
  /-- duality -/
  dual : ∀ r s, ⟪d r, v s⟫ = if r = s then 1 else 0

namespace Frame

variable (f : Frame)

/-- the lattice vector with integer coordinates `x` -/
noncomputable def lat (x : Fin 3 → ℤ) : Space := ∑ r, (x r : ℝ) • f.v r

theorem inner_lat (r : Fin 3) (x : Fin 3 → ℤ) : ⟪f.d r, f.lat x⟫ = x r := by
  simp [lat, inner_sum, inner_smul_right, f.dual]

/-- the translation by the lattice vector `lat x` -/
noncomputable def tr (x : Fin 3 → ℤ) : Space ≃ᵃⁱ[ℝ] Space := AffineIsometryEquiv.constVAdd ℝ Space (f.lat x)

theorem tr_apply (x : Fin 3 → ℤ) (z : Space) : f.tr x z = f.lat x + z := rfl

theorem d_ne (r : Fin 3) : f.d r ≠ 0 := by
  intro h
  have := f.dual r r
  simp [h] at this

theorem li : LinearIndependent ℝ f.v := by
  rw [Fintype.linearIndependent_iff]
  intro c hc r
  have := congrArg (fun z => ⟪f.d r, z⟫) hc
  simpa [inner_sum, inner_smul_right, f.dual] using this

/-- every vector is the combination of the `v r` with its coordinates `⟪d r, z⟫` -/
theorem expand (z : Space) : z = ∑ r, ⟪f.d r, z⟫ • f.v r := by
  let b := basisOfLinearIndependentOfCardEqFinrank f.li (by simp)
  have hb : ⇑b = f.v := coe_basisOfLinearIndependentOfCardEqFinrank _ _
  have h1 : z = ∑ r, b.repr z r • f.v r := by
    conv_lhs => rw [← b.sum_repr z]
    simp [hb]
  have h2 : ∀ r, ⟪f.d r, z⟫ = b.repr z r := by
    intro r
    conv_lhs => rw [h1]
    simp [inner_sum, inner_smul_right, f.dual]
  simp_rw [h2]
  exact h1

/-- the box of the points with coordinates between `lo` and `hi` -/
def box (lo hi : Fin 3 → ℝ) : Set Space := {z | ∀ r, lo r ≤ ⟪f.d r, z⟫ ∧ ⟪f.d r, z⟫ ≤ hi r}

theorem box_bounded (lo hi : Fin 3 → ℝ) : Bornology.IsBounded (f.box lo hi) := by
  rw [isBounded_iff_forall_norm_le]
  refine ⟨∑ r, max |lo r| |hi r| * ‖f.v r‖, fun z hz => ?_⟩
  conv_lhs => rw [f.expand z]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun r _ => ?_)
  rw [norm_smul, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_right (abs_le_max_abs_abs (hz r).1 (hz r).2) (norm_nonneg _)

theorem box_isPoly (lo hi : Fin 3 → ℝ) : IsPoly (f.box lo hi) := by
  refine ⟨f.box_bounded lo hi, Fin 3 ⊕ Fin 3, inferInstance, Sum.elim f.d (fun r => -f.d r),
    Sum.elim hi (fun r => -lo r), ?_⟩
  ext z
  simp only [box, sol, mem_ofPred_eq]
  constructor
  · intro h i
    rcases i with r | r
    · exact (h r).2
    · simpa [inner_neg_left] using (h r).1
  · intro h r
    exact ⟨by simpa [inner_neg_left] using h (Sum.inr r), h (Sum.inl r)⟩

theorem tr_mem_box (x : Fin 3 → ℤ) (lo hi : Fin 3 → ℝ) (z : Space) :
    f.tr x z ∈ f.box (fun r => lo r + x r) (fun r => hi r + x r) ↔ z ∈ f.box lo hi := by
  simp only [box, mem_ofPred_eq, tr_apply, inner_add_right, inner_lat]
  refine forall_congr' fun r => ?_
  constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith

theorem image_box (x : Fin 3 → ℤ) (lo hi : Fin 3 → ℝ) :
    f.tr x '' f.box lo hi = f.box (fun r => lo r + x r) (fun r => hi r + x r) := by
  ext w
  constructor
  · rintro ⟨z, hz, rfl⟩
    exact (f.tr_mem_box x lo hi z).2 hz
  · intro hw
    refine ⟨(f.tr x).symm w, ?_, (f.tr x).apply_symm_apply w⟩
    rw [← f.tr_mem_box x lo hi, (f.tr x).apply_symm_apply]
    exact hw

/-- the unit cell at the lattice point `x` -/
def cell (x : Fin 3 → ℤ) : Set Space := f.box (fun r => (x r : ℝ)) (fun r => (x r : ℝ) + 1)

theorem cell_isPoly (x : Fin 3 → ℤ) : IsPoly (f.cell x) := f.box_isPoly _ _

theorem image_cell (x y : Fin 3 → ℤ) : f.tr x '' f.cell y = f.cell (y + x) := by
  rw [cell, image_box, cell]
  congr 1 <;> funext r <;> simp only [Pi.add_apply] <;> push_cast <;> ring

theorem cell_disjoint {x y : Fin 3 → ℤ} (hxy : x ≠ y) :
    Disjoint (interior (f.cell x)) (interior (f.cell y)) := by
  obtain ⟨r, hr⟩ := Function.ne_iff.1 hxy
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  apply interior_eq_empty_of_null
  rcases lt_or_gt_of_ne hr with h | h
  · refine measure_mono_null ?_ (volume_plane (f.d_ne r) (y r))
    rintro z ⟨hz1, hz2⟩
    have h1 := (hz1 r).2
    have h2 := (hz2 r).1
    have h3 : (x r : ℝ) + 1 ≤ y r := by exact_mod_cast Int.add_one_le_iff.2 h
    show ⟪f.d r, z⟫ = y r
    linarith
  · refine measure_mono_null ?_ (volume_plane (f.d_ne r) (x r))
    rintro z ⟨hz1, hz2⟩
    have h1 := (hz1 r).1
    have h2 := (hz2 r).2
    have h3 : (y r : ℝ) + 1 ≤ x r := by exact_mod_cast Int.add_one_le_iff.2 h
    show ⟪f.d r, z⟫ = x r
    linarith

/-- every point lies in the cell of the integer parts of its coordinates -/
theorem mem_cell_floor (z : Space) : z ∈ f.cell (fun r => ⌊⟪f.d r, z⟫⌋) :=
  fun _ => ⟨Int.floor_le _, (Int.lt_floor_add_one _).le⟩

/-- **the Dehn invariant of a parallelepiped is zero** -/
theorem dehnSet_cell (x : Fin 3 → ℤ) : dehnSet (f.cell x) = 0 := by
  have hx : ∀ y : Fin 3 → ℤ, dehnSet (f.cell y) = dehnSet (f.cell 0) := by
    intro y
    have := f.image_cell y 0
    rw [zero_add] at this
    rw [← this, dehnSet_image]
  rw [hx x]
  set D := dehnSet (f.cell 0) with hD
  have hdbl : (2 : ℝ) • f.cell 0 = f.box (fun _ => 0) (fun _ => 2) := by
    ext w
    simp only [Set.mem_smul_set, cell, box, mem_ofPred_eq, Pi.zero_apply, Int.cast_zero, zero_add]
    constructor
    · rintro ⟨z, hz, rfl⟩ r
      rw [inner_smul_right]
      constructor <;> linarith [(hz r).1, (hz r).2]
    · intro hw
      refine ⟨(1 / 2 : ℝ) • w, fun r => ?_, by rw [smul_smul]; norm_num⟩
      rw [inner_smul_right]
      constructor <;> linarith [(hw r).1, (hw r).2]
  have h2 : dehnSet (f.box (fun _ => 0) (fun _ => 2)) = D + D := by
    rw [← hdbl, dehnSet_smul_set (by norm_num : (0 : ℝ) < 2), two_smul]
  have h8 : dehnSet (f.box (fun _ => 0) (fun _ => 2)) = ∑ _ε : Fin 3 → Fin 2, D := by
    rw [dehnSet_dissection (f.box_isPoly _ _)
      (p := fun ε : Fin 3 → Fin 2 => f.cell (fun r => ((ε r : ℕ) : ℤ))) (fun ε => f.cell_isPoly _)]
    · exact Finset.sum_congr rfl fun ε _ => hx _
    · ext z
      simp only [mem_iUnion]
      constructor
      · rintro ⟨ε, hz⟩ r
        have hε : ((ε r : ℕ) : ℝ) ≤ 1 := by
          have := (ε r).isLt
          exact_mod_cast Nat.lt_succ_iff.1 this
        have h0 : (0 : ℝ) ≤ ((ε r : ℕ) : ℝ) := Nat.cast_nonneg _
        have h1 := (hz r).1
        have h2 := (hz r).2
        simp only [Int.cast_natCast] at h1 h2
        constructor <;> linarith
      · intro hz
        refine ⟨fun r => if ⟪f.d r, z⟫ ≤ 1 then 0 else 1, fun r => ?_⟩
        by_cases h : ⟪f.d r, z⟫ ≤ 1
        · simp only [h, ite_true]
          have := (hz r).1
          constructor <;> norm_num <;> linarith
        · simp only [h, ite_false]
          have := (hz r).2
          push Not at h
          constructor <;> norm_num <;> linarith
    · intro ε ε' hne
      apply f.cell_disjoint
      intro h
      apply hne
      funext r
      have := congrFun h r
      exact Fin.ext (by exact_mod_cast this)
  rw [h2, Finset.sum_const, Finset.card_univ] at h8
  have hc : Fintype.card (Fin 3 → Fin 2) = 8 := by simp
  rw [hc] at h8
  have h6 : (6 : ℕ) • D = 0 := by
    have e : (8 : ℕ) • D = (6 : ℕ) • D + (D + D) := by
      rw [← two_nsmul, ← add_nsmul]
    rw [e] at h8
    exact right_eq_add.1 h8
  exact dehn_nsmul_eq_zero (by norm_num) h6

end Frame

/-- a polytope `Q` covered by finitely many polytopes `A j` (`j ∈ S`) with pairwise disjoint interiors: the Dehn
invariant of `Q` is the sum over the parts `A j ∩ Q` -/
theorem dehnSet_parts {J : Type} {Q : Set Space} (hQ : IsPoly Q) (A : J → Set Space) (hA : ∀ j, IsPoly (A j))
    (hd : Pairwise fun i j => Disjoint (interior (A i)) (interior (A j)))
    (S : Finset J) (hS : Q ⊆ ⋃ j ∈ S, A j) :
    dehnSet Q = ∑ j ∈ S, dehnSet (A j ∩ Q) := by
  rw [← Finset.sum_coe_sort S (fun j => dehnSet (A j ∩ Q))]
  apply dehnSet_dissection hQ (fun k : S => DehnCanon.Library.IsPoly.inter (hA k) hQ)
  · ext z
    simp only [mem_iUnion, mem_inter_iff]
    constructor
    · rintro ⟨k, -, hz⟩
      exact hz
    · intro hz
      have := hS hz
      simp only [mem_iUnion] at this
      obtain ⟨j, hj, hzj⟩ := this
      exact ⟨⟨j, hj⟩, hzj, hz⟩
  · intro i j hij
    exact (hd (fun h => hij (Subtype.ext h))).mono (interior_mono inter_subset_left)
      (interior_mono inter_subset_left)

/-- **A convex polytope whose copies tile space periodically has Dehn invariant zero.** The copies are
`G (k, x) '' P`, `k < m`, `x` an integer vector, where `G (k, x)` is `G (k, 0)` followed by the translation by
the lattice vector `f.lat x`; they cover space, have pairwise disjoint interiors, and every bounded set meets only
finitely many of them. -/
theorem dehnSet_eq_zero_of_periodic (f : Frame) {m : ℕ} {P : Set Space} (hP : IsPoly P)
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = f.lat x + G (k, 0) z)
    (hcov : (⋃ i, G i '' P) = univ)
    (hdis : Pairwise fun i j => Disjoint (interior (G i '' P)) (interior (G j '' P)))
    (hfin : ∀ B : Set Space, Bornology.IsBounded B → {i | (G i '' P ∩ B).Nonempty}.Finite) :
    dehnSet P = 0 := by
  classical
  set F := f.cell 0 with hF
  have hFp : IsPoly F := f.cell_isPoly 0
  have hT : ∀ i, IsPoly (G i '' P) := fun i => DehnCanon.Library.IsPoly.image hP (G i)
  -- the tile `(k, x)` is the translate of the tile `(k, 0)`
  have himg : ∀ k x, G (k, x) '' P = f.tr x '' (G (k, 0) '' P) := by
    intro k x
    rw [image_image]
    exact image_congr fun z _ => hG k x z
  -- the tiles that meet the cell
  set S0 : Finset (Fin m × (Fin 3 → ℤ)) := (hfin F (f.box_bounded _ _)).toFinset with hS0
  have hmem : ∀ i, i ∈ S0 ↔ (G i '' P ∩ F).Nonempty := fun i => by
    rw [hS0, Set.Finite.mem_toFinset, mem_ofPred_eq]
  -- step 1: the tiles cut the cell
  have h1 : dehnSet F = ∑ i ∈ S0, dehnSet (G i '' P ∩ F) := by
    apply dehnSet_parts hFp (fun i => G i '' P) hT hdis S0
    intro z hz
    have : z ∈ ⋃ i, G i '' P := hcov ▸ mem_univ z
    obtain ⟨i, hi⟩ := mem_iUnion.1 this
    exact mem_biUnion ((hmem i).2 ⟨z, hi, hz⟩) hi
  -- step 2: the cells cut the tile `(k, 0)`
  have h2 : ∀ k : Fin m, dehnSet (G (k, 0) '' P) = ∑ i ∈ S0 with i.1 = k, dehnSet (G i '' P ∩ F) := by
    intro k
    have hinj : Set.InjOn (fun i : Fin m × (Fin 3 → ℤ) => -i.2) (↑(S0.filter fun i => i.1 = k)) := by
      rintro ⟨k1, x1⟩ h1 ⟨k2, x2⟩ h2 h
      simp only [Finset.coe_filter, mem_ofPred_eq] at h1 h2
      have hx : x1 = x2 := neg_injective h
      rw [Prod.mk.injEq]
      exact ⟨h1.2.trans h2.2.symm, hx⟩
    rw [dehnSet_parts (hT (k, 0)) f.cell (fun x => f.cell_isPoly x) (fun x y hxy => f.cell_disjoint hxy)
      ((S0.filter fun i => i.1 = k).image fun i => -i.2), Finset.sum_image hinj]
    · refine Finset.sum_congr rfl fun i hi => ?_
      obtain ⟨k', x⟩ := i
      have hk : k' = k := (Finset.mem_filter.1 hi).2
      subst hk
      show dehnSet (f.cell (-x) ∩ G (k', 0) '' P) = dehnSet (G (k', x) '' P ∩ F)
      rw [← dehnSet_image (f.tr x), Set.image_inter (f.tr x).injective, f.image_cell, ← himg,
        neg_add_cancel, inter_comm]
    · intro z hz
      set x : Fin 3 → ℤ := fun r => ⌊⟪f.d r, z⟫⌋ with hx
      have hzx : z ∈ f.cell x := f.mem_cell_floor z
      refine mem_biUnion ?_ hzx
      rw [Finset.mem_coe, Finset.mem_image]
      refine ⟨(k, -x), Finset.mem_filter.2 ⟨(hmem _).2 ?_, rfl⟩, neg_neg x⟩
      refine ⟨f.tr (-x) z, ?_, ?_⟩
      · rw [himg]; exact mem_image_of_mem _ hz
      · have := f.image_cell (-x) x
        rw [add_neg_cancel] at this
        rw [hF, ← this]
        exact mem_image_of_mem _ hzx
  -- the sum over the copies
  have h3 : ∑ k : Fin m, dehnSet (G (k, 0) '' P) = dehnSet F := by
    rw [h1, Finset.sum_congr rfl fun k _ => h2 k]
    exact Finset.sum_fiberwise S0 (fun i => i.1) fun i => dehnSet (G i '' P ∩ F)
  rw [f.dehnSet_cell 0, Finset.sum_congr rfl fun k _ => dehnSet_image (G (k, 0)) P, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin] at h3
  refine dehn_nsmul_eq_zero ?_ h3
  rintro rfl
  have : (0 : Space) ∈ ⋃ i, G i '' P := hcov ▸ mem_univ _
  obtain ⟨i, -⟩ := mem_iUnion.1 this
  exact i.1.elim0

/-- the same for a tiling in the sense of `IsTiling` -/
theorem dehnSet_eq_zero_of_isTiling (f : Frame) {m : ℕ} {P : Set Space} (hP : IsPoly P)
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = f.lat x + G (k, 0) z) (ht : IsTiling P G) : dehnSet P = 0 :=
  dehnSet_eq_zero_of_periodic f hP G hG ht.2.2.1 ht.2.2.2.1 ht.2.2.2.2

/-- **parts of a polytope of Dehn invariant zero**: if `n ≥ 1` isometric copies of the polytope `P` with pairwise
disjoint interiors make up the polytope `R`, and `dehnSet R = 0`, then `dehnSet P = 0` -/
theorem dehnSet_eq_zero_of_parts {P R : Set Space} {n : ℕ} (hn : n ≠ 0) (hP : IsPoly P) (hR : IsPoly R)
    (g : Fin n → Space ≃ᵃⁱ[ℝ] Space) (hU : (⋃ i, g i '' P) = R)
    (hd : Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P)))
    (h0 : dehnSet R = 0) : dehnSet P = 0 := by
  have h := dehnSet_dissection hR (fun i => DehnCanon.Library.IsPoly.image hP (g i)) hU hd
  rw [h0, Finset.sum_congr rfl fun i _ => dehnSet_image (g i) P, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin] at h
  exact dehn_nsmul_eq_zero hn h.symm

/-! ## The statement of the Goldberg Revisited II entry, and its contrapositive -/

/-- **a convex polytope with a lattice-periodic tiling of space by congruent copies has Dehn invariant zero**: the copies
are `G (k, x)`, `k < m`, `x` an integer vector, `G (k, x)` being `G (k, 0)` moved by `∑ x r • v r`; `d`: the dual vectors -/
theorem periodicTiling_dehnSet (v d : Fin 3 → Space) (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0)
    {m : ℕ} {P : Set Space} (hP : IsPoly P) (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) (ht : IsTiling P G) : dehnSet P = 0 :=
  dehnSet_eq_zero_of_isTiling ⟨v, d, hvd⟩ hP G hG ht

/-- **A convex polytope of non-zero Dehn invariant has no lattice-periodic tiling of space by congruent copies**
(mirror images allowed): for no lattice basis `v` (with dual vectors `d`) and no finitely many isometries
`G (k, 0)`, `k < m`, do the copies `G (k, x) '' P`, `G (k, x) = (translation by ∑ x r • v r) ∘ G (k, 0)`, tile
space in the sense of `IsTiling`. -/
theorem no_periodicTiling {P : Set Space} (hP : IsPoly P) (hD : dehnSet P ≠ 0) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling P G :=
  fun ht => hD (periodicTiling_dehnSet v d hvd hP G hG ht)

end GoldbergRevisited
