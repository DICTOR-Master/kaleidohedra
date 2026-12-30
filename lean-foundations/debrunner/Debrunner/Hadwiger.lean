/-
Debrunner's theorem, step 2 (route step 1): Hadwiger functionals on the Dehn target.

The canon's Dehn invariants live in `DehnSpace = ℝ ⊗[ℚ] Angle`, `Angle = ℝ ⧸ ratPi`, `ratPi = ℚ·π`.
For a ℚ-linear `f : ℝ →ₗ[ℚ] ℚ` with `f π = 0`, `f` vanishes on `ratPi` and so descends to `Angle`
(`angleFun`); the map `ℓ ⊗ θ ↦ ℓ · f θ` is then a well-defined ℚ-linear map `hadwiger f hf : DehnSpace →ₗ[ℚ] ℝ`
(`hadwiger_tmul`, `hadwiger_edgeTerm`; additivity is `map_add`, `hadwiger_sum`).

**Separation** (`dehnSpace_eq_zero_iff`): an element of `DehnSpace` is zero if and only if every such
functional sends it to zero.  Proof: choose a ℚ-basis `b` of `Angle`; then `ℝ ⊗[ℚ] Angle ≅ (index →₀ ℝ)`
(`TensorProduct.equivFinsuppOfBasisRight`), and the `i`-th coordinate is `hadwiger` of the functional
`b.coord i ∘ (quotient map)`, which vanishes on π (`hadwigerGen_coord`).  No finite-dimensionality is needed:
the basis of the whole quotient does the work, so the quotient by ℚπ is handled once, by construction.

Corollaries: `dehnSet_eq_zero_iff_hadwiger` (Dehn invariant zero iff all Hadwiger invariants vanish) and
`hadwiger_dehnSet` (for a polytope, `Φ_f(P) = Σ over edges of length · f(dihedral angle)`, from
`dehnSet_eq_sum_edges`).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.DehnEdges

@[expose] public section

open scoped Real
open TensorProduct
open DehnCanon.Library

namespace Debrunner

/-- `π` is in `ratPi`. -/
lemma pi_mem_ratPi : π ∈ ratPi := Submodule.subset_span rfl

/-- A ℚ-linear `f` with `f π = 0` vanishes on all of `ratPi`. -/
lemma ratPi_le_ker {f : ℝ →ₗ[ℚ] ℚ} (hf : f π = 0) : ratPi ≤ LinearMap.ker f := by
  unfold ratPi
  rw [Submodule.span_le, Set.singleton_subset_iff]
  exact hf

lemma apply_eq_zero_of_mem_ratPi {f : ℝ →ₗ[ℚ] ℚ} (hf : f π = 0) {θ : ℝ} (hθ : θ ∈ ratPi) : f θ = 0 :=
  ratPi_le_ker hf hθ

/-- `f(q π) = 0`; in particular `f(2π) = 0`. -/
lemma apply_rat_mul_pi {f : ℝ →ₗ[ℚ] ℚ} (hf : f π = 0) (q : ℚ) : f (q * π) = 0 :=
  apply_eq_zero_of_mem_ratPi hf ((mem_ratPi_iff _).2 ⟨q, rfl⟩)

lemma apply_two_pi {f : ℝ →ₗ[ℚ] ℚ} (hf : f π = 0) : f (2 * π) = 0 := by
  have := apply_rat_mul_pi hf 2
  rwa [Rat.cast_ofNat] at this

/-- The functional `f` read on angle classes. -/
noncomputable def angleFun (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) : Angle →ₗ[ℚ] ℚ :=
  ratPi.liftQ f (ratPi_le_ker hf)

@[simp] lemma angleFun_mk (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (θ : ℝ) :
    angleFun f hf (Submodule.Quotient.mk θ) = f θ := rfl

/-- The ℚ-bilinear map `(ℓ, θ) ↦ ℓ · g θ`. -/
noncomputable def hadwigerPair (g : Angle →ₗ[ℚ] ℚ) : ℝ →ₗ[ℚ] Angle →ₗ[ℚ] ℝ :=
  LinearMap.mk₂ ℚ (fun ℓ θ => ℓ * (g θ : ℝ))
    (fun a b θ => add_mul a b _)
    (fun c a θ => by rw [smul_mul_assoc])
    (fun ℓ θ φ => by rw [map_add, Rat.cast_add, mul_add])
    (fun c ℓ θ => by simp only [map_smul, smul_eq_mul, Rat.cast_mul, Rat.smul_def]; ring)

/-- The functional on `DehnSpace` attached to any `g : Angle →ₗ[ℚ] ℚ`. -/
noncomputable def hadwigerGen (g : Angle →ₗ[ℚ] ℚ) : DehnSpace →ₗ[ℚ] ℝ :=
  TensorProduct.lift (hadwigerPair g)

@[simp] lemma hadwigerGen_tmul (g : Angle →ₗ[ℚ] ℚ) (ℓ : ℝ) (θ : Angle) :
    hadwigerGen g (ℓ ⊗ₜ θ) = ℓ * (g θ : ℝ) := by
  simp [hadwigerGen, hadwigerPair]

/-- **The Hadwiger invariant `Φ_f`** on the Dehn target, for `f : ℝ →ₗ[ℚ] ℚ` with `f π = 0`:
`ℓ ⊗ θ ↦ ℓ · f θ`. -/
noncomputable def hadwiger (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) : DehnSpace →ₗ[ℚ] ℝ :=
  hadwigerGen (angleFun f hf)

/-- Well defined: on a pure tensor `ℓ ⊗ [θ]` the value is `ℓ · f θ`, whatever representative `θ`. -/
@[simp] lemma hadwiger_tmul (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (ℓ θ : ℝ) :
    hadwiger f hf (ℓ ⊗ₜ (Submodule.Quotient.mk θ : Angle)) = ℓ * (f θ : ℝ) := by
  simp [hadwiger]

lemma hadwiger_edgeTerm (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (ℓ θ : ℝ) :
    hadwiger f hf (edgeTerm ℓ θ) = ℓ * (f θ : ℝ) :=
  hadwiger_tmul f hf ℓ θ

lemma hadwiger_add (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (x y : DehnSpace) :
    hadwiger f hf (x + y) = hadwiger f hf x + hadwiger f hf y := map_add _ x y

lemma hadwiger_sum {ι : Type*} (s : Finset ι) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (x : ι → DehnSpace) :
    hadwiger f hf (∑ i ∈ s, x i) = ∑ i ∈ s, hadwiger f hf (x i) := map_sum _ x s

/-- The quotient map followed by `g` vanishes on π. -/
lemma comp_mkQ_pi (g : Angle →ₗ[ℚ] ℚ) : (g ∘ₗ ratPi.mkQ) π = 0 := by
  rw [LinearMap.comp_apply, Submodule.mkQ_apply, (Submodule.Quotient.mk_eq_zero _).2 pi_mem_ratPi,
    map_zero]

lemma angleFun_comp_mkQ (g : Angle →ₗ[ℚ] ℚ) : angleFun (g ∘ₗ ratPi.mkQ) (comp_mkQ_pi g) = g :=
  Submodule.linearMap_qext _ (LinearMap.ext fun _ => rfl)

lemma hadwiger_comp_mkQ (g : Angle →ₗ[ℚ] ℚ) :
    hadwiger (g ∘ₗ ratPi.mkQ) (comp_mkQ_pi g) = hadwigerGen g := by
  rw [hadwiger, angleFun_comp_mkQ]

/-- The `i`-th coordinate of `x` in the basis `b` (of `Angle`) is the functional of `b.coord i`. -/
lemma hadwigerGen_coord {κ : Type*} [DecidableEq κ] (b : Module.Basis κ ℚ Angle) (i : κ) (x : DehnSpace) :
    hadwigerGen (b.coord i) x = TensorProduct.equivFinsuppOfBasisRight b x i := by
  induction x using TensorProduct.inductionOn with
  | tmul m n =>
    rw [hadwigerGen_tmul, TensorProduct.equivFinsuppOfBasisRight_apply_tmul_apply, Module.Basis.coord_apply,
      Rat.smul_def, mul_comm]
  | add x y hx hy => rw [map_add, map_add, Finsupp.add_apply, hx, hy]

/-- **Separation.** An element of the Dehn target is zero if and only if every Hadwiger functional
(`f` ℚ-linear, `f π = 0`) vanishes on it. -/
theorem dehnSpace_eq_zero_iff (x : DehnSpace) :
    x = 0 ↔ ∀ (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0), hadwiger f hf x = 0 := by
  classical
  constructor
  · rintro rfl f hf; exact map_zero _
  · intro h
    let b := Module.Basis.ofVectorSpace ℚ Angle
    have hc : TensorProduct.equivFinsuppOfBasisRight b x = 0 := by
      ext i
      rw [← hadwigerGen_coord, ← hadwiger_comp_mkQ, h, Finsupp.zero_apply]
    exact (TensorProduct.equivFinsuppOfBasisRight b).injective (by rw [hc, map_zero])

/-- Two elements of the Dehn target agree iff all Hadwiger functionals agree on them. -/
theorem dehnSpace_eq_iff (x y : DehnSpace) :
    x = y ↔ ∀ (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0), hadwiger f hf x = hadwiger f hf y := by
  rw [← sub_eq_zero, dehnSpace_eq_zero_iff]
  simp only [map_sub, sub_eq_zero]

section Solids

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- **Corollary.** The Dehn invariant of a set is zero iff all its Hadwiger invariants vanish. -/
theorem dehnSet_eq_zero_iff_hadwiger (P : Set E) :
    dehnSet P = 0 ↔ ∀ (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0), hadwiger f hf (dehnSet P) = 0 :=
  dehnSpace_eq_zero_iff _

/-- For a convex polytope: `Φ_f(P) = Σ over edges e of length(e) · f(dihedral angle of e)`. -/
theorem hadwiger_dehnSet {P : Set E} (hP : IsPoly P) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    hadwiger f hf (dehnSet P) =
      ∑ e ∈ (edges_finite hP).toFinset, edgeLength e * (f (edgeDihedral P e) : ℝ) := by
  rw [dehnSet_eq_sum_edges hP, hadwiger_sum]
  exact Finset.sum_congr rfl fun e _ => hadwiger_edgeTerm f hf _ _

end Solids

end Debrunner
