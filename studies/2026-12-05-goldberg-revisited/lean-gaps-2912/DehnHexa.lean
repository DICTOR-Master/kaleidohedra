module

public import GoldbergRevisited.DehnPenta
public import GoldbergRevisited.DehnHexaCerts
public import GoldbergRevisited.HexaProp6

@[expose] public section

/-!
# The Dehn invariant of Goldberg's hexahedra is zero (paper #134, Proposition 6)

For the pieces whose tiling of space is given by a checked rational certificate (`Cert`), or by the image of one
under a linear map commuting with the linear parts of its motions, the Dehn invariant (`DehnCanon.Library.dehnSet`)
is zero by `Cert.dehnSet_piece` and `Cert.dehnSet_conj` (module `DehnPeriodic`: a convex polytope with a
lattice-periodic tiling has Dehn invariant zero). That the piece is a convex polytope in the sense of the DehnCanon
library (a bounded intersection of finitely many half-spaces) comes from a kernel-checked half-space certificate
(`PCert`, module `DehnHexaCerts`) and `PCert.S_eq`.

Stated here: 6-I, 6-III-1, 6-III-0, 6-IV-1, 6-IV-0, 6-X, 6-XVIII, 6-XIX at the representatives of the paper's Table;
6-VI, 6-IX, 6-XIII, 6-XVI, 6-XX (single solids); and every member of 6-II-0, 6-VII, 6-XV, 6-XVII, 6-XX-0 and
6-XXI (6-XV and 6-XVII as convex halves of 5-XII and 6-XVI, `isPoly_of_split2`).
-/

namespace GoldbergRevisited

open Set
open scoped RealInnerProductSpace
open DehnCanon.Library (dehnSet IsPoly sol dehnSet_image)

/-! ## From a half-space certificate to a convex polytope -/

/-- the hull of a checked half-space certificate is a convex polytope of the DehnCanon library -/
theorem PCert.isPoly (c : PCert) (h : c.check = true) : IsPoly (hullL c.rc) := by
  refine ⟨((cornerSet_finite c.rc).isCompact_convexHull (𝕜 := ℝ)).isBounded, Fin c.nF, inferInstance,
    fun j => WithLp.toLp 2 (c.a j), fun j => c.b j + DictoNesting.dot3 (c.a j) (rv c.o), ?_⟩
  rw [← c.S_eq h]
  ext z
  rw [PCert.mem_S_iff]
  simp only [sol, mem_ofPred_eq]
  refine forall_congr' fun j => ?_
  rw [inner3]
  simp only [PCert.sh, DictoNesting.dot3, Pi.sub_apply]
  constructor <;> intro hh <;> linarith

/-- the two lists have the same members (a kernel-friendly test) -/
def sameQ (l₁ l₂ : List Q3) : Bool := (l₁.all fun u => l₂.any (eqQ u)) && (l₂.all fun u => l₁.any (eqQ u))

theorem hullL_congr {l₁ l₂ : List Q3} (h : sameQ l₁ l₂ = true) : hullL l₁ = hullL l₂ := by
  simp only [sameQ, Bool.and_eq_true, List.all_eq_true, List.any_eq_true] at h
  unfold hullL
  congr 1
  ext z
  simp only [cornerSet, mem_ofPred_eq]
  constructor
  · rintro ⟨v, hv, rfl⟩
    obtain ⟨w, hw, e⟩ := h.1 v hv
    exact ⟨w, hw, by rw [eq_of_eqQ e]⟩
  · rintro ⟨v, hv, rfl⟩
    obtain ⟨w, hw, e⟩ := h.2 v hv
    exact ⟨w, hw, by rw [eq_of_eqQ e]⟩

/-- the piece of a tiling certificate is a convex polytope, given a half-space certificate with the same corners -/
theorem Cert.isPoly_piece (c : Cert) (pc : PCert) (hpc : pc.check = true) (hm : sameQ c.corners pc.rc = true) :
    IsPoly c.piece := by
  rw [Cert.piece, hullL_congr hm]
  exact pc.isPoly hpc

/-- **the piece of a checked tiling certificate with a checked half-space certificate has Dehn invariant zero** -/
theorem Cert.dehnSet_piece' (c : Cert) (h : c.check = true) (pc : PCert) (hpc : pc.check = true)
    (hm : sameQ c.corners pc.rc = true) : dehnSet c.piece = 0 :=
  Cert.dehnSet_piece h (c.isPoly_piece pc hpc hm)

/-- the same for the image of the piece under a linear equivalence commuting with the linear parts of the motions -/
theorem Cert.dehnSet_conj' (c : Cert) (h : c.check = true) (pc : PCert) (hpc : pc.check = true)
    (hm : sameQ c.corners pc.rc = true) (L : Space ≃L[ℝ] Space)
    (hcomm : ∀ k z, (c.mot k).linR (L z) = L ((c.mot k).linR z)) : dehnSet (L '' c.piece) = 0 :=
  Cert.dehnSet_conj h L hcomm (isPoly_linear_image L (c.isPoly_piece pc hpc hm))

/-! ## The chiral representatives -/

theorem goldberg6I_dehnSet : dehnSet (goldberg6I 4 5 3 1 2 1 1 3) = 0 :=
  d6ICert_piece ▸ d6ICert.dehnSet_piece' d6ICert_check pp_d6I pp_d6I_check (by decide +kernel)

theorem goldberg6III1_dehnSet : dehnSet (goldberg6III1 3 2 2 2 (1 / 2)) = 0 :=
  d6III1Cert_piece ▸ d6III1Cert.dehnSet_piece' d6III1Cert_check pp_d6III1 pp_d6III1_check (by decide +kernel)

theorem goldberg6III0_dehnSet : dehnSet (goldberg6III0 3 2 2 2) = 0 :=
  d6III0Cert_piece ▸ d6III0Cert.dehnSet_piece' d6III0Cert_check pp_d6III0 pp_d6III0_check (by decide +kernel)

theorem goldberg6IV1_dehnSet : dehnSet (goldberg6IV1 (1 / 2) (1 / 4) 2) = 0 :=
  d6IV1Cert_piece ▸ d6IV1Cert.dehnSet_piece' d6IV1Cert_check pp_d6IV1 pp_d6IV1_check (by decide +kernel)

theorem goldberg6IV0_dehnSet : dehnSet (goldberg6IV0 (1 / 2) (1 / 4)) = 0 :=
  d6IV0Cert_piece ▸ d6IV0Cert.dehnSet_piece' d6IV0Cert_check pp_d6IV0 pp_d6IV0_check (by decide +kernel)

theorem goldberg6X_dehnSet : dehnSet (goldberg6X 2 0 (1 / 3)) = 0 :=
  d6XCert_piece ▸ d6XCert.dehnSet_piece' d6XCert_check pp_d6X pp_d6X_check (by decide +kernel)

theorem goldberg6XVIII_dehnSet : dehnSet (goldberg6XVIII 1 1 1 3 0) = 0 :=
  d6XVIIICert_piece ▸ d6XVIIICert.dehnSet_piece' d6XVIIICert_check pp_d6XVIII pp_d6XVIII_check (by decide +kernel)

theorem goldberg6XIX_dehnSet : dehnSet (goldberg6XIX 1 2 2 0 (1 / 2)) = 0 :=
  d6XIXCert_piece ▸ d6XIXCert.dehnSet_piece' d6XIXCert_check pp_d6XIX pp_d6XIX_check (by decide +kernel)

/-! ## Single solids -/

theorem goldberg6VI_dehnSet : dehnSet goldberg6VI = 0 :=
  hviCert_piece ▸ hviCert.dehnSet_piece' hviCert_check pp_hvi pp_hvi_check (by decide +kernel)

theorem goldberg6IX_dehnSet : dehnSet goldberg6IX = 0 :=
  hixCert_piece ▸ hixCert.dehnSet_piece' hixCert_check pp_hix pp_hix_check (by decide +kernel)

theorem goldberg6XVI_dehnSet : dehnSet goldberg6XVI = 0 :=
  hxviCert_piece ▸ hxviCert.dehnSet_piece' hxviCert_check pp_hxvi pp_hxvi_check (by decide +kernel)

theorem goldberg6XX_dehnSet : dehnSet goldberg6XX = 0 :=
  hxxCert_piece ▸ hxxCert.dehnSet_piece' hxxCert_check pp_hxx pp_hxx_check (by decide +kernel)

/-! ## Families: every member -/

/-- **6-II-0: every member has Dehn invariant zero** (`p, q, s > 0`) -/
theorem goldberg6II0_dehnSet (p q s : ℝ) (hp : 0 < p) (hq : 0 < q) (hs : 0 < s) :
    dehnSet (goldberg6II0 p q s) = 0 := by
  rw [← hii_0Map_piece p q s hp hq hs]
  refine hii_0Cert.dehnSet_conj' hii_0Cert_check pp_hii_0 pp_hii_0_check (by decide +kernel) _ (fun k z => ?_)
  rw [iiMap, diagE_apply, diagE_apply]
  exact Mot.linR_diagL _ (hii_0Cert_comm k) _ z

/-- **6-VII: every member has Dehn invariant zero** (`r ≠ s`, `r + 2 s ≠ 0`) -/
theorem goldberg6VII_dehnSet (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) : dehnSet (goldberg6VII r s) = 0 := by
  rw [← hviiMap_piece r s h1 h2]
  refine hviiCert.dehnSet_conj' hviiCert_check pp_hvii pp_hvii_check (by decide +kernel) _ (fun k z => ?_)
  rw [iiiMap, circE_apply, circE_apply]
  exact Mot.linR_circL _ (hviiCert_comm k) _ _ z

/-- **6-XIII has Dehn invariant zero** (a member of 6-VII, moved) -/
theorem goldberg6XIII_dehnSet : dehnSet goldberg6XIII = 0 := by
  rw [goldberg6XIII_eq, dehnSet_image]
  exact goldberg6VII_dehnSet (-1) 1 (by norm_num) (by norm_num)

/-- **6-XX-0: every member has Dehn invariant zero** (`λ > 0`) -/
theorem goldberg6XX0_dehnSet (lam : ℝ) (hl : 0 < lam) : dehnSet (goldberg6XX0 lam) = 0 := by
  rw [← xxMap_piece lam hl]
  refine hxxCert.dehnSet_conj' hxxCert_check pp_hxx pp_hxx_check (by decide +kernel) _ (fun k z => ?_)
  rw [xxMap, diagE_apply, diagE_apply]
  exact Mot.linR_diagL_yBlock _ (hxxCert_yBlock k) 1 lam z

/-- **6-XXI: every member has Dehn invariant zero** (`λ > 0`) -/
theorem goldberg6XXI_dehnSet (lam : ℝ) (hl : 0 < lam) : dehnSet (goldberg6XXI lam) = 0 := by
  rw [← hxxiMap_piece lam hl]
  refine hxxiCert.dehnSet_conj' hxxiCert_check pp_hxxi pp_hxxi_check (by decide +kernel) _ (fun k z => ?_)
  rw [iiiMap, circE_apply, circE_apply]
  exact Mot.linR_circL _ (hxxiCert_comm k) _ _ z

/-! ## Halves: 6-XV and 6-XVII -/

/-- **a convex half of a polytope is a polytope**: if the compact convex set `P` and an isometric copy of it lie
with disjoint interiors in the polytope `Q` (non-empty interior) and cover it, then `P` is the part of `Q` on one
side of a plane (a plane separating the two interiors) -/
theorem isPoly_of_split2 {Q P : Set Space} (hQp : IsPoly Q) (hQi : (interior Q).Nonempty)
    (σ : Space ≃ᵃⁱ[ℝ] Space) (hPc : IsCompact P) (hPv : Convex ℝ P) (h₁ : P ⊆ Q) (hcov : Q ⊆ P ∪ σ '' P)
    (hdis : Disjoint (interior P) (interior (σ '' P))) : IsPoly P := by
  have hσv : Convex ℝ (σ '' P) := hPv.affine_image σ.toAffineEquiv.toAffineMap
  have hσc : IsClosed (σ '' P) := (hPc.image σ.continuous).isClosed
  have hPi : (interior P).Nonempty := by
    by_contra h
    rw [not_nonempty_iff_eq_empty] at h
    have e1 : MeasureTheory.volume P = 0 := volume_eq_zero_of_interior_eq_empty hPv hPc.isClosed h
    have e2 : MeasureTheory.volume (σ '' P) = 0 :=
      volume_eq_zero_of_interior_eq_empty hσv hσc (by rw [interior_isometry_image, h, image_empty])
    have hQ0 : MeasureTheory.volume Q = 0 := MeasureTheory.measure_mono_null hcov (MeasureTheory.measure_union_null e1 e2)
    exact hQi.ne_empty (interior_eq_empty_of_null hQ0)
  have hσi : (interior (σ '' P)).Nonempty := by rw [interior_isometry_image]; exact hPi.image _
  obtain ⟨f, t, hf1, hf2⟩ :=
    geometric_hahn_banach_open_open hPv.interior isOpen_interior hσv.interior isOpen_interior hdis
  have hPle : ∀ z ∈ P, f z ≤ t := by
    intro z hz
    have hz' : z ∈ closure (interior P) := by
      rw [hPv.closure_interior_eq_closure_of_nonempty_interior hPi, hPc.isClosed.closure_eq]; exact hz
    exact closure_minimal (fun a ha => (hf1 a ha).le) (isClosed_le f.continuous continuous_const) hz'
  have hσge : ∀ z ∈ σ '' P, t ≤ f z := by
    intro z hz
    have hz' : z ∈ closure (interior (σ '' P)) := by
      rw [hσv.closure_interior_eq_closure_of_nonempty_interior hσi, hσc.closure_eq]; exact hz
    exact closure_minimal (fun a ha => (hf2 a ha).le) (isClosed_le continuous_const f.continuous) hz'
  have hQv : Convex ℝ Q := by
    obtain ⟨-, ι, _, a, b, rfl⟩ := hQp
    exact DehnCanon.Library.convex_sol a b
  set c : Space := (InnerProductSpace.toDual ℝ Space).symm f with hcdef
  have hc : ∀ z, ⟪c, z⟫ = f z := fun z => by rw [hcdef, InnerProductSpace.toDual_symm_apply]
  have hPeq : P = Q ∩ DehnCanon.Library.hsLe c t := by
    apply Subset.antisymm
    · intro z hz
      exact ⟨h₁ hz, by show ⟪c, z⟫ ≤ t; rw [hc]; exact hPle z hz⟩
    · rintro z ⟨hzQ, hzs⟩
      have hzs' : f z ≤ t := by rw [← hc]; exact hzs
      obtain ⟨p, hp⟩ := hPi
      have hseg : openSegment ℝ z p ⊆ P := by
        rintro w ⟨a, b, ha, hb, hab, rfl⟩
        have hw : a • z + b • p ∈ Q := hQv hzQ (h₁ (interior_subset hp)) ha.le hb.le hab
        rcases hcov hw with h | h
        · exact h
        · exfalso
          have h1 := hσge _ h
          have h2 := hf1 p hp
          rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul] at h1
          have e0 : t = a * t + b * t := by rw [← add_mul, hab, one_mul]
          have e1 : b * f p < b * t := mul_lt_mul_of_pos_left h2 hb
          have e2 : a * f z ≤ a * t := mul_le_mul_of_nonneg_left hzs' ha.le
          linarith
      have hz : z ∈ closure (openSegment ℝ z p) := by
        rw [closure_openSegment]; exact left_mem_segment ℝ z p
      exact hPc.isClosed.closure_subset_iff.2 hseg hz
  rw [hPeq]
  exact DehnCanon.Library.IsPoly.inter_hsLe hQp c t

/-- the split rule for the Dehn invariant: a convex half of a space-filling polytope of Dehn invariant zero is a
polytope of Dehn invariant zero -/
theorem splitRule_dehn : SplitRule2 (fun Q => FillsSpace Q ∧ IsPoly Q ∧ dehnSet Q = 0)
    (fun P => IsPoly P ∧ dehnSet P = 0) := by
  rintro Q P ⟨⟨ι, g, ht⟩, hQp, hQ0⟩ σ - hPc hPv h₁ h₂ hcov hdis
  have hPp := isPoly_of_split2 hQp ht.1.2.2 σ hPc hPv h₁ hcov hdis
  exact ⟨hPp, dehnSet_split2 hQ0 hQp hPp σ h₁ h₂ hcov hdis⟩

/-- **6-XVII: every member has Dehn invariant zero** (`t > 0`; half of 6-XVI) -/
theorem goldberg6XVII_dehnSet {t : ℝ} (ht : 0 < t) : dehnSet (goldberg6XVII t) = 0 :=
  (g6XVII_gen splitRule_dehn ⟨goldberg6XVI_fillsSpace,
    hxviCert_piece ▸ hxviCert.isPoly_piece pp_hxvi pp_hxvi_check (by decide +kernel), goldberg6XVI_dehnSet⟩ ht).2

/-- **6-XV: every member has Dehn invariant zero** (`a, h > 0`, `2 a + h < ζ`; half of 5-XII) -/
theorem goldberg6XV_dehnSet {a h ζ : ℝ} (ha : 0 < a) (hh : 0 < h) (hζ : 2 * a + h < ζ) :
    dehnSet (goldberg6XV a h ζ) = 0 :=
  (g6XV_gen splitRule_dehn ha hh hζ ⟨g5XII_fillsSpace a h ha.le hh.le (by linarith),
    g5XII_eq a h ▸ tp_isPoly oc dz oc_det (by intro i; fin_cases i <;> simp [l0, l1] <;> linarith),
    goldberg5XII_dehnSet a h ha.le hh.le (by linarith)⟩).2

end GoldbergRevisited
