module

public import GoldbergRevisited.Hepta7XXVII
public import GoldbergRevisited.Split

@[expose] public section

/-!
# Slices of a tiled cell: Goldberg's 8-XXIV (the square pinwheel sliced at top and bottom) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXIV, "1/8 of the square prism: slices off
top and bottom of 7-XXVII" (F66, 17 edges, 2204-1(10)).

* `fillsSpace_slice` (general): `P` tiles space with copies `G i '' P`; finitely many of them, `G (e k) '' P`, sliced by a closed
  convex set `S`, lie in a cell `Q` that fills space; and every copy meeting the interior of `Q` is one of the `G (e k) '' P`,
  meeting it inside `G (e k) '' (P ∩ S)`. Then the slices cover the interior of `Q`, hence `Q` (closed, convex, with interior),
  have disjoint interiors, and `P ∩ S` fills space (`fillsSpace_of_split`).
* `sbox_fillsSpace`: the box `[-1, 1]² × [-h, h]` fills space (lattice `(2, 0, 0)`, `(0, 2, 0)`, `(0, 0, 2h)`).
* `goldberg8XXIV_fillsSpace`: Part III's pinwheel piece of height `H` (`pinH f 0 H`, 7-XXVII, eight per prism
  `[-1, 1]² × [-H, H]`) cut by the slab `|z| ≤ h`, `0 < h ≤ H`: the eight motions keep `|z|`, so the eight slices fill the box of
  height `2h`. Goldberg's 8-XXIV is `f < 1/2`, `h < H` (F8, 17 edges, 2204-1(10), checked exactly in the Part IV study,
  `exact_slice25_26.py` and `slice_pin.py`); the theorem holds for all `0 ≤ f ≤ 1/2`, `0 < h ≤ H`.
-/

namespace GoldbergRevisited

open Set MeasureTheory

theorem coord_lt_of_mem_interior {A : Set Space} {z : Space} (hz : z ∈ interior A) (i : Fin 3) {c : ℝ}
    (hA : ∀ w ∈ A, w i ≤ c) : z i < c := by
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hz)
  by_contra hc
  push_neg at hc
  have hw : z + (ε / 2) • EuclideanSpace.single i (1 : ℝ) ∈ A := by
    apply hball
    rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, EuclideanSpace.norm_single, norm_one, mul_one,
      Real.norm_eq_abs, abs_of_pos (by linarith)]
    linarith
  have := hA _ hw
  simp at this
  linarith

theorem lt_coord_of_mem_interior {A : Set Space} {z : Space} (hz : z ∈ interior A) (i : Fin 3) {c : ℝ}
    (hA : ∀ w ∈ A, c ≤ w i) : c < z i := by
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hz)
  by_contra hc
  push_neg at hc
  have hw : z - (ε / 2) • EuclideanSpace.single i (1 : ℝ) ∈ A := by
    apply hball
    rw [Metric.mem_ball, dist_eq_norm, sub_sub_cancel_left, norm_neg, norm_smul, EuclideanSpace.norm_single, norm_one,
      mul_one, Real.norm_eq_abs, abs_of_pos (by linarith)]
    linarith
  have := hA _ hw
  simp at this
  linarith

theorem lin_lt_of_mem_interior {A : Set Space} {z : Space} (hz : z ∈ interior A) {n0 n1 n2 c : ℝ}
    (hn : 0 < n0 ^ 2 + n1 ^ 2 + n2 ^ 2) (hA : ∀ w ∈ A, n0 * w 0 + n1 * w 1 + n2 * w 2 ≤ c) :
    n0 * z 0 + n1 * z 1 + n2 * z 2 < c := by
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hz)
  set N : Space := !₂[n0, n1, n2] with hN
  have hN0 := norm_nonneg N
  set t := ε / (2 * (‖N‖ + 1)) with ht_def
  have ht : 0 < t := by positivity
  have hw : z + t • N ∈ A := by
    apply hball
    rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    have e : t * ‖N‖ = ε * ‖N‖ / (2 * (‖N‖ + 1)) := by rw [ht_def]; ring
    rw [e, div_lt_iff₀ (by positivity)]
    nlinarith
  have h1 := hA _ hw
  simp only [hN, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul, PiLp.toLp_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] at h1
  nlinarith [mul_pos ht hn]

/-- **slices of a tiled cell fill space** -/
theorem fillsSpace_slice {ι : Type} {m : ℕ} {P Q S : Set Space} {G : ι → Space ≃ᵃⁱ[ℝ] Space}
    (hT : IsTiling P G) (hQ : FillsSpace Q) (hQc : IsClosed Q) (hQv : Convex ℝ Q) (hQi : (interior Q).Nonempty)
    (hSc : IsClosed S) (hSv : Convex ℝ S) (e : Fin m → ι) (he : Function.Injective e)
    (hsub : ∀ k, G (e k) '' (P ∩ S) ⊆ Q)
    (hin : ∀ z ∈ interior Q, ∀ i, z ∈ G i '' P → ∃ k, e k = i ∧ z ∈ G i '' (P ∩ S)) :
    FillsSpace (P ∩ S) := by
  obtain ⟨⟨hPc, hPv, _⟩, _, hcov, hdis, _⟩ := hT
  have hPSc : IsCompact (P ∩ S) := hPc.inter_right hSc
  refine fillsSpace_of_split hQ (fun k => G (e k)) hPSc (hPv.inter hSv) hsub ?_ ?_
  · have hU : IsClosed (⋃ k, G (e k) '' (P ∩ S)) :=
      isClosed_iUnion_of_finite fun k => (hPSc.image (G (e k)).continuous).isClosed
    have hint : interior Q ⊆ ⋃ k, G (e k) '' (P ∩ S) := by
      intro z hz
      have hz' : z ∈ ⋃ i, G i '' P := hcov ▸ mem_univ z
      obtain ⟨i, hi⟩ := mem_iUnion.mp hz'
      obtain ⟨k, rfl, hk⟩ := hin z hz i hi
      exact mem_iUnion.mpr ⟨k, hk⟩
    have hcl : closure (interior Q) = Q := by
      rw [hQv.closure_interior_eq_closure_of_nonempty_interior hQi, hQc.closure_eq]
    intro z hz
    rw [← hcl] at hz
    exact closure_minimal hint hU hz
  · intro j k hjk
    exact (hdis (he.ne hjk)).mono (interior_mono (image_mono inter_subset_left))
      (interior_mono (image_mono inter_subset_left))

/-! ### The box `[-1, 1]² × [-h, h]` -/

/-- the box `[-1, 1]² × [-h, h]` -/
def sbox (h : ℝ) : Set Space := {z | -1 ≤ z 0 ∧ z 0 ≤ 1 ∧ -1 ≤ z 1 ∧ z 1 ≤ 1 ∧ -h ≤ z 2 ∧ z 2 ≤ h}

def sboxB (h : ℝ) : Fin 3 → Space := ![!₂[2, 0, 0], !₂[0, 2, 0], !₂[0, 0, 2 * h]]

theorem latR_sboxB (h : ℝ) (x : Fin 3 → ℤ) : latR (sboxB h) x = !₂[2 * (x 0 : ℝ), 2 * (x 1 : ℝ), 2 * h * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, sboxB, Fin.sum_univ_three] <;> ring

theorem sbox_eq (h : ℝ) : sbox h = WithLp.ofLp ⁻¹' Icc (![-1, -1, -h] : Fin 3 → ℝ) ![1, 1, h] := by
  ext z
  simp only [sbox, mem_setOf_eq, mem_preimage, mem_Icc, Pi.le_def, Fin.forall_fin_succ, IsEmpty.forall_iff]
  simp
  tauto

theorem isCompact_sbox (h : ℝ) : IsCompact (sbox h) := by
  rw [sbox_eq]
  exact (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 3 => ℝ)).toHomeomorph.isCompact_preimage.mpr isCompact_Icc

theorem isClosed_sbox (h : ℝ) : IsClosed (sbox h) := (isCompact_sbox h).isClosed

theorem convex_sbox (h : ℝ) : Convex ℝ (sbox h) := by
  intro x hx y hy a b ha hb hab
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := hx
  obtain ⟨k1, k2, k3, k4, k5, k6⟩ := hy
  simp only [sbox, mem_setOf_eq, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    nlinarith [mul_le_mul_of_nonneg_left h1 ha, mul_le_mul_of_nonneg_left k1 hb, mul_le_mul_of_nonneg_left h2 ha,
      mul_le_mul_of_nonneg_left k2 hb, mul_le_mul_of_nonneg_left h3 ha, mul_le_mul_of_nonneg_left k3 hb,
      mul_le_mul_of_nonneg_left h4 ha, mul_le_mul_of_nonneg_left k4 hb, mul_le_mul_of_nonneg_left h5 ha,
      mul_le_mul_of_nonneg_left k5 hb, mul_le_mul_of_nonneg_left h6 ha, mul_le_mul_of_nonneg_left k6 hb]

theorem volume_sbox (h : ℝ) (_hh : 0 < h) : volume (sbox h) = ENNReal.ofReal (8 * h) := by
  rw [sbox_eq, (PiLp.volume_preserving_ofLp (ι := Fin 3)).measure_preimage measurableSet_Icc.nullMeasurableSet,
    Real.volume_Icc_pi, Fin.prod_univ_three]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  rw [← ENNReal.ofReal_mul (by norm_num), ← ENNReal.ofReal_mul (by norm_num)]
  congr 1; ring

theorem sbox_interior (h : ℝ) (hh : 0 < h) : (interior (sbox h)).Nonempty := by
  refine ⟨0, mem_interior_iff_mem_nhds.mpr (Metric.mem_nhds_iff.mpr ⟨min 1 h, lt_min one_pos hh, ?_⟩)⟩
  intro w hw
  rw [Metric.mem_ball, dist_zero_right] at hw
  have hc : ∀ i, |w i| ≤ ‖w‖ := fun i => by
    have := PiLp.norm_apply_le w i
    simpa [Real.norm_eq_abs] using this
  have h1 : ‖w‖ < 1 := lt_of_lt_of_le hw (min_le_left _ _)
  have h2 : ‖w‖ < h := lt_of_lt_of_le hw (min_le_right _ _)
  have a0 := abs_le.mp ((hc 0).trans h1.le)
  have a1 := abs_le.mp ((hc 1).trans h1.le)
  have a2 := abs_le.mp ((hc 2).trans h2.le)
  exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

/-- **the box `[-1, 1]² × [-h, h]` tiles space by translations** -/
theorem sbox_isTiling (h : ℝ) (hh : 0 < h) : IsTiling (sbox h) (fun p : Fin 1 × (Fin 3 → ℤ) =>
    (AffineIsometryEquiv.refl ℝ Space).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (sboxB h) p.2))) := by
  have hdet : rdet (sboxB h 0) (sboxB h 1) (sboxB h 2) = 8 * h := by simp [sboxB, rdet]; ring
  refine tiling_of_cells (b := sboxB h) (by rw [hdet]; positivity) (isCompact_sbox h) (convex_sbox h)
    (fun _ : Fin 1 => AffineIsometryEquiv.refl ℝ Space) ?_ ?_
  · intro k k' x hkx
    have hx : x ≠ 0 := fun hx => hkx ⟨Subsingleton.elim _ _, hx⟩
    simp only [AffineIsometryEquiv.coe_refl, image_id]
    rcases zc3' (x 2) with h2 | h2 | h2
    · refine null_of_sides (N := !₂[0, 0, 1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_
      · intro z hz; obtain ⟨_, _, _, _, _, b6⟩ := hz; simp [inner3]; linarith
      · rintro _ ⟨w, ⟨_, _, _, _, b5, _⟩, rfl⟩
        simp [inner3, latR_sboxB, vadd_eq_add]; nlinarith
    · refine null_of_sides (N := !₂[0, 0, -1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_
      · intro z hz; obtain ⟨_, _, _, _, b5, _⟩ := hz; simp [inner3]; linarith
      · rintro _ ⟨w, ⟨_, _, _, _, _, b6⟩, rfl⟩
        simp [inner3, latR_sboxB, vadd_eq_add]; nlinarith
    · rcases zc3' (x 0) with h0 | h0 | h0
      · refine null_of_sides (N := !₂[1, 0, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
        · intro z hz; obtain ⟨_, b2, _, _, _, _⟩ := hz; simp [inner3]; linarith
        · rintro _ ⟨w, ⟨b1, _, _, _, _, _⟩, rfl⟩
          simp [inner3, latR_sboxB, vadd_eq_add]; linarith
      · refine null_of_sides (N := !₂[-1, 0, 0]) (c := 1) (ne_zero_of_coord 0 (by simp)) ?_ ?_
        · intro z hz; obtain ⟨b1, _, _, _, _, _⟩ := hz; simp [inner3]; linarith
        · rintro _ ⟨w, ⟨_, b2, _, _, _, _⟩, rfl⟩
          simp [inner3, latR_sboxB, vadd_eq_add]; linarith
      · rcases zc3' (x 1) with h1 | h1 | h1
        · refine null_of_sides (N := !₂[0, 1, 0]) (c := 1) (ne_zero_of_coord 1 (by simp)) ?_ ?_
          · intro z hz; obtain ⟨_, _, _, b4, _, _⟩ := hz; simp [inner3]; linarith
          · rintro _ ⟨w, ⟨_, _, b3, _, _, _⟩, rfl⟩
            simp [inner3, latR_sboxB, vadd_eq_add]; linarith
        · refine null_of_sides (N := !₂[0, -1, 0]) (c := 1) (ne_zero_of_coord 1 (by simp)) ?_ ?_
          · intro z hz; obtain ⟨_, _, b3, _, _, _⟩ := hz; simp [inner3]; linarith
          · rintro _ ⟨w, ⟨_, _, _, b4, _, _⟩, rfl⟩
            simp [inner3, latR_sboxB, vadd_eq_add]; linarith
        · exfalso; apply hx
          have e0 : x 0 = 0 := by exact_mod_cast h0
          have e1 : x 1 = 0 := by exact_mod_cast h1
          have e2 : x 2 = 0 := by exact_mod_cast h2
          funext r; fin_cases r <;> simp [e0, e1, e2]
  · simp only [Finset.univ_unique, Finset.sum_singleton, AffineIsometryEquiv.coe_refl, image_id, volume_sbox h hh, hdet]
    exact le_of_eq (by rw [abs_of_pos (by positivity)])

/-- **the box `[-1, 1]² × [-h, h]` fills space** -/
theorem sbox_fillsSpace (h : ℝ) (hh : 0 < h) : FillsSpace (sbox h) := ⟨_, _, sbox_isTiling h hh⟩

/-! ### 8-XXIV -/

section XXIV

variable {f H h : ℝ}

theorem pinFam_z (k : Fin 8) (p : Space) : pinFam k p 2 = p 2 ∨ pinFam k p 2 = -p 2 := by
  fin_cases k <;> simp [pinFam, pm0_apply, pm1_apply, pm2_apply, pm3_apply, pm4_apply, pm5_apply, pm6_apply, pm7_apply]

/-- the slab `|z| ≤ h` -/
def zslab (h : ℝ) : Set Space := {z | -h ≤ z 2 ∧ z 2 ≤ h}

theorem isClosed_zslab (h : ℝ) : IsClosed (zslab h) := by
  simp only [zslab, ofPred_and]
  exact (isClosed_le continuous_const (by fun_prop)).inter (isClosed_le (by fun_prop) continuous_const)

theorem convex_zslab (h : ℝ) : Convex ℝ (zslab h) := by
  intro x hx y hy a b ha hb hab
  obtain ⟨h1, h2⟩ := hx
  obtain ⟨k1, k2⟩ := hy
  simp only [zslab, mem_setOf_eq, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
  constructor <;> nlinarith [mul_le_mul_of_nonneg_left h1 ha, mul_le_mul_of_nonneg_left k1 hb,
    mul_le_mul_of_nonneg_left h2 ha, mul_le_mul_of_nonneg_left k2 hb]

/-- the tiling of Part III's pinwheel piece of height `H` -/
noncomputable def pinHG (hH : 0 < H) (p : Fin 8 × (Fin 3 → ℤ)) : Space ≃ᵃⁱ[ℝ] Space :=
  (pinFam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (zE hH (latR (pinB 0) p.2)))

theorem pinH_isTiling (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) : IsTiling (pinH f 0 H) (pinHG hH) := by
  have h := tiles_map (zE hH) (h := pinHG hH) ?_ (pin_isTiling (g := 0) hf0 (by linarith) le_rfl)
  · have e := pinH_eq (f := f) (g := 0) hH
    rw [zero_div] at e
    rwa [e] at h
  · rintro ⟨k, x⟩ z
    simp only [pinHG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, map_add, pinFam_zE hH]

/-- a point of a copy `pinFam k '' pinH` -/
theorem pinFam_pinH (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (k : Fin 8) {w : Space}
    (hw : w ∈ pinFam k '' pinH f 0 H) :
    -1 ≤ w 0 ∧ w 0 ≤ 1 ∧ -1 ≤ w 1 ∧ w 1 ≤ 1 ∧ -H ≤ w 2 ∧ w 2 ≤ H := by
  have e := pinH_eq (f := f) (g := 0) hH
  rw [zero_div] at e
  rw [← e] at hw
  obtain ⟨_, ⟨q, hq, rfl⟩, rfl⟩ := hw
  rw [pinFam_zE hH, zE_apply]
  obtain ⟨b1, b2, b3, b4, b5, b6⟩ := pinFam_box hf0 (by linarith) le_rfl k _ ⟨q, hq, rfl⟩
  simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons]
  refine ⟨b1, b2, b3, b4, ?_, ?_⟩ <;> nlinarith

theorem zE_latR (hH : 0 < H) (x : Fin 3 → ℤ) :
    zE hH (latR (pinB 0) x) = !₂[2 * (x 0 : ℝ), 2 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] := by
  rw [latR_pinB, zE_apply]; ext i; fin_cases i <;> simp

variable (f H h) in
/-- **Goldberg's 8-XXIV**: Part III's pinwheel piece of height `H` (7-XXVII) cut by the slab `|z| ≤ h` -/
def goldberg8XXIV : Set Space := pinH f 0 H ∩ zslab h

/-- **every slice of 7-XXVII fills space** (8-XXIV) -/
theorem goldberg8XXIV_fillsSpace (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H) :
    FillsSpace (goldberg8XXIV f H h) := by
  refine fillsSpace_slice (pinH_isTiling hf0 hf1 hH) (sbox_fillsSpace h hh) (isClosed_sbox h) (convex_sbox h)
    (sbox_interior h hh) (isClosed_zslab h) (convex_zslab h) (fun k : Fin 8 => (k, (0 : Fin 3 → ℤ)))
    (fun a b hab => (Prod.mk.inj hab).1) ?_ ?_
  · intro k
    rintro _ ⟨p, ⟨hp, hs1, hs2⟩, rfl⟩
    simp only [pinHG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, latR_zero, map_zero, zero_add]
    obtain ⟨b1, b2, b3, b4, _, _⟩ := pinFam_pinH hf0 hf1 hH k ⟨p, hp, rfl⟩
    refine ⟨b1, b2, b3, b4, ?_⟩
    rcases pinFam_z k p with e | e <;> rw [e] <;> constructor <;> linarith
  · rintro z hz ⟨k, x⟩ ⟨p, hp, rfl⟩
    have hw := pinFam_pinH hf0 hf1 hH k ⟨p, hp, rfl⟩
    have hzw : pinHG hH (k, x) p = !₂[2 * (x 0 : ℝ), 2 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] + pinFam k p := by
      simp only [pinHG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
        vadd_eq_add, zE_latR]
    have l0 := lt_coord_of_mem_interior hz 0 (c := -1) (fun v hv => hv.1)
    have u0 := coord_lt_of_mem_interior hz 0 (c := 1) (fun v hv => hv.2.1)
    have l1 := lt_coord_of_mem_interior hz 1 (c := -1) (fun v hv => hv.2.2.1)
    have u1 := coord_lt_of_mem_interior hz 1 (c := 1) (fun v hv => hv.2.2.2.1)
    have l2 := lt_coord_of_mem_interior hz 2 (c := -h) (fun v hv => hv.2.2.2.2.1)
    have u2 := coord_lt_of_mem_interior hz 2 (c := h) (fun v hv => hv.2.2.2.2.2)
    rw [hzw] at l0 u0 l1 u1 l2 u2
    simp only [PiLp.add_apply, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons] at l0 u0 l1 u1 l2 u2
    obtain ⟨b1, b2, b3, b4, b5, b6⟩ := hw
    have e0 : (x 0 : ℝ) = 0 := by
      rcases zc3' (x 0) with c | c | c
      · nlinarith
      · nlinarith
      · exact c
    have e1 : (x 1 : ℝ) = 0 := by
      rcases zc3' (x 1) with c | c | c
      · nlinarith
      · nlinarith
      · exact c
    have e2 : (x 2 : ℝ) = 0 := by
      rcases zc3' (x 2) with c | c | c
      · nlinarith
      · nlinarith
      · exact c
    have hx : x = 0 := by
      have f0 : x 0 = 0 := by exact_mod_cast e0
      have f1 : x 1 = 0 := by exact_mod_cast e1
      have f2 : x 2 = 0 := by exact_mod_cast e2
      funext r; fin_cases r <;> simp [f0, f1, f2]
    subst hx
    refine ⟨k, rfl, p, ⟨hp, ?_⟩, rfl⟩
    simp only [Pi.zero_apply, Int.cast_zero, mul_zero, zero_add] at l2 u2
    rcases pinFam_z k p with e | e <;> rw [e] at l2 u2 <;> constructor <;> linarith

end XXIV

end GoldbergRevisited
