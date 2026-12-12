module

public import GoldbergRevisited.HexaLattice

@[expose] public section

/-! Poincare route, coverage form (Goldberg Revisited Part III, decision 1; 12 Dec 2026).

Converse of `lattice_cover`: if finitely many compact pieces, repeated by a lattice, cover space and their volumes add
up to at most the volume of a lattice cell, then any two distinct copies meet in a null set; so `tiling_of_cells`
applies. A Poincare argument then only has to give coverage (from the corner cycles), not disjointness.
With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

/-- if the volumes of countably many sets add up to at most the volume of their union (finite), then any two of them
meet in a null set -/
theorem null_inter_of_tsum_le {α : Type*} [MeasurableSpace α] {μ : Measure α} {ι : Type*} [Countable ι]
    (A : ι → Set α) (hA : ∀ i, NullMeasurableSet (A i) μ) (hfin : μ (⋃ i, A i) ≠ ⊤)
    (hle : ∑' i, μ (A i) ≤ μ (⋃ i, A i)) {i j : ι} (hij : i ≠ j) : μ (A i ∩ A j) = 0 := by
  classical
  set A' : ι → Set α := fun r => if r = j then A j \ A i else A r with hA'
  have hU : (⋃ r, A' r) = ⋃ r, A r := by
    apply Subset.antisymm
    · refine iUnion_subset fun r => ?_
      by_cases hr : r = j
      · simp only [hA', hr, if_true]; exact diff_subset.trans (subset_iUnion A j)
      · simp only [hA', hr, if_false]; exact subset_iUnion A r
    · refine iUnion_subset fun r => ?_
      by_cases hr : r = j
      · subst hr
        intro z hz
        by_cases hzi : z ∈ A i
        · exact mem_iUnion.mpr ⟨i, by simp only [hA', hij, if_false]; exact hzi⟩
        · exact mem_iUnion.mpr ⟨r, by simp only [hA', if_true]; exact ⟨hz, hzi⟩⟩
      · intro z hz; exact mem_iUnion.mpr ⟨r, by simp only [hA', hr, if_false]; exact hz⟩
  set S := ∑' r, (if r = j then 0 else μ (A r)) with hS
  have h1 : ∑' r, μ (A r) = μ (A j) + S := ENNReal.tsum_eq_add_tsum_ite j
  have h2 : ∑' r, μ (A' r) = μ (A j \ A i) + S := by
    rw [ENNReal.tsum_eq_add_tsum_ite j]
    congr 1
    · simp [hA']
    · congr 1; funext r; by_cases hr : r = j <;> simp [hA', hr]
  have h3 : μ (⋃ r, A r) ≤ μ (A j \ A i) + S := by
    rw [← hU, ← h2]; exact measure_iUnion_le A'
  have hSfin : S ≠ ⊤ := by
    intro hS'
    apply hfin
    apply top_le_iff.mp
    calc ⊤ = μ (A j) + S := by rw [hS', add_top]
      _ = ∑' r, μ (A r) := h1.symm
      _ ≤ μ (⋃ r, A r) := hle
  have h4 : μ (A j) ≤ μ (A j \ A i) := by
    have := (h1.symm.le.trans hle).trans h3
    exact (ENNReal.add_le_add_iff_right hSfin).mp this
  have h5 := measure_inter_add_diff₀ (μ := μ) (A j) (hA i)
  have hjfin : μ (A j) ≠ ⊤ := ne_top_of_le_ne_top hfin (measure_mono (subset_iUnion A j))
  have h6 : μ (A j ∩ A i) = 0 := by
    have hd : μ (A j \ A i) ≠ ⊤ := ne_top_of_le_ne_top hjfin (measure_mono diff_subset)
    have : μ (A j ∩ A i) + μ (A j \ A i) ≤ 0 + μ (A j \ A i) := by rw [h5, zero_add]; exact h4
    exact le_antisymm ((ENNReal.add_le_add_iff_right hd).mp this) bot_le
  rw [inter_comm]; exact h6

section LatticeCover

variable {b : Fin 3 → Space} (hb : rdet (b 0) (b 1) (b 2) ≠ 0)
include hb

theorem latR_eq_zero {x : Fin 3 → ℤ} (h : latR b x = 0) : x = 0 := by
  rw [latR_eq_colMap, ← bE_apply hb] at h
  have h1 := (bE hb).injective (h.trans (map_zero _).symm)
  funext r
  have := congrArg (fun z : Space => z r) h1
  simpa using this

/-- **coverage and volume give a tiling**: finitely many compact pieces repeated by a lattice that cover space, with
volumes adding up to at most the cell volume, meet pairwise in null sets -/
theorem lattice_null_of_cover {ι : Type} [Fintype ι] (K : ι → Set Space) (hK : ∀ k, IsCompact (K k))
    (hcov : (⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k) = univ)
    (hvol : ∑ k, volume (K k) ≤ ENNReal.ofReal |rdet (b 0) (b 1) (b 2)|) :
    (∀ k k' (x : Fin 3 → ℤ), ¬ (k = k' ∧ x = 0) → volume (K k ∩ (latR b x +ᵥ K k')) = 0) ∧
      ENNReal.ofReal |rdet (b 0) (b 1) (b 2)| ≤ ∑ k, volume (K k) := by
  have hF : IsAddFundamentalDomain (GBR hb) (ZSpan.fundamentalDomain (bbR hb)) volume :=
    ZSpan.isAddFundamentalDomain' (bbR hb) volume
  set F0 := ZSpan.fundamentalDomain (bbR hb)
  set A : ι × GBR hb → Set Space := fun p => ((p.2 : Space) +ᵥ K p.1) ∩ F0 with hAdef
  have hAm : ∀ p, NullMeasurableSet (A p) volume := fun p =>
    (((hK p.1).isClosed.measurableSet).const_vadd _).nullMeasurableSet.inter hF.nullMeasurableSet
  have hUA : (⋃ p, A p) = F0 := by
    apply Subset.antisymm
    · exact iUnion_subset fun p => inter_subset_right
    · intro z hz
      have hz' : z ∈ ⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k := hcov ▸ mem_univ z
      obtain ⟨k, hk⟩ := mem_iUnion.mp hz'
      obtain ⟨x, hx⟩ := mem_iUnion.mp hk
      exact mem_iUnion.mpr ⟨(k, ⟨latR b x, (mem_GBR hb).mpr ⟨x, rfl⟩⟩), hx, hz⟩
  have hsumA : ∑' p, volume (A p) = ∑ k, volume (K k) := by
    rw [show (∑' p : ι × GBR hb, volume (A p)) = ∑' k, ∑' g : GBR hb, volume (((g : Space) +ᵥ K k) ∩ F0) from
        ENNReal.tsum_prod (f := fun k (g : GBR hb) => volume (((g : Space) +ᵥ K k) ∩ F0)), tsum_fintype]
    congr 1
    funext k
    exact (hF.measure_eq_tsum (K k)).symm
  have hF0 : volume F0 = ENNReal.ofReal |rdet (b 0) (b 1) (b 2)| := volume_F0R hb
  have hfin : volume (⋃ p, A p) ≠ ⊤ := by rw [hUA, hF0]; exact ENNReal.ofReal_ne_top
  have hle : ∑' p, volume (A p) ≤ volume (⋃ p, A p) := by rw [hsumA, hUA, hF0]; exact hvol
  refine ⟨?_, ?_⟩
  · intro k k' x hne
    have hOm : MeasurableSet (K k ∩ (latR b x +ᵥ K k')) :=
      (hK k).isClosed.measurableSet.inter (((hK k').isClosed.measurableSet).const_vadd _)
    rw [hF.measure_eq_tsum (K k ∩ (latR b x +ᵥ K k'))]
    apply ENNReal.tsum_eq_zero.mpr
    intro h
    have hmem : (h : Space) + latR b x ∈ GBR hb := add_mem h.2 ((mem_GBR hb).mpr ⟨x, rfl⟩)
    have hij : ((k, h) : ι × GBR hb) ≠ (k', ⟨(h : Space) + latR b x, hmem⟩) := by
      intro he
      apply hne
      have hk : k = k' := congrArg Prod.fst he
      have hh := congrArg (fun p : ι × GBR hb => (p.2 : Space)) he
      simp only at hh
      exact ⟨hk, latR_eq_zero hb (by simpa using hh.symm)⟩
    apply measure_mono_null _ (null_inter_of_tsum_le A hAm hfin hle hij)
    intro z hz
    simp only [hAdef]
    obtain ⟨hz1, hz2⟩ := hz
    rw [Set.vadd_set_inter] at hz1
    refine ⟨⟨hz1.1, hz2⟩, ⟨?_, hz2⟩⟩
    have := hz1.2
    simp only [Set.mem_vadd_set, vadd_eq_add, AddSubgroup.vadd_def] at this ⊢
    obtain ⟨u, ⟨v, hv, rfl⟩, rfl⟩ := this
    exact ⟨v, hv, by abel⟩
  · rw [← hF0, ← hUA, ← hsumA]
    exact measure_iUnion_le A

/-- **tiling from coverage**: as `tiling_of_cells`, with coverage and the volume bound in place of null overlaps -/
theorem tiling_of_cover {ι : Type} [Fintype ι] {P : Set Space} (hPc : IsCompact P) (hPv : Convex ℝ P)
    (g : ι → Space ≃ᵃⁱ[ℝ] Space) (hcov : (⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ g k '' P) = univ)
    (hvol : ∑ k, volume (g k '' P) ≤ ENNReal.ofReal |rdet (b 0) (b 1) (b 2)|) :
    IsTiling P (fun p : ι × (Fin 3 → ℤ) => (g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR b p.2))) := by
  obtain ⟨hnull, hge⟩ := lattice_null_of_cover hb (fun k => g k '' P) (fun k => hPc.image (g k).continuous) hcov hvol
  exact tiling_of_cells hb hPc hPv g hnull hge

end LatticeCover

section Cones

/-- 2D cross product -/
def cr2 (u v : ℝ × ℝ) : ℝ := u.1 * v.2 - u.2 * v.1

/-- the closed cone spanned by `u` and `v` (the directions turning positively from `u` to `v`, less than `π`) -/
def cone2 (u v : ℝ × ℝ) : Set (ℝ × ℝ) := {d | ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ d = a • u + b • v}

/-- **three cones round a point cover the plane** when their edge directions turn positively, each by less than `π`:
every direction lies in one of the cones -/
theorem cones3_cover {u0 u1 u2 : ℝ × ℝ} (h01 : 0 < cr2 u0 u1) (h12 : 0 < cr2 u1 u2) (h20 : 0 < cr2 u2 u0)
    (d : ℝ × ℝ) : d ∈ cone2 u0 u1 ∨ d ∈ cone2 u1 u2 ∨ d ∈ cone2 u2 u0 := by
  -- Cramer: d = (cr2 d u1 / cr2 u0 u1) u0 + (cr2 u0 d / cr2 u0 u1) u1, and likewise for the other pairs
  have key : ∀ {p q : ℝ × ℝ}, 0 < cr2 p q → d = (cr2 d q / cr2 p q) • p + (cr2 p d / cr2 p q) • q := by
    intro p q hpq
    have hne : cr2 p q ≠ 0 := hpq.ne'
    ext
    · simp only [Prod.smul_fst, Prod.fst_add, smul_eq_mul]
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, eq_div_iff hne]
      simp only [cr2]; ring
    · simp only [Prod.smul_snd, Prod.snd_add, smul_eq_mul]
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, eq_div_iff hne]
      simp only [cr2]; ring
  have cone_of : ∀ {p q : ℝ × ℝ}, 0 < cr2 p q → 0 ≤ cr2 d q → 0 ≤ cr2 p d → d ∈ cone2 p q := by
    intro p q hpq h1 h2
    exact ⟨_, _, div_nonneg h1 hpq.le, div_nonneg h2 hpq.le, key hpq⟩
  -- the signs s_i = cr2 u_i d: d is in cone (u_i, u_{i+1}) when s_i >= 0 and s_{i+1} <= 0
  by_cases a0 : 0 ≤ cr2 u0 d
  · by_cases a1 : 0 ≤ cr2 u1 d
    · by_cases a2 : 0 ≤ cr2 u2 d
      · -- all three >= 0: impossible unless d = 0 (then any cone)
        have hsum : cr2 u1 u2 * cr2 u0 d + cr2 u2 u0 * cr2 u1 d + cr2 u0 u1 * cr2 u2 d = 0 := by
          simp only [cr2]; ring
        have e0 : cr2 u0 d = 0 := by nlinarith [mul_nonneg h12.le a0, mul_nonneg h20.le a1, mul_nonneg h01.le a2]
        have e1 : cr2 u1 d = 0 := by nlinarith [mul_nonneg h12.le a0, mul_nonneg h20.le a1, mul_nonneg h01.le a2]
        left
        exact cone_of h01 (by simp only [cr2] at *; linarith) (le_of_eq e0.symm)
      · right; left
        exact cone_of h12 (by simp only [cr2] at *; linarith) a1
    · left
      exact cone_of h01 (by simp only [cr2] at *; linarith) a0
  · by_cases a2 : 0 ≤ cr2 u2 d
    · right; right
      exact cone_of h20 (by simp only [cr2] at *; linarith) a2
    · by_cases a1 : 0 ≤ cr2 u1 d
      · right; left
        exact cone_of h12 (by simp only [cr2] at *; linarith) a1
      · -- all three < 0: impossible
        exfalso
        have hsum : cr2 u1 u2 * cr2 u0 d + cr2 u2 u0 * cr2 u1 d + cr2 u0 u1 * cr2 u2 d = 0 := by
          simp only [cr2]; ring
        simp only [not_le] at a0 a1 a2
        nlinarith [mul_pos h12 (neg_pos.mpr a0), mul_pos h20 (neg_pos.mpr a1), mul_pos h01 (neg_pos.mpr a2)]

end Cones

section OpenCover

variable {b : Fin 3 → Space} (hb : rdet (b 0) (b 1) (b 2) ≠ 0)
include hb

/-- **open and closed**: a union of lattice translates of finitely many compact pieces in which every point has a
ball round it inside the union is all of space (the union is closed by local finiteness; space is connected) -/
theorem lattice_union_univ_of_open {ι : Type} [Fintype ι] (K : ι → Set Space) (hK : ∀ k, IsCompact (K k))
    (hne : ∃ k, (K k).Nonempty)
    (hopen : ∀ z ∈ (⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k), ∃ ε > 0,
      Metric.ball z ε ⊆ ⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k) :
    (⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k) = univ := by
  set U := ⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ K k with hU
  have hUG : U = ⋃ k, ⋃ g : GBR hb, (g : Space) +ᵥ K k := by
    rw [hU]; ext z; simp only [mem_iUnion]
    constructor
    · rintro ⟨k, x, hz⟩; exact ⟨k, ⟨latR b x, (mem_GBR hb).mpr ⟨x, rfl⟩⟩, hz⟩
    · rintro ⟨k, g, hz⟩
      obtain ⟨x, hx⟩ := (mem_GBR hb).mp g.2
      exact ⟨k, x, by rw [← hx]; exact hz⟩
  have hUc : IsClosed U := by
    rw [hUG]
    exact isClosed_iUnion_of_finite fun k =>
      (GBR_locallyFinite hb (hK k)).isClosed_iUnion fun g => by
        rw [← Set.image_vadd]; exact ((hK k).image (continuous_const.add continuous_id)).isClosed
  have hUo : IsOpen U := Metric.isOpen_iff.mpr hopen
  obtain ⟨k, w, hw⟩ := hne
  have hUne : U.Nonempty := ⟨latR b 0 +ᵥ w, mem_iUnion.mpr ⟨k, mem_iUnion.mpr ⟨0, vadd_mem_vadd_set hw⟩⟩⟩
  exact (isClopen_iff.mp ⟨hUc, hUo⟩).resolve_left hUne.ne_empty

/-- **tiling from local covering**: compact convex copies `g k '' P`, repeated by a lattice, with volumes adding up to
at most the cell volume, in which every point of the union has a ball round it inside the union, form a tiling -/
theorem tiling_of_local_cover {ι : Type} [Fintype ι] [Nonempty ι] {P : Set Space} (hPc : IsCompact P)
    (hPv : Convex ℝ P) (hPne : P.Nonempty) (g : ι → Space ≃ᵃⁱ[ℝ] Space)
    (hopen : ∀ z ∈ (⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ g k '' P), ∃ ε > 0,
      Metric.ball z ε ⊆ ⋃ k, ⋃ x : Fin 3 → ℤ, latR b x +ᵥ g k '' P)
    (hvol : ∑ k, volume (g k '' P) ≤ ENNReal.ofReal |rdet (b 0) (b 1) (b 2)|) :
    IsTiling P (fun p : ι × (Fin 3 → ℤ) => (g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR b p.2))) :=
  tiling_of_cover hb hPc hPv g
    (lattice_union_univ_of_open hb (fun k => g k '' P) (fun k => hPc.image (g k).continuous)
      ⟨Classical.arbitrary ι, hPne.image _⟩ hopen) hvol

end OpenCover

end GoldbergRevisited
