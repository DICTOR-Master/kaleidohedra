module

public import Mathlib
public import DictoHeptahedra.Corollary

@[expose] public section
/-!
# The star law (Proposition 10 of #126)

Cut a tetrahedron at one corner `v` by the plane parallel to the opposite face, a third of the way along the edges from `v`:
the corner cut off is the image of the tetrahedron under the homothety of centre `v` and ratio `1/3` (`cornerAt_eq_third`),
so it has `1/27` of the volume (`volume_cornerAt`). A tetrahedron is its kept piece (`cutTet`, the heptahedron) and its three
cut corners (`tetra_eq_cut_union`), and the heptahedron has exactly `8/9` of the volume (`volume_cutTet`).

The star of the close-packed (tetrahedral-octahedral) honeycomb at an atom: the 14 cells round the atom `0` (8 tetrahedra and
6 octahedra, atoms at the points `(±6, ±6, 0)`, … of the face-centred cubic lattice) are cut into centre pyramids; the 48
pyramids that have the atom as a corner (24 from tetrahedra, 24 from octahedra) each lose their corner at the atom. Each is the
tetrahedron (atom, cell centre `Zc`, two neighbouring atoms `Bc`, `Cc`), indexed by `(m, s, o)`: `m` the coordinate along which
the corner reaches furthest, `s` the signs, `o = true` for an octahedron. The 48 corners cover a neighbourhood of the atom
(`fcc_star_cover`), their open cones from the atom are disjoint (`fcc_star_disjoint`), and each of the 144 faces through the
atom (three per corner) is a face of exactly two corners (`fcc_star_walls`), making 72 walls: they make one solid star.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

open MeasureTheory

section General
variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The tetrahedron with corners `v, P₁, P₂, P₃`. -/
def tetra (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

/-- The corner of that tetrahedron cut at `v`, a third of the way along the edges from `v` (barycentric coordinate at `v` at
least `2/3`). -/
def cornerAt (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 / 3 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

/-- The homothety of centre `v` and ratio `1/3`. -/
noncomputable def third (v x : V) : V := v + (1 / 3 : ℝ) • (x - v)

/-- **The cut corner is a one-third homothety** (centre the corner) of the tetrahedron. -/
theorem cornerAt_eq_third (v P₁ P₂ P₃ : V) : cornerAt v P₁ P₂ P₃ = third v '' tetra v P₁ P₂ P₃ := by
  ext x; constructor
  · rintro ⟨a, b, c, ha, hb, hc, hs, rfl⟩
    refine ⟨v + (3 * a) • (P₁ - v) + (3 * b) • (P₂ - v) + (3 * c) • (P₃ - v),
      ⟨3 * a, 3 * b, 3 * c, by linarith, by linarith, by linarith, by linarith, rfl⟩, ?_⟩
    simp only [third]; module
  · rintro ⟨y, ⟨a, b, c, ha, hb, hc, hs, rfl⟩, rfl⟩
    refine ⟨a / 3, b / 3, c / 3, by positivity, by positivity, by positivity, by linarith, ?_⟩
    simp only [third]; module

/-- **A tetrahedron is its heptahedron and its three cut corners.** -/
theorem tetra_eq_cut_union (O X₁ X₂ X₃ : V) :
    tetra O X₁ X₂ X₃ = cutTet O X₁ X₂ X₃ ∪ cornerAt X₁ O X₂ X₃ ∪ cornerAt X₂ O X₁ X₃ ∪ cornerAt X₃ O X₁ X₂ := by
  ext x; constructor
  · rintro ⟨l₁, l₂, l₃, h₁, h₂, h₃, hs, rfl⟩
    by_cases k₁ : 2 / 3 < l₁
    · left; left; right
      exact ⟨1 - l₁ - l₂ - l₃, l₂, l₃, by linarith, h₂, h₃, by linarith, by module⟩
    by_cases k₂ : 2 / 3 < l₂
    · left; right
      exact ⟨1 - l₁ - l₂ - l₃, l₁, l₃, by linarith, h₁, h₃, by linarith, by module⟩
    by_cases k₃ : 2 / 3 < l₃
    · right
      exact ⟨1 - l₁ - l₂ - l₃, l₁, l₂, by linarith, h₁, h₂, by linarith, by module⟩
    left; left; left
    exact ⟨l₁, l₂, l₃, h₁, h₂, h₃, hs, by linarith, by linarith, by linarith, rfl⟩
  · rintro (((⟨l₁, l₂, l₃, h₁, h₂, h₃, hs, -, -, -, rfl⟩ | ⟨a, b, c, ha, hb, hc, hs, rfl⟩) |
      ⟨a, b, c, ha, hb, hc, hs, rfl⟩) | ⟨a, b, c, ha, hb, hc, hs, rfl⟩)
    · exact ⟨l₁, l₂, l₃, h₁, h₂, h₃, hs, rfl⟩
    · exact ⟨1 - a - b - c, b, c, by linarith, hb, hc, by linarith, by module⟩
    · exact ⟨b, 1 - a - b - c, c, hb, by linarith, hc, by linarith, by module⟩
    · exact ⟨b, c, 1 - a - b - c, hb, hc, by linarith, by linarith, by module⟩

end General

section Volume

/-- The homothety of ratio `1/3` divides the volume of any set by 27 (any space of dimension 3, any Haar measure). -/
theorem volume_third {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [MeasurableSpace E] [BorelSpace E]
    [FiniteDimensional ℝ E] (μ : Measure E) [μ.IsAddHaarMeasure] (h3 : Module.finrank ℝ E = 3) (v : E) (S : Set E) :
    27 * μ (third v '' S) = μ S := by
  have hf : third v = (fun y => (2 / 3 : ℝ) • v + y) ∘ (fun x => (1 / 3 : ℝ) • x) := by
    funext x; simp only [third, Function.comp]; module
  rw [hf, Set.image_comp, Set.image_smul, Set.image_add_left, measure_preimage_add, Measure.addHaar_smul, h3,
    ← mul_assoc]
  have e : ENNReal.ofReal |(1 / 3 : ℝ) ^ 3| = (27 : ENNReal)⁻¹ := by
    rw [show |(1 / 3 : ℝ) ^ 3| = (27 : ℝ)⁻¹ by norm_num [abs_of_pos], ENNReal.ofReal_inv_of_pos (by norm_num)]; simp
  rw [e, ENNReal.mul_inv_cancel (by norm_num) (by norm_num), one_mul]

/-- **The cut corner has `1/27` of the volume of its tetrahedron.** -/
theorem volume_cornerAt {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [MeasurableSpace E] [BorelSpace E]
    [FiniteDimensional ℝ E] (μ : Measure E) [μ.IsAddHaarMeasure] (h3 : Module.finrank ℝ E = 3) (v P₁ P₂ P₃ : E) :
    27 * μ (cornerAt v P₁ P₂ P₃) = μ (tetra v P₁ P₂ P₃) := by
  rw [cornerAt_eq_third]; exact volume_third μ h3 v _

/-- The standard tetrahedron in coordinates. -/
def stdTet : Set (Fin 3 → ℝ) := {m | 0 ≤ m 0 ∧ 0 ≤ m 1 ∧ 0 ≤ m 2 ∧ m 0 + m 1 + m 2 ≤ 1}
/-- Its heptahedron (kept corner `0`). -/
def stdCut : Set (Fin 3 → ℝ) := {m | m ∈ stdTet ∧ m 0 ≤ 2 / 3 ∧ m 1 ≤ 2 / 3 ∧ m 2 ≤ 2 / 3}
/-- Its corner cut at the `i`-th unit point. -/
def stdCorner (i : Fin 3) : Set (Fin 3 → ℝ) := {m | m ∈ stdTet ∧ 2 / 3 ≤ m i}

lemma stdTet_closed : IsClosed stdTet := by
  simp only [stdTet, Set.ofPred_and]
  refine (isClosed_le continuous_const (continuous_apply 0)).inter ((isClosed_le continuous_const (continuous_apply 1)).inter
    ((isClosed_le continuous_const (continuous_apply 2)).inter (isClosed_le (by fun_prop) continuous_const)))

lemma stdCorner_closed (i : Fin 3) : IsClosed (stdCorner i) := by
  simp only [stdCorner, Set.ofPred_and, Set.ofPred_mem_eq]
  exact stdTet_closed.inter (isClosed_le continuous_const (continuous_apply i))

lemma stdTet_finite : volume stdTet < ⊤ := by
  have : stdTet ⊆ Set.Icc (0 : Fin 3 → ℝ) 1 := by
    rintro m ⟨h0, h1, h2, hs⟩
    refine ⟨fun i => ?_, fun i => ?_⟩ <;> fin_cases i <;> simp <;> linarith
  exact (measure_mono this).trans_lt isCompact_Icc.measure_lt_top

lemma stdCorner_eq (i : Fin 3) : stdCorner i = third (Pi.single i 1) '' stdTet := by
  ext m; constructor
  · rintro ⟨⟨h0, h1, h2, hs⟩, hi⟩
    refine ⟨(3 : ℝ) • m - (2 : ℝ) • Pi.single i 1, ?_, ?_⟩
    · refine ⟨?_, ?_, ?_, ?_⟩ <;> fin_cases i <;> simp [Pi.single_apply] at hi ⊢ <;> linarith
    · funext j; simp only [third]; fin_cases i <;> fin_cases j <;> simp <;> ring
  · rintro ⟨n, ⟨h0, h1, h2, hs⟩, rfl⟩
    fin_cases i <;> simp [stdCorner, stdTet, third] <;> refine ⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩ <;> linarith

lemma volume_stdCorner (i : Fin 3) : 27 * volume (stdCorner i) = volume stdTet := by
  rw [stdCorner_eq]; exact volume_third volume (by simp) _ _

lemma volume_stdCut : 9 * volume stdCut = 8 * volume stdTet := by
  -- the tetrahedron is the heptahedron and the three corners; the corners are disjoint, and meet the heptahedron only in
  -- the planes `m i = 2/3`, which have volume zero
  have hU : stdTet = stdCut ∪ (stdCorner 0 ∪ stdCorner 1 ∪ stdCorner 2) := by
    ext m; simp only [stdCut, stdCorner, Set.mem_union, Set.mem_setOf_eq]
    constructor
    · intro h
      by_cases k0 : 2 / 3 ≤ m 0
      · exact Or.inr (Or.inl (Or.inl ⟨h, k0⟩))
      by_cases k1 : 2 / 3 ≤ m 1
      · exact Or.inr (Or.inl (Or.inr ⟨h, k1⟩))
      by_cases k2 : 2 / 3 ≤ m 2
      · exact Or.inr (Or.inr ⟨h, k2⟩)
      exact Or.inl ⟨h, by linarith, by linarith, by linarith⟩
    · rintro (⟨h, -⟩ | (⟨h, -⟩ | ⟨h, -⟩) | ⟨h, -⟩) <;> exact h
  have d01 : Disjoint (stdCorner 0) (stdCorner 1) := by
    rw [Set.disjoint_left]; rintro m ⟨⟨-, -, h2, hs⟩, a⟩ ⟨-, b⟩; linarith
  have d012 : Disjoint (stdCorner 0 ∪ stdCorner 1) (stdCorner 2) := by
    rw [Set.disjoint_left]; rintro m (⟨⟨-, h1, -, hs⟩, a⟩ | ⟨⟨h0, -, -, hs⟩, a⟩) ⟨-, b⟩ <;> linarith
  have hnull : volume (stdCut ∩ (stdCorner 0 ∪ stdCorner 1 ∪ stdCorner 2)) = 0 := by
    refine measure_mono_null (t := {f : Fin 3 → ℝ | f 0 = 2 / 3} ∪ {f | f 1 = 2 / 3} ∪ {f | f 2 = 2 / 3}) ?_ ?_
    · rintro m ⟨⟨-, a0, a1, a2⟩, (⟨-, b⟩ | ⟨-, b⟩) | ⟨-, b⟩⟩
      · left; left; show m 0 = 2 / 3; linarith
      · left; right; show m 1 = 2 / 3; linarith
      · right; show m 2 = 2 / 3; linarith
    · simp only [measure_union_null_iff]
      exact ⟨⟨Measure.pi_hyperplane _ 0 _, Measure.pi_hyperplane _ 1 _⟩, Measure.pi_hyperplane _ 2 _⟩
  have hV : volume stdTet = volume stdCut + (volume (stdCorner 0) + volume (stdCorner 1) + volume (stdCorner 2)) := by
    conv_lhs => rw [hU]
    rw [measure_union₀ (((stdCorner_closed 0).union (stdCorner_closed 1)).union
        (stdCorner_closed 2)).measurableSet.nullMeasurableSet hnull,
      measure_union d012 (stdCorner_closed 2).measurableSet, measure_union d01 (stdCorner_closed 1).measurableSet]
  have c0 := volume_stdCorner 0
  have c1 := volume_stdCorner 1
  have c2 := volume_stdCorner 2
  have ft := stdTet_finite
  have fc : volume stdCut < ⊤ := (measure_mono (fun m (h : m ∈ stdCut) => h.1)).trans_lt ft
  have f0 : volume (stdCorner 0) < ⊤ := (measure_mono (fun m (h : m ∈ stdCorner 0) => h.1)).trans_lt ft
  have f1 : volume (stdCorner 1) < ⊤ := (measure_mono (fun m (h : m ∈ stdCorner 1) => h.1)).trans_lt ft
  have f2 : volume (stdCorner 2) < ⊤ := (measure_mono (fun m (h : m ∈ stdCorner 2) => h.1)).trans_lt ft
  lift volume stdTet to NNReal using ft.ne with T
  lift volume stdCut to NNReal using fc.ne with K
  lift volume (stdCorner 0) to NNReal using f0.ne with A
  lift volume (stdCorner 1) to NNReal using f1.ne with B
  lift volume (stdCorner 2) to NNReal using f2.ne with C
  norm_cast at hV c0 c1 c2 ⊢
  apply NNReal.eq
  have hV' := congrArg NNReal.toReal hV
  have c0' := congrArg NNReal.toReal c0
  have c1' := congrArg NNReal.toReal c1
  have c2' := congrArg NNReal.toReal c2
  push_cast at hV' c0' c1' c2' ⊢
  linarith

/-- The linear map `m ↦ m₀ a + m₁ b + m₂ c`. -/
def linA (a b c : Fin 3 → ℝ) : (Fin 3 → ℝ) →ₗ[ℝ] (Fin 3 → ℝ) where
  toFun m := m 0 • a + m 1 • b + m 2 • c
  map_add' m n := by simp only [Pi.add_apply, add_smul]; abel
  map_smul' r m := by simp only [Pi.smul_apply, smul_eq_mul, mul_smul, RingHom.id_apply, smul_add]

lemma tetra_eq_image (O X₁ X₂ X₃ : Fin 3 → ℝ) :
    tetra O X₁ X₂ X₃ = (fun y => O + y) '' (linA (X₁ - O) (X₂ - O) (X₃ - O) '' stdTet) := by
  ext x; constructor
  · rintro ⟨a, b, c, ha, hb, hc, hs, rfl⟩
    refine ⟨linA (X₁ - O) (X₂ - O) (X₃ - O) ![a, b, c], ⟨![a, b, c], ?_, rfl⟩, ?_⟩
    · simp only [stdTet, Set.mem_setOf_eq]; simp; exact ⟨ha, hb, hc, hs⟩
    · simp [linA, add_assoc]
  · rintro ⟨_, ⟨m, ⟨h0, h1, h2, hs⟩, rfl⟩, rfl⟩
    exact ⟨m 0, m 1, m 2, h0, h1, h2, hs, by simp [linA, add_assoc]⟩

lemma cutTet_eq_image (O X₁ X₂ X₃ : Fin 3 → ℝ) :
    cutTet O X₁ X₂ X₃ = (fun y => O + y) '' (linA (X₁ - O) (X₂ - O) (X₃ - O) '' stdCut) := by
  ext x; constructor
  · rintro ⟨a, b, c, ha, hb, hc, hs, ka, kb, kc, rfl⟩
    refine ⟨linA (X₁ - O) (X₂ - O) (X₃ - O) ![a, b, c], ⟨![a, b, c], ?_, rfl⟩, ?_⟩
    · simp only [stdCut, stdTet, Set.mem_setOf_eq]; simp; exact ⟨⟨ha, hb, hc, hs⟩, ka, kb, kc⟩
    · simp [linA, add_assoc]
  · rintro ⟨_, ⟨m, ⟨⟨h0, h1, h2, hs⟩, k0, k1, k2⟩, rfl⟩, rfl⟩
    exact ⟨m 0, m 1, m 2, h0, h1, h2, hs, k0, k1, k2, by simp [linA, add_assoc]⟩

/-- **The heptahedron has exactly `8/9` of the volume of its tetrahedron** (any tetrahedron of `ℝ³`). -/
theorem volume_cutTet (O X₁ X₂ X₃ : Fin 3 → ℝ) :
    9 * volume (cutTet O X₁ X₂ X₃) = 8 * volume (tetra O X₁ X₂ X₃) := by
  rw [cutTet_eq_image, tetra_eq_image, Set.image_add_left, Set.image_add_left, measure_preimage_add,
    measure_preimage_add, Measure.addHaar_image_linearMap, Measure.addHaar_image_linearMap, mul_left_comm,
    volume_stdCut, mul_left_comm]

end Volume

section FccStar

/-- Signs: `true ↦ 1`, `false ↦ -1`. -/
def sgz (b : Bool) : ℤ := if b then 1 else -1

/-- Index of a corner of the close-packed vertex star: coordinate `m`, signs `s`, kind `o` (`true`: octahedron). -/
abbrev SIdx := Fin 3 × (Fin 3 → Bool) × Bool

/-- Integer coordinates of the cell centre of the corner's tetrahedron (octahedron centre `(±6, 0, 0)`, …; tetrahedron
centre `(±3, ±3, ±3)`). -/
def ZcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if i.2.2 then (if t = i.1 then 6 * sgz (i.2.1 t) else 0) else 3 * sgz (i.2.1 t)
/-- The first neighbouring atom of the corner's tetrahedron, `6 s_m e_m + 6 s_(m+1) e_(m+1)`. -/
def BcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if t = i.1 then 6 * sgz (i.2.1 t) else if t = i.1 + 1 then 6 * sgz (i.2.1 t) else 0
/-- The second neighbouring atom, `6 s_m e_m + 6 s_(m+2) e_(m+2)`. -/
def CcZ (i : SIdx) : Fin 3 → ℤ := fun t =>
  if t = i.1 then 6 * sgz (i.2.1 t) else if t = i.1 + 2 then 6 * sgz (i.2.1 t) else 0

/-- Real points. -/
def toR (p : Fin 3 → ℤ) : Fin 3 → ℝ := fun t => (p t : ℝ)

/-- The corner at the atom `0` of the tetrahedron (atom, cell centre, two neighbouring atoms). -/
def starCorner (i : SIdx) : Set (Fin 3 → ℝ) := cornerAt 0 (toR (ZcZ i)) (toR (BcZ i)) (toR (CcZ i))

/-- The open cone from the atom over the corner. -/
def starCone (i : SIdx) : Set (Fin 3 → ℝ) :=
  {x | ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧ x = a • toR (ZcZ i) + b • toR (BcZ i) + c • toR (CcZ i)}

/-- The three outer points of a corner's tetrahedron. -/
def starPt (i : SIdx) : Fin 3 → Fin 3 → ℤ := ![ZcZ i, BcZ i, CcZ i]

lemma sgz_cast_mul_self (b : Bool) : ((sgz b : ℤ) : ℝ) * (sgz b : ℝ) = 1 := by cases b <;> simp [sgz]

lemma sgz_sq (b : Bool) : ((sgz b : ℤ) : ℝ) ^ 2 = 1 := by cases b <;> simp [sgz]

lemma sgz_cast_abs (b : Bool) : |((sgz b : ℤ) : ℝ)| = 1 := by cases b <;> simp [sgz]

/-- **The 48 corners at an atom cover a neighbourhood of it** (all points with `|x₀| + |x₁| + |x₂| ≤ 2`). -/
theorem fcc_star_cover (x : Fin 3 → ℝ) (hx : |x 0| + |x 1| + |x 2| ≤ 2) : ∃ i : SIdx, x ∈ starCorner i := by
  set s : Fin 3 → Bool := fun t => decide (0 ≤ x t) with hs
  have key : ∀ t, x t = (sgz (s t) : ℝ) * |x t| := by
    intro t; by_cases h : 0 ≤ x t
    · simp [hs, h, sgz, abs_of_nonneg h]
    · simp [hs, h, sgz, abs_of_neg (not_le.mp h)]
  have k0 := key 0; have k1 := key 1; have k2 := key 2
  have a0 := abs_nonneg (x 0); have a1 := abs_nonneg (x 1); have a2 := abs_nonneg (x 2)
  -- the coordinate reaching furthest
  rcases le_total (|x 1|) (|x 0|) with h10 | h01 <;> rcases le_total (|x 2|) (|x 0|) with h20 | h02 <;>
    rcases le_total (|x 2|) (|x 1|) with h21 | h12
  all_goals first
    | (by_cases ho : |x 1| + |x 2| ≤ |x 0|
       · refine ⟨(0, s, true), (|x 0| - |x 1| - |x 2|) / 6, |x 1| / 6, |x 2| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(0, s, false), (|x 1| + |x 2| - |x 0|) / 3, (|x 0| - |x 2|) / 6, (|x 0| - |x 1|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)
    | (by_cases ho : |x 2| + |x 0| ≤ |x 1|
       · refine ⟨(1, s, true), (|x 1| - |x 2| - |x 0|) / 6, |x 2| / 6, |x 0| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(1, s, false), (|x 2| + |x 0| - |x 1|) / 3, (|x 1| - |x 0|) / 6, (|x 1| - |x 2|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)
    | (by_cases ho : |x 0| + |x 1| ≤ |x 2|
       · refine ⟨(2, s, true), (|x 2| - |x 0| - |x 1|) / 6, |x 0| / 6, |x 1| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(2, s, false), (|x 0| + |x 1| - |x 2|) / 3, (|x 2| - |x 1|) / 6, (|x 2| - |x 0|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)

/-- What a point of an open cone tells: its signs, the coordinate reaching furthest, and the kind. -/
lemma starCone_facts (i : SIdx) (x : Fin 3 → ℝ) (h : x ∈ starCone i) :
    (∀ t, 0 < (sgz (i.2.1 t) : ℝ) * x t) ∧
    (∀ t, t ≠ i.1 → (sgz (i.2.1 t) : ℝ) * x t < (sgz (i.2.1 i.1) : ℝ) * x i.1) ∧
    (i.2.2 = true → (sgz (i.2.1 (i.1 + 1)) : ℝ) * x (i.1 + 1) + (sgz (i.2.1 (i.1 + 2)) : ℝ) * x (i.1 + 2) <
      (sgz (i.2.1 i.1) : ℝ) * x i.1) ∧
    (i.2.2 = false → (sgz (i.2.1 i.1) : ℝ) * x i.1 <
      (sgz (i.2.1 (i.1 + 1)) : ℝ) * x (i.1 + 1) + (sgz (i.2.1 (i.1 + 2)) : ℝ) * x (i.1 + 2)) := by
  obtain ⟨m, s, o⟩ := i
  obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h
  refine ⟨fun t => ?_, fun t ht => ?_, fun ho => ?_, fun ho => ?_⟩ <;> (try fin_cases t) <;> fin_cases m <;>
    cases o <;> simp [ZcZ, BcZ, CcZ, toR] at * <;> (try ring_nf) <;> (try simp only [sgz_sq, one_mul, mul_one]) <;>
    linarith

/-- **The open cones of the 48 corners are disjoint**: a point of two of them names the same corner. -/
theorem fcc_star_disjoint (i j : SIdx) (x : Fin 3 → ℝ) (hi : x ∈ starCone i) (hj : x ∈ starCone j) : i = j := by
  obtain ⟨p1, p2, p3, p4⟩ := starCone_facts i x hi
  obtain ⟨r1, r2, r3, r4⟩ := starCone_facts j x hj
  have hs : i.2.1 = j.2.1 := by
    funext t
    have u := p1 t; have v := r1 t
    cases h1 : i.2.1 t <;> cases h2 : j.2.1 t <;> simp_all [sgz] <;> linarith
  obtain ⟨m, s, o⟩ := i
  obtain ⟨m', s', o'⟩ := j
  simp only at hs; subst hs
  have hm : m = m' := by
    by_contra hne
    have u := p2 m' (Ne.symm hne); have v := r2 m hne
    simp only at u v; linarith
  subst hm
  cases o <;> cases o' <;> simp_all <;> linarith

/-! Wall blocks (kernel computation). -/

theorem walls_m0_f_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, false) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, false) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m0_f_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, false) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, false) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m0_f_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, false) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, false) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m0_t_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, true) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, true) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m0_t_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, true) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, true) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m0_t_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((0 : Fin 3)), s, true) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((0 : Fin 3)), s, true) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_f_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, false) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, false) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_f_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, false) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, false) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_f_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, false) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, false) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_t_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, true) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, true) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_t_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, true) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, true) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m1_t_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((1 : Fin 3)), s, true) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((1 : Fin 3)), s, true) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_f_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, false) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, false) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_f_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, false) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, false) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_f_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, false) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, false) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_t_w0 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, true) ((0 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, true) ((0 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_t_w1 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, true) ((1 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, true) ((1 : Fin 3) + 2))).card = 2 := by
  decide +kernel

theorem walls_m2_t_w2 : ∀ s : Fin 3 → Bool,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt (((2 : Fin 3)), s, true) ((2 : Fin 3) + 1) ∧
      starPt j q = starPt (((2 : Fin 3)), s, true) ((2 : Fin 3) + 2))).card = 2 := by
  decide +kernel

/-- **Each inner wall is shared by exactly two corners**: for every corner and every wall through the atom (spanned by two
of its three outer points), exactly two of the 48 corners have both points. Proved by kernel computation in 18 blocks (one per
coordinate `m`, kind `o` and wall `w`), so that no single declaration is large. -/
theorem fcc_star_walls : ∀ i : SIdx, ∀ w : Fin 3,
    (Finset.univ.filter (fun j : SIdx => ∃ p q : Fin 3, p ≠ q ∧ starPt j p = starPt i (w + 1) ∧
      starPt j q = starPt i (w + 2))).card = 2 := by
  rintro ⟨m, s, o⟩ w
  fin_cases m <;> cases o <;> fin_cases w
  exacts [walls_m0_f_w0 s, walls_m0_f_w1 s, walls_m0_f_w2 s, walls_m0_t_w0 s, walls_m0_t_w1 s, walls_m0_t_w2 s, walls_m1_f_w0 s, walls_m1_f_w1 s, walls_m1_f_w2 s, walls_m1_t_w0 s, walls_m1_t_w1 s, walls_m1_t_w2 s, walls_m2_f_w0 s, walls_m2_f_w1 s, walls_m2_f_w2 s, walls_m2_t_w0 s, walls_m2_t_w1 s, walls_m2_t_w2 s]

/-- There are 48 corners. -/
theorem fcc_star_card : Fintype.card SIdx = 48 := by decide

end FccStar

end DictoHeptahedraProof
