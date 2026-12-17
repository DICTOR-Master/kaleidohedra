module

public import GoldbergRevisited.P4Slice
public import GoldbergRevisited.Hepta7XXIX

@[expose] public section

/-!
# Goldberg's 8-XXVI (the triangular pinwheel sliced at top and bottom) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXVI, "1/6 of the triangular prism: slices
off 7-XXIX" (F66, 17 edges, 2204-1(10)).

Part III's triangular pinwheel `pin3H f 0 H` (7-XXIX) tiles space by twelve motions and the lattice `(3/2, √3/2, 0)`,
`(0, √3, 0)`, `(0, 0, 2H)`; the twelve copies fill the rhombic prism (two triangular prisms). Cut by the slab `|z| ≤ h`
(`0 < h ≤ H`), the twelve slices fill the rhombic prism of height `2h`, which is a linear image of the box `[-1, 1]² × [-h, h]`
translated (`p4rhQ`), so it tiles by the image of the box lattice (`tiles_map`). `fillsSpace_slice` (`P4Slice.lean`) then gives
`goldberg8XXVI_fillsSpace` for all `0 ≤ f ≤ 1/2`, `0 < h ≤ H`. Goldberg's 8-XXVI is `f < 1/2`, `h < H` (F8, 17 edges,
2204-1(10), checked exactly in the Part IV study, `exact_slice25_26.py`).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-! ### The rhombic prism of height `2h` -/

theorem p4rh_det : LinearMap.det (colMap !₂[3 / 4, sq3 / 4, 0] !₂[0, sq3 / 2, 0] !₂[0, 0, 1]) ≠ 0 := by
  rw [det_colMap]
  have e : rdet !₂[3 / 4, sq3 / 4, 0] !₂[0, sq3 / 2, 0] !₂[0, 0, 1] = 3 * sq3 / 8 := by simp [rdet]; ring
  rw [e]; have := sq3_pos; positivity

/-- the linear map taking the box to the rhombic prism (centred at the origin) -/
noncomputable def p4rhA : Space ≃L[ℝ] Space := (LinearMap.equivOfDetNeZero _ p4rh_det).toContinuousLinearEquiv

theorem p4rhA_apply (z : Space) : p4rhA z = !₂[3 / 4 * z 0, sq3 / 4 * z 0 + sq3 / 2 * z 1, z 2] := by
  show colMap _ _ _ z = _
  ext i; fin_cases i <;> simp [colMap] <;> ring

/-- the centre of the rhombic prism -/
noncomputable def p4rhT : Space := !₂[1 / 4, sq3 / 4, 0]

/-- **the rhombic prism** `-1/2 ≤ x ≤ 1`, `-√3 ≤ 3y - √3 x ≤ 2√3`, `|z| ≤ h` -/
noncomputable def p4rhQ (h : ℝ) : Set Space := AffineIsometryEquiv.constVAdd ℝ Space p4rhT '' (p4rhA '' sbox h)

theorem mem_p4rhQ {h : ℝ} {z : Space} : z ∈ p4rhQ h ↔ -(1 / 2) ≤ z 0 ∧ z 0 ≤ 1 ∧ -sq3 ≤ 3 * z 1 - sq3 * z 0 ∧
    3 * z 1 - sq3 * z 0 ≤ 2 * sq3 ∧ -h ≤ z 2 ∧ z 2 ≤ h := by
  have hs := sq3_pos
  have hm := sq3_mul
  constructor
  · rintro ⟨_, ⟨p, ⟨b1, b2, b3, b4, b5, b6⟩, rfl⟩, rfl⟩
    simp only [AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, p4rhA_apply, p4rhT, PiLp.add_apply, PiLp.toLp_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
    refine ⟨by linarith, by linarith, ?_, ?_, by linarith, by linarith⟩ <;> nlinarith
  · rintro ⟨b1, b2, b3, b4, b5, b6⟩
    refine ⟨p4rhA !₂[(4 * z 0 - 1) / 3, 2 * sq3 / 3 * z 1 - 2 * z 0 / 3 - 1 / 3, z 2],
      ⟨_, ⟨?_, ?_, ?_, ?_, ?_, ?_⟩, rfl⟩, ?_⟩
    all_goals simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]
    · linarith
    · linarith
    · nlinarith
    · nlinarith
    · linarith
    · linarith
    · show p4rhT + p4rhA _ = z
      rw [p4rhA_apply, p4rhT]
      ext i; fin_cases i <;> simp
      · ring
      · linear_combination (z 1 / 3) * hm

theorem p4rhQ_fillsSpace (h : ℝ) (hh : 0 < h) : FillsSpace (p4rhQ h) := by
  have h1 : FillsSpace (p4rhA '' sbox h) := ⟨_, fun p : Fin 1 × (Fin 3 → ℤ) =>
      (AffineIsometryEquiv.refl ℝ Space).trans (AffineIsometryEquiv.constVAdd ℝ Space (p4rhA (latR (sboxB h) p.2))),
    tiles_map p4rhA (fun i z => by simp [map_add]) (sbox_isTiling h hh)⟩
  exact fillsSpace_image _ h1

theorem isCompact_p4rhQ (h : ℝ) : IsCompact (p4rhQ h) :=
  ((isCompact_sbox h).image p4rhA.continuous).image (AffineIsometryEquiv.constVAdd ℝ Space p4rhT).continuous

theorem convex_p4rhQ (h : ℝ) : Convex ℝ (p4rhQ h) :=
  ((convex_sbox h).linear_image p4rhA.toLinearEquiv.toLinearMap).affine_image
    (AffineIsometryEquiv.constVAdd ℝ Space p4rhT).toAffineEquiv.toAffineMap

theorem p4rhQ_interior (h : ℝ) (hh : 0 < h) : (interior (p4rhQ h)).Nonempty := by
  have hs := sq3_pos
  set U : Set Space := {z | -(1 / 2) < z 0} ∩ {z | z 0 < 1} ∩ {z | -sq3 < 3 * z 1 - sq3 * z 0} ∩
    {z | 3 * z 1 - sq3 * z 0 < 2 * sq3} ∩ {z | -h < z 2} ∩ {z | z 2 < h}
  have hU : IsOpen U := by
    refine (((((isOpen_lt continuous_const ?_).inter (isOpen_lt ?_ continuous_const)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const) <;> fun_prop
  have hUQ : U ⊆ p4rhQ h := by
    rintro z ⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩
    exact mem_p4rhQ.mpr ⟨a1.le, a2.le, a3.le, a4.le, a5.le, a6.le⟩
  refine ⟨p4rhT, interior_maximal hUQ hU ?_⟩
  simp only [U, p4rhT, mem_inter_iff, mem_setOf_eq, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨⟨⟨⟨⟨by norm_num, by norm_num⟩, by nlinarith⟩, by nlinarith⟩, by linarith⟩, by linarith⟩

/-! ### 8-XXVI -/

section XXVI

variable {f H h : ℝ}

theorem pin3Fam_z (k : Fin 12) (p : Space) : pin3Fam k p 2 = p 2 ∨ pin3Fam k p 2 = -p 2 := by
  fin_cases k <;> simp [pin3Fam, tr0_apply, tr1_apply, tr2_apply, tr3_apply, tr4_apply, tr5_apply, tr6_apply,
    tr7_apply, tr8_apply, tr9_apply, tr10_apply, tr11_apply]

/-- the tiling of Part III's triangular pinwheel piece of height `H` -/
noncomputable def pin3HG (hH : 0 < H) (p : Fin 12 × (Fin 3 → ℤ)) : Space ≃ᵃⁱ[ℝ] Space :=
  (pin3Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (z6E hH (latR (pin6B 0) p.2)))

theorem pin3H_isTiling (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) : IsTiling (pin3H f 0 H) (pin3HG hH) := by
  have h := tiles_map (z6E hH) (h := pin3HG hH) ?_ (pin3_isTiling (g := 0) hf0 (by linarith) le_rfl)
  · have e := pin3H_eq (f := f) (g := 0) hH
    rw [zero_div] at e
    rwa [e] at h
  · rintro ⟨k, x⟩ z
    simp only [pin3HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, map_add, pin3Fam_z6E hH]

theorem pin3Fam_pin3H (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (k : Fin 12) {w : Space}
    (hw : w ∈ pin3Fam k '' pin3H f 0 H) :
    -(1 / 2) ≤ w 0 ∧ w 0 ≤ 1 ∧ -sq3 ≤ 3 * w 1 - sq3 * w 0 ∧ 3 * w 1 - sq3 * w 0 ≤ 2 * sq3 ∧ -H ≤ w 2 ∧ w 2 ≤ H := by
  have e := pin3H_eq (f := f) (g := 0) hH
  rw [zero_div] at e
  rw [← e] at hw
  obtain ⟨_, ⟨q, hq, rfl⟩, rfl⟩ := hw
  rw [pin3Fam_z6E hH, z6E_apply]
  obtain ⟨b1, b2, b3, b4, b5, b6⟩ := pin3Fam_box hf0 (by linarith) le_rfl k _ ⟨q, hq, rfl⟩
  simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons]
  refine ⟨b1, b2, b3, b4, ?_, ?_⟩ <;> nlinarith

theorem z6E_latR (hH : 0 < H) (x : Fin 3 → ℤ) :
    z6E hH (latR (pin6B 0) x) = !₂[3 / 2 * (x 0 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] := by
  rw [latR_pin6B (g := 0), z6E_apply]; ext i; fin_cases i <;> simp

variable (f H h) in
/-- **Goldberg's 8-XXVI**: Part III's triangular pinwheel piece of height `H` (7-XXIX) cut by the slab `|z| ≤ h` -/
def goldberg8XXVI : Set Space := pin3H f 0 H ∩ zslab h

/-- **every slice of 7-XXIX fills space** (8-XXVI) -/
theorem goldberg8XXVI_fillsSpace (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H) :
    FillsSpace (goldberg8XXVI f H h) := by
  have hs := sq3_pos
  refine fillsSpace_slice (pin3H_isTiling hf0 hf1 hH) (p4rhQ_fillsSpace h hh) (isCompact_p4rhQ h).isClosed
    (convex_p4rhQ h) (p4rhQ_interior h hh) (isClosed_zslab h) (convex_zslab h)
    (fun k : Fin 12 => (k, (0 : Fin 3 → ℤ))) (fun a b hab => (Prod.mk.inj hab).1) ?_ ?_
  · intro k
    rintro _ ⟨p, ⟨hp, hs1, hs2⟩, rfl⟩
    simp only [pin3HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, latR_zero, map_zero, zero_add]
    obtain ⟨b1, b2, b3, b4, _, _⟩ := pin3Fam_pin3H hf0 hf1 hH k ⟨p, hp, rfl⟩
    refine mem_p4rhQ.mpr ⟨b1, b2, b3, b4, ?_⟩
    rcases pin3Fam_z k p with e | e <;> rw [e] <;> constructor <;> linarith
  · rintro z hz ⟨k, x⟩ ⟨p, hp, rfl⟩
    have hw := pin3Fam_pin3H hf0 hf1 hH k ⟨p, hp, rfl⟩
    have hzw : pin3HG hH (k, x) p =
        !₂[3 / 2 * (x 0 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] + pin3Fam k p := by
      simp only [pin3HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
        vadd_eq_add, z6E_latR]
    have l0 := lt_coord_of_mem_interior hz 0 (c := -(1 / 2)) (fun v hv => (mem_p4rhQ.mp hv).1)
    have u0 := coord_lt_of_mem_interior hz 0 (c := 1) (fun v hv => (mem_p4rhQ.mp hv).2.1)
    have l1 := lin_lt_of_mem_interior hz (n0 := sq3) (n1 := -3) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_p4rhQ.mp hv).2.2.1; linarith)
    have u1 := lin_lt_of_mem_interior hz (n0 := -sq3) (n1 := 3) (n2 := 0) (c := 2 * sq3) (by positivity)
      (fun v hv => by have := (mem_p4rhQ.mp hv).2.2.2.1; linarith)
    have l2 := lt_coord_of_mem_interior hz 2 (c := -h) (fun v hv => (mem_p4rhQ.mp hv).2.2.2.2.1)
    have u2 := coord_lt_of_mem_interior hz 2 (c := h) (fun v hv => (mem_p4rhQ.mp hv).2.2.2.2.2)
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
      · nlinarith [mul_le_mul_of_nonneg_left c hs.le]
      · nlinarith [mul_le_mul_of_nonneg_left c hs.le]
      · exact c
    have e2 : (x 2 : ℝ) = 0 := by
      rcases zc3' (x 2) with c | c | c
      · nlinarith [mul_le_mul_of_nonneg_left c hH.le]
      · nlinarith [mul_le_mul_of_nonneg_left c hH.le]
      · exact c
    have hx : x = 0 := by
      have f0 : x 0 = 0 := by exact_mod_cast e0
      have f1 : x 1 = 0 := by exact_mod_cast e1
      have f2 : x 2 = 0 := by exact_mod_cast e2
      funext r; fin_cases r <;> simp [f0, f1, f2]
    subst hx
    refine ⟨k, rfl, p, ⟨hp, ?_⟩, rfl⟩
    simp only [Pi.zero_apply, Int.cast_zero, mul_zero, zero_add] at l2 u2
    rcases pin3Fam_z k p with e | e <;> rw [e] at l2 u2 <;> constructor <;> linarith

end XXVI

end GoldbergRevisited
