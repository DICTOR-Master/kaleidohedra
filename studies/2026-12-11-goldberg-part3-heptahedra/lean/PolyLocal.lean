module

public import GoldbergRevisited.PoincareCover

@[expose] public section

/-! Local covering in the plane (Goldberg Revisited Part III, Poincare route, milestone M1; 12 Dec 2026).

Coverage of the plane by copies of a polygon is local: each point needs a small ball covered by the finitely many
copies around it, and those copies are the same for every member of a family, however degenerate. This file gives
the planar tools: a point near a corner `p` lies in the triangle `p, p + α D, p + β D'` as soon as its direction from
`p` is in the cone of `D, D'`; so if cones round `p` cover all directions and each cone's corner triangle lies in a
set `Q j`, a whole ball round `p` lies in the union of the `Q j` (`corner_cover`). `cones4_cover`: four cones whose
edge directions turn positively cover the plane (three: `cones3_cover`). With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set

section PolyLocal

/-- a combination with nonnegative weights adding up to `1` of three points lies in their convex hull -/
theorem mem_hull3 (u v w : ℝ × ℝ) {a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (h : a + b + c = 1) :
    a • u + b • v + c • w ∈ convexHull ℝ ({u, v, w} : Set (ℝ × ℝ)) := by
  have hu : u ∈ convexHull ℝ ({u, v, w} : Set (ℝ × ℝ)) := subset_convexHull ℝ _ (by simp)
  have hv : v ∈ convexHull ℝ ({u, v, w} : Set (ℝ × ℝ)) := subset_convexHull ℝ _ (by simp)
  have hw : w ∈ convexHull ℝ ({u, v, w} : Set (ℝ × ℝ)) := subset_convexHull ℝ _ (by simp)
  have hcv := convex_convexHull ℝ ({u, v, w} : Set (ℝ × ℝ))
  by_cases hab : a + b = 0
  · have ha0 : a = 0 := by linarith
    have hb0 : b = 0 := by linarith
    have hc1 : c = 1 := by linarith
    subst ha0 hb0 hc1; simpa using hw
  · have hpos : 0 < a + b := lt_of_le_of_ne (by linarith) (Ne.symm hab)
    have hx : (a / (a + b)) • u + (b / (a + b)) • v ∈ convexHull ℝ ({u, v, w} : Set (ℝ × ℝ)) :=
      hcv hu hv (div_nonneg ha hpos.le) (div_nonneg hb hpos.le) (by field_simp)
    have := hcv hx hw hpos.le hc (by linarith)
    convert this using 1
    simp only [smul_add, smul_smul]
    rw [mul_div_cancel₀ _ hab, mul_div_cancel₀ _ hab]

/-- `|cr2 d v| ≤ 2 ‖d‖ ‖v‖` (sup norm on `ℝ × ℝ`) -/
theorem abs_cr2_le (d v : ℝ × ℝ) : |cr2 d v| ≤ 2 * ‖d‖ * ‖v‖ := by
  have h1 : |d.1| ≤ ‖d‖ := norm_fst_le d
  have h2 : |d.2| ≤ ‖d‖ := norm_snd_le d
  have h3 : |v.1| ≤ ‖v‖ := norm_fst_le v
  have h4 : |v.2| ≤ ‖v‖ := norm_snd_le v
  unfold cr2
  calc |d.1 * v.2 - d.2 * v.1| ≤ |d.1 * v.2| + |d.2 * v.1| := abs_sub _ _
    _ = |d.1| * |v.2| + |d.2| * |v.1| := by rw [abs_mul, abs_mul]
    _ ≤ ‖d‖ * ‖v‖ + ‖d‖ * ‖v‖ := by
        gcongr <;> first | exact abs_nonneg _ | exact norm_nonneg _ | assumption
    _ = 2 * ‖d‖ * ‖v‖ := by ring

/-- **one cone**: a point `y` whose direction `d = y - p` lies in the cone of `D, D'` (`cr2 D d ≥ 0`, `cr2 d D' ≥ 0`)
and that is near `p` lies in the triangle `p, p + α D, p + β D'` -/
theorem cone_tri {p D D' : ℝ × ℝ} {α β : ℝ} (hc : 0 < cr2 D D') (hα : 0 < α) (hβ : 0 < β) :
    ∃ ε > 0, ∀ y : ℝ × ℝ, ‖y - p‖ < ε → 0 ≤ cr2 D (y - p) → 0 ≤ cr2 (y - p) D' →
      y ∈ convexHull ℝ ({p, p + α • D, p + β • D'} : Set (ℝ × ℝ)) := by
  set K := 2 * ‖D'‖ / (cr2 D D' * α) + 2 * ‖D‖ / (cr2 D D' * β) + 1 with hK
  have hKpos : 0 < K := by
    have : 0 ≤ 2 * ‖D'‖ / (cr2 D D' * α) := by positivity
    have : 0 ≤ 2 * ‖D‖ / (cr2 D D' * β) := by positivity
    linarith
  refine ⟨1 / K, by positivity, fun y hy h1 h2 => ?_⟩
  set d := y - p with hd
  set c := cr2 D D'
  set s := cr2 d D' / c
  set t := cr2 D d / c
  have hs : 0 ≤ s := div_nonneg h2 hc.le
  have ht : 0 ≤ t := div_nonneg h1 hc.le
  have key : d = s • D + t • D' := by
    have hne : c ≠ 0 := hc.ne'
    ext
    · simp only [Prod.smul_fst, Prod.fst_add, smul_eq_mul, s, t]
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, eq_div_iff hne]
      simp only [c, cr2]; ring
    · simp only [Prod.smul_snd, Prod.snd_add, smul_eq_mul, s, t]
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, ← add_div, eq_div_iff hne]
      simp only [c, cr2]; ring
  -- the weights s / α, t / β add up to at most 1
  have hb1 : s ≤ 2 * ‖d‖ * ‖D'‖ / c := div_le_div_of_nonneg_right ((le_abs_self _).trans (abs_cr2_le d D')) hc.le
  have hb2 : t ≤ 2 * ‖D‖ * ‖d‖ / c := by
    refine div_le_div_of_nonneg_right ((le_abs_self _).trans ?_) hc.le
    have := abs_cr2_le D d; linarith [mul_comm ‖D‖ ‖d‖]
  have hdK : ‖d‖ * K < 1 := by
    have h := (lt_div_iff₀ hKpos).mp hy; linarith
  have hsum : s / α + t / β ≤ 1 := by
    have e1 : s / α ≤ ‖d‖ * (2 * ‖D'‖ / (c * α)) := by
      rw [div_le_iff₀ hα]
      calc s ≤ 2 * ‖d‖ * ‖D'‖ / c := hb1
        _ = ‖d‖ * (2 * ‖D'‖ / (c * α)) * α := by field_simp
    have e2 : t / β ≤ ‖d‖ * (2 * ‖D‖ / (c * β)) := by
      rw [div_le_iff₀ hβ]
      calc t ≤ 2 * ‖D‖ * ‖d‖ / c := hb2
        _ = ‖d‖ * (2 * ‖D‖ / (c * β)) * β := by field_simp
    have hn : 0 ≤ ‖d‖ := norm_nonneg _
    have : ‖d‖ * (2 * ‖D'‖ / (c * α)) + ‖d‖ * (2 * ‖D‖ / (c * β)) ≤ ‖d‖ * K := by
      rw [hK]; nlinarith
    linarith
  have hy' : y = (1 - s / α - t / β) • p + (s / α) • (p + α • D) + (t / β) • (p + β • D') := by
    have : y = p + d := by rw [hd]; abel
    rw [this, key]
    simp only [smul_add, smul_smul, sub_smul, one_smul]
    rw [div_mul_cancel₀ _ hα.ne', div_mul_cancel₀ _ hβ.ne']
    abel
  rw [hy']
  exact mem_hull3 _ _ _ (by linarith) (div_nonneg hs hα.le) (div_nonneg ht hβ.le) (by ring)

/-- **corner cover**: cones round `p` (edge directions `D j`, `D' j`, each turning positively) that cover all
directions, each with its corner triangle in a set `Q j`: a ball round `p` lies in the union of the `Q j` -/
theorem corner_cover {n : ℕ} {p : ℝ × ℝ} {D D' : Fin (n + 1) → ℝ × ℝ} {α β : Fin (n + 1) → ℝ}
    {Q : Fin (n + 1) → Set (ℝ × ℝ)} (hc : ∀ j, 0 < cr2 (D j) (D' j)) (hα : ∀ j, 0 < α j) (hβ : ∀ j, 0 < β j)
    (htri : ∀ j, convexHull ℝ ({p, p + α j • D j, p + β j • D' j} : Set (ℝ × ℝ)) ⊆ Q j)
    (hdir : ∀ d : ℝ × ℝ, ∃ j, 0 ≤ cr2 (D j) d ∧ 0 ≤ cr2 d (D' j)) :
    ∃ ε > 0, ∀ y : ℝ × ℝ, ‖y - p‖ < ε → ∃ j, y ∈ Q j := by
  choose ε hε hcov using fun j => cone_tri (p := p) (hc j) (hα j) (hβ j)
  obtain ⟨j0, -, hj0⟩ := Finset.univ.exists_min_image ε ⟨0, Finset.mem_univ _⟩
  refine ⟨ε j0, hε j0, fun y hy => ?_⟩
  obtain ⟨j, h1, h2⟩ := hdir (y - p)
  exact ⟨j, htri j (hcov j y (lt_of_lt_of_le hy (hj0 j (Finset.mem_univ _))) h1 h2)⟩

/-- the Plucker identity for 2D cross products -/
theorem cr2_plucker (a b c d : ℝ × ℝ) : cr2 b c * cr2 a d + cr2 c a * cr2 b d + cr2 a b * cr2 c d = 0 := by
  simp only [cr2]; ring

/-- **four cones round a point cover the plane** when their edge directions turn positively, each by less than `π`
(the total turn is then `2π`: less than `4π`, and a multiple of `2π`) -/
theorem cones4_cover {u0 u1 u2 u3 : ℝ × ℝ} (h01 : 0 < cr2 u0 u1) (h12 : 0 < cr2 u1 u2) (h23 : 0 < cr2 u2 u3)
    (h30 : 0 < cr2 u3 u0) (d : ℝ × ℝ) :
    (0 ≤ cr2 u0 d ∧ 0 ≤ cr2 d u1) ∨ (0 ≤ cr2 u1 d ∧ 0 ≤ cr2 d u2) ∨ (0 ≤ cr2 u2 d ∧ 0 ≤ cr2 d u3) ∨
      (0 ≤ cr2 u3 d ∧ 0 ≤ cr2 d u0) := by
  have anti : ∀ x y : ℝ × ℝ, cr2 x y = -cr2 y x := fun x y => by simp only [cr2]; ring
  have p1 := cr2_plucker u0 u1 u2 d
  have p2 := cr2_plucker u1 u2 u3 d
  have p3 := cr2_plucker u2 u3 u0 d
  have p4 := cr2_plucker u3 u0 u1 d
  have q1 := cr2_plucker u0 u1 u2 u3
  rw [anti d u1, anti d u2, anti d u3, anti d u0]
  by_contra hno
  simp only [not_or, not_and_or, not_le] at hno
  obtain ⟨c1, c2, c3, c4⟩ := hno
  -- no cone means s_i ≥ 0 → s_{i+1} > 0 (s_i = cr2 u_i d), so all four are positive or all negative;
  -- a positive combination of three of the u_i vanishes (Plucker), contradiction
  have h20 : 0 < -cr2 u0 u2 → 0 < cr2 u2 u0 := fun h => by rw [anti]; exact h
  rcases c1 with c1 | c1 <;> rcases c2 with c2 | c2 <;> rcases c3 with c3 | c3 <;> rcases c4 with c4 | c4 <;>
    (try linarith) <;>
    rcases lt_trichotomy (cr2 u0 u2) 0 with h | h | h
  all_goals first
    | nlinarith [mul_pos h30 h23, h20 (by linarith)]
    | (have h' := h20 (by linarith); nlinarith [p1, mul_pos h12 h01])
    | nlinarith [p3]
    | (rw [h] at p1 p3; nlinarith [p1])
    | skip
  all_goals first
    | (have h' := h20 (by linarith)
       first
       | nlinarith [mul_pos h' (show 0 < -cr2 u1 d by linarith), mul_pos h12 (show 0 < -cr2 u0 d by linarith),
           mul_pos h01 (show 0 < -cr2 u2 d by linarith)]
       | nlinarith [mul_pos h' (show 0 < cr2 u1 d by linarith), mul_pos h12 (show 0 < cr2 u0 d by linarith),
           mul_pos h01 (show 0 < cr2 u2 d by linarith)])
    | nlinarith [mul_pos h30 (show 0 < -cr2 u2 d by linarith), mul_pos h (show 0 < -cr2 u3 d by linarith),
        mul_pos h23 (show 0 < -cr2 u0 d by linarith)]
    | nlinarith [mul_pos h30 (show 0 < cr2 u2 d by linarith), mul_pos h (show 0 < cr2 u3 d by linarith),
        mul_pos h23 (show 0 < cr2 u0 d by linarith)]
    | (rw [h] at p1
       first
       | nlinarith [mul_pos h12 (show 0 < cr2 u0 d by linarith), mul_pos h01 (show 0 < cr2 u2 d by linarith)]
       | nlinarith [mul_pos h12 (show 0 < -cr2 u0 d by linarith), mul_pos h01 (show 0 < -cr2 u2 d by linarith)])

/-- `cr2` is additive in its first argument over finite sums -/
theorem cr2_sum {n : ℕ} (μ : Fin n → ℝ) (D : Fin n → ℝ × ℝ) (d : ℝ × ℝ) :
    cr2 (∑ i, μ i • D i) d = ∑ i, μ i * cr2 (D i) d := by
  simp only [cr2, Prod.fst_sum, Prod.snd_sum, Prod.smul_fst, Prod.smul_snd, smul_eq_mul, Finset.sum_mul,
    ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun i _ => by ring

open Fin.NatCast in
/-- **balanced directions cover the plane**: if a combination of the directions `D i` with nonnegative weights, not
all zero, vanishes, then every direction lies in one of the cones `(D i, D (i + 1))` (indices cyclic) -/
theorem cones_cover_of_balanced {n : ℕ} (D : Fin (n + 1) → ℝ × ℝ) (μ : Fin (n + 1) → ℝ) (hμ : ∀ i, 0 ≤ μ i)
    (hμ1 : 0 < ∑ i, μ i) (hbal : ∑ i, μ i • D i = 0) (d : ℝ × ℝ) :
    ∃ i, 0 ≤ cr2 (D i) d ∧ 0 ≤ cr2 d (D (i + 1)) := by
  by_contra hno
  push Not at hno
  have anti : ∀ x y : ℝ × ℝ, cr2 x y = -cr2 y x := fun x y => by simp only [cr2]; ring
  -- s i ≥ 0 forces s (i + 1) > 0
  have step : ∀ i, 0 ≤ cr2 (D i) d → 0 < cr2 (D (i + 1)) d := fun i h => by
    have := hno i h; rw [anti] at this; linarith
  have hsum0 : ∑ i, μ i * cr2 (D i) d = 0 := by rw [← cr2_sum, hbal]; simp [cr2]
  have hall : (∀ i, 0 < cr2 (D i) d) ∨ (∀ i, cr2 (D i) d < 0) := by
    by_cases hex : ∃ j, 0 ≤ cr2 (D j) d
    · obtain ⟨j, hj⟩ := hex
      left
      have hk : ∀ k : ℕ, 0 < cr2 (D (j + ((k + 1 : ℕ) : Fin (n + 1)))) d := by
        intro k
        induction k with
        | zero => simpa using step j hj
        | succ k ih =>
          have := step _ ih.le
          rwa [add_assoc, show ((k + 1 : ℕ) : Fin (n + 1)) + 1 = ((k + 1 + 1 : ℕ) : Fin (n + 1)) by
            push_cast; ring] at this
      intro i
      by_cases hij : i = j
      · subst hij
        have := hk n
        rwa [show ((n + 1 : ℕ) : Fin (n + 1)) = 0 by simp, add_zero] at this
      · have h0 : (i - j).val ≠ 0 := by
          intro h; apply hij; have : i - j = 0 := Fin.ext h; exact sub_eq_zero.mp this
        obtain ⟨k, hk'⟩ := Nat.exists_eq_succ_of_ne_zero h0
        have := hk k
        rwa [show k + 1 = (i - j).val from hk'.symm, Fin.cast_val_eq_self, add_sub_cancel] at this
    · right; push Not at hex; exact hex
  obtain ⟨i0, hi0⟩ : ∃ i, 0 < μ i := by
    by_contra h; push Not at h
    have : ∑ i, μ i ≤ 0 := Finset.sum_nonpos fun i _ => h i
    linarith
  rcases hall with h | h
  · have : 0 < ∑ i, μ i * cr2 (D i) d :=
      Finset.sum_pos' (fun i _ => mul_nonneg (hμ i) (h i).le) ⟨i0, Finset.mem_univ _, mul_pos hi0 (h i0)⟩
    linarith
  · have : ∑ i, μ i * cr2 (D i) d < 0 := by
      have := Finset.sum_pos' (fun i _ => mul_nonneg (hμ i) (neg_pos.mpr (h i)).le)
        ⟨i0, Finset.mem_univ _, mul_pos hi0 (neg_pos.mpr (h i0))⟩
      simp only [mul_neg, Finset.sum_neg_distrib] at this; linarith
    linarith

end PolyLocal

end GoldbergRevisited
