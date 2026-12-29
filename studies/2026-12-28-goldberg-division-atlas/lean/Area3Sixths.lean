import Area3Instances
/-!
# Area 3 (29 Dec 2026): the sixths of the truncated octahedron about the axis (1, 1, 1), with any turn; volumes of the parts

* `area3_truncOct_sixth`: for every direction `u = (s, t, -s-t) ≠ 0` at right angles to the axis `(1, 1, 1)`, the part of the
  truncated octahedron nearest to `u` among the six images of `u` under the group `S₆` (the turns about the axis and the
  point reflection: a wedge of 60 degrees about the axis, turned by any angle) fills space. One theorem for the class of
  sixths of area 1 (orbit-cone lemma with a symbolic point).
* `volume_half`, `volume_orbitCone`: the parts have exactly `1/2` and `1/(n+1)` of the volume of the parent; instances for
  the pieces of `Area3Instances.lean` and `Area3XII.lean`.
With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set MeasureTheory

/-! ## Volumes -/

/-- **a half has half the volume**: `σ` maps `Q` onto itself and reverses the linear form `n` -/
theorem volume_half {Q : Set Space} (hQ : MeasurableSet Q) (σ : Space ≃ᵃⁱ[ℝ] Space) (hσQ : σ '' Q = Q) {n : Space}
    (hn : n ≠ 0) (hσ : ∀ z, inner ℝ n (σ z) = -inner ℝ n z) :
    2 * volume (Q ∩ {z | inner ℝ n z ≤ 0}) = volume Q := by
  have hAB : σ '' (Q ∩ {z | inner ℝ n z ≤ 0}) = Q ∩ {z | 0 ≤ inner ℝ n z} := by
    ext w; constructor
    · rintro ⟨z, ⟨hz, hzn⟩, rfl⟩
      refine ⟨hσQ.subset ⟨z, hz, rfl⟩, ?_⟩
      simp only [mem_setOf_eq] at hzn ⊢; rw [hσ]; linarith
    · rintro ⟨hw, hwn⟩
      obtain ⟨x, hx, rfl⟩ := hσQ.symm.subset hw
      refine ⟨x, ⟨hx, ?_⟩, rfl⟩
      simp only [mem_setOf_eq] at hwn ⊢; rw [hσ] at hwn; linarith
  have hBm : MeasurableSet (Q ∩ {z | 0 ≤ inner ℝ n z}) :=
    hQ.inter (isClosed_le continuous_const (by fun_prop)).measurableSet
  have hnull : volume ((Q ∩ {z | inner ℝ n z ≤ 0}) ∩ (Q ∩ {z | 0 ≤ inner ℝ n z})) = 0 := by
    apply measure_mono_null _ (volume_plane hn 0)
    rintro z ⟨⟨_, h1⟩, ⟨_, h2⟩⟩; exact le_antisymm h1 h2
  have hU : (Q ∩ {z | inner ℝ n z ≤ 0}) ∪ (Q ∩ {z | 0 ≤ inner ℝ n z}) = Q := by
    ext z; constructor
    · rintro (h | h) <;> exact h.1
    · intro hz; rcases le_total (inner ℝ n z) 0 with h | h
      · exact Or.inl ⟨hz, h⟩
      · exact Or.inr ⟨hz, h⟩
  have hvB : volume (Q ∩ {z | 0 ≤ inner ℝ n z}) = volume (Q ∩ {z | inner ℝ n z ≤ 0}) := by
    rw [← hAB, volume_isometry_image]
  conv_rhs => rw [← hU]
  rw [measure_union₀ hBm.nullMeasurableSet hnull, hvB, two_mul]

/-- **an orbit cone has `1/(n+1)` of the volume** (hypotheses of `fillsSpace_orbitCone`) -/
theorem volume_orbitCone {n : ℕ} {Q : Set Space} (hQc : IsCompact Q)
    (u : Fin (n + 1) → Space) (hu : Function.Injective u) (τ : Fin (n + 1) → Space ≃ᵃⁱ[ℝ] Space)
    (hin : ∀ j x y, inner ℝ (τ j x) (τ j y) = inner ℝ x y) (hτQ : ∀ j, τ j '' Q = Q)
    (hτ0 : ∀ j, τ j (u 0) = u j) (hperm : ∀ j k, ∃ m, τ j (u k) = u m) :
    ((n : ENNReal) + 1) * volume (Q ∩ orbitCone u) = volume Q := by
  have hsurj : ∀ j k, ∃ m, τ j (u m) = u k := by
    intro j
    choose f hf using hperm j
    have finj : Function.Injective f := fun a b hab => hu ((τ j).injective (by rw [hf a, hf b, hab]))
    intro k
    obtain ⟨m, rfl⟩ := Finite.injective_iff_surjective.mp finj k
    exact ⟨m, hf m⟩
  have himg : ∀ j, ∀ x ∈ orbitCone u, ∀ k, inner ℝ (u k) (τ j x) ≤ inner ℝ (u j) (τ j x) := by
    intro j x hx k
    obtain ⟨m, hm⟩ := hsurj j k
    calc inner ℝ (u k) (τ j x) = inner ℝ (u m) x := by rw [← hm, hin]
      _ ≤ inner ℝ (u 0) x := hx m
      _ = inner ℝ (u j) (τ j x) := by rw [← hτ0 j, hin]
  have hcov : (⋃ j, τ j '' (Q ∩ orbitCone u)) = Q := by
    apply Subset.antisymm
    · exact iUnion_subset fun j => (image_mono inter_subset_left).trans (hτQ j).subset
    · intro z hz
      obtain ⟨j, hj⟩ := Finite.exists_max (fun k => inner ℝ (u k) z)
      have hz' : z ∈ τ j '' Q := by rw [hτQ j]; exact hz
      obtain ⟨x, hx, rfl⟩ := hz'
      refine mem_iUnion.mpr ⟨j, x, ⟨hx, fun k => ?_⟩, rfl⟩
      obtain ⟨m, hm⟩ := hperm j k
      calc inner ℝ (u k) x = inner ℝ (u m) (τ j x) := by rw [← hm, hin]
        _ ≤ inner ℝ (u j) (τ j x) := hj m
        _ = inner ℝ (u 0) x := by rw [← hτ0 j, hin]
  have hnull : Pairwise (Function.onFun (AEDisjoint volume) fun j => τ j '' (Q ∩ orbitCone u)) := by
    intro j k hjk
    show volume (τ j '' (Q ∩ orbitCone u) ∩ τ k '' (Q ∩ orbitCone u)) = 0
    refine null_of_sides (N := u k - u j) (sub_ne_zero.mpr fun h => hjk (hu h).symm) (c := 0) ?_ ?_
    · rintro _ ⟨x, hx, rfl⟩; rw [inner_sub_left]; linarith [himg j x hx.2 k]
    · rintro _ ⟨x, hx, rfl⟩; rw [inner_sub_left]; linarith [himg k x hx.2 j]
  have hm : ∀ j, NullMeasurableSet (τ j '' (Q ∩ orbitCone u)) volume := fun j =>
    ((hQc.inter_right (isClosed_orbitCone u)).image (τ j).continuous).isClosed.measurableSet.nullMeasurableSet
  conv_rhs => rw [← hcov]
  rw [measure_iUnion₀ hnull hm, tsum_fintype]
  simp [volume_isometry_image]

/-- the point reflection in the origin, as a motion -/
noncomputable def a3Neg : Space ≃ᵃⁱ[ℝ] Space := isoR p4XVIIIm5 p4XVIIIm5_ortho 0
theorem a3Neg_apply (z : Space) : a3Neg z = -z := p7Neg_apply z

theorem a3Neg_inner (x y : Space) : inner ℝ (a3Neg x) (a3Neg y) = inner ℝ x y := by
  rw [a3Neg_apply, a3Neg_apply, inner_neg_neg]

theorem a3Neg_truncOct : a3Neg '' truncOct = truncOct :=
  image_eq_of_invol (fun z => by rw [a3Neg_apply, a3Neg_apply, neg_neg]) p4XVIIIm5_sub

/-- **every central half of the truncated octahedron has half its volume** (12-VIII, 10-XXII, 10-XXVI) -/
theorem area3_truncOct_centralHalf_volume {n : Space} (hn : n ≠ 0) :
    2 * volume (truncOct ∩ {z | inner ℝ n z ≤ 0}) = volume truncOct :=
  volume_half isCompact_truncOct7.isClosed.measurableSet a3Neg a3Neg_truncOct hn
    (fun z => by rw [a3Neg_apply, inner_neg_right])

/-- **every half of 16-I by a plane through the 2-fold axis `x` has half its volume** (13-V) -/
theorem area3_cell16_axisHalf_volume {n : Space} (hn : n ≠ 0) (h0 : n 0 = 0) :
    2 * volume (cell16 ∩ {z | inner ℝ n z ≤ 0}) = volume cell16 :=
  volume_half isCompact_cell16.isClosed.measurableSet c16HX (image_eq_of_invol c16HX_c16HX c16HX_cell16) hn
    (fun z => by rw [c16HX_apply, inner3, inner3, h0]; simp; ring)

/-- **10-XVIII has a quarter of the volume of the truncated octahedron** -/
theorem area3_10XVIII_volume : ((3 : ENNReal) + 1) * volume (truncOct ∩ orbitCone a3u4) = volume truncOct := by
  have h := volume_orbitCone isCompact_truncOct7 a3u4 a3u4_inj a3tau4 a3tau4_inner a3tau4_truncOct
    (fun j => by rw [a3tau4_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3tau4_perm j k⟩)
  simpa using h

/-- **10-VI has a sixth of the volume of 16-I** -/
theorem area3_10VI_volume : ((5 : ENNReal) + 1) * volume (cell16 ∩ orbitCone a3u6) = volume cell16 := by
  have h := volume_orbitCone isCompact_cell16 a3u6 a3u6_inj a3tau6 a3tau6_inner a3tau6_cell16
    (fun j => by rw [a3tau6_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3tau6_perm j k⟩)
  simpa using h

/-! ## The sixths about the axis (1, 1, 1), with any turn -/

/-- the group `S₆`: the turns about the axis `(1, 1, 1)`, and the same followed by the point reflection -/
noncomputable def s6tau : Fin 6 → Space ≃ᵃⁱ[ℝ] Space :=
  ![p7R 0, p7R 1, p7R 2, a3Neg, a3Neg.trans (p7R 1), a3Neg.trans (p7R 2)]

/-- the six images of the direction `(s, t, -s-t)` -/
noncomputable def s6u (s t : ℝ) : Fin 6 → Space :=
  ![!₂[s, t, -s - t], !₂[-s - t, s, t], !₂[t, -s - t, s], !₂[-s, -t, s + t], !₂[s + t, -s, -t], !₂[-t, s + t, -s]]

def s6pi : Fin 6 → Fin 6 → Fin 6 :=
  ![![0, 1, 2, 3, 4, 5], ![1, 2, 0, 4, 5, 3], ![2, 0, 1, 5, 3, 4], ![3, 4, 5, 0, 1, 2], ![4, 5, 3, 1, 2, 0], ![5, 3, 4, 2, 0, 1]]

theorem s6_perm (s t : ℝ) (j k : Fin 6) : s6tau j (s6u s t k) = s6u s t (s6pi j k) := by
  fin_cases j <;> fin_cases k <;>
    (ext i; fin_cases i <;>
      simp [s6tau, s6u, s6pi, p7R0, p7R1, p7R2, a3Neg_apply, AffineIsometryEquiv.coe_trans] <;> ring)

theorem s6u_inj {s t : ℝ} (h : ¬ (s = 0 ∧ t = 0)) : Function.Injective (s6u s t) := by
  intro j k hjk
  have h0 := congrArg (fun z : Space => z 0) hjk
  have h1 := congrArg (fun z : Space => z 1) hjk
  have h2 := congrArg (fun z : Space => z 2) hjk
  fin_cases j <;> fin_cases k <;> first | rfl | (exfalso; simp [s6u] at h0 h1 h2 <;> exact h ⟨by linarith, by linarith⟩)

set_option maxHeartbeats 1000000 in
theorem s6tau_inner (j : Fin 6) (x y : Space) : inner ℝ (s6tau j x) (s6tau j y) = inner ℝ x y := by
  fin_cases j
  exacts [p7R_inner 0 x y, p7R_inner 1 x y, p7R_inner 2 x y, a3Neg_inner x y,
    inner_trans a3Neg_inner (p7R_inner 1) x y, inner_trans a3Neg_inner (p7R_inner 2) x y]

theorem p7R_truncOct_eq (j : Fin 3) : p7R j '' truncOct = truncOct := by
  fin_cases j
  exacts [image_eq_of_invol p7R_00 (p7R_truncOct 0), image_eq_of_inv (p7R_truncOct 1) (p7R_truncOct 2) p7R_12,
    image_eq_of_inv (p7R_truncOct 2) (p7R_truncOct 1) p7R_21]

theorem s6tau_truncOct (j : Fin 6) : s6tau j '' truncOct = truncOct := by
  fin_cases j
  exacts [p7R_truncOct_eq 0, p7R_truncOct_eq 1, p7R_truncOct_eq 2, a3Neg_truncOct,
    image_trans_eq a3Neg_truncOct (p7R_truncOct_eq 1), image_trans_eq a3Neg_truncOct (p7R_truncOct_eq 2)]

/-- **every sixth of the truncated octahedron about the axis `(1, 1, 1)` fills space**: the part nearest to the direction
`(s, t, -s-t)` among its six images under `S₆` (a wedge of 60 degrees about the axis, with any turn) -/
theorem area3_truncOct_sixth {s t : ℝ} (h : ¬ (s = 0 ∧ t = 0)) : FillsSpace (truncOct ∩ orbitCone (s6u s t)) :=
  fillsSpace_orbitCone truncOct_fillsSpace isCompact_truncOct7 (convex_convexHull ℝ _) (s6u s t) (s6u_inj h) s6tau
    s6tau_inner s6tau_truncOct (fun j => by rw [s6_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, s6_perm s t j k⟩)

/-- **and has a sixth of its volume** -/
theorem area3_truncOct_sixth_volume {s t : ℝ} (h : ¬ (s = 0 ∧ t = 0)) :
    ((5 : ENNReal) + 1) * volume (truncOct ∩ orbitCone (s6u s t)) = volume truncOct := by
  have h' := volume_orbitCone isCompact_truncOct7 (s6u s t) (s6u_inj h) s6tau
    s6tau_inner s6tau_truncOct (fun j => by rw [s6_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, s6_perm s t j k⟩)
  simpa using h'

#print axioms volume_half
#print axioms volume_orbitCone
#print axioms area3_truncOct_sixth
#print axioms area3_truncOct_sixth_volume
#print axioms area3_10VI_volume
end GoldbergRevisited
