module

public import GoldbergRevisited.P4Slice3
public import GoldbergRevisited.P4Slice6

@[expose] public section

/-!
# Goldberg's 8-XXVII-0 (the triangular pinwheel cut by the regular hexagon, top and bottom removed) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335, Section 7: "Modification of six 7-XXIX
makes a hexagonal prism composed of six 8-XXVII. The removal of the bottom prism makes 8-XXVII-0" (table: F206, 15 edges,
224-36).

Part III's triangular pinwheel `pin3H f 0 H` (7-XXIX) lies in the equilateral triangular prism of circumradius 1. Cut by the
regular hexagonal prism `hexT h` of inradius `1/2` and height `2h` (`0 < h ≤ H`), the six copies of the triangular prism at
the origin (motions `tr0`-`tr5`, which keep the hexagon) fill `hexT h`, and no other copy of the tiling meets its interior
(the six copies of the neighbouring triangular prism lie beyond the edge line `x + √3 y = 1`). `hexT h` is a linear image of
the hexagonal prism `hexS h` (`P4Slice6.lean`), so it tiles (`tiles_map`); `fillsSpace_slice` gives
`goldberg8XXVII0_fillsSpace` for all `0 ≤ f ≤ 1/2`, `0 < h ≤ H`. Goldberg's 8-XXVII-0 is the member `h = H - p`, `p` the
height of the bottom prism of 8-XXVII (`h = H` is 8-XXVII itself); checked exactly in the Part IV study
(`exact_xxvii0_lean.py`).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-! ### The regular hexagonal prism of inradius `1/2` -/

theorem p4hx_det : LinearMap.det (colMap !₂[0, sq3 / 3, 0] !₂[-(sq3 / 3), 0, 0] !₂[0, 0, 1]) ≠ 0 := by
  rw [det_colMap]
  have e : rdet !₂[0, sq3 / 3, 0] !₂[-(sq3 / 3), 0, 0] !₂[0, 0, 1] = sq3 * sq3 / 9 := by simp [rdet]; ring
  rw [e, sq3_mul]; norm_num

/-- the linear map taking `hexS` to the hexagonal prism of inradius `1/2` (a turn by 90 degrees and the scale `1/√3`) -/
noncomputable def p4hxA : Space ≃L[ℝ] Space := (LinearMap.equivOfDetNeZero _ p4hx_det).toContinuousLinearEquiv

theorem p4hxA_apply (z : Space) : p4hxA z = !₂[-(sq3 / 3) * z 1, sq3 / 3 * z 0, z 2] := by
  show colMap _ _ _ z = _
  ext i; fin_cases i <;> simp [colMap] <;> ring

/-- **the regular hexagonal prism** of inradius `1/2` and height `2h`, inscribed in the triangular prism of `pin3` -/
noncomputable def hexT (h : ℝ) : Set Space := p4hxA '' hexS h

theorem mem_hexT {h : ℝ} {z : Space} : z ∈ hexT h ↔ -(1 / 2) ≤ z 0 ∧ z 0 ≤ 1 / 2 ∧ -1 ≤ z 0 + sq3 * z 1 ∧
    z 0 + sq3 * z 1 ≤ 1 ∧ -1 ≤ z 0 - sq3 * z 1 ∧ z 0 - sq3 * z 1 ≤ 1 ∧ -h ≤ z 2 ∧ z 2 ≤ h := by
  have hs := sq3_pos
  have hm := sq3_mul
  constructor
  · rintro ⟨p, hp, rfl⟩
    obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := mem_hexS.mp hp
    simp only [p4hxA_apply, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, b7, b8⟩ <;> nlinarith
  · rintro ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩
    refine ⟨!₂[sq3 * z 1, -(sq3 * z 0), z 2], mem_hexS.mpr ?_, ?_⟩
    · simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
        Matrix.tail_cons]
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_, b7, b8⟩ <;> nlinarith
    · rw [p4hxA_apply]
      ext i; fin_cases i <;> simp
      · linear_combination (z 0 / 3) * hm
      · linear_combination (z 1 / 3) * hm

theorem hexT_fillsSpace (h : ℝ) (hh : 0 < h) : FillsSpace (hexT h) :=
  ⟨_, fun p : Fin 1 × (Fin 3 → ℤ) =>
      (AffineIsometryEquiv.refl ℝ Space).trans (AffineIsometryEquiv.constVAdd ℝ Space (p4hxA (latR (hexSB h) p.2))),
    tiles_map p4hxA (fun i z => by simp [map_add]) (hexS_isTiling h hh)⟩

theorem isCompact_hexT (h : ℝ) : IsCompact (hexT h) := (isCompact_hexS h).image p4hxA.continuous

theorem convex_hexT (h : ℝ) : Convex ℝ (hexT h) := (convex_hexS h).linear_image p4hxA.toLinearEquiv.toLinearMap

theorem hexT_interior (h : ℝ) (hh : 0 < h) : (interior (hexT h)).Nonempty := by
  have hs := sq3_pos
  set U : Set Space := {z | -(1 / 2) < z 0} ∩ {z | z 0 < 1 / 2} ∩ {z | -1 < z 0 + sq3 * z 1} ∩
    {z | z 0 + sq3 * z 1 < 1} ∩ {z | -1 < z 0 - sq3 * z 1} ∩ {z | z 0 - sq3 * z 1 < 1} ∩ {z | -h < z 2} ∩ {z | z 2 < h}
  have hU : IsOpen U := by
    refine (((((((isOpen_lt continuous_const ?_).inter (isOpen_lt ?_ continuous_const)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const)).inter
      (isOpen_lt continuous_const ?_)).inter (isOpen_lt ?_ continuous_const) <;> fun_prop
  have hUQ : U ⊆ hexT h := by
    rintro z ⟨⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩, a7⟩, a8⟩
    exact mem_hexT.mpr ⟨a1.le, a2.le, a3.le, a4.le, a5.le, a6.le, a7.le, a8.le⟩
  refine ⟨0, interior_maximal hUQ hU ?_⟩
  simp only [U, mem_inter_iff, mem_setOf_eq, PiLp.zero_apply]
  refine ⟨⟨⟨⟨⟨⟨⟨by norm_num, by norm_num⟩, by norm_num⟩, by norm_num⟩, by norm_num⟩, by norm_num⟩, by linarith⟩, hh⟩

/-! ### 8-XXVII-0 -/

section XXVII0

variable {f H h : ℝ}

set_option maxHeartbeats 2000000 in
/-- the six motions about the origin keep the hexagonal prism -/
theorem hexT_of_fam {k : Fin 12} (hk : k.val < 6) {p : Space} (hz : pin3Fam k p ∈ hexT h) : p ∈ hexT h := by
  have hs := sq3_pos
  have hm := sq3_mul
  obtain ⟨a1, a2, a3, a4, a5, a6, a7, a8⟩ := mem_hexT.mp hz
  refine mem_hexT.mpr ?_
  fin_cases k <;>
    simp [pin3Fam, tr0_apply, tr1_apply, tr2_apply, tr3_apply, tr4_apply, tr5_apply] at a1 a2 a3 a4 a5 a6 a7 a8 hk ⊢ <;>
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    nlinarith [congrArg (· * p 0) hm, congrArg (· * p 1) hm]

theorem fam_of_hexT {k : Fin 12} (hk : k.val < 6) {p : Space} (hp : p ∈ hexT h) : pin3Fam k p ∈ hexT h := by
  have hs := sq3_pos
  have hm := sq3_mul
  obtain ⟨a1, a2, a3, a4, a5, a6, a7, a8⟩ := mem_hexT.mp hp
  refine mem_hexT.mpr ?_
  fin_cases k <;> simp [pin3Fam, tr0_apply, tr1_apply, tr2_apply, tr3_apply, tr4_apply, tr5_apply] at hk ⊢ <;>
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    nlinarith [congrArg (· * p 0) hm, congrArg (· * p 1) hm]

/-- the six motions of the neighbouring triangular prism carry the triangle beyond the line `x + √3 y = 1` -/
theorem fam_far {k : Fin 12} (hk : 6 ≤ k.val) {q : Space} (h1 : -(1 / 2) ≤ q 0) (h2 : q 0 + sq3 * q 1 ≤ 1)
    (h3 : q 0 - sq3 * q 1 ≤ 1) : 1 ≤ pin3Fam k q 0 + sq3 * pin3Fam k q 1 := by
  have hs := sq3_pos
  have hm := sq3_mul
  fin_cases k <;> simp [pin3Fam, tr6_apply, tr7_apply, tr8_apply, tr9_apply, tr10_apply, tr11_apply] at hk ⊢ <;>
    nlinarith [congrArg (· * q 0) hm, congrArg (· * q 1) hm]

theorem pin3H_tri (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) {p : Space} (hp : p ∈ pin3H f 0 H) :
    -(1 / 2) ≤ p 0 ∧ p 0 + sq3 * p 1 ≤ 1 ∧ p 0 - sq3 * p 1 ≤ 1 := by
  have e := pin3H_eq (f := f) (g := 0) hH
  rw [zero_div] at e
  rw [← e] at hp
  obtain ⟨q, hq, rfl⟩ := hp
  obtain ⟨b1, b2, b3, _, _⟩ := pin3_box hf0 (by linarith) le_rfl q hq
  simp only [z6E_apply, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one]
  exact ⟨b1, b2, b3⟩

variable (f H h) in
/-- **Goldberg's 8-XXVII-0** (and 8-XXVII at `h = H`): Part III's triangular pinwheel piece of height `H` (7-XXIX) cut by
the regular hexagonal prism of inradius `1/2` and height `2h` -/
def goldberg8XXVII0 : Set Space := pin3H f 0 H ∩ hexT h

set_option maxHeartbeats 2000000 in
/-- **every hexagonal cut of 7-XXIX fills space** (8-XXVII-0) -/
theorem goldberg8XXVII0_fillsSpace (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H) :
    FillsSpace (goldberg8XXVII0 f H h) := by
  have hs := sq3_pos
  have hm := sq3_mul
  refine fillsSpace_slice (pin3H_isTiling hf0 hf1 hH) (hexT_fillsSpace h hh) (isCompact_hexT h).isClosed
    (convex_hexT h) (hexT_interior h hh) (isCompact_hexT h).isClosed (convex_hexT h)
    (fun k : Fin 6 => ((⟨k.val, by omega⟩ : Fin 12), (0 : Fin 3 → ℤ)))
    (fun a b hab => Fin.ext (by simpa using congrArg Fin.val (Prod.mk.inj hab).1)) ?_ ?_
  · intro k
    rintro _ ⟨p, ⟨_, hpS⟩, rfl⟩
    simp only [pin3HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
      vadd_eq_add, latR_zero, map_zero, zero_add]
    exact fam_of_hexT (by simp) hpS
  · rintro z hz ⟨k, x⟩ ⟨p, hp, rfl⟩
    have hw := pin3Fam_pin3H hf0 hf1 hH k ⟨p, hp, rfl⟩
    have hzw : pin3HG hH (k, x) p =
        !₂[3 / 2 * (x 0 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), H * (2 * (x 2 : ℝ))] + pin3Fam k p := by
      simp only [pin3HG, AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd,
        vadd_eq_add, z6E_latR]
    have l0 := lt_coord_of_mem_interior hz 0 (c := -(1 / 2)) (fun v hv => (mem_hexT.mp hv).1)
    have u0 := coord_lt_of_mem_interior hz 0 (c := 1) (fun v hv => by have := (mem_hexT.mp hv).2.1; linarith)
    have l1 := lin_lt_of_mem_interior hz (n0 := sq3) (n1 := -3) (n2 := 0) (c := sq3) (by positivity)
      (fun v hv => by have := (mem_hexT.mp hv).2.2.2.2.2.1; nlinarith [congrArg (· * v 1) hm])
    have u1 := lin_lt_of_mem_interior hz (n0 := -sq3) (n1 := 3) (n2 := 0) (c := 2 * sq3) (by positivity)
      (fun v hv => by
        have := (mem_hexT.mp hv).2.2.2.2.1; have := (mem_hexT.mp hv).1; nlinarith [congrArg (· * v 1) hm])
    have u3 := lin_lt_of_mem_interior hz (n0 := 1) (n1 := sq3) (n2 := 0) (c := 1) (by positivity)
      (fun v hv => by have := (mem_hexT.mp hv).2.2.2.1; linarith)
    have l2 := lt_coord_of_mem_interior hz 2 (c := -h) (fun v hv => (mem_hexT.mp hv).2.2.2.2.2.2.1)
    have u2 := coord_lt_of_mem_interior hz 2 (c := h) (fun v hv => (mem_hexT.mp hv).2.2.2.2.2.2.2)
    have hzQ := interior_subset hz
    rw [hzw] at l0 u0 l1 u1 u3 l2 u2 hzQ
    simp only [PiLp.add_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons] at l0 u0 l1 u1 u3 l2 u2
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
    simp only [Pi.zero_apply, Int.cast_zero, mul_zero, zero_add] at u3
    have hk : k.val < 6 := by
      by_contra hk6
      obtain ⟨t1, t2, t3⟩ := pin3H_tri hf0 hf1 hH hp
      have := fam_far (k := k) (by omega) t1 t2 t3
      linarith
    have hzQ' : pin3Fam k p ∈ hexT h := by
      have e : (!₂[3 / 2 * ((0 : Fin 3 → ℤ) 0 : ℝ), sq3 / 2 * ((0 : Fin 3 → ℤ) 0 : ℝ) + sq3 * ((0 : Fin 3 → ℤ) 1 : ℝ),
          H * (2 * ((0 : Fin 3 → ℤ) 2 : ℝ))] : Space) = 0 := by ext i; fin_cases i <;> simp
      rwa [e, zero_add] at hzQ
    exact ⟨⟨k.val, hk⟩, rfl, p, ⟨hp, hexT_of_fam hk hzQ'⟩, rfl⟩

end XXVII0

end GoldbergRevisited

