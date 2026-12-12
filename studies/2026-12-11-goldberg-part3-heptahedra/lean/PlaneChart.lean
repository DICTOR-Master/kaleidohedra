module

public import GoldbergRevisited.PrismLift

@[expose] public section

/-! Planar charts for tilings by convex polygons (Goldberg Revisited Part III, Poincare route, milestone M2c; 13 Dec 2026).

A point `y` has a whole ball in a set `U` when the directions round `y` are cut into cones, turning positively, each
cone carrying a triangle at `y` inside a convex part of `U` (`chart_cover`). Two ready-made charts: the corner of three
cones (`dir3`) and the straight line on which two copies meet on each side, each side broken at its own point
(`line_chart`; this is the non-edge-to-edge meeting of Kershner's type-2 tiling). A planar ball whose points carry whole
vertical columns in a set of space gives a ball in space (`ball_of_column`). With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set

section PlaneChart

/-- **a chart**: cones round `y`, turning positively and covering all directions, each with a triangle in a convex
part of `U`, give a whole ball round `y` in `U` -/
theorem chart_cover {n : ℕ} {U : Set (ℝ × ℝ)} {y : ℝ × ℝ} (D : Fin (n + 1) → ℝ × ℝ)
    (hc : ∀ j, 0 < cr2 (D j) (D (j + 1)))
    (hdir : ∀ d : ℝ × ℝ, ∃ j, 0 ≤ cr2 (D j) d ∧ 0 ≤ cr2 d (D (j + 1)))
    (hQ : ∀ j, ∃ Q : Set (ℝ × ℝ), Q ⊆ U ∧ Convex ℝ Q ∧ y ∈ Q ∧ (∃ α : ℝ, 0 < α ∧ y + α • D j ∈ Q) ∧
      ∃ β : ℝ, 0 < β ∧ y + β • D (j + 1) ∈ Q) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - y‖ < ε → y' ∈ U := by
  choose Q hQ using hQ
  have hQU := fun j => (hQ j).1
  have hQc := fun j => (hQ j).2.1
  have hyQ := fun j => (hQ j).2.2.1
  choose α hαpos hαQ using fun j => (hQ j).2.2.2.1
  choose β hβpos hβQ using fun j => (hQ j).2.2.2.2
  obtain ⟨ε, hε, hcov⟩ := corner_cover (p := y) (D := D) (D' := fun j => D (j + 1)) (α := α) (β := β) (Q := Q)
    hc hαpos hβpos (fun j => convexHull_min (by
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl
      · exact hyQ j
      · exact hαQ j
      · exact hβQ j) (hQc j)) hdir
  exact ⟨ε, hε, fun y' hy' => by obtain ⟨j, hj⟩ := hcov y' hy'; exact hQU j hj⟩

/-- three directions turning positively, each by less than `π`: their three cones cover all directions -/
theorem dir3 {D0 D1 D2 : ℝ × ℝ} (h01 : 0 < cr2 D0 D1) (h12 : 0 < cr2 D1 D2) (h20 : 0 < cr2 D2 D0) (d : ℝ × ℝ) :
    ∃ j : Fin 3, 0 ≤ cr2 (![D0, D1, D2] j) d ∧ 0 ≤ cr2 d (![D0, D1, D2] (j + 1)) :=
  cones_cover_of_balanced ![D0, D1, D2] ![cr2 D1 D2, cr2 D2 D0, cr2 D0 D1]
    (by intro i; fin_cases i <;> simp <;> linarith) (by simp [Fin.sum_univ_three]; linarith)
    (by ext <;> simp [Fin.sum_univ_three, cr2] <;> ring) d

/-- **barycentric weights** of a point of the convex hull of five points -/
theorem hull5_weights {A B C D E y : ℝ × ℝ} (hy : y ∈ convexHull ℝ ({A, B, C, D, E} : Set (ℝ × ℝ))) :
    ∃ w0 w1 w2 w3 w4 : ℝ, 0 ≤ w0 ∧ 0 ≤ w1 ∧ 0 ≤ w2 ∧ 0 ≤ w3 ∧ 0 ≤ w4 ∧ w0 + w1 + w2 + w3 + w4 = 1 ∧
      y = w0 • A + w1 • B + w2 • C + w3 • D + w4 • E := by
  have key : convexHull ℝ ({A, B, C, D, E} : Set (ℝ × ℝ)) ⊆ {y | ∃ w0 w1 w2 w3 w4 : ℝ, 0 ≤ w0 ∧ 0 ≤ w1 ∧ 0 ≤ w2 ∧
      0 ≤ w3 ∧ 0 ≤ w4 ∧ w0 + w1 + w2 + w3 + w4 = 1 ∧ y = w0 • A + w1 • B + w2 • C + w3 • D + w4 • E} := by
    apply convexHull_min
    · intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl
      · exact ⟨1, 0, 0, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 1, 0, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 0, 1, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 0, 0, 1, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 0, 0, 0, 1, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
    · rintro _ ⟨w0, w1, w2, w3, w4, h0, h1, h2, h3, h4, hs, rfl⟩ _ ⟨v0, v1, v2, v3, v4, k0, k1, k2, k3, k4, ks, rfl⟩
        a b ha hb hab
      refine ⟨a * w0 + b * v0, a * w1 + b * v1, a * w2 + b * v2, a * w3 + b * v3, a * w4 + b * v4,
        by positivity, by positivity, by positivity, by positivity, by positivity,
        by linear_combination a * hs + b * ks + hab, ?_⟩
      ext <;> simp [smul_eq_mul] <;> ring
  exact key hy

/-- a point of a segment between two points of a convex set lies in it -/
theorem seg_mem {Q : Set (ℝ × ℝ)} (hc : Convex ℝ Q) {a b : ℝ × ℝ} (ha : a ∈ Q) (hb : b ∈ Q) {s : ℝ} (h0 : 0 ≤ s)
    (h1 : s ≤ 1) {y : ℝ × ℝ} (hy : y = a + s • (b - a)) : y ∈ Q :=
  hy ▸ hc.add_smul_sub_mem ha hb ⟨h0, h1⟩

theorem mem_of_eq' {Q : Set (ℝ × ℝ)} {a b : ℝ × ℝ} (h : a = b) (hb : b ∈ Q) : a ∈ Q := h ▸ hb

/-- **the line chart**: on the segment from `X0` to `X1`, one side carries two convex copies `Q1` (from `X0` to the break
`X0 + l (X1 - X0)`) and `Q2` (from there to `X1`) sharing a point `L` off the line, the other side two copies `R1`, `R2`
broken at `X0 + m (X1 - X0)` and sharing a point `R`. Then every point strictly inside the segment has a ball in their
union, whatever the order of the two breaks. -/
theorem line_chart {U : Set (ℝ × ℝ)} {X0 X1 L R : ℝ × ℝ} {Q1 Q2 R1 R2 : Set (ℝ × ℝ)} {l m t : ℝ}
    (hl0 : 0 < l) (hl1 : l < 1) (hm0 : 0 < m) (hm1 : m < 1) (ht0 : 0 < t) (ht1 : t < 1)
    (hL : 0 < cr2 (X1 - X0) (L - X0)) (hR : cr2 (X1 - X0) (R - X0) < 0)
    (hQ1 : Q1 ⊆ U) (hQ2 : Q2 ⊆ U) (hR1 : R1 ⊆ U) (hR2 : R2 ⊆ U)
    (cQ1 : Convex ℝ Q1) (cQ2 : Convex ℝ Q2) (cR1 : Convex ℝ R1) (cR2 : Convex ℝ R2)
    (q10 : X0 ∈ Q1) (q1c : X0 + l • (X1 - X0) ∈ Q1) (q1L : L ∈ Q1)
    (q2c : X0 + l • (X1 - X0) ∈ Q2) (q21 : X1 ∈ Q2) (q2L : L ∈ Q2)
    (r10 : X0 ∈ R1) (r1f : X0 + m • (X1 - X0) ∈ R1) (r1R : R ∈ R1)
    (r2f : X0 + m • (X1 - X0) ∈ R2) (r21 : X1 ∈ R2) (r2R : R ∈ R2) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (X0 + t • (X1 - X0))‖ < ε → y' ∈ U := by
  set u := X1 - X0 with hu
  set y := X0 + t • u with hy
  have eL : cr2 u (L - y) = cr2 u (L - X0) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have eR : cr2 u (R - y) = cr2 u (R - X0) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have c0 : 0 < cr2 u (L - y) := eL ▸ hL
  have c1 : 0 < cr2 (L - y) (-u) := by
    have : cr2 (L - y) (-u) = cr2 u (L - y) := by simp only [cr2, Prod.fst_neg, Prod.snd_neg]; ring
    rw [this]; exact c0
  have c2 : 0 < cr2 (-u) (R - y) := by
    have : cr2 (-u) (R - y) = -cr2 u (R - y) := by simp only [cr2, Prod.fst_neg, Prod.snd_neg]; ring
    rw [this, eR]; linarith
  have c3 : 0 < cr2 (R - y) u := by
    have : cr2 (R - y) u = -cr2 u (R - y) := by simp only [cr2]; ring
    rw [this, eR]; linarith
  -- y on each copy's piece of the line
  have e1 : ∀ c : ℝ, 0 < c → X0 + (t / c) • (X0 + c • u - X0) = y := fun c hc => by
    rw [hy, add_sub_cancel_left, smul_smul, div_mul_cancel₀ _ hc.ne']
  have e2 : ∀ c : ℝ, c < 1 → X0 + c • u + ((t - c) / (1 - c)) • (X1 - (X0 + c • u)) = y := fun c hc => by
    have h1 : X1 - (X0 + c • u) = (1 - c) • u := by rw [hu]; module
    rw [h1, smul_smul, div_mul_cancel₀ _ (by linarith : (1 - c) ≠ 0), hy]; module
  have yQ1 : t ≤ l → y ∈ Q1 := fun h => seg_mem cQ1 q10 q1c (div_nonneg ht0.le hl0.le)
    ((div_le_one hl0).mpr h) (e1 l hl0).symm
  have yQ2 : l ≤ t → y ∈ Q2 := fun h => seg_mem cQ2 q2c q21 (div_nonneg (by linarith) (by linarith))
    ((div_le_one (by linarith)).mpr (by linarith)) (e2 l hl1).symm
  have yR1 : t ≤ m → y ∈ R1 := fun h => seg_mem cR1 r10 r1f (div_nonneg ht0.le hm0.le)
    ((div_le_one hm0).mpr h) (e1 m hm0).symm
  have yR2 : m ≤ t → y ∈ R2 := fun h => seg_mem cR2 r2f r21 (div_nonneg (by linarith) (by linarith))
    ((div_le_one (by linarith)).mpr (by linarith)) (e2 m hm1).symm
  have toL : y + (1 : ℝ) • (L - y) = L := by rw [one_smul]; abel
  have toR : y + (1 : ℝ) • (R - y) = R := by rw [one_smul]; abel
  apply chart_cover (n := 3) ![u, L - y, -u, R - y]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
    · exact c3
  · intro d
    exact cones_cover_of_balanced _ ![1, 0, 1, 0] (by intro i; fin_cases i <;> simp)
      (by simp [Fin.sum_univ_four]) (by simp [Fin.sum_univ_four]) d
  · intro j; fin_cases j
    · -- cone (u, L - y)
      by_cases h : t < l
      · exact ⟨Q1, hQ1, cQ1, yQ1 h.le, ⟨l - t, by linarith, mem_of_eq' (show y + (l - t) • u = X0 + l • u by rw [hy]; module) q1c⟩,
          ⟨1, one_pos, by simpa using (toL ▸ q1L)⟩⟩
      · push Not at h
        exact ⟨Q2, hQ2, cQ2, yQ2 h, ⟨1 - t, by linarith, mem_of_eq' (show y + (1 - t) • u = X1 by rw [hy, hu]; module) q21⟩,
          ⟨1, one_pos, by simpa using (toL ▸ q2L)⟩⟩
    · -- cone (L - y, -u)
      by_cases h : t ≤ l
      · exact ⟨Q1, hQ1, cQ1, yQ1 h, ⟨1, one_pos, by simpa using (toL ▸ q1L)⟩,
          ⟨t, ht0, mem_of_eq' (show y + t • (-u) = X0 by rw [hy]; module) q10⟩⟩
      · push Not at h
        exact ⟨Q2, hQ2, cQ2, yQ2 h.le, ⟨1, one_pos, by simpa using (toL ▸ q2L)⟩,
          ⟨t - l, by linarith, mem_of_eq' (show y + (t - l) • (-u) = X0 + l • u by rw [hy]; module) q2c⟩⟩
    · -- cone (-u, R - y)
      by_cases h : t ≤ m
      · exact ⟨R1, hR1, cR1, yR1 h, ⟨t, ht0, mem_of_eq' (show y + t • (-u) = X0 by rw [hy]; module) r10⟩,
          ⟨1, one_pos, by simpa using (toR ▸ r1R)⟩⟩
      · push Not at h
        exact ⟨R2, hR2, cR2, yR2 h.le, ⟨t - m, by linarith, mem_of_eq' (show y + (t - m) • (-u) = X0 + m • u by rw [hy]; module) r2f⟩,
          ⟨1, one_pos, by simpa using (toR ▸ r2R)⟩⟩
    · -- cone (R - y, u)
      by_cases h : t < m
      · exact ⟨R1, hR1, cR1, yR1 h.le, ⟨1, one_pos, by simpa using (toR ▸ r1R)⟩,
          ⟨m - t, by linarith, mem_of_eq' (show y + (m - t) • u = X0 + m • u by rw [hy]; module) r1f⟩⟩
      · push Not at h
        exact ⟨R2, hR2, cR2, yR2 h, ⟨1, one_pos, by simpa using (toR ▸ r2R)⟩,
          ⟨1 - t, by linarith, mem_of_eq' (show y + (1 - t) • u = X1 by rw [hy, hu]; module) r21⟩⟩

/-- **from the plane to space**: if every point over a planar set `W` (a whole vertical column) lies in `U`, a planar
ball in `W` round `y` gives the ball of the same radius in `U` round any point over `y` -/
theorem ball_of_column {U : Set Space} {W : Set (ℝ × ℝ)} (hcol : ∀ w : Space, (w 0, w 1) ∈ W → w ∈ U)
    {y : ℝ × ℝ} {ε : ℝ} (hball : ∀ y' : ℝ × ℝ, ‖y' - y‖ < ε → y' ∈ W) {z : Space} (hz : (z 0, z 1) = y) :
    Metric.ball z ε ⊆ U := by
  intro w hw
  apply hcol
  apply hball
  rw [Metric.mem_ball, dist_eq_norm] at hw
  rw [← hz, Prod.mk_sub_mk, Prod.norm_def]
  refine lt_of_le_of_lt (max_le ?_ ?_) hw
  · have := PiLp.norm_apply_le (w - z) 0
    simpa using this
  · have := PiLp.norm_apply_le (w - z) 1
    simpa using this

end PlaneChart

end GoldbergRevisited
