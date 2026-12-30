/-
The heptahedra of the deltahedra: the Dehn invariant of the triaugmented triangular prism J51 (30 Dec 2026).

J51 is the right triangular prism with equal edges with a square pyramid with equal edges (half a regular octahedron)
on each of its three square faces. Here, with edge √2:

* `F`: the frame with edges `v₁, v₂` (60° apart) and `v₃` (perpendicular to both), all of length √2, and the dual
  normals `n₁ = (2v₁ − v₂)/3`, `n₂ = (2v₂ − v₁)/3`, `n₃ = v₃/2`. `prism`: the triangular prism with corners
  `0, v₁, v₂` and `v₃, v₁ + v₃, v₂ + v₃`, the half of the parallelepiped of `F` cut by the plane `λ₁ + λ₂ = 1` through
  its centre. `dehnSet_prism`: its Dehn invariant is zero (`DehnTable.Frame.dehnSet_centralHalf`: every half of a
  parallelepiped cut through its centre).
* `H`: the upper half of the regular octahedron `octSet` of the Dehn Canon (corners ±eᵢ, edge √2), a square pyramid
  with equal edges. `dehnSet_H`: half the octahedron's invariant (the point reflection in `0` carries the upper half
  onto the lower one).
* `pyrA`, `pyrB`, `pyrC`: `H` moved by isometries `place …` onto the three square faces of the prism, apex outward
  (`pyrA_corners`, `pyrB_corners`, `pyrC_corners`: the four base corners go to the four corners of the face).
* `J51 = prism ∪ pyrA ∪ pyrB ∪ pyrC`. The four pieces have pairwise disjoint interiors (each pair is separated by a
  plane). `dehnLocal_J51`: by the Dehn Canon's union theorem `dehnLocal_iUnion` (paper #113: the invariant read from
  a finite union of convex polytopes with disjoint interiors is the sum of theirs), the Dehn invariant of J51 is
  `0 + 3 · D(octahedron)/2 = −(3/2) D(tetraSet)`, that is `−3` times the Dehn invariant of the regular tetrahedron
  with the same edge √2 (`dehnLocal_J51_tetra`); not zero (`dehnLocal_J51_ne_zero`), and not zero for every similar
  copy, any size and any position (`J51_copy_ne_zero`).

Uses DICTO's Dehn Canon (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003; `Dehn11Union`, `Dehn7Octa`,
`Dehn4Similar`), DICTO's Dehn table module `DehnTable.Heptahedra` (`dehnSet_centralHalf`) and #126's `step_of_interior`
(module `DictoHeptahedra.Tiling`). With Claude (Anthropic).
-/
import DehnCanon.Dehn11Union
import DehnCanon.Dehn7Octa
import DehnTable.Heptahedra
import DictoHeptahedra.Tiling

open scoped RealInnerProductSpace Pointwise
open Set Module DehnCanon.Library

namespace DeltaHepta.TriPrism

/-! ### Three vectors and their inner products -/

noncomputable def v1 : R3 := !₂[√2, 0, 0]
noncomputable def v2 : R3 := !₂[√2 / 2, √6 / 2, 0]
noncomputable def v3 : R3 := !₂[0, 0, √2]

lemma s2 : √2 * √2 = 2 := Real.mul_self_sqrt (by norm_num)
lemma s6 : √6 * √6 = 6 := Real.mul_self_sqrt (by norm_num)

lemma g11 : ⟪v1, v1⟫ = 2 := by rw [v1, inner3]; simp
lemma g12 : ⟪v1, v2⟫ = 1 := by rw [v1, inner3]; simp [v2]; nlinarith [s2]
lemma g13 : ⟪v1, v3⟫ = 0 := by rw [v1, inner3]; simp [v3]
lemma g22 : ⟪v2, v2⟫ = 2 := by rw [v2, inner3]; simp; nlinarith [s2, s6]
lemma g23 : ⟪v2, v3⟫ = 0 := by rw [v2, inner3]; simp [v3]
lemma g33 : ⟪v3, v3⟫ = 2 := by rw [v3, inner3]; simp
lemma g21 : ⟪v2, v1⟫ = 1 := by rw [real_inner_comm]; exact g12
lemma g31 : ⟪v3, v1⟫ = 0 := by rw [real_inner_comm]; exact g13
lemma g32 : ⟪v3, v2⟫ = 0 := by rw [real_inner_comm]; exact g23

/-- The vector `a v₁ + b v₂ + c v₃`. -/
noncomputable def vc (a b c : ℝ) : R3 := a • v1 + b • v2 + c • v3

lemma inner_vc (a b c a' b' c' : ℝ) :
    ⟪vc a b c, vc a' b' c'⟫ = 2 * a * a' + a * b' + b * a' + 2 * b * b' + 2 * c * c' := by
  simp only [vc, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
    g11, g12, g13, g21, g22, g23, g31, g32, g33]
  ring

/-- `κ = √(3/2)`, the factor that makes the face normals unit vectors. -/
noncomputable def κ : ℝ := √6 / 2

lemma κ_pos : 0 < κ := by unfold κ; positivity
lemma κκ : κ * κ = 3 / 2 := by unfold κ; nlinarith [s6]

/-! ### The prism: half of a parallelepiped cut through its centre -/

/-- The frame: edges `v₁, v₂, v₃`, dual normals `n₁, n₂, n₃`. -/
noncomputable def F : DehnTable.Frame where
  n := ![vc (2 / 3) (-1 / 3) 0, vc (-1 / 3) (2 / 3) 0, vc 0 0 (1 / 2)]
  v := ![vc 1 0 0, vc 0 1 0, vc 0 0 1]
  bi := by
    intro i j
    fin_cases i <;> fin_cases j <;> simp [inner_vc] <;> norm_num

lemma Fn0 : F.n 0 = vc (2 / 3) (-1 / 3) 0 := rfl
lemma Fn1 : F.n 1 = vc (-1 / 3) (2 / 3) 0 := rfl

/-- **The right triangular prism with equal edges √2**: corners `0, v₁, v₂, v₃, v₁ + v₃, v₂ + v₃`. -/
noncomputable def prism : Set R3 := F.cell ∩ hsLe (F.n 0 + F.n 1) ⟪F.n 0 + F.n 1, F.ctr⟫

lemma n01_ne : F.n 0 + F.n 1 ≠ 0 := by
  intro h
  have := congrArg (fun y => ⟪y, F.v 0⟫) h
  simp [inner_add_left, F.bi] at this

/-- **The prism has Dehn invariant zero.** -/
theorem dehnSet_prism : dehnSet prism = 0 := F.dehnSet_centralHalf _ n01_ne

lemma isPoly_prism : IsPoly prism := F.isPoly_cell.inter_hsLe _ _

lemma mem_prism {x : R3} (hx : x ∈ prism) :
    0 ≤ ⟪F.n 0, x⟫ ∧ 0 ≤ ⟪F.n 1, x⟫ ∧ ⟪F.n 0, x⟫ + ⟪F.n 1, x⟫ ≤ 1 := by
  obtain ⟨hc, hl⟩ := hx
  rw [F.mem_cell0] at hc
  have hl' : ⟪F.n 0 + F.n 1, x⟫ ≤ ⟪F.n 0 + F.n 1, F.ctr⟫ := hl
  rw [inner_add_left, inner_add_left, F.inner_ctr, F.inner_ctr] at hl'
  exact ⟨(hc 0).1, (hc 1).1, by linarith⟩

/-! ### The half octahedron -/

noncomputable def e3 : R3 := !₂[0, 0, 1]

/-- The upper half of the regular octahedron `octSet` (corners ±eᵢ): a square pyramid with all edges √2. -/
noncomputable def H : Set R3 := octSet ∩ hsGe e3 0

lemma isPoly_H : IsPoly H := isPoly_oct.inter_hsGe _ _

lemma e3_ne : e3 ≠ 0 := by
  intro h
  have := congrArg (fun y : R3 => y 2) h
  simp [e3] at this

lemma octN_rev : ∀ j : Fin 8, octN (Fin.rev j) = -octN j := by
  intro j
  fin_cases j <;> ext k <;> fin_cases k <;> simp [octN]

lemma neg_mem_oct {y : R3} (hy : y ∈ octSet) : -y ∈ octSet := by
  intro j
  have h := hy (Fin.rev j)
  have hb : octB (Fin.rev j) = octB j := by fin_cases j <;> rfl
  rw [octN_rev, hb, inner_neg_left] at h
  rw [inner_neg_right]; exact h

/-- **The half octahedron has half the octahedron's Dehn invariant.** -/
theorem dehnSet_H : dehnSet H = (1 / 2 : ℝ) • dehnSet octSet := by
  set ρ := AffineIsometryEquiv.pointReflection ℝ (0 : R3) with hρ
  have hρx : ∀ x, ρ x = -x := by
    intro x; rw [hρ, AffineIsometryEquiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add]; abel
  have himg : ρ '' H = octSet ∩ hsLe e3 0 := by
    ext y
    simp only [Set.mem_image, mem_inter_iff, H, hρx]
    constructor
    · rintro ⟨x, ⟨hx, hxg⟩, rfl⟩
      refine ⟨neg_mem_oct hx, ?_⟩
      have h' : ⟪-e3, x⟫ ≤ -0 := hxg
      show ⟪e3, -x⟫ ≤ 0
      rw [inner_neg_right]; rw [inner_neg_left] at h'; linarith
    · rintro ⟨hy, hyl⟩
      refine ⟨-y, ⟨neg_mem_oct hy, ?_⟩, neg_neg y⟩
      have h' : ⟪e3, y⟫ ≤ 0 := hyl
      show ⟪-e3, -y⟫ ≤ -0
      rw [inner_neg_left, inner_neg_right]; linarith
  have hcut := dehnSet_cut isPoly_oct e3 0 e3_ne
  rw [← himg, dehnSet_image] at hcut
  have hH : octSet ∩ hsGe e3 0 = H := rfl
  rw [hcut, hH, ← two_smul ℝ (dehnSet H), smul_smul]; norm_num

lemma mem_H {y : R3} (hy : y ∈ H) : 0 ≤ y 2 ∧ y 0 + y 1 + y 2 ≤ 1 ∧ -y 0 - y 1 + y 2 ≤ 1 := by
  obtain ⟨ho, hg⟩ := hy
  have h0 : ⟪(!₂[1, 1, 1] : R3), y⟫ ≤ 1 := ho 0
  have h6 : ⟪(!₂[(-1), (-1), 1] : R3), y⟫ ≤ 1 := ho 6
  have hz : ⟪-e3, y⟫ ≤ -0 := hg
  rw [inner3] at h0 h6
  rw [inner_neg_left, e3, inner3] at hz
  refine ⟨by linarith, by linarith, by linarith⟩

/-! ### Placing the half octahedron: an isometry sending the coordinate axes to an orthonormal triple -/

/-- Three orthonormal vectors. -/
def ON (w0 w1 w2 : R3) : Prop :=
  ⟪w0, w0⟫ = 1 ∧ ⟪w1, w1⟫ = 1 ∧ ⟪w2, w2⟫ = 1 ∧ ⟪w0, w1⟫ = 0 ∧ ⟪w0, w2⟫ = 0 ∧ ⟪w1, w2⟫ = 0

/-- `y ↦ y₀ w₀ + y₁ w₁ + y₂ w₂`. -/
noncomputable def plin (w0 w1 w2 : R3) : R3 →ₗ[ℝ] R3 where
  toFun y := y 0 • w0 + y 1 • w1 + y 2 • w2
  map_add' y z := by simp only [PiLp.add_apply]; module
  map_smul' c y := by simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply]; module

lemma plin_apply (w0 w1 w2 y : R3) : plin w0 w1 w2 y = y 0 • w0 + y 1 • w1 + y 2 • w2 := rfl

lemma plin_inner {w0 w1 w2 : R3} (h : ON w0 w1 w2) (y z : R3) :
    ⟪plin w0 w1 w2 y, plin w0 w1 w2 z⟫ = ⟪y, z⟫ := by
  obtain ⟨h00, h11, h22, h01, h02, h12⟩ := h
  have h10 : ⟪w1, w0⟫ = 0 := by rw [real_inner_comm]; exact h01
  have h20 : ⟪w2, w0⟫ = 0 := by rw [real_inner_comm]; exact h02
  have h21 : ⟪w2, w1⟫ = 0 := by rw [real_inner_comm]; exact h12
  simp only [plin_apply, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
    h00, h11, h22, h01, h02, h12, h10, h20, h21]
  rw [inner3']; ring

lemma plin_inj {w0 w1 w2 : R3} (h : ON w0 w1 w2) : Function.Injective (plin w0 w1 w2) := by
  intro y z hyz
  have h0 : plin w0 w1 w2 (y - z) = 0 := by rw [map_sub, hyz, sub_self]
  have h1 : ⟪y - z, y - z⟫ = 0 := by rw [← plin_inner h, h0, inner_zero_left]
  exact sub_eq_zero.1 (inner_self_eq_zero.1 h1)

/-- The isometry `y ↦ f + y₀ w₀ + y₁ w₁ + y₂ w₂`. -/
noncomputable def place (f w0 w1 w2 : R3) (h : ON w0 w1 w2) : R3 ≃ᵃⁱ[ℝ] R3 :=
  ((LinearEquiv.ofInjectiveEndo (plin w0 w1 w2) (plin_inj h)).isometryOfInner
    (fun y z => plin_inner h y z)).toAffineIsometryEquiv.trans (AffineIsometryEquiv.constVAdd ℝ R3 f)

lemma place_apply (f w0 w1 w2 : R3) (h : ON w0 w1 w2) (y : R3) :
    place f w0 w1 w2 h y = f + (y 0 • w0 + y 1 • w1 + y 2 • w2) := rfl

lemma inner_place (f w0 w1 w2 : R3) (h : ON w0 w1 w2) (c y : R3) :
    ⟪c, place f w0 w1 w2 h y⟫ = ⟪c, f⟫ + y 0 * ⟪c, w0⟫ + y 1 * ⟪c, w1⟫ + y 2 * ⟪c, w2⟫ := by
  rw [place_apply, inner_add_right, inner_add_right, inner_add_right, real_inner_smul_right,
    real_inner_smul_right, real_inner_smul_right]; ring

/-! ### The three pyramids -/

lemma onA : ON (vc (1 / 2) 0 (1 / 2)) (vc (1 / 2) 0 (-1 / 2)) (vc (κ / 3) (-2 * κ / 3) 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> rw [inner_vc] <;> nlinarith [κκ]
lemma onB : ON (vc 0 (1 / 2) (1 / 2)) (vc 0 (1 / 2) (-1 / 2)) (vc (-2 * κ / 3) (κ / 3) 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> rw [inner_vc] <;> nlinarith [κκ]
lemma onC : ON (vc (-1 / 2) (1 / 2) (1 / 2)) (vc (-1 / 2) (1 / 2) (-1 / 2)) (vc (κ / 3) (κ / 3) 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> rw [inner_vc] <;> nlinarith [κκ]

/-- The isometries placing `H` on the faces `λ₂ = 0` (A), `λ₁ = 0` (B) and `λ₁ + λ₂ = 1` (C) of the prism. -/
noncomputable def gA : R3 ≃ᵃⁱ[ℝ] R3 := place (vc (1 / 2) 0 (1 / 2)) _ _ _ onA
noncomputable def gB : R3 ≃ᵃⁱ[ℝ] R3 := place (vc 0 (1 / 2) (1 / 2)) _ _ _ onB
noncomputable def gC : R3 ≃ᵃⁱ[ℝ] R3 := place (vc (1 / 2) (1 / 2) (1 / 2)) _ _ _ onC

noncomputable def pyrA : Set R3 := gA '' H
noncomputable def pyrB : Set R3 := gB '' H
noncomputable def pyrC : Set R3 := gC '' H

/-- The base corners (±1, 0, 0), (0, ±1, 0) of `H` go to the corners `v₁ + v₃, 0, v₁, v₃` of face A. -/
lemma pyrA_corners : gA !₂[1, 0, 0] = vc 1 0 1 ∧ gA !₂[-1, 0, 0] = vc 0 0 0 ∧
    gA !₂[0, 1, 0] = vc 1 0 0 ∧ gA !₂[0, -1, 0] = vc 0 0 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [gA, place_apply] <;> simp [vc] <;> module

/-- The base corners of `H` go to the corners `v₂ + v₃, 0, v₂, v₃` of face B. -/
lemma pyrB_corners : gB !₂[1, 0, 0] = vc 0 1 1 ∧ gB !₂[-1, 0, 0] = vc 0 0 0 ∧
    gB !₂[0, 1, 0] = vc 0 1 0 ∧ gB !₂[0, -1, 0] = vc 0 0 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [gB, place_apply] <;> simp [vc] <;> module

/-- The base corners of `H` go to the corners `v₂ + v₃, v₁, v₂, v₁ + v₃` of face C. -/
lemma pyrC_corners : gC !₂[1, 0, 0] = vc 0 1 1 ∧ gC !₂[-1, 0, 0] = vc 1 0 0 ∧
    gC !₂[0, 1, 0] = vc 0 1 0 ∧ gC !₂[0, -1, 0] = vc 1 0 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [gC, place_apply] <;> simp [vc] <;> module

/-! ### Disjoint interiors -/

lemma disj {A B : Set R3} (c : R3) (r : ℝ) (hc : 0 < ⟪c, c⟫) (hA : ∀ x ∈ A, ⟪c, x⟫ ≤ r)
    (hB : ∀ x ∈ B, r ≤ ⟪c, x⟫) : Disjoint (interior A) (interior B) := by
  rw [Set.disjoint_left]
  intro x hxA hxB
  obtain ⟨ε, hε, hy⟩ := DictoHeptahedraProof.step_of_interior hxA c
  have h1 := hA _ hy
  have h2 := hB _ (interior_subset hxB)
  rw [inner_add_right, real_inner_smul_right] at h1
  nlinarith [mul_pos hε hc]

lemma d_PA : Disjoint (interior prism) (interior pyrA) := by
  refine disj ((-1 : ℝ) • F.n 1) 0 ?_ ?_ ?_
  · rw [Fn1, real_inner_smul_left, real_inner_smul_right, inner_vc]; norm_num
  · intro x hx; obtain ⟨_, h1, _⟩ := mem_prism hx; rw [real_inner_smul_left]; linarith
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, -, -⟩ := mem_H hy
    rw [gA, inner_place, Fn1]
    simp only [real_inner_smul_left, inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

lemma d_PB : Disjoint (interior prism) (interior pyrB) := by
  refine disj ((-1 : ℝ) • F.n 0) 0 ?_ ?_ ?_
  · rw [Fn0, real_inner_smul_left, real_inner_smul_right, inner_vc]; norm_num
  · intro x hx; obtain ⟨h0, _, _⟩ := mem_prism hx; rw [real_inner_smul_left]; linarith
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, -, -⟩ := mem_H hy
    rw [gB, inner_place, Fn0]
    simp only [real_inner_smul_left, inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

lemma d_PC : Disjoint (interior prism) (interior pyrC) := by
  refine disj (F.n 0 + F.n 1) 1 ?_ ?_ ?_
  · rw [Fn0, Fn1, inner_add_left, inner_add_right, inner_add_right, inner_vc, inner_vc, inner_vc, inner_vc]
    norm_num
  · intro x hx; obtain ⟨_, _, h⟩ := mem_prism hx; rw [inner_add_left]; exact h
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, -, -⟩ := mem_H hy
    rw [gC, inner_place, Fn0, Fn1]
    simp only [inner_add_left, inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

lemma d_AB : Disjoint (interior pyrA) (interior pyrB) := by
  refine (disj (vc 1 (-1) 0) 0 ?_ ?_ ?_).symm
  · rw [inner_vc]; norm_num
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gB, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gA, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

lemma d_AC : Disjoint (interior pyrA) (interior pyrC) := by
  refine disj (vc 0 1 0) 1 ?_ ?_ ?_
  · rw [inner_vc]; norm_num
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gA, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gC, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

lemma d_BC : Disjoint (interior pyrB) (interior pyrC) := by
  refine disj (vc 1 0 0) 1 ?_ ?_ ?_
  · rw [inner_vc]; norm_num
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gB, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]
  · rintro x ⟨y, hy, rfl⟩
    obtain ⟨h2, h0, h6⟩ := mem_H hy
    rw [gC, inner_place]; simp only [inner_vc]
    nlinarith [mul_nonneg h2 κ_pos.le]

/-! ### The triaugmented triangular prism -/

/-- The four pieces. -/
noncomputable def piece : Fin 4 → Set R3 := ![prism, pyrA, pyrB, pyrC]

/-- **The triaugmented triangular prism J51** (edge √2): the prism with the three pyramids on its square faces. -/
noncomputable def J51 : Set R3 := ⋃ k, piece k

lemma isPoly_piece : ∀ k, IsPoly (piece k) := by
  intro k
  fin_cases k
  · exact isPoly_prism
  · exact isPoly_H.image gA
  · exact isPoly_H.image gB
  · exact isPoly_H.image gC

lemma piece_disj : Pairwise fun i j => Disjoint (interior (piece i)) (interior (piece j)) := by
  intro i j hij
  fin_cases i <;> fin_cases j <;> first
    | exact absurd rfl hij
    | exact d_PA | exact d_PB | exact d_PC | exact d_AB | exact d_AC | exact d_BC
    | exact d_PA.symm | exact d_PB.symm | exact d_PC.symm | exact d_AB.symm | exact d_AC.symm
    | exact d_BC.symm

/-- **The Dehn invariant of J51 is 3/2 that of the regular octahedron of the same edge.** -/
theorem dehnLocal_J51 : dehnLocal J51 = (3 / 2 : ℝ) • dehnSet octSet := by
  rw [J51, dehnLocal_iUnion isPoly_piece piece_disj, Fin.sum_univ_four]
  have e0 : piece 0 = prism := rfl
  have e1 : piece 1 = pyrA := rfl
  have e2 : piece 2 = pyrB := rfl
  have e3' : piece 3 = pyrC := rfl
  rw [e0, e1, e2, e3', dehnSet_prism, pyrA, pyrB, pyrC, dehnSet_image, dehnSet_image, dehnSet_image, dehnSet_H]
  module

/-- The octahedron of edge √2 has minus the Dehn invariant of the regular tetrahedron `tetraSet` (edge 2√2). -/
theorem dehnSet_oct_tetra : dehnSet octSet = -dehnSet tetraSet := by
  rw [dehnSet_oct, dehnSet_tetra]
  unfold tetrahedron
  rw [dehn_const, List.sum_replicate, nsmul_eq_mul]
  unfold edgeTerm
  rw [← TensorProduct.neg_tmul]
  congr 1
  push_cast; ring

/-- **J51 has −3 times the Dehn invariant of the regular tetrahedron with the same edge √2** (`(1/2) • tetraSet`). -/
theorem dehnLocal_J51_tetra : dehnLocal J51 = (-3 : ℝ) • dehnSet ((1 / 2 : ℝ) • tetraSet) := by
  rw [dehnLocal_J51, dehnSet_oct_tetra, dehnSet_smul_set (by norm_num : (0 : ℝ) < 1 / 2)]
  module

/-- **The Dehn invariant of the triaugmented triangular prism is not zero.** -/
theorem dehnLocal_J51_ne_zero : dehnLocal J51 ≠ 0 := by
  rw [dehnLocal_J51]; exact smul_ne_zero (by norm_num) dehnSet_oct_ne_zero

/-- Any size, any position: the image of J51 scaled by `a > 0` and moved by an isometry `g` has the Dehn invariant
of J51 times `a`. -/
theorem dehnLocal_J51_copy {a : ℝ} (ha : 0 < a) (g : R3 ≃ᵃⁱ[ℝ] R3) :
    dehnLocal (g '' (a • J51)) = a • dehnLocal J51 := by
  have hU : g '' (a • J51) = ⋃ k, g '' (a • piece k) := by
    rw [J51, Set.smul_set_iUnion, Set.image_iUnion]
  have hp : ∀ k, IsPoly (g '' (a • piece k)) := fun k => ((isPoly_piece k).smul_set ha).image g
  have hint : ∀ S : Set R3, interior (g '' (a • S)) = g '' ((fun x => a • x) '' interior S) := by
    intro S
    rw [← AffineIsometryEquiv.coe_toHomeomorph, ← g.toHomeomorph.image_interior, interior_smul₀ ha.ne',
      Set.image_smul]
  have hd : Pairwise fun i j => Disjoint (interior (g '' (a • piece i))) (interior (g '' (a • piece j))) := by
    intro i j hij
    rw [hint, hint]
    exact (Set.disjoint_image_iff g.injective).2
      ((Set.disjoint_image_iff (smul_right_injective R3 ha.ne')).2 (piece_disj hij))
  rw [hU, dehnLocal_iUnion hp hd, J51, dehnLocal_iUnion isPoly_piece piece_disj, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [dehnSet_image, dehnSet_smul_set ha]

/-- **No similar copy of J51 (any size, any position) has Dehn invariant zero.** -/
theorem J51_copy_ne_zero {a : ℝ} (ha : 0 < a) (g : R3 ≃ᵃⁱ[ℝ] R3) : dehnLocal (g '' (a • J51)) ≠ 0 := by
  rw [dehnLocal_J51_copy ha g]; exact smul_ne_zero ha.ne' dehnLocal_J51_ne_zero

end DeltaHepta.TriPrism
