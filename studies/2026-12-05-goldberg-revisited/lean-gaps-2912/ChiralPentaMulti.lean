module

public import GoldbergRevisited.ChiralMultiCerts

@[expose] public section

/-!
# Chirality of every member of the pentahedron families with two or three parameters (paper #129)

From the kernel-checked covers of `ChiralMultiCerts` (sign certificates on boxes, module `ChiralMulti`):

* `goldberg5VIII1_chiral`: every member of 5-VIII-1 (`0 < h`, `0 < c`, `3 h c < W`) is chiral;
* `goldberg5XI_chiral`: every member of 5-XI (`0 < a`, `0 < l < 1`);
* `goldberg5XII_chiral`: every member of 5-XII with `0 < a`, `0 < h`;
* `goldberg5XIII1_chiral`: every member of 5-XIII-1 with `0 ≤ a`, `0 < k < h`, except the right prism `a = 0`,
  `h = 2 k`;
* `goldberg5XIV1_chiral`: every member of 5-XIV-1 with `0 ≤ p`, `0 ≤ q`, `0 < p + q`, `0 < f`;
* `goldberg5XIII0_chiral`: every member of 5-XIII-0 (`0 ≤ a`, `0 < h`) except `a, h = √2/4, 3√2/4`;
* `goldberg5XIV0_chiral`: every member of 5-XIV-0 (`0 ≤ p`, `0 ≤ q`, `0 < p + q`) except `p = q = √2/4`.

The two excepted members are achiral (Part I entry, `g5XIII0_achiral_member`, `g5XIV0_achiral_member`), so the last
two statements give the complete achiral sets of 5-XIII-0 and 5-XIV-0.
-/

namespace GoldbergRevisited

open Set

namespace Multi

/-! ## The corners, as in the statements -/

noncomputable def c5VIII1 (h c W : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[0, h, 0], !₂[h * c, 0, h], !₂[W / 2 - h * c / 2, 0, 0],
    !₂[W / 2 + h * c / 2, h, 0], !₂[W / 2 - h * c / 2, 0, h]]

theorem g5VIII1_hull (h c W : ℝ) : goldberg5VIII1 h c W = convexHull ℝ (range (c5VIII1 h c W)) := by
  rw [range_six]; rfl

noncomputable def c5XI (a l : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[(1 - l) / 2, (1 - l) * √3 / 2, 2 * a * (1 - l)], !₂[0, 0, 3 * a / 2],
    !₂[1, 0, a], !₂[3 / 4, √3 / 4, 3 * a / 2], !₂[1 - l, 0, a + 2 * a * l]]

theorem g5XI_hull (a l : ℝ) : goldberg5XI a l = convexHull ℝ (range (c5XI a l)) := by
  rw [range_six]; rfl

noncomputable def c5XII (a h : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, a], !₂[1 / 2, √3 / 2, 2 * a], !₂[0, 0, 3 * a + h], !₂[1, 0, a + h],
    !₂[1 / 2, √3 / 2, 2 * a + h]]

theorem g5XII_hull (a h : ℝ) : goldberg5XII a h = convexHull ℝ (range (c5XII a h)) := by
  rw [range_six]; rfl

noncomputable def c5XIII1 (a h k : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, a], !₂[1 / 2, √3 / 2, 2 * a], !₂[0, 0, (3 * a + h) / 2],
    !₂[1, 0, a + h - k], !₂[1 / 2, √3 / 2, 2 * a + k]]

theorem g5XIII1_hull (a h k : ℝ) : goldberg5XIII1 a h k = convexHull ℝ (range (c5XIII1 a h k)) := by
  rw [range_six]; rfl

noncomputable def c5XIII0 (a h : ℝ) : Fin 5 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, a], !₂[1 / 2, √3 / 2, 2 * a], !₂[0, 0, (3 * a + h) / 2], !₂[1, 0, a + h]]

theorem g5XIII0_hull (a h : ℝ) : goldberg5XIII0 a h = convexHull ℝ (range (c5XIII0 a h)) := by
  rw [range_five]; rfl

noncomputable def c5XIV1 (p q f : ℝ) : Fin 6 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, p], !₂[1 / 2, √3 / 2, p + q], !₂[0, 0, 2 * p + q + f],
    !₂[1, 0, 2 * p + 2 * q + f], !₂[1 / 2, √3 / 2, p + q + f]]

theorem g5XIV1_hull (p q f : ℝ) : goldberg5XIV1 p q f = convexHull ℝ (range (c5XIV1 p q f)) := by
  rw [range_six]; rfl

noncomputable def c5XIV0 (p q : ℝ) : Fin 5 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, p], !₂[1 / 2, √3 / 2, p + q], !₂[0, 0, 2 * p + q], !₂[1, 0, 2 * p + 2 * q]]

theorem g5XIV0_hull (p q : ℝ) : goldberg5XIV0 p q = convexHull ℝ (range (c5XIV0 p q)) := by
  rw [range_five]; rfl

/-! ## Evaluation of polynomial literals -/

/-- the value of a polynomial in `y, z` -/
noncomputable def e2 : P2 → ℝ → ℝ → ℝ
  | [], _, _ => 0
  | c :: p, y, z => ev c z + y * e2 p y z

/-- the value of a polynomial in `x, y, z` -/
noncomputable def e3 : P3 → ℝ → ℝ → ℝ → ℝ
  | [], _, _, _ => 0
  | c :: p, x, y, z => e2 c y z + x * e3 p x y z

theorem lev1_eq (z : ℝ) (p : P1) : lev z () p = ev p z := by
  induction p with
  | nil => rfl
  | cons c p ih => show (c : ℝ) + z * lev z () p = _; rw [ih]; rfl

theorem lev2_eq (y z : ℝ) (p : P2) : lev y ((z, ()) : ℝ × Unit) p = e2 p y z := by
  induction p with
  | nil => rfl
  | cons c p ih => show lev z () c + y * lev y ((z, ()) : ℝ × Unit) p = _; rw [ih, lev1_eq]; rfl

theorem ev3_eq (p : P3) (t : Fin 3 → ℝ) : ev3 p t = e3 p (t 0) (t 1) (t 2) := by
  rw [ev3]
  induction p with
  | nil => rfl
  | cons c p ih =>
    show lev (t 1) ((t 2, ()) : ℝ × Unit) c + t 0 * lev (t 0) ((t 1, (t 2, ())) : ℝ × (ℝ × Unit)) p = _
    rw [ih, lev2_eq]; rfl

/-- the corner identities in the frame `hexL` -/
macro "hexM_corners" c:ident cp:ident : tactic =>
  `(tactic| (intro i; fin_cases i <;> ext k <;> fin_cases k <;>
    simp [$c:ident, $cp:ident, hexL_apply, hexLin, colMap_apply, ev3_eq, e3, e2] <;> ring_nf))

/-- membership of the parameters in the box -/
macro "boxM" bx:ident : tactic =>
  `(tactic| (intro v; fin_cases v <;> simp [$bx:ident, Ivl.mem, *]))

/-! ## 5-VIII-1 -/

/-- **every member of 5-VIII-1 is chiral** -/
theorem goldberg5VIII1_chiral (h c W : ℝ) (hh : 0 < h) (hc : 0 < c) (hW : 3 * (h * c) < W) :
    ¬ Achiral (goldberg5VIII1 h c W) := by
  have hu : 0 < W / h - 3 * c := by rw [sub_pos, lt_div_iff₀ hh]; linarith
  have hne := hh.ne'
  exact chiral6M bxM5VIII1 trM5VIII1 (t := ![c, W / h - 3 * c, 0]) (by boxM bxM5VIII1)
    (homL h hh.ne') (det_homL_pos h hh) gE (pow_pos hh 2) (homL_form h hh.ne') cpM5VIII1 wM5VIII1
    trM5VIII1_check (c5VIII1 h c W)
    (by intro i; fin_cases i <;> ext k <;> fin_cases k <;>
          simp [c5VIII1, cpM5VIII1, homL_apply, ev3_eq, e3, e2] <;> (try field_simp) <;> (try ring))
    (g5VIII1_hull _ _ _)

/-! ## 5-XI, 5-XII -/

/-- **every member of 5-XI is chiral** -/
theorem goldberg5XI_chiral (a l : ℝ) (ha : 0 < a) (hl0 : 0 < l) (hl1 : l < 1) : ¬ Achiral (goldberg5XI a l) :=
  chiral6M bxM5XI trM5XI (t := ![a, l, 0]) (by boxM bxM5XI) hexL det_hexL_pos gH one_pos gH_form
    cpM5XI wM5XI trM5XI_check (c5XI a l) (by hexM_corners c5XI cpM5XI) (g5XI_hull _ _)

/-- **every member of 5-XII with `0 < a`, `0 < h` is chiral** (at `a = 0` the piece is a right prism) -/
theorem goldberg5XII_chiral (a h : ℝ) (ha : 0 < a) (hh : 0 < h) : ¬ Achiral (goldberg5XII a h) :=
  chiral6M bxM5XII trM5XII (t := ![a, h, 0]) (by boxM bxM5XII) hexL det_hexL_pos gH one_pos gH_form
    cpM5XII wM5XII trM5XII_check (c5XII a h) (by hexM_corners c5XII cpM5XII) (g5XII_hull _ _)

/-! ## 5-XIII-1, 5-XIV-1 -/

/-- **every member of 5-XIII-1 with `0 < k < h` is chiral**, except the right prism `a = 0`, `h = 2 k` -/
theorem goldberg5XIII1_chiral (a h k : ℝ) (ha : 0 ≤ a) (hk0 : 0 < k) (hkh : k < h) (hne : ¬ (a = 0 ∧ h = 2 * k)) :
    ¬ Achiral (goldberg5XIII1 a h k) := by
  have hm : 0 < h - k := by linarith
  rcases ha.eq_or_lt with ha0 | ha0
  · replace ha0 : a = 0 := ha0.symm
    subst ha0
    rcases lt_trichotomy h (2 * k) with hlt | heq | hgt
    · have hu : 0 < 2 * k - h := by linarith
      exact chiral6M bxM5XIII1a0m trM5XIII1a0m (t := ![h - k, 2 * k - h, 0]) (by boxM bxM5XIII1a0m) hexL
        det_hexL_pos gH one_pos gH_form cpM5XIII1a0m wM5XIII1a0m trM5XIII1a0m_check (c5XIII1 0 h k)
        (by hexM_corners c5XIII1 cpM5XIII1a0m) (g5XIII1_hull _ _ _)
    · exact absurd ⟨rfl, heq⟩ hne
    · have hu : 0 < h - 2 * k := by linarith
      exact chiral6M bxM5XIII1a0p trM5XIII1a0p (t := ![k, h - 2 * k, 0]) (by boxM bxM5XIII1a0p) hexL
        det_hexL_pos gH one_pos gH_form cpM5XIII1a0p wM5XIII1a0p trM5XIII1a0p_check (c5XIII1 0 h k)
        (by hexM_corners c5XIII1 cpM5XIII1a0p) (g5XIII1_hull _ _ _)
  · exact chiral6M bxM5XIII1 trM5XIII1 (t := ![a, k, h - k]) (by boxM bxM5XIII1) hexL det_hexL_pos
      gH one_pos gH_form cpM5XIII1 wM5XIII1 trM5XIII1_check (c5XIII1 a h k) (by hexM_corners c5XIII1 cpM5XIII1)
      (g5XIII1_hull _ _ _)

/-- **every member of 5-XIV-1 with `0 < f` is chiral** (`p, q ≥ 0`, not both zero) -/
theorem goldberg5XIV1_chiral (p q f : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hpq : 0 < p + q) (hf : 0 < f) :
    ¬ Achiral (goldberg5XIV1 p q f) := by
  rcases hp.eq_or_lt with hp0 | hp0
  · replace hp0 : p = 0 := hp0.symm
    have hq0 : 0 < q := by linarith
    exact chiral6M bxM5XIV1p0 trM5XIV1p0 (t := ![p, q, f]) (by boxM bxM5XIV1p0) hexL
      det_hexL_pos gH one_pos gH_form cpM5XIV1 wM5XIV1 trM5XIV1p0_check (c5XIV1 p q f)
      (by hexM_corners c5XIV1 cpM5XIV1) (g5XIV1_hull _ _ _)
  rcases hq.eq_or_lt with hq0 | hq0
  · replace hq0 : q = 0 := hq0.symm
    exact chiral6M bxM5XIV1q0 trM5XIV1q0 (t := ![p, q, f]) (by boxM bxM5XIV1q0) hexL
      det_hexL_pos gH one_pos gH_form cpM5XIV1 wM5XIV1 trM5XIV1q0_check (c5XIV1 p q f)
      (by hexM_corners c5XIV1 cpM5XIV1) (g5XIV1_hull _ _ _)
  · exact chiral6M bxM5XIV1 trM5XIV1 (t := ![p, q, f]) (by boxM bxM5XIV1) hexL
      det_hexL_pos gH one_pos gH_form cpM5XIV1 wM5XIV1 trM5XIV1_check (c5XIV1 p q f)
      (by hexM_corners c5XIV1 cpM5XIV1) (g5XIV1_hull _ _ _)

/-! ## The frame with heights in units of `√2/4` -/

/-- the frame map `(x, y, z) ↦ (x + y/2, (√3/2) y, (√2/4) z)` -/
noncomputable def hexZLin : Space →ₗ[ℝ] Space := colMap !₂[1, 0, 0] !₂[1 / 2, √3 / 2, 0] !₂[0, 0, √2 / 4]

theorem det_hexZLin : LinearMap.det hexZLin = √3 / 2 * (√2 / 4) := by
  rw [hexZLin, det_colMap]; simp [rdet]

noncomputable def hexZ : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero hexZLin (by rw [det_hexZLin]; positivity)).toContinuousLinearEquiv

theorem hexZ_apply (z : Space) : hexZ z = hexZLin z := rfl

theorem det_hexZ_pos : 0 < LinearMap.det (hexZ.toLinearEquiv : Space →ₗ[ℝ] Space) := by
  have : (hexZ.toLinearEquiv : Space →ₗ[ℝ] Space) = hexZLin := by
    apply LinearMap.ext; intro z; rfl
  rw [this, det_hexZLin]; positivity

theorem gL_form (x : Space) : ‖hexZ x‖ ^ 2 = 1 * gform gL x := by
  rw [norm_sq_space]
  simp only [hexZ_apply, hexZLin, colMap_apply, gform, gL, Fin.sum_univ_three]
  simp
  have h3 : (√3 : ℝ) ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h2 : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  ring_nf
  rw [h3, h2]; ring

/-! ## 5-XIII-0 and 5-XIV-0: the complete achiral sets -/

/-- **every member of 5-XIII-0 other than `a, h = √2/4, 3√2/4` is chiral** -/
theorem goldberg5XIII0_chiral (a h : ℝ) (ha : 0 ≤ a) (hh : 0 < h) (hne : ¬ (a = √2 / 4 ∧ h = 3 * √2 / 4)) :
    ¬ Achiral (goldberg5XIII0 a h) := by
  have h2 : (√2 : ℝ) * √2 = 2 := Real.mul_self_sqrt (by norm_num)
  have s2 : (0 : ℝ) < √2 := by positivity
  rcases ha.eq_or_lt with ha0 | ha0
  · replace ha0 : a = 0 := ha0.symm
    have hu : 0 < h - 3 * a := by rw [ha0]; linarith
    exact chiral5M bxM5XIII0pa0 trM5XIII0pa0 (t := ![a, h - 3 * a, 0]) (by boxM bxM5XIII0pa0)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII0p wM5XIII0p trM5XIII0pa0_check (c5XIII0 a h)
      (by hexM_corners c5XIII0 cpM5XIII0p) (g5XIII0_hull _ _)
  rcases lt_trichotomy h (3 * a) with hlt | heq | hgt
  · have hu : 0 < a - h / 3 := by linarith
    exact chiral5M bxM5XIII0m trM5XIII0m (t := ![h, a - h / 3, 0]) (by boxM bxM5XIII0m)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII0m wM5XIII0m trM5XIII0m_check (c5XIII0 a h)
      (by hexM_corners c5XIII0 cpM5XIII0m) (g5XIII0_hull _ _)
  · subst heq
    have hτ : 2 * √2 * a ≠ 1 := by
      intro e
      apply hne
      have ea : a = √2 / 4 := by nlinarith
      exact ⟨ea, by rw [ea]; ring⟩
    have hc : ∀ i, c5XIII0 a (3 * a) i = hexZ (pv3 (cpM5XIII0L i) ![2 * √2 * a, 0, 0]) := by
      intro i; fin_cases i <;> ext k <;> fin_cases k <;>
        simp [c5XIII0, cpM5XIII0L, hexZ_apply, hexZLin, colMap_apply, ev3_eq, e3, e2] <;> nlinarith [h2]
    have hpos : 0 < 2 * √2 * a := by positivity
    rcases lt_or_gt_of_ne hτ with hlt | hgt
    · exact chiral5M bxM5XIII0L trM5XIII0L (t := ![2 * √2 * a, 0, 0]) (by boxM bxM5XIII0L)
        hexZ det_hexZ_pos gL one_pos gL_form cpM5XIII0L wM5XIII0L trM5XIII0L_check (c5XIII0 a (3 * a)) hc
        (g5XIII0_hull _ _)
    · exact chiral5M bxM5XIII0Lhi trM5XIII0Lhi (t := ![2 * √2 * a, 0, 0]) (by boxM bxM5XIII0Lhi)
        hexZ det_hexZ_pos gL one_pos gL_form cpM5XIII0L wM5XIII0L trM5XIII0Lhi_check (c5XIII0 a (3 * a)) hc
        (g5XIII0_hull _ _)
  · have hu : 0 < h - 3 * a := by linarith
    exact chiral5M bxM5XIII0p trM5XIII0p (t := ![a, h - 3 * a, 0]) (by boxM bxM5XIII0p)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII0p wM5XIII0p trM5XIII0p_check (c5XIII0 a h)
      (by hexM_corners c5XIII0 cpM5XIII0p) (g5XIII0_hull _ _)

/-- on the line `p = q` the piece 5-XIV-0 is the piece 5-XIII-0 with `h = 3 a` -/
theorem g5XIV0_diag (p : ℝ) : goldberg5XIV0 p p = goldberg5XIII0 p (3 * p) := by
  rw [goldberg5XIV0, goldberg5XIII0]
  congr 4 <;> ring_nf

/-- **every member of 5-XIV-0 other than `p = q = √2/4` is chiral** -/
theorem goldberg5XIV0_chiral (p q : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hpq : 0 < p + q)
    (hne : ¬ (p = √2 / 4 ∧ q = √2 / 4)) : ¬ Achiral (goldberg5XIV0 p q) := by
  rcases lt_trichotomy p q with hlt | heq | hgt
  · have hu : 0 < q - p := by linarith
    rcases hp.eq_or_lt with hp0 | hp0
    · replace hp0 : p = 0 := hp0.symm
      have hq' : 0 < q := by linarith
      exact chiral5M bxM5XIV0pp0 trM5XIV0pp0 (t := ![p, q - p, 0]) (by boxM bxM5XIV0pp0)
        hexL det_hexL_pos gH one_pos gH_form cpM5XIV0p wM5XIV0p trM5XIV0pp0_check (c5XIV0 p q)
        (by hexM_corners c5XIV0 cpM5XIV0p) (g5XIV0_hull _ _)
    · exact chiral5M bxM5XIV0p trM5XIV0p (t := ![p, q - p, 0]) (by boxM bxM5XIV0p)
        hexL det_hexL_pos gH one_pos gH_form cpM5XIV0p wM5XIV0p trM5XIV0p_check (c5XIV0 p q)
        (by hexM_corners c5XIV0 cpM5XIV0p) (g5XIV0_hull _ _)
  · subst heq
    rw [g5XIV0_diag]
    refine goldberg5XIII0_chiral p (3 * p) hp (by linarith) fun e => hne ⟨e.1, e.1⟩
  · have hu : 0 < p - q := by linarith
    rcases hq.eq_or_lt with hq0 | hq0
    · replace hq0 : q = 0 := hq0.symm
      have hp' : 0 < p := by linarith
      exact chiral5M bxM5XIV0mq0 trM5XIV0mq0 (t := ![q, p - q, 0]) (by boxM bxM5XIV0mq0)
        hexL det_hexL_pos gH one_pos gH_form cpM5XIV0m wM5XIV0m trM5XIV0mq0_check (c5XIV0 p q)
        (by hexM_corners c5XIV0 cpM5XIV0m) (g5XIV0_hull _ _)
    · exact chiral5M bxM5XIV0m trM5XIV0m (t := ![q, p - q, 0]) (by boxM bxM5XIV0m)
        hexL det_hexL_pos gH one_pos gH_form cpM5XIV0m wM5XIV0m trM5XIV0m_check (c5XIV0 p q)
        (by hexM_corners c5XIV0 cpM5XIV0m) (g5XIV0_hull _ _)

end Multi

end GoldbergRevisited
