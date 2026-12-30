/-
The Dehn table (DICTO, decision 1a of 21 Dec 2026), the fundamental-domain step: **the tiles of one repeating unit
of a periodic tiling have Dehn invariants adding up to zero.** This discharges the hypothesis `hsum` of
`DehnTable.unit_without_bridges` and `DehnTable.bridges_alphaPart` for periodic tilings of space and for periodic
slabs (the tilings of #106 and the slabs of #47), so the necessity of the bridges stands on the tiling alone.

Set-up. A `Frame` is three normals `n i` and three edge vectors `v j` with `⟪n i, v j⟫ = δᵢⱼ`. Its cell is the
parallelepiped `0 ≤ ⟪n i, x⟫ ≤ 1` spanned by the `v j`; the lattice translations are `tr m = Σ mⱼ vⱼ`, `m ∈ ℤ³`.

* `Frame.dehnSet_cell`: **every parallelepiped has Dehn invariant zero.** Proof: the cell is cut into eight
  translates of the half-size cell, so `D = 8 · D/2 = 4 D`, hence `D = 0` (canon: dissection, motions, scaling).
* `dehn_sum_periodic`: finitely many convex tiles `p k` whose translates by a symmetric set `M ∋ 0` of lattice
  vectors have pairwise disjoint interiors and fill exactly the union of the translated cells: then
  `Σ dehnSet (p k) = 0`. Proof: cut each tile by the cells, move each piece back into the base cell by a
  lattice translation; the moved pieces dissect the cell (the classical scissors congruence of a fundamental
  domain with the cell, by translations).
* `dehn_sum_space` (`M = ℤ³`, the translates fill space) and `dehn_sum_slab` (`M = ℤ² × 0`, the translates fill
  the slab `0 ≤ ⟪n 2, x⟫ ≤ 1`).
* `space_without_bridges`, `slab_without_bridges`, `periodic_bridges_alphaPart`: the necessity theorem and the
  bridge budget of `Bridges.lean` with `hsum` proved.
* Controls: `stdFrame` (the unit cube is a frame), `cell_tiles_space` (the hypotheses are met: the cell alone tiles
  space), and the negative control `tetra_not_periodic` (no copy of the regular tetrahedron tiles space by
  translations of any lattice, so the conclusion is not empty).

Credits: Dehn (1901); the Dehn Canon (DICTO, Palomar PALOMAR-2026-11-20-000003): `dehnSet_dissection`,
`dehnSet_image`, `dehnSet_smul_set`, `IsPoly`, `IsSimilarCopy`, `dehnSet_similarCopy`, `dehnSet_tetra_ne_zero`.
The fundamental-domain argument is classical (Dehn invariant of a space-filling polyhedron vanishes: Debrunner
1980; here only for lattice-periodic tilings). With Claude (Anthropic). No `sorry`.
-/
module

public import DehnTable.Bridges

@[expose] public section

open scoped RealInnerProductSpace Pointwise
open Set Module

namespace DehnTable

open DehnCanon.Library

/-! ### Boxes, translations, frames -/

/-- The box `lo i ≤ ⟪n i, x⟫ ≤ hi i`. -/
def box (n : Fin 3 → R3) (lo hi : Fin 3 → ℝ) : Set R3 := {x | ∀ i, lo i ≤ ⟪n i, x⟫ ∧ ⟪n i, x⟫ ≤ hi i}

/-- Translation by `t`, as a rigid motion. -/
def shift (t : R3) (P : Set R3) : Set R3 := (AffineIsometryEquiv.constVAdd ℝ R3 t) '' P

lemma mem_shift {t x : R3} {P : Set R3} : x ∈ shift t P ↔ x - t ∈ P := by
  simp only [shift, Set.mem_image, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add]
  constructor
  · rintro ⟨y, hy, rfl⟩; simpa using hy
  · intro h; exact ⟨x - t, h, by abel⟩

lemma shift_zero (P : Set R3) : shift 0 P = P := by ext x; simp [mem_shift]

lemma dehnSet_shift (t : R3) (P : Set R3) : dehnSet (shift t P) = dehnSet P := dehnSet_image _ P

lemma isPoly_shift {P : Set R3} (hP : IsPoly P) (t : R3) : IsPoly (shift t P) := hP.image _

lemma shift_box (n : Fin 3 → R3) (t : R3) (lo hi : Fin 3 → ℝ) :
    shift t (box n lo hi) = box n (fun i => lo i + ⟪n i, t⟫) (fun i => hi i + ⟪n i, t⟫) := by
  ext x
  simp only [mem_shift, box, mem_ofPred_eq, inner_sub_right]
  constructor <;> intro h i <;> have := h i <;> constructor <;> linarith [this.1, this.2]

lemma smul_box (n : Fin 3 → R3) {a : ℝ} (ha : 0 < a) (lo hi : Fin 3 → ℝ) :
    a • box n lo hi = box n (fun i => a * lo i) (fun i => a * hi i) := by
  ext x
  rw [Set.mem_smul_set_iff_inv_smul_mem₀ ha.ne']
  simp only [box, mem_ofPred_eq, inner_smul_right]
  have key : ∀ y : ℝ, a * (a⁻¹ * y) = y := fun y => by field_simp
  constructor
  · intro h i
    have := h i
    constructor
    · have := mul_le_mul_of_nonneg_left this.1 ha.le; rwa [key] at this
    · have := mul_le_mul_of_nonneg_left this.2 ha.le; rwa [key] at this
  · intro h i
    have := h i
    have hi : 0 ≤ a⁻¹ := inv_nonneg.2 ha.le
    constructor
    · have := mul_le_mul_of_nonneg_left this.1 hi; rwa [← mul_assoc, inv_mul_cancel₀ ha.ne', one_mul] at this
    · have := mul_le_mul_of_nonneg_left this.2 hi; rwa [← mul_assoc, inv_mul_cancel₀ ha.ne', one_mul] at this

lemma box_eq_sol (n : Fin 3 → R3) (lo hi : Fin 3 → ℝ) :
    box n lo hi = sol (fun p : Fin 3 × Bool => if p.2 then n p.1 else -n p.1)
      (fun p => if p.2 then hi p.1 else -lo p.1) := by
  ext x
  simp only [box, sol, mem_ofPred_eq, Prod.forall, Bool.forall_bool, Bool.false_eq_true, if_false, if_true,
    inner_neg_left]
  constructor
  · intro h i; exact ⟨by linarith [(h i).1], (h i).2⟩
  · intro h i; exact ⟨by linarith [(h i).1], (h i).2⟩

/-- Two sets on the two sides of a plane have disjoint interiors. -/
lemma disjoint_interior_of_sides {A B : Set R3} {c : R3} {d : ℝ} (hc : c ≠ 0) (hA : A ⊆ hsLe c d)
    (hB : B ⊆ hsGe c d) : Disjoint (interior A) (interior B) := by
  rw [Set.disjoint_left]
  intro x hxA hxB
  have hx : A ∩ B ∈ nhds x := by
    rw [← mem_interior_iff_mem_nhds, interior_inter]; exact ⟨hxA, hxB⟩
  have hcont : Continuous fun t : ℝ => x + t • c := by fun_prop
  have h0 : (fun t : ℝ => x + t • c) ⁻¹' (A ∩ B) ∈ nhds (0 : ℝ) := by
    apply hcont.continuousAt.preimage_mem_nhds
    simpa using hx
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.1 h0
  have hm1 : (ε / 2) ∈ Metric.ball (0 : ℝ) ε := by
    rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos (by positivity)]; linarith
  have hm2 : (-(ε / 2)) ∈ Metric.ball (0 : ℝ) ε := by
    rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_neg, abs_of_pos (by positivity)]; linarith
  have h1 : x + (ε / 2) • c ∈ A ∩ B := hball hm1
  have h2 : x + (-(ε / 2)) • c ∈ A ∩ B := hball hm2
  have e1 : ⟪c, x + (ε / 2) • c⟫ ≤ d := hA h1.1
  have e2 : d ≤ ⟪c, x + (-(ε / 2)) • c⟫ := mem_hsGe.1 (hB h2.2)
  rw [inner_add_right, inner_smul_right, real_inner_self_eq_norm_sq] at e1 e2
  have h3 : 0 < ‖c‖ ^ 2 := pow_pos (norm_pos_iff.2 hc) 2
  have h4 := mul_pos (half_pos hε) h3
  linarith

lemma box_disjoint {n : Fin 3 → R3} {lo hi lo' hi' : Fin 3 → ℝ} (i : Fin 3) (hn : n i ≠ 0)
    (h : hi i ≤ lo' i) : Disjoint (interior (box n lo hi)) (interior (box n lo' hi')) :=
  disjoint_interior_of_sides hn (fun _ hx => (hx i).2) (fun _ hx => mem_hsGe.2 (h.trans (hx i).1))

/-- A frame: normals `n i` and edge vectors `v j` with `⟪n i, v j⟫ = δᵢⱼ`. -/
structure Frame where
  n : Fin 3 → R3
  v : Fin 3 → R3
  bi : ∀ i j, ⟪n i, v j⟫ = if i = j then 1 else 0

namespace Frame

variable (F : Frame)

/-- The point with frame coordinates `c`. -/
def vec (c : Fin 3 → ℝ) : R3 := ∑ j, c j • F.v j

/-- The lattice translation with integer coordinates `m`. -/
def tr (m : Fin 3 → ℤ) : R3 := F.vec fun i => (m i : ℝ)

/-- The cell: the parallelepiped spanned by the edge vectors. -/
def cell : Set R3 := box F.n 0 1

/-- The slab of the frame: `0 ≤ ⟪n 2, x⟫ ≤ 1`. -/
def slab : Set R3 := {x | 0 ≤ ⟪F.n 2, x⟫ ∧ ⟪F.n 2, x⟫ ≤ 1}

lemma inner_vec (i : Fin 3) (c : Fin 3 → ℝ) : ⟪F.n i, F.vec c⟫ = c i := by
  simp [vec, inner_sum, real_inner_smul_right, F.bi]

lemma inner_tr (i : Fin 3) (m : Fin 3 → ℤ) : ⟪F.n i, F.tr m⟫ = m i := F.inner_vec i _

lemma tr_zero : F.tr 0 = 0 := by simp [tr, vec]

lemma tr_neg (m : Fin 3 → ℤ) : F.tr (-m) = -F.tr m := by
  simp [tr, vec, Finset.sum_neg_distrib, neg_smul]

lemma n_ne (i : Fin 3) : F.n i ≠ 0 := by
  intro h; have := F.bi i i; simp [h] at this

lemma linInd : LinearIndependent ℝ F.n := by
  rw [Fintype.linearIndependent_iff]
  intro g hg i
  have := congrArg (fun y => ⟪y, F.v i⟫) hg
  simpa [sum_inner, real_inner_smul_left, F.bi] using this

lemma span_top : Submodule.span ℝ (Set.range F.n) = ⊤ :=
  F.linInd.span_eq_top_of_card_eq_finrank (by simp)

lemma eq_zero_of_inner {y : R3} (h : ∀ i, ⟪F.n i, y⟫ = 0) : y = 0 := by
  have hy : y ∈ Submodule.span ℝ (Set.range F.n) := F.span_top ▸ Submodule.mem_top
  obtain ⟨c, hc⟩ := (Submodule.mem_span_range_iff_exists_fun ℝ).1 hy
  have : ⟪y, y⟫ = 0 := by
    calc ⟪y, y⟫ = ⟪∑ i, c i • F.n i, y⟫ := by rw [hc]
      _ = 0 := by simp [sum_inner, real_inner_smul_left, h]
  exact inner_self_eq_zero.1 this

lemma rep (x : R3) : x = F.vec fun i => ⟪F.n i, x⟫ := by
  apply sub_eq_zero.1 (F.eq_zero_of_inner fun i => ?_)
  rw [inner_sub_right, F.inner_vec, sub_self]

lemma isBounded_box (lo hi : Fin 3 → ℝ) : Bornology.IsBounded (box F.n lo hi) := by
  rw [isBounded_iff_forall_norm_le]
  refine ⟨∑ i, (|lo i| + |hi i|) * ‖F.v i‖, fun x hx => ?_⟩
  calc ‖x‖ = ‖F.vec fun i => ⟪F.n i, x⟫‖ := by rw [← F.rep x]
    _ = ‖∑ i, ⟪F.n i, x⟫ • F.v i‖ := rfl
    _ ≤ ∑ i, ‖⟪F.n i, x⟫ • F.v i‖ := norm_sum_le _ _
    _ ≤ _ := Finset.sum_le_sum fun i _ => by
        rw [norm_smul, Real.norm_eq_abs]
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
        have := hx i
        rw [abs_le]
        constructor <;> linarith [neg_abs_le (lo i), le_abs_self (hi i), abs_nonneg (lo i),
          abs_nonneg (hi i), this.1, this.2]

lemma isPoly_box (lo hi : Fin 3 → ℝ) : IsPoly (box F.n lo hi) :=
  ⟨F.isBounded_box lo hi, Fin 3 × Bool, inferInstance, _, _, box_eq_sol _ _ _⟩

lemma isPoly_cell : IsPoly F.cell := F.isPoly_box 0 1

lemma mem_cell0 {y : R3} : y ∈ F.cell ↔ ∀ i, 0 ≤ ⟪F.n i, y⟫ ∧ ⟪F.n i, y⟫ ≤ 1 := by
  simp [cell, box]

lemma shift_cell (m : Fin 3 → ℤ) :
    shift (F.tr m) F.cell = box F.n (fun i => (m i : ℝ)) (fun i => (m i : ℝ) + 1) := by
  rw [cell, shift_box]
  congr 1 <;> funext i <;> simp [F.inner_tr] <;> ring

lemma mem_cell {m : Fin 3 → ℤ} {x : R3} :
    x ∈ shift (F.tr m) F.cell ↔ ∀ i, (m i : ℝ) ≤ ⟪F.n i, x⟫ ∧ ⟪F.n i, x⟫ ≤ (m i : ℝ) + 1 := by
  rw [F.shift_cell]; rfl

lemma cells_disjoint {m m' : Fin 3 → ℤ} (h : m ≠ m') :
    Disjoint (interior (shift (F.tr m) F.cell)) (interior (shift (F.tr m') F.cell)) := by
  rw [F.shift_cell, F.shift_cell]
  obtain ⟨i, hi⟩ := Function.ne_iff.1 h
  rcases lt_or_gt_of_ne hi with hlt | hlt
  · have h1 : m i + 1 ≤ m' i := Int.add_one_le_iff.mpr hlt
    exact box_disjoint i (F.n_ne i) (by exact_mod_cast h1)
  · have h1 : m' i + 1 ≤ m i := Int.add_one_le_iff.mpr hlt
    exact (box_disjoint i (F.n_ne i) (by exact_mod_cast h1)).symm

lemma mem_cell_floor (x : R3) : x ∈ shift (F.tr fun i => ⌊⟪F.n i, x⟫⌋) F.cell := by
  rw [F.mem_cell]; intro i; exact ⟨Int.floor_le _, (Int.lt_floor_add_one _).le⟩

/-! ### Every parallelepiped has Dehn invariant zero -/

/-- Lower corner coordinates of the eight half cells. -/
noncomputable def halfLo (ε : Fin 3 → Bool) (i : Fin 3) : ℝ := if ε i then 1 / 2 else 0

/-- The eight half cells. -/
def halfPiece (ε : Fin 3 → Bool) : Set R3 := box F.n (halfLo ε) (fun i => halfLo ε i + 1 / 2)

lemma halfLo_cases (ε : Fin 3 → Bool) (i : Fin 3) :
    (ε i = true ∧ halfLo ε i = 1 / 2) ∨ (ε i = false ∧ halfLo ε i = 0) := by
  unfold halfLo; cases ε i <;> simp

/-- **The Dehn invariant of every parallelepiped is zero.** -/
theorem dehnSet_cell : dehnSet F.cell = 0 := by
  classical
  have hhalf : box F.n 0 (fun _ => 1 / 2) = (1 / 2 : ℝ) • F.cell := by
    rw [cell, smul_box _ (by norm_num)]; congr 1 <;> funext i <;> simp
  have hpc : ∀ ε, F.halfPiece ε = shift (F.vec (halfLo ε)) (box F.n 0 (fun _ => 1 / 2)) := by
    intro ε; rw [shift_box, halfPiece]; congr 1 <;> funext i <;> simp [F.inner_vec, add_comm]
  have hU : (⋃ ε, F.halfPiece ε) = F.cell := by
    ext x
    simp only [mem_iUnion, halfPiece, box, mem_ofPred_eq, F.mem_cell0]
    constructor
    · rintro ⟨ε, h⟩ i
      have := h i
      rcases halfLo_cases ε i with ⟨-, e⟩ | ⟨-, e⟩ <;> rw [e] at this <;>
        constructor <;> linarith [this.1, this.2]
    · intro h
      refine ⟨fun i => decide (1 / 2 ≤ ⟪F.n i, x⟫), fun i => ?_⟩
      by_cases hc : (1 / 2 : ℝ) ≤ ⟪F.n i, x⟫
      · have e : halfLo (fun i => decide (1 / 2 ≤ ⟪F.n i, x⟫)) i = 1 / 2 := if_pos (decide_eq_true hc)
        rw [e]; constructor <;> linarith [(h i).2]
      · have e : halfLo (fun i => decide (1 / 2 ≤ ⟪F.n i, x⟫)) i = 0 :=
          if_neg fun h => hc (of_decide_eq_true h)
        rw [e]; constructor <;> linarith [(h i).1]
  have hD : Pairwise fun ε ε' => Disjoint (interior (F.halfPiece ε)) (interior (F.halfPiece ε')) := by
    intro ε ε' hne
    obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
    unfold halfPiece
    rcases halfLo_cases ε i with ⟨h1, e1⟩ | ⟨h1, e1⟩ <;> rcases halfLo_cases ε' i with ⟨h2, e2⟩ | ⟨h2, e2⟩
    · exact absurd (h1.trans h2.symm) hi
    · exact (box_disjoint i (F.n_ne i) (by rw [e1, e2]; norm_num)).symm
    · exact box_disjoint i (F.n_ne i) (by rw [e1, e2]; norm_num)
    · exact absurd (h1.trans h2.symm) hi
  have hdis : dehnSet F.cell = ∑ ε, dehnSet (F.halfPiece ε) :=
    dehnSet_dissection F.isPoly_cell (fun ε => F.isPoly_box _ _) hU hD
  have hval : ∀ ε, dehnSet (F.halfPiece ε) = (1 / 2 : ℝ) • dehnSet F.cell := by
    intro ε
    rw [hpc ε, dehnSet_shift, hhalf, dehnSet_smul_set (by norm_num)]
  rw [Finset.sum_congr rfl (fun ε _ => hval ε), Finset.sum_const, Finset.card_univ] at hdis
  have hc : Fintype.card (Fin 3 → Bool) = 8 := by simp
  rw [hc, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul] at hdis
  norm_num at hdis
  -- hdis : dehnSet F.cell = 4 • dehnSet F.cell
  have h3 : (3 : ℝ) • dehnSet F.cell = 0 := by
    calc (3 : ℝ) • dehnSet F.cell = (4 : ℝ) • dehnSet F.cell - dehnSet F.cell := by
          rw [show (4 : ℝ) = 3 + 1 by norm_num, add_smul, one_smul, add_sub_cancel_right]
      _ = 0 := by rw [← hdis, sub_self]
  calc dehnSet F.cell = (1 / 3 : ℝ) • ((3 : ℝ) • dehnSet F.cell) := by rw [smul_smul]; norm_num
    _ = 0 := by rw [h3, smul_zero]

end Frame

/-! ### The fundamental-domain step -/

/-- **One repeating unit of a periodic tiling has Dehn sum zero.** Finitely many convex tiles `p k`; their
translates by the lattice vectors `tr m`, `m ∈ M` (`M` contains `0` and is closed under negation), have pairwise
disjoint interiors and fill exactly the union of the translated cells. Then `Σ dehnSet (p k) = 0`. -/
theorem dehn_sum_periodic (F : Frame) (M : Set (Fin 3 → ℤ)) (h0 : 0 ∈ M) (hneg : ∀ m ∈ M, -m ∈ M)
    {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', m ∈ M → m' ∈ M → (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m ∈ M, shift (F.tr m) (p k)) = ⋃ m ∈ M, shift (F.tr m) F.cell) :
    ∑ k, dehnSet (p k) = 0 := by
  classical
  -- a bound for the frame coordinates of all tiles
  obtain ⟨K, hK⟩ : ∃ K : ℝ, ∀ k, ∀ x ∈ p k, ∀ i, |⟪F.n i, x⟫| ≤ K := by
    have hb : Bornology.IsBounded (⋃ k, p k) := Bornology.isBounded_iUnion.2 fun k => (hp k).1
    obtain ⟨R, hR⟩ := isBounded_iff_forall_norm_le.1 hb
    refine ⟨∑ j, ‖F.n j‖ * max R 0, fun k x hx i => ?_⟩
    calc |⟪F.n i, x⟫| ≤ ‖F.n i‖ * ‖x‖ := abs_real_inner_le_norm _ _
      _ ≤ ‖F.n i‖ * max R 0 :=
          mul_le_mul_of_nonneg_left ((hR x (mem_iUnion.2 ⟨k, hx⟩)).trans (le_max_left _ _)) (norm_nonneg _)
      _ ≤ ∑ j, ‖F.n j‖ * max R 0 :=
          Finset.single_le_sum (f := fun j => ‖F.n j‖ * max R 0)
            (fun j _ => mul_nonneg (norm_nonneg _) (le_max_right _ _)) (Finset.mem_univ i)
  set G : Finset (Fin 3 → ℤ) := (Fintype.piFinset fun _ : Fin 3 => Finset.Icc (-(⌈K⌉ + 1)) (⌈K⌉ + 1)).filter
    (· ∈ M) with hGdef
  have hGM : ∀ m ∈ G, m ∈ M := fun m hm => by rw [hGdef] at hm; exact (Finset.mem_filter.1 hm).2
  have hG : ∀ m ∈ M, (∀ i, |(m i : ℝ)| ≤ K + 1) → m ∈ G := by
    intro m hm hb
    rw [hGdef]
    refine Finset.mem_filter.2 ⟨Fintype.mem_piFinset.2 fun i => Finset.mem_Icc.2 ?_, hm⟩
    have h1 := abs_le.1 (hb i)
    have h2 := Int.le_ceil K
    constructor
    · have : ((-(⌈K⌉ + 1) : ℤ) : ℝ) ≤ m i := by push_cast; linarith [h1.1]
      exact_mod_cast this
    · have : (m i : ℝ) ≤ ((⌈K⌉ + 1 : ℤ) : ℝ) := by push_cast; linarith [h1.2]
      exact_mod_cast this
  -- every point of a tile lies in a cell of `G`
  have hA : ∀ k, ∀ x ∈ p k, ∃ m ∈ G, x ∈ shift (F.tr m) F.cell := by
    intro k x hx
    have : x ∈ ⋃ k, ⋃ m ∈ M, shift (F.tr m) (p k) :=
      mem_iUnion.2 ⟨k, mem_iUnion₂.2 ⟨0, h0, by rw [F.tr_zero, shift_zero]; exact hx⟩⟩
    rw [hcov] at this
    obtain ⟨m, hm, hxm⟩ := mem_iUnion₂.1 this
    refine ⟨m, hG m hm fun i => ?_, hxm⟩
    have h1 := (F.mem_cell.1 hxm) i
    have h2 := abs_le.1 (hK k x hx i)
    rw [abs_le]; constructor <;> linarith [h1.1, h1.2, h2.1, h2.2]
  -- every point of the cell lies in a tile moved back by a vector of `G`
  have hB : ∀ y ∈ F.cell, ∃ k, ∃ m ∈ G, y ∈ shift (F.tr (-m)) (p k) := by
    intro y hy
    have : y ∈ ⋃ m ∈ M, shift (F.tr m) F.cell :=
      mem_iUnion₂.2 ⟨0, h0, by rw [F.tr_zero, shift_zero]; exact hy⟩
    rw [← hcov] at this
    obtain ⟨k, hk⟩ := mem_iUnion.1 this
    obtain ⟨m, hm, hym⟩ := mem_iUnion₂.1 hk
    refine ⟨k, -m, hG (-m) (hneg m hm) fun i => ?_, by rwa [neg_neg]⟩
    have h1 := (F.mem_cell0.1 hy) i
    have h2 := abs_le.1 (hK k _ (mem_shift.1 hym) i)
    rw [inner_sub_right, F.inner_tr] at h2
    simp only [Pi.neg_apply, Int.cast_neg, abs_neg]
    rw [abs_le]; constructor <;> linarith [h1.1, h1.2, h2.1, h2.2]
  -- each tile is cut by the cells, and each piece moved back into the base cell
  have hstep : ∀ k, dehnSet (p k) = ∑ m ∈ G, dehnSet (shift (F.tr (-m)) (p k) ∩ F.cell) := by
    intro k
    have hd := dehnSet_dissection (κ := G) (hp k)
      (p := fun m : G => p k ∩ shift (F.tr m) F.cell)
      (fun m => (hp k).inter (isPoly_shift F.isPoly_cell _))
      (by
        ext x; simp only [mem_iUnion, mem_inter_iff]
        constructor
        · rintro ⟨m, hx, -⟩; exact hx
        · intro hx; obtain ⟨m, hm, hxm⟩ := hA k x hx; exact ⟨⟨m, hm⟩, hx, hxm⟩)
      (by
        intro a b hab
        exact (F.cells_disjoint (fun h => hab (Subtype.ext h))).mono
          (interior_mono inter_subset_right) (interior_mono inter_subset_right))
    rw [hd, ← Finset.sum_coe_sort G]
    refine Finset.sum_congr rfl fun m _ => ?_
    rw [← dehnSet_shift (F.tr (-(m : Fin 3 → ℤ)))]
    congr 1
    ext x
    simp only [mem_shift, mem_inter_iff, F.tr_neg, sub_neg_eq_add, add_sub_cancel_right]
  -- the moved pieces dissect the cell
  have hcell := dehnSet_dissection (κ := κ × G) F.isPoly_cell
    (p := fun q : κ × G => shift (F.tr (-(q.2 : Fin 3 → ℤ))) (p q.1) ∩ F.cell)
    (fun q => (isPoly_shift (hp q.1) _).inter F.isPoly_cell)
    (by
      ext y; simp only [mem_iUnion, mem_inter_iff, Prod.exists]
      constructor
      · rintro ⟨k, m, -, hy⟩; exact hy
      · intro hy; obtain ⟨k, m, hm, hym⟩ := hB y hy; exact ⟨k, ⟨m, hm⟩, hym, hy⟩)
    (by
      rintro ⟨k, m⟩ ⟨k', m'⟩ hne
      refine (hdisj k k' _ _ (hneg _ (hGM _ m.2)) (hneg _ (hGM _ m'.2)) ?_).mono
        (interior_mono inter_subset_left) (interior_mono inter_subset_left)
      intro h
      apply hne
      simp only [Prod.mk.injEq, neg_inj] at h
      exact Prod.ext h.1 (Subtype.ext h.2))
  rw [Fintype.sum_prod_type] at hcell
  calc ∑ k, dehnSet (p k)
      = ∑ k, ∑ m : G, dehnSet (shift (F.tr (-(m : Fin 3 → ℤ))) (p k) ∩ F.cell) :=
        Finset.sum_congr rfl fun k _ => (hstep k).trans (Finset.sum_coe_sort G _).symm
    _ = dehnSet F.cell := hcell.symm
    _ = 0 := F.dehnSet_cell

/-- **Periodic tilings of space.** Finitely many convex tiles whose lattice translates have pairwise disjoint
interiors and fill space: their Dehn invariants add up to zero. -/
theorem dehn_sum_space (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m, shift (F.tr m) (p k)) = univ) :
    ∑ k, dehnSet (p k) = 0 := by
  refine dehn_sum_periodic F univ (mem_univ _) (fun _ _ => mem_univ _) p hp
    (fun k k' m m' _ _ h => hdisj k k' m m' h) ?_
  simp only [mem_univ, iUnion_true]
  rw [hcov]
  symm
  apply eq_univ_of_forall
  intro x
  exact mem_iUnion.2 ⟨_, F.mem_cell_floor x⟩

/-- The cells with third coordinate `0` fill the slab. -/
lemma Frame.slab_eq (F : Frame) : (⋃ m ∈ {m : Fin 3 → ℤ | m 2 = 0}, shift (F.tr m) F.cell) = F.slab := by
  ext x
  simp only [mem_iUnion, F.mem_cell, Frame.slab, mem_ofPred_eq, exists_prop]
  constructor
  · rintro ⟨m, hm, h⟩
    have := h 2
    rw [hm] at this
    simpa using this
  · rintro ⟨h1, h2⟩
    refine ⟨fun i => if i = 2 then 0 else ⌊⟪F.n i, x⟫⌋, by simp, fun i => ?_⟩
    by_cases hi : i = 2
    · subst hi; simpa using ⟨h1, h2⟩
    · simp only [hi, ite_false]; exact ⟨Int.floor_le _, (Int.lt_floor_add_one _).le⟩

/-- **Periodic slabs.** Finitely many convex tiles whose translates by the plane lattice `ℤ v₀ + ℤ v₁` have
pairwise disjoint interiors and fill exactly the slab `0 ≤ ⟪n 2, x⟫ ≤ 1` (a slab with flat faces, periodic
along its planes): their Dehn invariants add up to zero. -/
theorem dehn_sum_slab (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', m 2 = 0 → m' 2 = 0 → (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m ∈ {m : Fin 3 → ℤ | m 2 = 0}, shift (F.tr m) (p k)) = F.slab) :
    ∑ k, dehnSet (p k) = 0 :=
  dehn_sum_periodic F {m | m 2 = 0} (by simp) (fun m hm => by simpa using hm) p hp
    (fun k k' m m' hm hm' h => hdisj k k' m m' hm hm' h) (by rw [hcov, F.slab_eq])

/-! ### The necessity of the bridges, with `hsum` proved -/

/-- The tile condition of the necessity theorem. -/
def PlatonicOrZero (Q : Set R3) : Prop :=
  IsSimilarCopy dodSet Q ∨ IsSimilarCopy icoSet Q ∨ IsSimilarCopy tetraSet Q ∨ IsSimilarCopy octSet Q ∨
    dehnSet Q = 0

/-- **No periodic tiling of space by Platonic solids and zero pieces contains a dodecahedron or an
icosahedron**: the repeating unit of every periodic tiling (#106) needs bridges. -/
theorem space_without_bridges (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m, shift (F.tr m) (p k)) = univ) (hP : ∀ k, PlatonicOrZero (p k)) :
    ∀ k, ¬ IsSimilarCopy dodSet (p k) ∧ ¬ IsSimilarCopy icoSet (p k) := fun k =>
  unit_without_bridges Finset.univ p (fun i _ => hP i) (dehn_sum_space F p hp hdisj hcov) k (Finset.mem_univ k)

/-- **No periodic slab of Platonic solids and zero pieces contains a dodecahedron or an icosahedron**: every
slab of #47 with a dodecahedron or an icosahedron needs bridges. -/
theorem slab_without_bridges (F : Frame) {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', m 2 = 0 → m' 2 = 0 → (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m ∈ {m : Fin 3 → ℤ | m 2 = 0}, shift (F.tr m) (p k)) = F.slab)
    (hP : ∀ k, PlatonicOrZero (p k)) :
    ∀ k, ¬ IsSimilarCopy dodSet (p k) ∧ ¬ IsSimilarCopy icoSet (p k) := fun k =>
  unit_without_bridges Finset.univ p (fun i _ => hP i) (dehn_sum_slab F p hp hdisj hcov) k (Finset.mem_univ k)

open Classical in
/-- **The bridge budget of a periodic tiling or slab.** In the repeating unit of any periodic tiling (any `M`,
in particular space or slab) that contains a dodecahedron or an icosahedron, the other tiles carry a strictly
positive `wordAlpha` reading. -/
theorem periodic_bridges_alphaPart (F : Frame) (M : Set (Fin 3 → ℤ)) (h0 : 0 ∈ M) (hneg : ∀ m ∈ M, -m ∈ M)
    {κ : Type} [Fintype κ] (p : κ → Set R3) (hp : ∀ k, IsPoly (p k))
    (hdisj : ∀ k k' m m', m ∈ M → m' ∈ M → (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) (p k))) (interior (shift (F.tr m') (p k'))))
    (hcov : (⋃ k, ⋃ m ∈ M, shift (F.tr m) (p k)) = ⋃ m ∈ M, shift (F.tr m) F.cell)
    (j : κ) (hDI : IsSimilarCopy dodSet (p j) ∨ IsSimilarCopy icoSet (p j)) :
    0 < alphaPart (∑ i ∈ Finset.univ.filter (fun i => ¬ (IsSimilarCopy dodSet (p i) ∨
      IsSimilarCopy icoSet (p i))), dehnSet (p i)) :=
  bridges_alphaPart Finset.univ p (dehn_sum_periodic F M h0 hneg p hp hdisj hcov) j (Finset.mem_univ j) hDI

/-! ### Controls -/

/-- The unit cube frame. -/
noncomputable def stdFrame : Frame where
  n := fun i => EuclideanSpace.single i 1
  v := fun i => EuclideanSpace.single i 1
  bi := fun i j => by
    simp [EuclideanSpace.inner_single_left]

/-- Positive control: the hypotheses of `dehn_sum_space` are met (the cell alone tiles space). -/
theorem cell_tiles_space (F : Frame) :
    (∀ (k k' : Unit) (m m' : Fin 3 → ℤ), (k, m) ≠ (k', m') →
      Disjoint (interior (shift (F.tr m) F.cell)) (interior (shift (F.tr m') F.cell))) ∧
    (⋃ (_ : Unit), ⋃ m, shift (F.tr m) F.cell) = univ := by
  refine ⟨fun k k' m m' h => F.cells_disjoint fun hm => h (by rw [hm]), ?_⟩
  exact eq_univ_of_forall fun x => mem_iUnion.2 ⟨(), mem_iUnion.2 ⟨_, F.mem_cell_floor x⟩⟩

/-- Negative control (the conclusion has content): no similar copy of the regular tetrahedron tiles space by the
translations of a lattice. -/
theorem tetra_not_periodic (F : Frame) (T : Set R3) (hT : IsSimilarCopy tetraSet T) :
    ¬ ((∀ m m' : Fin 3 → ℤ, m ≠ m' →
        Disjoint (interior (shift (F.tr m) T)) (interior (shift (F.tr m') T))) ∧
      (⋃ m, shift (F.tr m) T) = univ) := by
  rintro ⟨hd, hc⟩
  have hs := dehn_sum_space F (κ := Unit) (fun _ => T) (fun _ => isPoly_tetra.similarCopy hT)
    (fun k k' m m' h => hd m m' fun hm => h (by rw [hm]))
    (by rw [iUnion_const]; exact hc)
  simp only [Finset.univ_unique, Finset.sum_singleton] at hs
  obtain ⟨a, ha, e⟩ := dehnSet_similarCopy hT
  rw [e] at hs
  apply dehnSet_tetra_ne_zero
  calc dehnSet tetraSet = a⁻¹ • (a • dehnSet tetraSet) := by rw [smul_smul, inv_mul_cancel₀ ha.ne', one_smul]
    _ = 0 := by rw [hs, smul_zero]

end DehnTable
