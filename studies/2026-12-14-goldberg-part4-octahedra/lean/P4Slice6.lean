module

public import GoldbergRevisited.P4Slice3
public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 8-XXV (the hexagonal pinwheel sliced at top and bottom) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXV, "1/12 of the hexagonal prism: slices
off 7-XXVIII" (F66, 17 edges, 2204-1(10)).

* `hexS_fillsSpace`: the regular hexagonal prism of circumradius 1 and height `2h` (`hexS h`, eight half-spaces) tiles space by
  the lattice `(3/2, √3/2, 0)`, `(0, √3, 0)`, `(0, 0, 2h)` (`tiling_of_cells`): lattice translates are separated by its slabs,
  and its volume is at least the covolume `3√3 h`, since it holds three rhombic prisms (`p4rh1`, `p4rh2`, `p4rh3`, translated
  linear images of the box `[-1, 1]² × [-h, h]`, each of volume `√3 h`, meeting in planes).
* `goldberg8XXV_fillsSpace`: Part III's hexagonal pinwheel `pin6H f 0 H` (7-XXVIII, twelve per hexagonal prism of height `2H`)
  cut by the slab `|z| ≤ h`, `0 < h ≤ H` (`fillsSpace_slice`, `P4Slice.lean`), for all `0 ≤ f ≤ 1/2`. Goldberg's 8-XXV is
  `f < 1/2`, `h < H` (F8, 17 edges, 2204-1(10), checked exactly in the Part IV study, `exact_slice25_26.py`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

/-- the half-space `n₀ x + n₁ y + n₂ z ≤ c` -/
def hsp (n0 n1 n2 c : ℝ) : Set Space := {z | n0 * z 0 + n1 * z 1 + n2 * z 2 ≤ c}

theorem convex_hsp (n0 n1 n2 c : ℝ) : Convex ℝ (hsp n0 n1 n2 c) :=
  convex_halfSpace_le (f := fun z : Space => n0 * z 0 + n1 * z 1 + n2 * z 2)
    ⟨fun x y => by simp only [PiLp.add_apply]; ring, fun a x => by simp only [PiLp.smul_apply, smul_eq_mul]; ring⟩ c

theorem isClosed_hsp (n0 n1 n2 c : ℝ) : IsClosed (hsp n0 n1 n2 c) := isClosed_le (by fun_prop) continuous_const

/-- **the regular hexagonal prism** of circumradius 1 and height `2h` -/
noncomputable def hexS (h : ℝ) : Set Space :=
  hsp 0 1 0 (sq3 / 2) ∩ hsp 0 (-1) 0 (sq3 / 2) ∩ hsp sq3 1 0 sq3 ∩ hsp (-sq3) (-1) 0 sq3 ∩ hsp (-sq3) 1 0 sq3 ∩
    hsp sq3 (-1) 0 sq3 ∩ hsp 0 0 1 h ∩ hsp 0 0 (-1) h

theorem mem_hexS {h : ℝ} {z : Space} : z ∈ hexS h ↔ z 1 ≤ sq3 / 2 ∧ -(sq3 / 2) ≤ z 1 ∧ sq3 * z 0 + z 1 ≤ sq3 ∧
    -sq3 ≤ sq3 * z 0 + z 1 ∧ -sq3 * z 0 + z 1 ≤ sq3 ∧ -sq3 ≤ -sq3 * z 0 + z 1 ∧ -h ≤ z 2 ∧ z 2 ≤ h := by
  simp only [hexS, hsp, mem_inter_iff, mem_setOf_eq]
  constructor
  · rintro ⟨⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩, a7⟩, a8⟩
    refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨a1, a2, a3, a4, a5, a6, a7, a8⟩
    refine ⟨⟨⟨⟨⟨⟨⟨by linarith, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩,
      by linarith⟩

theorem convex_hexS (h : ℝ) : Convex ℝ (hexS h) := by
  unfold hexS
  repeat' apply Convex.inter
  all_goals exact convex_hsp _ _ _ _

theorem isClosed_hexS (h : ℝ) : IsClosed (hexS h) := by
  unfold hexS
  repeat' apply IsClosed.inter
  all_goals exact isClosed_hsp _ _ _ _

theorem hexS_sub_sbox (h : ℝ) : hexS h ⊆ sbox h := by
  intro z hz
  obtain ⟨a1, a2, a3, a4, a5, a6, a7, a8⟩ := mem_hexS.mp hz
  have hs := sq3_pos
  have lo : sq3 / 2 < 1 := by nlinarith [sq3_mul]
  refine ⟨?_, ?_, by linarith, by linarith, a7, a8⟩
  · nlinarith
  · nlinarith

theorem isCompact_hexS (h : ℝ) : IsCompact (hexS h) :=
  (isCompact_sbox h).of_isClosed_subset (isClosed_hexS h) (hexS_sub_sbox h)

theorem hexS_interior (h : ℝ) (hh : 0 < h) : (interior (hexS h)).Nonempty := by
  have hs := sq3_pos
  set U : Set Space := {z | z 1 < sq3 / 2} ∩ {z | -(sq3 / 2) < z 1} ∩ {z | sq3 * z 0 + z 1 < sq3} ∩
    {z | -sq3 < sq3 * z 0 + z 1} ∩ {z | -sq3 * z 0 + z 1 < sq3} ∩ {z | -sq3 < -sq3 * z 0 + z 1} ∩ {z | -h < z 2} ∩
    {z | z 2 < h}
  have hU : IsOpen U := by
    refine ((((((((isOpen_lt ?_ continuous_const).inter (isOpen_lt continuous_const ?_)).inter
      (isOpen_lt ?_ continuous_const)).inter (isOpen_lt continuous_const ?_)).inter
      (isOpen_lt ?_ continuous_const)).inter (isOpen_lt continuous_const ?_)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const)) <;> fun_prop
  have hUQ : U ⊆ hexS h := by
    rintro z ⟨⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩, a7⟩, a8⟩
    exact mem_hexS.mpr ⟨a1.le, a2.le, a3.le, a4.le, a5.le, a6.le, a7.le, a8.le⟩
  refine ⟨0, interior_maximal hUQ hU ?_⟩
  simp only [U, mem_inter_iff, mem_setOf_eq, PiLp.zero_apply, mul_zero, add_zero]
  refine ⟨⟨⟨⟨⟨⟨⟨by linarith, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩, by linarith⟩,
    by linarith⟩

/-! ### Three rhombic prisms in the hexagonal prism -/

/-- a rhombic prism: the box `[-1, 1]² × [-h, h]` under `p ↦ T + p₀ a + p₁ b + p₂ e₃` -/
noncomputable def p4rhom (T a b : Space) (h : ℝ) : Set Space := T +ᵥ (colMap a b !₂[0, 0, 1] '' sbox h)

theorem volume_p4rhom (T a b : Space) {h : ℝ} (hh : 0 < h) :
    volume (p4rhom T a b h) = ENNReal.ofReal (|rdet a b !₂[0, 0, 1]| * (8 * h)) := by
  rw [p4rhom, measure_vadd, Measure.addHaar_image_linearMap, det_colMap, volume_sbox h hh,
    ← ENNReal.ofReal_mul (abs_nonneg _)]

theorem isCompact_p4rhom (T a b : Space) (h : ℝ) : IsCompact (p4rhom T a b h) := by
  rw [p4rhom, ← image_vadd]
  exact ((isCompact_sbox h).image (colMap a b !₂[0, 0, 1]).continuous_of_finiteDimensional).image
    (continuous_const.add continuous_id)

noncomputable def V1h : Space := !₂[1 / 4, sq3 / 4, 0]
noncomputable def V2h : Space := !₂[-1 / 2, 0, 0]
noncomputable def V3h : Space := !₂[1 / 4, -sq3 / 4, 0]
noncomputable def A0h : Space := !₂[1 / 2, 0, 0]
noncomputable def A2h : Space := !₂[-1 / 4, sq3 / 4, 0]
noncomputable def A4h : Space := !₂[-1 / 4, -sq3 / 4, 0]

/-- the rhombic prisms between the corner directions `0°, 120°`, `120°, 240°`, `240°, 360°` -/
noncomputable def p4rh1 (h : ℝ) : Set Space := p4rhom V1h A0h A2h h
noncomputable def p4rh2 (h : ℝ) : Set Space := p4rhom V2h A2h A4h h
noncomputable def p4rh3 (h : ℝ) : Set Space := p4rhom V3h A4h A0h h

theorem p4rhom_pt {T a b : Space} {h : ℝ} {z : Space} (hz : z ∈ p4rhom T a b h) :
    ∃ p ∈ sbox h, z = !₂[T 0 + p 0 * a 0 + p 1 * b 0, T 1 + p 0 * a 1 + p 1 * b 1, T 2 + p 0 * a 2 + p 1 * b 2 + p 2] := by
  obtain ⟨_, ⟨p, hp, rfl⟩, rfl⟩ := hz
  refine ⟨p, hp, ?_⟩
  ext i; fin_cases i <;> simp [colMap_apply, vadd_eq_add] <;> ring

set_option maxHeartbeats 1000000 in
theorem p4rh_sub (h : ℝ) : p4rh1 h ∪ p4rh2 h ∪ p4rh3 h ⊆ hexS h := by
  have hs := sq3_pos
  have hm := sq3_mul
  rintro z ((hz | hz) | hz) <;> obtain ⟨p, ⟨b1, b2, b3, b4, b5, b6⟩, rfl⟩ := p4rhom_pt hz <;>
    simp only [V1h, V2h, V3h, A0h, A2h, A4h, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] <;>
    refine mem_hexS.mpr ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [PiLp.toLp_apply, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] <;>
    nlinarith [mul_nonneg (sub_nonneg.2 b1) hs.le, mul_nonneg (sub_nonneg.2 b2) hs.le,
      mul_nonneg (sub_nonneg.2 b3) hs.le, mul_nonneg (sub_nonneg.2 b4) hs.le]

theorem p4rh_null12 (h : ℝ) : volume (p4rh1 h ∩ p4rh2 h) = 0 := by
  have hs := sq3_pos
  have hm := sq3_mul
  refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_ <;> intro z hz <;>
    obtain ⟨p, ⟨b1, b2, b3, b4, b5, b6⟩, rfl⟩ := p4rhom_pt hz <;>
    simp [inner3, V1h, V2h, A0h, A2h, A4h] <;>
    nlinarith [mul_nonneg (sub_nonneg.2 b1) hs.le, mul_nonneg (sub_nonneg.2 b2) hs.le,
      mul_nonneg (sub_nonneg.2 b3) hs.le, mul_nonneg (sub_nonneg.2 b4) hs.le]

theorem p4rh_null23 (h : ℝ) : volume (p4rh2 h ∩ p4rh3 h) = 0 := by
  have hs := sq3_pos
  have hm := sq3_mul
  refine null_of_sides (N := !₂[sq3, -1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_ <;> intro z hz <;>
    obtain ⟨p, ⟨b1, b2, b3, b4, b5, b6⟩, rfl⟩ := p4rhom_pt hz <;>
    simp [inner3, V2h, V3h, A0h, A2h, A4h] <;>
    nlinarith [mul_nonneg (sub_nonneg.2 b1) hs.le, mul_nonneg (sub_nonneg.2 b2) hs.le,
      mul_nonneg (sub_nonneg.2 b3) hs.le, mul_nonneg (sub_nonneg.2 b4) hs.le]

theorem p4rh_null13 (h : ℝ) : volume (p4rh1 h ∩ p4rh3 h) = 0 := by
  have hs := sq3_pos
  have hm := sq3_mul
  refine null_of_sides (N := !₂[0, -1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_ <;> intro z hz <;>
    obtain ⟨p, ⟨b1, b2, b3, b4, b5, b6⟩, rfl⟩ := p4rhom_pt hz <;>
    simp [inner3, V1h, V3h, A0h, A2h, A4h] <;>
    nlinarith [mul_nonneg (sub_nonneg.2 b1) hs.le, mul_nonneg (sub_nonneg.2 b2) hs.le,
      mul_nonneg (sub_nonneg.2 b3) hs.le, mul_nonneg (sub_nonneg.2 b4) hs.le]

theorem volume_hexS_ge (h : ℝ) (hh : 0 < h) : ENNReal.ofReal (3 * sq3 * h) ≤ volume (hexS h) := by
  have hs := sq3_pos
  have v : ∀ a b : Space, a = A0h ∧ b = A2h ∨ a = A2h ∧ b = A4h ∨ a = A4h ∧ b = A0h →
      |rdet a b !₂[0, 0, 1]| * (8 * h) = sq3 * h := by
    rintro a b (⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩) <;> simp [rdet, A0h, A2h, A4h] <;>
      first | (rw [abs_of_pos (by nlinarith)]; ring) | (rw [abs_of_neg (by nlinarith)]; ring)
  have m1 : volume (p4rh1 h) = ENNReal.ofReal (sq3 * h) := by
    rw [p4rh1, volume_p4rhom _ _ _ hh, v _ _ (Or.inl ⟨rfl, rfl⟩)]
  have m2 : volume (p4rh2 h) = ENNReal.ofReal (sq3 * h) := by
    rw [p4rh2, volume_p4rhom _ _ _ hh, v _ _ (Or.inr (Or.inl ⟨rfl, rfl⟩))]
  have m3 : volume (p4rh3 h) = ENNReal.ofReal (sq3 * h) := by
    rw [p4rh3, volume_p4rhom _ _ _ hh, v _ _ (Or.inr (Or.inr ⟨rfl, rfl⟩))]
  have n3 : NullMeasurableSet (p4rh3 h) := (isCompact_p4rhom _ _ _ h).isClosed.measurableSet.nullMeasurableSet
  have n2 : NullMeasurableSet (p4rh2 h) := (isCompact_p4rhom _ _ _ h).isClosed.measurableSet.nullMeasurableSet
  have u12 : volume (p4rh1 h ∪ p4rh2 h) = volume (p4rh1 h) + volume (p4rh2 h) := measure_union₀ n2 (p4rh_null12 h)
  have u : volume (p4rh1 h ∪ p4rh2 h ∪ p4rh3 h) = volume (p4rh1 h ∪ p4rh2 h) + volume (p4rh3 h) := by
    refine measure_union₀ n3 ?_
    show volume ((p4rh1 h ∪ p4rh2 h) ∩ p4rh3 h) = 0
    rw [union_inter_distrib_right]
    exact measure_union_null (p4rh_null13 h) (p4rh_null23 h)
  calc ENNReal.ofReal (3 * sq3 * h) = volume (p4rh1 h ∪ p4rh2 h ∪ p4rh3 h) := by
        rw [u, u12, m1, m2, m3, ← ENNReal.ofReal_add (by positivity) (by positivity),
          ← ENNReal.ofReal_add (by positivity) (by positivity)]
        congr 1; ring
    _ ≤ volume (hexS h) := measure_mono (p4rh_sub h)

/-- the lattice of the hexagonal prism of height `2h` -/
noncomputable def hexSB (h : ℝ) : Fin 3 → Space := ![!₂[3 / 2, sq3 / 2, 0], !₂[0, sq3, 0], !₂[0, 0, 2 * h]]

theorem latR_hexSB (h : ℝ) (x : Fin 3 → ℤ) :
    latR (hexSB h) x = !₂[3 / 2 * (x 0 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), 2 * h * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, hexSB, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 2000000 in
/-- **the regular hexagonal prism of height `2h` tiles space by translations** -/
theorem hexS_isTiling (h : ℝ) (hh : 0 < h) : IsTiling (hexS h) (fun p : Fin 1 × (Fin 3 → ℤ) =>
    (AffineIsometryEquiv.refl ℝ Space).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (hexSB h) p.2))) := by
  have hs := sq3_pos
  have hdet : rdet (hexSB h 0) (hexSB h 1) (hexSB h 2) = 3 * sq3 * h := by simp [hexSB, rdet]; ring
  refine tiling_of_cells (b := hexSB h) (by rw [hdet]; positivity) (isCompact_hexS h) (convex_hexS h)
    (fun _ : Fin 1 => AffineIsometryEquiv.refl ℝ Space) ?_ ?_
  · intro k k' x hkx
    have hx : x ≠ 0 := fun hx => hkx ⟨Subsingleton.elim _ _, hx⟩
    simp only [AffineIsometryEquiv.coe_refl, image_id]
    have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ =>
      hx (funext fun r => by fin_cases r <;> simp [a, b, c])
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ 2 ≤ x 0 + 2 * x 1 ∨ x 0 + 2 * x 1 ≤ -2 ∨ 2 ≤ 2 * x 0 + x 1 ∨
        2 * x 0 + x 1 ≤ -2 ∨ 2 ≤ x 1 - x 0 ∨ x 1 - x 0 ≤ -2) with c | c | c | c | c | c | c | c
    · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast c
      refine null_of_sides (N := !₂[0, 0, 1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.2.2.2.2.2]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]; nlinarith [this.2.2.2.2.2.2.1]
    · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast c
      refine null_of_sides (N := !₂[0, 0, -1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.2.2.2.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]; nlinarith [this.2.2.2.2.2.2.2]
    · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast c
      refine null_of_sides (N := !₂[0, 1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]; nlinarith [this.2.1, mul_le_mul_of_nonneg_left hr hs.le]
    · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast c
      refine null_of_sides (N := !₂[0, -1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]; nlinarith [this.1, mul_le_mul_of_nonneg_left hr hs.le]
    · have hr : (2 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast c
      refine null_of_sides (N := !₂[sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]
        nlinarith [this.2.2.2.1, mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
    · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast c
      refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]
        nlinarith [this.2.2.1, mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
    · have hr : (2 : ℝ) ≤ (x 1 : ℝ) - (x 0 : ℝ) := by exact_mod_cast c
      refine null_of_sides (N := !₂[-sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.2.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]
        nlinarith [this.2.2.2.2.2.1, mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
    · have hr : (x 1 : ℝ) - (x 0 : ℝ) ≤ -2 := by exact_mod_cast c
      refine null_of_sides (N := !₂[sq3, -1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
      · intro z hz; have := mem_hexS.mp hz; simp [inner3]; linarith [this.2.2.2.2.2.1]
      · rintro _ ⟨w, hw, rfl⟩; have := mem_hexS.mp hw
        simp [inner3, latR_hexSB, vadd_eq_add]
        nlinarith [this.2.2.2.2.1, mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · simp only [Finset.univ_unique, Finset.sum_singleton, AffineIsometryEquiv.coe_refl, image_id, hdet]
    rw [abs_of_pos (by positivity)]
    exact volume_hexS_ge h hh

/-- **the regular hexagonal prism of height `2h` fills space** -/
theorem hexS_fillsSpace (h : ℝ) (hh : 0 < h) : FillsSpace (hexS h) := ⟨_, _, hexS_isTiling h hh⟩

/-! ### 8-XXV -/

section XXV

variable {f H h : ℝ}

theorem pin6Fam_z (k : Fin 12) (p : Space) : pin6Fam k p 2 = p 2 ∨ pin6Fam k p 2 = -p 2 := by
  fin_cases k <;> simp [pin6Fam, q0_apply, q1_apply, q2_apply, q3_apply, q4_apply, q5_apply, q6_apply,
    q7_apply, q8_apply, q9_apply, q10_apply, q11_apply]

/-- the tiling of Part III's hexagonal pinwheel piece of height `H` -/
noncomputable def pin6HG (hH : 0 < H) (p : Fin 12 × (Fin 3 → ℤ)) : Space ≃ᵃⁱ[ℝ] Space :=
  (pin6Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (z6E hH (latR (pin6B 0) p.2)))

theorem pin6H_isTiling (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) : IsTiling (pin6H f 0 H) (pin6HG hH) := by
  have h := tiles_map (z6E hH) (h := pin6HG hH) ?_ (pin6_isTiling (g := 0) hf0 (by linarith) le_rfl)
  · have e := pin6H_eq (f := f) (g := 0) hH
    rw [zero_div] at e
    rwa [e] at h
  · rintro ⟨k, x⟩ z
    simp only [pin6HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, map_add, pin6Fam_z6E hH]

theorem pin6Fam_pin6H (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (k : Fin 12) {w : Space}
    (hw : w ∈ pin6Fam k '' pin6H f 0 H) :
    w 1 ≤ sq3 / 2 ∧ -(sq3 / 2) ≤ w 1 ∧ sq3 * w 0 + w 1 ≤ sq3 ∧ -sq3 ≤ sq3 * w 0 + w 1 ∧
      -sq3 * w 0 + w 1 ≤ sq3 ∧ -sq3 ≤ -sq3 * w 0 + w 1 ∧ -H ≤ w 2 ∧ w 2 ≤ H := by
  have e := pin6H_eq (f := f) (g := 0) hH
  rw [zero_div] at e
  rw [← e] at hw
  obtain ⟨_, ⟨q, hq, rfl⟩, rfl⟩ := hw
  rw [pin6Fam_z6E hH, z6E_apply]
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := pin6Fam_box hf0 (by linarith) le_rfl k _ ⟨q, hq, rfl⟩
  simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons]
  refine ⟨b1, b2, b3, b4, b5, b6, ?_, ?_⟩ <;> nlinarith

variable (f H h) in
/-- **Goldberg's 8-XXV**: Part III's hexagonal pinwheel piece of height `H` (7-XXVIII) cut by the slab `|z| ≤ h` -/
def goldberg8XXV : Set Space := pin6H f 0 H ∩ zslab h

set_option maxHeartbeats 2000000 in
/-- **every slice of 7-XXVIII fills space** (8-XXV) -/
theorem goldberg8XXV_fillsSpace (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H) :
    FillsSpace (goldberg8XXV f H h) := by
  have hs := sq3_pos
  refine fillsSpace_slice (pin6H_isTiling hf0 hf1 hH) (hexS_fillsSpace h hh) (isClosed_hexS h)
    (convex_hexS h) (hexS_interior h hh) (isClosed_zslab h) (convex_zslab h)
    (fun k : Fin 12 => (k, (0 : Fin 3 → ℤ))) (fun a b hab => (Prod.mk.inj hab).1) ?_ ?_
  · intro k
    rintro _ ⟨p, ⟨hp, hs1, hs2⟩, rfl⟩
    simp only [pin6HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, latR_zero, map_zero, zero_add]
    obtain ⟨b1, b2, b3, b4, b5, b6, _, _⟩ := pin6Fam_pin6H hf0 hf1 hH k ⟨p, hp, rfl⟩
    refine mem_hexS.mpr ⟨b1, b2, b3, b4, b5, b6, ?_⟩
    rcases pin6Fam_z k p with e | e <;> rw [e] <;> constructor <;> linarith
  · rintro z hz ⟨k, x⟩ ⟨p, hp, rfl⟩
    have hw := pin6Fam_pin6H hf0 hf1 hH k ⟨p, hp, rfl⟩
    have hzw : pin6HG hH (k, x) p =
        !₂[3 / 2 * (x 0 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] + pin6Fam k p := by
      simp only [pin6HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
        vadd_eq_add, z6E_latR]
    have a1 := coord_lt_of_mem_interior hz 1 (c := sq3 / 2) (fun v hv => (mem_hexS.mp hv).1)
    have a2 := lt_coord_of_mem_interior hz 1 (c := -(sq3 / 2)) (fun v hv => (mem_hexS.mp hv).2.1)
    have a3 := lin_lt_of_mem_interior hz (n0 := sq3) (n1 := 1) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_hexS.mp hv).2.2.1; linarith)
    have a4 := lin_lt_of_mem_interior hz (n0 := -sq3) (n1 := -1) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_hexS.mp hv).2.2.2.1; linarith)
    have a5 := lin_lt_of_mem_interior hz (n0 := -sq3) (n1 := 1) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_hexS.mp hv).2.2.2.2.1; linarith)
    have a6 := lin_lt_of_mem_interior hz (n0 := sq3) (n1 := -1) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_hexS.mp hv).2.2.2.2.2.1; linarith)
    have l2 := lt_coord_of_mem_interior hz 2 (c := -h) (fun v hv => (mem_hexS.mp hv).2.2.2.2.2.2.1)
    have u2 := coord_lt_of_mem_interior hz 2 (c := h) (fun v hv => (mem_hexS.mp hv).2.2.2.2.2.2.2)
    rw [hzw] at a1 a2 a3 a4 a5 a6 l2 u2
    simp only [PiLp.add_apply, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons] at a1 a2 a3 a4 a5 a6 l2 u2
    obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := hw
    have hx : x = 0 := by
      by_contra hx
      have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ =>
        hx (funext fun r => by fin_cases r <;> simp [a, b, c])
      rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ 2 ≤ x 0 + 2 * x 1 ∨ x 0 + 2 * x 1 ≤ -2 ∨ 2 ≤ 2 * x 0 + x 1 ∨
          2 * x 0 + x 1 ≤ -2 ∨ 2 ≤ x 1 - x 0 ∨ x 1 - x 0 ≤ -2) with c | c | c | c | c | c | c | c
      · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hH.le]
      · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hH.le]
      · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
      · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
      · have hr : (2 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
      · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
      · have hr : (2 : ℝ) ≤ (x 1 : ℝ) - (x 0 : ℝ) := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
      · have hr : (x 1 : ℝ) - (x 0 : ℝ) ≤ -2 := by exact_mod_cast c
        nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
    subst hx
    refine ⟨k, rfl, p, ⟨hp, ?_⟩, rfl⟩
    simp only [Pi.zero_apply, Int.cast_zero, mul_zero, zero_add] at l2 u2
    rcases pin6Fam_z k p with e | e <;> rw [e] at l2 u2 <;> constructor <;> linarith

end XXV

end GoldbergRevisited
