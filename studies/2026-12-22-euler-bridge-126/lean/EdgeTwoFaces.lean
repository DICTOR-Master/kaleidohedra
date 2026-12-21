/-
Two face-lattice facts for convex polyhedra in real three-space.

* `ncard_faces_of_edge`: every edge (1-face) of a 3-dimensional convex polytope lies in exactly
  two 2-faces.
* `four_le_vertices`: a 3-dimensional convex polytope has at least four vertices, and
  `no_two_faces_regular`: if every vertex lies in at least one edge, there are not exactly two
  2-faces. These two facts, with double counting and Euler, force `3 ≤ a` and `3 ≤ b` in the
  Platonic classification (see `EulerBridge.platonic_types_of_polytope'`).

Method for `ncard_faces_of_edge`. Take a point `x` in the middle of the edge `e` and the
tangent cone `K` of `p` at `x` (the inequalities of a halfspace presentation that are tight
at `x`). Faces of `K` correspond to faces of `p` through `x`, with the same dimension
(`G ↦ {y ∈ p | y - x ∈ G}`, inverse `g ↦ conicHull (g - x)`). Every nonempty face of `K`
contains the line of the edge, so `K` has no 0-face, exactly one 1-face and one 3-face; the
Euler relation for polyhedral cones (sum of `(-1)^dim` over faces is `0`) then leaves exactly
two 2-faces.

Not ours, and used here:
* `EulersGem` (Michal Wallace / tangentproofs, Apache-2.0): `IsPolytope`, `IsFaceOf`, `affDim`,
  `facesOfDim`, `conicHull`, the Euler relation for polyhedral cones
  (`faceEulerSum_polyhedral_cone_diff_zero`, Paulson's `Euler_polyhedral_cone`), face
  finiteness, `faces_dim_eq_finrank_eq_singleton`, `affDim_image_affine`,
  `isConic_of_isFaceOf`, `eq_singleton_of_affDim_eq_zero`, `interior_closedHalfspace`.
* `EulerPolyhedron` (Kim Morrison, Apache-2.0): `IsPolytope.isPolyhedron`, the finite
  halfspace presentation of a finite convex hull.
* Mathlib: Krein–Milman (`closure_convexHull_extremePoints`) and linear algebra.
With Claude (Anthropic).
-/
import EulerPolyhedron
import EulersGem.PlatonicOfEuler
import EulersGem.ConeSlice
import EulersGem.ConeFaceCell
import Mathlib.Analysis.Convex.KreinMilman
import Mathlib.Tactic

open Set Topology
open scoped RealInnerProductSpace

namespace EulerBridge

open EulersGem EulersGem.Platonic

section General

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

lemma comb_sub (a b : ℝ) (hab : a + b = 1) (y z x : E) :
    a • (y - x) + b • (z - x) = (a • y + b • z) - x := by
  have hx : x = a • x + b • x := by rw [← add_smul, hab, one_smul]
  conv_rhs => rw [hx]
  simp only [smul_sub]
  abel

lemma small_scale {r : ℝ} (hr : 0 < r) (v w : E) :
    ∃ s : ℝ, 0 < s ∧ ‖s • v‖ < r ∧ ‖s • w‖ < r := by
  have hN : 0 < ‖v‖ + ‖w‖ + 1 := by positivity
  refine ⟨r / (‖v‖ + ‖w‖ + 1), by positivity, ?_, ?_⟩ <;>
    rw [norm_smul, Real.norm_of_nonneg (by positivity), div_mul_eq_mul_div,
      div_lt_iff₀ hN] <;> nlinarith [norm_nonneg v, norm_nonneg w]

/-- Normals of the inequalities tight at `x`. -/
def tightNormals (H : Set (Hyperplane E)) (x : E) : Set E :=
  {a | ∃ h ∈ H, ⟪h.1, x⟫ = h.2 ∧ h.1 = a}

/-- The tangent cone at `x` of the polyhedron presented by `H`. -/
def tcone (H : Set (Hyperplane E)) (x : E) : Set E :=
  ⋂ a ∈ tightNormals H x, closedHalfspace a 0

lemma tightNormals_finite {H : Set (Hyperplane E)} (hH : H.Finite) (x : E) :
    (tightNormals H x).Finite :=
  (hH.image Prod.fst).subset (by rintro a ⟨h, hh, -, rfl⟩; exact ⟨h, hh, rfl⟩)

lemma mem_iff_of_rep {H : Set (Hyperplane E)} {p : Set E}
    (hrep : p = ⋂ h ∈ H, closedHalfspace h.1 h.2) {y : E} :
    y ∈ p ↔ ∀ h ∈ H, ⟪h.1, y⟫ ≤ h.2 := by
  rw [hrep]; simp only [mem_iInter, closedHalfspace, mem_ofPred_eq]

lemma mem_tcone_iff {H : Set (Hyperplane E)} {x v : E} :
    v ∈ tcone H x ↔ ∀ h ∈ H, ⟪h.1, x⟫ = h.2 → ⟪h.1, v⟫ ≤ 0 := by
  constructor
  · intro hv h hh ht
    exact (mem_iInter₂.mp hv) h.1 ⟨h, hh, ht, rfl⟩
  · intro hv
    refine mem_iInter₂.mpr ?_
    rintro a ⟨h, hh, ht, rfl⟩
    exact hv h hh ht

lemma sub_mem_tcone {H : Set (Hyperplane E)} {p : Set E}
    (hrep : p = ⋂ h ∈ H, closedHalfspace h.1 h.2) {x y : E} (hy : y ∈ p) :
    y - x ∈ tcone H x := by
  rw [mem_tcone_iff]
  intro h hh ht
  have := (mem_iff_of_rep hrep).mp hy h hh
  rw [inner_sub_right, ht]
  linarith

/-- Near `x`, the polyhedron agrees with `x + tcone`. -/
lemma tcone_local {H : Set (Hyperplane E)} (hH : H.Finite) {p : Set E}
    (hrep : p = ⋂ h ∈ H, closedHalfspace h.1 h.2) {x : E} (hx : x ∈ p) :
    ∃ r > 0, ∀ v ∈ tcone H x, ‖v‖ < r → x + v ∈ p := by
  have hev : ∀ᶠ v in 𝓝 (0 : E), ∀ h ∈ H, ⟪h.1, x⟫ < h.2 → ⟪h.1, x + v⟫ < h.2 := by
    rw [Filter.eventually_all_finite hH]
    intro h _
    by_cases hlt : ⟪h.1, x⟫ < h.2
    · have hc : Continuous fun v : E => ⟪h.1, x + v⟫ :=
        continuous_const.inner (continuous_const.add continuous_id)
      have h0 : (fun v : E => ⟪h.1, x + v⟫) 0 < (fun _ : E => h.2) 0 := by simpa using hlt
      exact (hc.continuousAt.eventually_lt continuousAt_const h0).mono fun v hv _ => hv
    · exact Filter.Eventually.of_forall fun v hh => absurd hh hlt
  obtain ⟨r, hr, hball⟩ := Metric.eventually_nhds_iff.mp hev
  refine ⟨r, hr, fun v hv hvr => ?_⟩
  rw [mem_iff_of_rep hrep]
  intro h hh
  have hxh := (mem_iff_of_rep hrep).mp hx h hh
  rcases lt_or_eq_of_le hxh with hlt | heq
  · exact (hball (by simpa [dist_zero_right] using hvr) h hh hlt).le
  · have := (mem_tcone_iff.mp hv) h hh heq
    rw [inner_add_right, heq]
    linarith

/-! ### Faces of the cone and faces through `x` -/

variable {p K G g : Set E} {x : E} {r : ℝ}

lemma faceOf_pullback (hpconv : Convex ℝ p) (hsub : ∀ y ∈ p, y - x ∈ K)
    (hG : IsFaceOf K G) : IsFaceOf p {y ∈ p | y - x ∈ G} := by
  refine ⟨⟨fun y hy => hy.1, ?_⟩, ?_⟩
  · intro y1 hy1 y2 hy2 z hz hseg
    refine ⟨hy1, ?_⟩
    obtain ⟨a, b, ha, hb, hab, rfl⟩ := hseg
    have hseg' : (a • y1 + b • y2) - x ∈ openSegment ℝ (y1 - x) (y2 - x) :=
      ⟨a, b, ha, hb, hab, comb_sub a b hab y1 y2 x⟩
    exact hG.isExtreme.left_mem_of_mem_openSegment (hsub y1 hy1) (hsub y2 hy2) hz.2 hseg'
  · intro y1 hy1 y2 hy2 a b ha hb hab
    refine ⟨hpconv hy1.1 hy2.1 ha hb hab, ?_⟩
    rw [← comb_sub a b hab]
    exact hG.convex hy1.2 hy2.2 ha hb hab

lemma affDim_pullback [FiniteDimensional ℝ E]
    (hloc : ∀ v ∈ K, ‖v‖ < r → x + v ∈ p) (hr : 0 < r)
    (hGK : G ⊆ K) (hGconic : IsConic G) (hGne : G.Nonempty) :
    affDim {y ∈ p | y - x ∈ G} = affDim G := by
  set S := {y ∈ p | y - x ∈ G}
  let f : E →ᵃ[ℝ] E := (AffineEquiv.constVAdd ℝ E (-x)).toAffineMap
  have hf : Function.Injective f := (AffineEquiv.constVAdd ℝ E (-x)).injective
  rw [← affDim_image_affine f hf S]
  have hfS : f '' S ⊆ G := by
    rintro _ ⟨y, hy, rfl⟩
    simpa [f, neg_add_eq_sub] using hy.2
  have hball : G ∩ Metric.ball 0 r ⊆ f '' S := by
    rintro v ⟨hvG, hvr⟩
    refine ⟨x + v, ⟨hloc v (hGK hvG) (by simpa using hvr), by simpa using hvG⟩, by simp [f]⟩
  have h0 : (0 : E) ∈ G := isConic_zero_mem hGconic hGne
  have hspan : G ⊆ (affineSpan ℝ (G ∩ Metric.ball 0 r) : Set E) := by
    intro v hv
    obtain ⟨s, hs, hsv, -⟩ := small_scale hr v v
    have h0' : (0 : E) ∈ G ∩ Metric.ball 0 r := ⟨h0, by simpa using hr⟩
    have hsv' : s • v ∈ G ∩ Metric.ball 0 r := ⟨hGconic hv s hs.le, by simpa using hsv⟩
    have hdir : s • v ∈ (affineSpan ℝ (G ∩ Metric.ball 0 r)).direction := by
      rw [direction_affineSpan]
      simpa using vsub_mem_vectorSpan ℝ hsv' h0'
    have hdir' := Submodule.smul_mem _ s⁻¹ hdir
    rw [smul_smul, inv_mul_cancel₀ hs.ne', one_smul] at hdir'
    have := AffineSubspace.vadd_mem_of_mem_direction hdir' (subset_affineSpan ℝ _ h0')
    simpa using this
  apply le_antisymm
  · exact affDim_le_of_subset hfS
  · calc affDim G ≤ affDim (affineSpan ℝ (G ∩ Metric.ball 0 r) : Set E) :=
          affDim_le_of_subset hspan
      _ = affDim (G ∩ Metric.ball 0 r) :=
          affDim_eq_of_affineSpan_eq (AffineSubspace.affineSpan_coe _)
      _ ≤ affDim (f '' S) := affDim_le_of_subset hball

lemma subset_of_pullback_subset {G₁ G₂ : Set E} (hloc : ∀ v ∈ K, ‖v‖ < r → x + v ∈ p)
    (hr : 0 < r) (hG₁K : G₁ ⊆ K) (hG₁c : IsConic G₁) (hG₂c : IsConic G₂)
    (h : {y ∈ p | y - x ∈ G₁} ⊆ {y ∈ p | y - x ∈ G₂}) : G₁ ⊆ G₂ := by
  intro v hv
  obtain ⟨s, hs, hsv, -⟩ := small_scale hr v v
  have hsvG : s • v ∈ G₁ := hG₁c hv s hs.le
  have hmem : x + s • v ∈ {y ∈ p | y - x ∈ G₁} :=
    ⟨hloc _ (hG₁K hsvG) hsv, by simpa using hsvG⟩
  have h2 : s • v ∈ G₂ := by simpa using (h hmem).2
  have := hG₂c h2 s⁻¹ (inv_nonneg.mpr hs.le)
  rwa [smul_smul, inv_mul_cancel₀ hs.ne', one_smul] at this

lemma cone_of_face (hpconv : Convex ℝ p) (hsub : ∀ y ∈ p, y - x ∈ K)
    (hloc : ∀ v ∈ K, ‖v‖ < r → x + v ∈ p) (hr : 0 < r) (hKconic : IsConic K)
    (hg : IsFaceOf p g) (hxg : x ∈ g) :
    IsFaceOf K (conicHull ((fun y => y - x) '' g)) ∧
      {y ∈ p | y - x ∈ conicHull ((fun y => y - x) '' g)} = g := by
  set G := conicHull ((fun y => y - x) '' g) with hGdef
  have heq : {y ∈ p | y - x ∈ G} = g := by
    ext y
    constructor
    · rintro ⟨hyp, c, _, hc, ⟨z, hz, rfl⟩, hyc⟩
      rcases le_or_gt c 1 with hc1 | hc1
      · have hy : y = (1 - c) • x + c • z := by
          rw [show y = (y - x) + x by abel, hyc]
          module
        rw [hy]
        exact hg.convex hxg hz (by linarith) hc (by ring)
      · have hc0 : c ≠ 0 := by linarith
        have hzseg : z ∈ openSegment ℝ x y := by
          refine ⟨1 - c⁻¹, c⁻¹, ?_, inv_pos.mpr (by linarith), by ring, ?_⟩
          · have := inv_lt_one_of_one_lt₀ hc1
            linarith
          · have hy : y = x + c • (z - x) := by rw [← hyc]; abel
            rw [hy, smul_add, smul_smul, inv_mul_cancel₀ hc0, one_smul]
            module
        exact hg.isExtreme.right_mem_of_mem_openSegment (hg.isExtreme.subset hxg) hyp hz hzseg
    · intro hy
      exact ⟨hg.isExtreme.subset hy, 1, y - x, zero_le_one, ⟨y, hy, rfl⟩, by simp⟩
  have hGK : G ⊆ K := by
    rintro _ ⟨c, _, hc, ⟨z, hz, rfl⟩, rfl⟩
    exact hKconic (hsub z (hg.isExtreme.subset hz)) c hc
  have hGconv : Convex ℝ G := by
    refine convex_conicHull ?_
    rintro _ ⟨y1, hy1, rfl⟩ _ ⟨y2, hy2, rfl⟩ a b ha hb hab
    exact ⟨a • y1 + b • y2, hg.convex hy1 hy2 ha hb hab, (comb_sub a b hab y1 y2 x).symm⟩
  refine ⟨⟨⟨hGK, ?_⟩, hGconv⟩, heq⟩
  intro v1 hv1 v2 hv2 w hw hseg
  obtain ⟨s, hs, hs1, hs2⟩ := small_scale hr v1 v2
  obtain ⟨a, b, ha, hb, hab, rfl⟩ := hseg
  have hp1 : x + s • v1 ∈ p := hloc _ (hKconic hv1 s hs.le) hs1
  have hp2 : x + s • v2 ∈ p := hloc _ (hKconic hv2 s hs.le) hs2
  have hcomb : a • (x + s • v1) + b • (x + s • v2) = x + s • (a • v1 + b • v2) := by
    calc a • (x + s • v1) + b • (x + s • v2) = (a + b) • x + s • (a • v1 + b • v2) := by
          module
      _ = x + s • (a • v1 + b • v2) := by rw [hab, one_smul]
  have hmemS : x + s • (a • v1 + b • v2) ∈ {y ∈ p | y - x ∈ G} := by
    refine ⟨hcomb ▸ hpconv hp1 hp2 ha.le hb.le hab, ?_⟩
    rw [add_sub_cancel_left]
    exact isConic_conicHull _ hw s hs.le
  rw [heq] at hmemS
  have hseg' : x + s • (a • v1 + b • v2) ∈ openSegment ℝ (x + s • v1) (x + s • v2) :=
    ⟨a, b, ha, hb, hab, hcomb⟩
  have h1 : x + s • v1 ∈ g := hg.isExtreme.left_mem_of_mem_openSegment hp1 hp2 hmemS hseg'
  have h1' : s • v1 ∈ G := ⟨1, (x + s • v1) - x, zero_le_one, ⟨_, h1, rfl⟩, by simp⟩
  have := isConic_conicHull _ h1' s⁻¹ (inv_nonneg.mpr hs.le)
  rwa [smul_smul, inv_mul_cancel₀ hs.ne', one_smul] at this

lemma line_in_face {d : E} (hKconic : IsConic K) (hd : d ∈ K) (hnd : -d ∈ K)
    (hG : IsFaceOf K G) (hGne : G.Nonempty) : ∀ t : ℝ, t • d ∈ G := by
  have hGc : IsConic G := isConic_of_isFaceOf hKconic hG
  have h0 : (0 : E) ∈ G := isConic_zero_mem hGc hGne
  have hseg : (0 : E) ∈ openSegment ℝ d (-d) :=
    ⟨1 / 2, 1 / 2, by norm_num, by norm_num, by norm_num, by module⟩
  have hdG : d ∈ G := hG.isExtreme.left_mem_of_mem_openSegment hd hnd h0 hseg
  have hndG : -d ∈ G := hG.isExtreme.right_mem_of_mem_openSegment hd hnd h0 hseg
  intro t
  rcases le_or_gt 0 t with ht | ht
  · exact hGc hdG t ht
  · have := hGc hndG (-t) (by linarith)
    simpa using this

lemma mem_span_of_affDim_one [FiniteDimensional ℝ E] {s : Set E} (hs : affDim s = 1)
    {a b : E} (ha : a ∈ s) (hb : b ∈ s) (hab : a ≠ b) :
    ∀ y ∈ s, y - a ∈ Submodule.span ℝ {b - a} := by
  have hne : s.Nonempty := ⟨a, ha⟩
  have hfr : Module.finrank ℝ (affineSpan ℝ s).direction = 1 := by
    have := affDim_eq_finrank_direction hne
    rw [hs] at this
    omega
  have hmem : b - a ∈ (affineSpan ℝ s).direction := by
    rw [direction_affineSpan]; exact vsub_mem_vectorSpan ℝ hb ha
  have hle : Submodule.span ℝ {b - a} ≤ (affineSpan ℝ s).direction := by
    rw [Submodule.span_le, Set.singleton_subset_iff]; exact hmem
  have heq : Submodule.span ℝ {b - a} = (affineSpan ℝ s).direction :=
    Submodule.eq_of_le_of_finrank_eq hle
      (by rw [finrank_span_singleton (sub_ne_zero.mpr (Ne.symm hab)), hfr])
  intro y hy
  rw [heq, direction_affineSpan]
  exact vsub_mem_vectorSpan ℝ hy ha

end General

/-! ### Real three-space -/

local notation "E3" => EuclideanSpace ℝ (Fin 3)

/-- **Every edge of a convex polyhedron lies in exactly two 2-faces.** -/
theorem ncard_faces_of_edge {p : Set E3} (hp : IsPolytope p) (hdim : affDim p = 3)
    {e : Set E3} (he : e ∈ facesOfDim p 1) :
    {f ∈ facesOfDim p 2 | e ⊆ f}.ncard = 2 := by
  obtain ⟨H, hH, hrep⟩ := hp.isPolyhedron
  have hpconv : Convex ℝ p := by obtain ⟨V, _, rfl⟩ := hp; exact convex_convexHull ℝ V
  obtain ⟨heface, hedim⟩ := he
  have hene : e.Nonempty := by
    rw [nonempty_iff_ne_empty]; rintro rfl; simp at hedim
  have hnt : e.Nontrivial := by
    obtain ⟨u, hu⟩ := hene
    by_contra hsub
    rw [Set.not_nontrivial_iff] at hsub
    rw [hsub.eq_singleton_of_mem hu, affDim_singleton] at hedim
    norm_num at hedim
  obtain ⟨u, hu, w, hw, huw⟩ := hnt
  obtain ⟨x, hxdef⟩ : ∃ x : E3, x = (2 : ℝ)⁻¹ • u + (2 : ℝ)⁻¹ • w := ⟨_, rfl⟩
  obtain ⟨d, hddef⟩ : ∃ d : E3, d = w - x := ⟨_, rfl⟩
  have hxe : x ∈ e := by
    rw [hxdef]; exact heface.convex hu hw (by norm_num) (by norm_num) (by norm_num)
  have hxp : x ∈ p := heface.isExtreme.subset hxe
  have hd0 : d ≠ 0 := by
    intro h
    have h' : (2 : ℝ)⁻¹ • (w - u) = 0 := by
      rw [← h, hddef, hxdef]; module
    rcases smul_eq_zero.mp h' with h2 | h2
    · norm_num at h2
    · exact huw (sub_eq_zero.mp h2).symm
  have hud : u - x = -d := by rw [hddef, hxdef]; module
  obtain ⟨K, hKdef⟩ : ∃ K : Set E3, K = tcone H x := ⟨_, rfl⟩
  have hKconic : IsConic K := by
    rw [hKdef]; exact isPolyhedralCone_isConic ⟨_, tightNormals_finite hH x, rfl⟩
  have hKconv : Convex ℝ K := by rw [hKdef]; exact convex_polyhedralCone _
  have hsub : ∀ y ∈ p, y - x ∈ K := fun y hy => hKdef ▸ sub_mem_tcone hrep hy
  obtain ⟨r, hr, hloc'⟩ := tcone_local hH hrep hxp
  have hloc : ∀ v ∈ K, ‖v‖ < r → x + v ∈ p := hKdef ▸ hloc'
  have hdK : d ∈ K := hddef ▸ hsub w (heface.isExtreme.subset hw)
  have hndK : -d ∈ K := hud ▸ hsub u (heface.isExtreme.subset hu)
  have hline : ∀ G, IsFaceOf K G → G.Nonempty → ∀ t : ℝ, t • d ∈ G :=
    fun G hG hGne => line_in_face hKconic hdK hndK hG hGne
  have hGK : ∀ G, IsFaceOf K G → G ⊆ K := fun G hG => hG.isExtreme.subset
  have hxw : x ≠ w := fun h => hd0 (by rw [hddef, h, sub_self])
  have he_sub : ∀ G, IsFaceOf K G → G.Nonempty → e ⊆ {y ∈ p | y - x ∈ G} := by
    intro G hG hGne y hy
    refine ⟨heface.isExtreme.subset hy, ?_⟩
    obtain ⟨t, ht⟩ := Submodule.mem_span_singleton.mp (mem_span_of_affDim_one hedim hxe hw hxw y hy)
    rw [← ht, ← hddef]
    exact hline G hG hGne t
  have hdimpull : ∀ G, IsFaceOf K G → G.Nonempty →
      affDim {y ∈ p | y - x ∈ G} = affDim G := fun G hG hGne =>
    affDim_pullback hloc hr (hGK G hG) (isConic_of_isFaceOf hKconic hG) hGne
  have hpullK : {y ∈ p | y - x ∈ K} = p := by
    ext y; exact ⟨fun h => h.1, fun h => ⟨h, hsub y h⟩⟩
  have hKdim : affDim K = 3 := by
    rw [← hdimpull K (isFaceOf_refl hKconv) ⟨d, hdK⟩, hpullK, hdim]
  obtain ⟨hG0face, hG0eq⟩ := cone_of_face hpconv hsub hloc hr hKconic heface hxe
  have hG0ne : (conicHull ((fun y => y - x) '' e)).Nonempty :=
    ⟨0, zero_mem_conicHull ⟨x - x, x, hxe, rfl⟩⟩
  have hG0dim : affDim (conicHull ((fun y => y - x) '' e)) = 1 := by
    rw [← hdimpull _ hG0face hG0ne, hG0eq, hedim]
  have hone : ∀ G, IsFaceOf K G → affDim G = 1 → G = (Submodule.span ℝ {d} : Set E3) := by
    intro G hG hGd
    have hGne : G.Nonempty := by
      rw [nonempty_iff_ne_empty]; rintro rfl; simp at hGd
    apply subset_antisymm
    · intro y hy
      have h0 : (0 : E3) ∈ G := by simpa using hline G hG hGne 0
      have hdG : d ∈ G := by simpa using hline G hG hGne 1
      have := mem_span_of_affDim_one hGd h0 hdG hd0.symm y hy
      simpa using this
    · intro y hy
      obtain ⟨t, rfl⟩ := Submodule.mem_span_singleton.mp hy
      exact hline G hG hGne t
  -- face counts of the cone
  have hn0 : {f | IsFaceOf K f ∧ affDim f = 0}.ncard = 0 := by
    have : {f | IsFaceOf K f ∧ affDim f = 0} = ∅ := by
      ext G
      simp only [mem_ofPred_eq, mem_empty_iff_false, iff_false, not_and]
      intro hG hGd
      obtain ⟨a, rfl⟩ := eq_singleton_of_affDim_eq_zero hGd
      have h0 := hline _ hG (singleton_nonempty a) 0
      have h1 := hline _ hG (singleton_nonempty a) 1
      simp only [zero_smul, one_smul, mem_singleton_iff] at h0 h1
      exact hd0 (h1.trans h0.symm)
    rw [this, ncard_empty]
  have hn1 : {f | IsFaceOf K f ∧ affDim f = 1}.ncard = 1 := by
    have : {f | IsFaceOf K f ∧ affDim f = 1} = {conicHull ((fun y => y - x) '' e)} := by
      ext G
      simp only [mem_ofPred_eq, mem_singleton_iff]
      constructor
      · rintro ⟨hG, hGd⟩
        rw [hone G hG hGd, hone _ hG0face hG0dim]
      · rintro rfl
        exact ⟨hG0face, hG0dim⟩
    rw [this, ncard_singleton]
  have hn3 : {f | IsFaceOf K f ∧ affDim f = 3}.ncard = 1 := by
    have h := faces_dim_eq_finrank_eq_singleton hKconv
      (by rw [hKdim, finrank_euclideanSpace_fin]; norm_num)
    rw [finrank_euclideanSpace_fin] at h
    simp only [Nat.cast_ofNat] at h
    rw [h, ncard_singleton]
  -- the Euler relation for the cone
  have hAs : (tightNormals H x \ {0}).Nonempty := by
    by_contra hemp
    rw [not_nonempty_iff_eq_empty] at hemp
    have hKuniv : K = univ := by
      rw [hKdef, tcone, iInter_closedHalfspace_diff_zero, hemp]; simp
    have hG0univ : conicHull ((fun y => y - x) '' e) = univ := by
      apply eq_univ_of_forall
      intro v
      have h0 : (0 : E3) ∈ conicHull ((fun y => y - x) '' e) := by
        simpa using hline _ hG0face hG0ne 0
      have hseg : (0 : E3) ∈ openSegment ℝ v (-v) :=
        ⟨1 / 2, 1 / 2, by norm_num, by norm_num, by norm_num, by module⟩
      exact hG0face.isExtreme.left_mem_of_mem_openSegment (by rw [hKuniv]; trivial)
        (by rw [hKuniv]; trivial) h0 hseg
    rw [hG0univ, affDim_univ, finrank_euclideanSpace_fin] at hG0dim
    norm_num at hG0dim
  have hpos : ({y : E3 | ∀ a ∈ tightNormals H x \ {0}, 0 < ⟪a, y⟫}).Nonempty := by
    obtain ⟨z, hz⟩ := interior_nonempty_of_affDim_eq_finrank hpconv
      (by rw [hdim, finrank_euclideanSpace_fin]; norm_num)
    refine ⟨x - z, ?_⟩
    rintro a ⟨⟨h, hh, ht, rfl⟩, ha0⟩
    have hzint : z ∈ interior (closedHalfspace h.1 h.2) :=
      interior_mono (fun y hy => (mem_iff_of_rep hrep).mp hy h hh) hz
    rw [interior_closedHalfspace (by simpa using ha0)] at hzint
    have hzlt : ⟪h.1, z⟫ < h.2 := hzint
    rw [inner_sub_right, ht]
    linarith
  have heuler : faceEulerSum K 3 = 0 := by
    have := faceEulerSum_polyhedral_cone_diff_zero (tightNormals_finite hH x) hAs hpos
    rw [finrank_euclideanSpace_fin] at this
    rw [hKdef]; exact this
  simp only [faceEulerSum, Finset.sum_range_succ, Finset.sum_range_zero, Nat.cast_zero,
    Nat.cast_one, Nat.cast_ofNat] at heuler
  rw [hn0, hn1, hn3] at heuler
  have hn2 : {f | IsFaceOf K f ∧ affDim f = 2}.ncard = 2 := by
    norm_num at heuler
    omega
  -- faces of the cone ↔ faces of `p` through the edge
  have hbij : {G | IsFaceOf K G ∧ affDim G = 2}.ncard = {f ∈ facesOfDim p 2 | e ⊆ f}.ncard := by
    refine Set.ncard_congr (fun G _ => {y ∈ p | y - x ∈ G}) ?_ ?_ ?_
    · rintro G ⟨hG, hGd⟩
      have hGne : G.Nonempty := by
        rw [nonempty_iff_ne_empty]; rintro rfl; simp at hGd
      exact ⟨⟨faceOf_pullback hpconv hsub hG, by rw [hdimpull G hG hGne, hGd]⟩,
        he_sub G hG hGne⟩
    · rintro G1 G2 ⟨hG1, -⟩ ⟨hG2, -⟩ heq
      exact subset_antisymm
        (subset_of_pullback_subset hloc hr (hGK _ hG1) (isConic_of_isFaceOf hKconic hG1)
          (isConic_of_isFaceOf hKconic hG2) heq.le)
        (subset_of_pullback_subset hloc hr (hGK _ hG2) (isConic_of_isFaceOf hKconic hG2)
          (isConic_of_isFaceOf hKconic hG1) heq.ge)
    · rintro g ⟨⟨hg, hgd⟩, heg⟩
      obtain ⟨hGface, hGeq⟩ := cone_of_face hpconv hsub hloc hr hKconic hg (heg hxe)
      have hGne : (conicHull ((fun y => y - x) '' g)).Nonempty :=
        ⟨0, zero_mem_conicHull ⟨x - x, x, heg hxe, rfl⟩⟩
      refine ⟨_, ⟨hGface, ?_⟩, hGeq⟩
      rw [← hdimpull _ hGface hGne, hGeq, hgd]
  rw [← hbij, hn2]

/-- A finite convex hull is the convex hull of its extreme points (Krein–Milman). -/
lemma convexHull_extremePoints_of_isPolytope {p : Set E3} (hp : IsPolytope p) :
    convexHull ℝ (p.extremePoints ℝ) = p := by
  obtain ⟨V, hV, rfl⟩ := hp
  have hfin : ((convexHull ℝ V).extremePoints ℝ).Finite :=
    hV.subset extremePoints_convexHull_subset
  have h := closure_convexHull_extremePoints (hV.isCompact_convexHull ℝ) (convex_convexHull ℝ V)
  rwa [(hfin.isCompact_convexHull ℝ).isClosed.closure_eq] at h

/-- **A 3-dimensional convex polytope has at least four vertices.** -/
theorem four_le_vertices {p : Set E3} (hp : IsPolytope p) (hdim : affDim p = 3) :
    4 ≤ (facesOfDim p 0).ncard := by
  classical
  have hKM := convexHull_extremePoints_of_isPolytope hp
  have hfin : (p.extremePoints ℝ).Finite := by
    obtain ⟨V, hV, rfl⟩ := hp
    exact hV.subset extremePoints_convexHull_subset
  have hle : (p.extremePoints ℝ).ncard ≤ (facesOfDim p 0).ncard := by
    rw [← Set.ncard_image_of_injective _ Set.singleton_injective]
    apply Set.ncard_le_ncard _ (facesOfDim_finite_of_isPolytope hp 0)
    rintro _ ⟨z, hz, rfl⟩
    exact ⟨⟨isExtreme_singleton.mpr hz, convex_singleton z⟩, affDim_singleton z⟩
  by_contra hlt
  rw [not_le] at hlt
  set S := p.extremePoints ℝ with hSdef
  have hSne : S.Nonempty := by
    by_contra h
    rw [not_nonempty_iff_eq_empty] at h
    rw [h, convexHull_empty] at hKM
    rw [← hKM, affDim_empty] at hdim
    norm_num at hdim
  set T := hfin.toFinset with hT
  have hTpos : 0 < T.card := by
    rw [Finset.card_pos]; simpa [T] using hSne
  have hTcard : T.card = (T.card - 1) + 1 := by omega
  have hfr := finrank_vectorSpan_image_finset_le (k := ℝ) (id : E3 → E3) T hTcard
  have hTS : ((T.image id : Finset E3) : Set E3) = S := by simp [T]
  rw [hTS] at hfr
  have hTle : T.card ≤ 3 := by
    rw [hT, ← Set.ncard_eq_toFinset_card S hfin]; omega
  have hdimS : affDim p = (Module.finrank ℝ (vectorSpan ℝ S) : ℤ) := by
    rw [← hKM, affDim_eq_finrank_direction (hSne.mono (subset_convexHull ℝ S)),
      affineSpan_convexHull, direction_affineSpan]
  rw [hdimS] at hdim
  omega

/-- If every vertex lies in some edge, a convex polyhedron does not have exactly two 2-faces
(both would contain every edge, hence every vertex, hence the whole polytope). -/
theorem no_two_faces_regular {p : Set E3} (hp : IsPolytope p) (hdim : affDim p = 3) {b : ℕ}
    (hb0 : b ≠ 0)
    (hvert_edges : ∀ v ∈ facesOfDim p 0, {e ∈ facesOfDim p 1 | v ⊆ e}.ncard = b)
    (hF2 : (facesOfDim p 2).ncard = 2) : False := by
  have hfin2 := facesOfDim_finite_of_isPolytope hp 2
  obtain ⟨f, hf⟩ : (facesOfDim p 2).Nonempty := Set.nonempty_of_ncard_ne_zero (by omega)
  have hall : ∀ e ∈ facesOfDim p 1, e ⊆ f := by
    intro e he
    have h2 := ncard_faces_of_edge hp hdim he
    have hEq : {g ∈ facesOfDim p 2 | e ⊆ g} = facesOfDim p 2 :=
      Set.eq_of_subset_of_ncard_le (fun g hg => hg.1) (by rw [h2, hF2]) hfin2
    have hmem : f ∈ {g ∈ facesOfDim p 2 | e ⊆ g} := by rw [hEq]; exact hf
    exact hmem.2
  have hextf : p.extremePoints ℝ ⊆ f := by
    intro z hz
    have hv : ({z} : Set E3) ∈ facesOfDim p 0 :=
      ⟨⟨isExtreme_singleton.mpr hz, convex_singleton z⟩, affDim_singleton z⟩
    obtain ⟨e, he, hze⟩ := Set.nonempty_of_ncard_ne_zero (by rw [hvert_edges _ hv]; exact hb0)
    exact hall e he (hze (mem_singleton z))
  have hpf : p ⊆ f := by
    rw [← convexHull_extremePoints_of_isPolytope hp]
    exact convexHull_min hextf hf.1.convex
  have hfp : f = p := subset_antisymm hf.1.isExtreme.subset hpf
  have h2 := hf.2
  rw [hfp, hdim] at h2
  norm_num at h2

end EulerBridge

#print axioms EulerBridge.ncard_faces_of_edge
#print axioms EulerBridge.four_le_vertices
#print axioms EulerBridge.no_two_faces_regular
