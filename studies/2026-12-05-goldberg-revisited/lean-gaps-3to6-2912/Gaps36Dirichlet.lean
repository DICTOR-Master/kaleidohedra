import GoldbergRevisited.HeptaHalf
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the Dirichlet regions of a group orbit tile space

Parts V and VI of *Goldberg's Space-Fillers Revisited* use the statement (Part V, proof of Theorem 1, argument (c)):
"the Dirichlet regions of the points of one orbit of a space group cover space, have disjoint interiors, and are carried
onto one another by the group; so the region of one point fills space". This module proves it once, for every family of
isometries that is closed under composition and inverses (a group of isometries), acts on the point `p` with trivial
stabiliser, and has a locally finite, relatively dense orbit of `p`.

* `dirichletCell g p`: the points at least as near to `p` as to every `g i p`.
* `dirichlet_isTiling`: the copies `g i '' dirichletCell g p` are a tiling of space in the strict sense of the entries
  (`IsTiling`: convex body, countably many copies, cover, disjoint interiors, locally finite).
* `dirichlet_fillsSpace`.
* `dirichletCell_image_of_symm`: an isometry fixing `p` and permuting the orbit maps the region onto itself.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- the **Dirichlet region** of `p` among the points `g i p` -/
def dirichletCell {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space) : Set Space :=
  {x | ∀ i, dist x p ≤ dist x (g i p)}

/-- nearer to `p` than to `q` is a closed half-space -/
theorem dist_le_dist_iff_inner (x p q : Space) :
    dist x p ≤ dist x q ↔ inner ℝ (q - p) x ≤ (‖q‖ ^ 2 - ‖p‖ ^ 2) / 2 := by
  rw [dist_eq_norm, dist_eq_norm]
  have h1 : ‖x - p‖ ≤ ‖x - q‖ ↔ ‖x - p‖ ^ 2 ≤ ‖x - q‖ ^ 2 :=
    (pow_le_pow_iff_left₀ (norm_nonneg _) (norm_nonneg _) (by norm_num)).symm
  rw [h1, norm_sub_sq_real, norm_sub_sq_real, inner_sub_left, real_inner_comm x q, real_inner_comm x p]
  constructor <;> intro h <;> linarith

theorem dirichletCell_isClosed {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space) : IsClosed (dirichletCell g p) := by
  have : dirichletCell g p = ⋂ i, {x | dist x p ≤ dist x (g i p)} := by ext x; simp [dirichletCell]
  rw [this]
  exact isClosed_iInter fun i => isClosed_le (by fun_prop) (by fun_prop)

theorem dirichletCell_convex {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space) : Convex ℝ (dirichletCell g p) := by
  have : dirichletCell g p = ⋂ i, {x | inner ℝ (g i p - p) x ≤ (‖g i p‖ ^ 2 - ‖p‖ ^ 2) / 2} := by
    ext x; simp only [dirichletCell, mem_ofPred_eq, mem_iInter]
    exact forall_congr' fun i => dist_le_dist_iff_inner x p (g i p)
  rw [this]
  exact convex_iInter fun i => convex_halfSpace_le (f := fun z => inner ℝ (g i p - p) z)
    ⟨fun x y => inner_add_right _ _ _, fun r x => real_inner_smul_right _ _ _⟩ _

/-- a point of the image `g i '' D` is at least as near to `g i p` as to every orbit point -/
theorem dirichlet_image_near {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space)
    (hmul : ∀ i j, ∃ k, ∀ z, g i (g j z) = g k z) (hinv : ∀ i, ∃ k, ∀ z, g i (g k z) = z)
    (i j : ι) {y : Space} (hy : y ∈ g i '' dirichletCell g p) : dist y (g i p) ≤ dist y (g j p) := by
  obtain ⟨y', hy', rfl⟩ := hy
  obtain ⟨i', hi'⟩ := hinv i
  obtain ⟨k, hk⟩ := hmul i' j
  have e : g j p = g i (g k p) := by rw [← hk, hi']
  rw [e, (g i).dist_map, (g i).dist_map]
  exact hy' k

/-- **the Dirichlet regions of a group orbit tile space.** `g` is a family of isometries closed under composition
(`hmul`) and containing inverses (`hinv`); `p` has trivial stabiliser (`hinj`); the orbit of `p` is locally finite
(`hfin`) and every point of space is within `R` of it (`hdense`). Then the copies `g i '' dirichletCell g p` tile space. -/
theorem dirichlet_isTiling {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space)
    (hmul : ∀ i j, ∃ k, ∀ z, g i (g j z) = g k z) (hinv : ∀ i, ∃ k, ∀ z, g i (g k z) = z)
    (hinj : ∀ i j, g i p = g j p → i = j)
    (hfin : ∀ B : Set Space, Bornology.IsBounded B → {i | g i p ∈ B}.Finite)
    (R : ℝ) (hdense : ∀ x, ∃ i, dist x (g i p) ≤ R) :
    IsTiling (dirichletCell g p) g := by
  have hbound : ∀ x ∈ dirichletCell g p, dist x p ≤ R := by
    intro x hx; obtain ⟨i, hi⟩ := hdense x; exact (hx i).trans hi
  refine ⟨⟨?_, dirichletCell_convex g p, ?_⟩, ?_, ?_, ?_, ?_⟩
  · -- compact
    refine Metric.isCompact_of_isClosed_isBounded (dirichletCell_isClosed g p) ?_
    exact (Metric.isBounded_closedBall (x := p) (r := R)).subset fun x hx => Metric.mem_closedBall.2 (hbound x hx)
  · -- non-empty interior: a ball about `p`
    have hF : ((fun i => g i p) '' {i | g i p ∈ Metric.closedBall p 1}).Finite :=
      (hfin _ Metric.isBounded_closedBall).image _
    have hS : IsClosed (((fun i => g i p) '' {i | g i p ∈ Metric.closedBall p 1}) \ {p}) :=
      (hF.subset sdiff_subset).isClosed
    have hp : p ∈ (((fun i => g i p) '' {i | g i p ∈ Metric.closedBall p 1}) \ {p})ᶜ := by simp
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 hS.isOpen_compl p hp
    have hfar : ∀ i, g i p ≠ p → min ε 1 ≤ dist p (g i p) := by
      intro i hne
      by_contra hlt
      push Not at hlt
      have h1 : dist p (g i p) < ε := lt_of_lt_of_le hlt (min_le_left _ _)
      have h2 : dist p (g i p) < 1 := lt_of_lt_of_le hlt (min_le_right _ _)
      have hin : g i p ∈ Metric.ball p ε := by rw [Metric.mem_ball, dist_comm]; exact h1
      have hmem : g i p ∈ ((fun i => g i p) '' {i | g i p ∈ Metric.closedBall p 1}) \ {p} :=
        ⟨⟨i, by simp only [mem_ofPred_eq, Metric.mem_closedBall]; rw [dist_comm]; exact h2.le, rfl⟩, by simpa using hne⟩
      exact hball hin hmem
    have hm : 0 < min ε 1 := lt_min hε one_pos
    refine ⟨p, mem_interior.2 ⟨Metric.ball p (min ε 1 / 2), ?_, Metric.isOpen_ball, Metric.mem_ball_self (by linarith)⟩⟩
    intro x hx i
    rw [Metric.mem_ball] at hx
    by_cases hne : g i p = p
    · rw [hne]
    · have := hfar i hne
      have tri : dist p (g i p) ≤ dist p x + dist x (g i p) := dist_triangle _ _ _
      rw [dist_comm p x] at tri
      linarith
  · -- countably many copies
    have hc : (univ : Set ι) = ⋃ n : ℕ, {i | g i p ∈ Metric.closedBall (0 : Space) n} := by
      ext i; simp only [mem_univ, mem_iUnion, mem_ofPred_eq, Metric.mem_closedBall, true_iff]
      exact exists_nat_ge _
    rw [← Set.countable_univ_iff, hc]
    exact Set.countable_iUnion fun n => (hfin _ Metric.isBounded_closedBall).countable
  · -- cover
    rw [eq_univ_iff_forall]
    intro x
    obtain ⟨i₁, hi₁⟩ := hdense x
    have hfinx : {i | g i p ∈ Metric.closedBall x R}.Finite := hfin _ Metric.isBounded_closedBall
    have hne : {i | g i p ∈ Metric.closedBall x R}.Nonempty :=
      ⟨i₁, by simp only [mem_ofPred_eq, Metric.mem_closedBall]; rw [dist_comm]; exact hi₁⟩
    obtain ⟨i₀, hi₀, hmin⟩ := hfinx.exists_minimalFor (fun i => dist x (g i p)) _ hne
    have hi₀R : dist x (g i₀ p) ≤ R := by
      have := hi₀; simp only [mem_ofPred_eq, Metric.mem_closedBall] at this; rwa [dist_comm] at this
    have hall : ∀ j, dist x (g i₀ p) ≤ dist x (g j p) := by
      intro j
      by_cases hj : dist x (g j p) ≤ R
      · have hjm : j ∈ {i | g i p ∈ Metric.closedBall x R} := by
          simp only [mem_ofPred_eq, Metric.mem_closedBall]; rw [dist_comm]; exact hj
        rcases le_total (dist x (g i₀ p)) (dist x (g j p)) with h | h
        · exact h
        · exact hmin hjm h
      · push Not at hj; linarith
    refine mem_iUnion.2 ⟨i₀, (g i₀).symm x, ?_, by simp⟩
    intro j
    obtain ⟨k, hk⟩ := hmul i₀ j
    have e1 : dist ((g i₀).symm x) p = dist x (g i₀ p) := by
      rw [← (g i₀).dist_map]; simp
    have e2 : dist ((g i₀).symm x) (g j p) = dist x (g k p) := by
      rw [← (g i₀).dist_map, hk]; simp
    rw [e1, e2]; exact hall k
  · -- disjoint interiors
    intro i j hij
    show Disjoint _ _
    rw [Set.disjoint_left]
    intro x hxi hxj
    have hab : g i p ≠ g j p := fun h => hij (hinj i j h)
    have hU : IsOpen (interior (g i '' dirichletCell g p) ∩ interior (g j '' dirichletCell g p)) :=
      isOpen_interior.inter isOpen_interior
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 hU x ⟨hxi, hxj⟩
    have heq : ∀ y ∈ Metric.ball x ε, inner ℝ (g j p - g i p) y = (‖g j p‖ ^ 2 - ‖g i p‖ ^ 2) / 2 := by
      intro y hy
      obtain ⟨h1, h2⟩ := hball hy
      have a1 := (dist_le_dist_iff_inner y (g i p) (g j p)).1
        (dirichlet_image_near g p hmul hinv i j (interior_subset h1))
      have a2 := (dist_le_dist_iff_inner y (g j p) (g i p)).1
        (dirichlet_image_near g p hmul hinv j i (interior_subset h2))
      have : inner ℝ (g i p - g j p) y = -inner ℝ (g j p - g i p) y := by
        rw [← inner_neg_left, neg_sub]
      rw [this] at a2
      linarith
    set v : Space := g j p - g i p with hv
    have hv0 : v ≠ 0 := sub_ne_zero.2 (Ne.symm hab)
    have hnv : 0 < ‖v‖ := norm_pos_iff.2 hv0
    have hy : x + (ε / (2 * ‖v‖)) • v ∈ Metric.ball x ε := by
      rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs,
        abs_of_pos (by positivity)]
      field_simp
      linarith
    have e1 := heq x (Metric.mem_ball_self hε)
    have e2 := heq _ hy
    rw [inner_add_right, real_inner_smul_right, e1, real_inner_self_eq_norm_sq] at e2
    have : 0 < ε / (2 * ‖v‖) * ‖v‖ ^ 2 := by positivity
    linarith
  · -- locally finite
    intro B hB
    obtain ⟨r, hr⟩ := hB.subset_closedBall (0 : Space)
    refine (hfin _ (Metric.isBounded_closedBall (x := (0 : Space)) (r := r + R))).subset ?_
    rintro i ⟨y, ⟨y', hy', rfl⟩, hyB⟩
    simp only [mem_ofPred_eq, Metric.mem_closedBall]
    have h1 : dist (g i y') 0 ≤ r := Metric.mem_closedBall.1 (hr hyB)
    have h2 : dist (g i p) (g i y') ≤ R := by rw [(g i).dist_map, dist_comm]; exact hbound y' hy'
    linarith [dist_triangle (g i p) (g i y') 0]

/-- **the Dirichlet region of a point of a group orbit fills space** -/
theorem dirichlet_fillsSpace {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space)
    (hmul : ∀ i j, ∃ k, ∀ z, g i (g j z) = g k z) (hinv : ∀ i, ∃ k, ∀ z, g i (g k z) = z)
    (hinj : ∀ i j, g i p = g j p → i = j)
    (hfin : ∀ B : Set Space, Bornology.IsBounded B → {i | g i p ∈ B}.Finite)
    (R : ℝ) (hdense : ∀ x, ∃ i, dist x (g i p) ≤ R) :
    FillsSpace (dirichletCell g p) :=
  ⟨ι, g, dirichlet_isTiling g p hmul hinv hinj hfin R hdense⟩

/-- an involutive isometry that fixes `p` and permutes the orbit maps the Dirichlet region onto itself -/
theorem dirichletCell_image_of_symm {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) (p : Space) (σ : Space ≃ᵃⁱ[ℝ] Space)
    (hσσ : ∀ z, σ (σ z) = z) (hσp : σ p = p) (hσo : ∀ i, ∃ j, σ (g i p) = g j p) :
    σ '' dirichletCell g p = dirichletCell g p := by
  have hsub : σ '' dirichletCell g p ⊆ dirichletCell g p := by
    rintro _ ⟨x, hx, rfl⟩ i
    obtain ⟨j, hj⟩ := hσo i
    have e1 : dist (σ x) p = dist x p := by conv_lhs => rw [← hσp]; exact σ.dist_map x p
    have e2 : dist (σ x) (g i p) = dist x (g j p) := by
      rw [← hj, ← σ.dist_map (σ x) (g i p), hσσ]
    rw [e1, e2]; exact hx j
  refine Subset.antisymm hsub fun x hx => ⟨σ x, hsub ⟨x, hx, rfl⟩, hσσ x⟩

end GoldbergRevisited
