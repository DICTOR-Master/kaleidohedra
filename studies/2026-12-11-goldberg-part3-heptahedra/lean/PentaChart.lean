module

public import GoldbergRevisited.PrismVolume

@[expose] public section

/-! Charts at the points of a convex pentagon (Goldberg Revisited Part III, Poincare route, milestone M2c; 13 Dec 2026).

A point of a strictly convex pentagon `V0 … V4` given by barycentric weights: if no side carries it, the five cones
from it to consecutive corners turn positively and the weights balance them, so a ball round it lies in the pentagon
(`int_chart`). A point strictly inside the side `V0 V1`, with a convex neighbour holding `V0`, `V1` and a point `Z`
strictly beyond that side, has a ball in the pentagon and the neighbour together (`edge_chart`). The positivity of every
cone is a sum of the pentagon's convexity quantities with nonnegative weights. With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set

section PentaChart

theorem ConvexPos5.rot {A B C D E : ℝ × ℝ} (h : ConvexPos5 A B C D E) : ConvexPos5 B C D E A := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := h
  exact ⟨t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15, t1, t2, t3⟩

/-- the cone at `y` between two consecutive corners, as weights times convexity quantities -/
theorem cone_weights (V0 V1 V2 V3 V4 : ℝ × ℝ) {w0 w1 w2 w3 w4 : ℝ} (hs : w0 + w1 + w2 + w3 + w4 = 1) :
    cr2 (V0 - (w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4)) (V1 - (w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4)) =
      w2 * cr2 (V1 - V0) (V2 - V0) + w3 * cr2 (V1 - V0) (V3 - V0) + w4 * cr2 (V1 - V0) (V4 - V0) := by
  have e : w0 = 1 - w1 - w2 - w3 - w4 := by linarith
  subst e
  simp only [cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
  ring

/-- **the interior chart** -/
theorem int_chart {U P : Set (ℝ × ℝ)} {V0 V1 V2 V3 V4 : ℝ × ℝ} (hc : ConvexPos5 V0 V1 V2 V3 V4) (hPU : P ⊆ U)
    (cP : Convex ℝ P) (p0 : V0 ∈ P) (p1 : V1 ∈ P) (p2 : V2 ∈ P) (p3 : V3 ∈ P) (p4 : V4 ∈ P)
    {w0 w1 w2 w3 w4 : ℝ} (h0 : 0 ≤ w0) (h1 : 0 ≤ w1) (h2 : 0 ≤ w2) (h3 : 0 ≤ w3) (h4 : 0 ≤ w4)
    (hs : w0 + w1 + w2 + w3 + w4 = 1) (hyP : w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4 ∈ P)
    (e0 : 0 < w2 ∨ 0 < w3 ∨ 0 < w4) (e1 : 0 < w3 ∨ 0 < w4 ∨ 0 < w0) (e2 : 0 < w4 ∨ 0 < w0 ∨ 0 < w1)
    (e3 : 0 < w0 ∨ 0 < w1 ∨ 0 < w2) (e4 : 0 < w1 ∨ 0 < w2 ∨ 0 < w3) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4)‖ < ε → y' ∈ U := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  set y := w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4 with hy
  have pos3 : ∀ a b c x y z : ℝ, 0 ≤ a → 0 ≤ b → 0 ≤ c → 0 < x → 0 < y → 0 < z → (0 < a ∨ 0 < b ∨ 0 < c) →
      0 < a * x + b * y + c * z := by
    intro a b c x y z ha hb hc hx hy hz h
    rcases h with h | h | h
    · have := mul_pos h hx; positivity
    · have := mul_pos h hy; positivity
    · have := mul_pos h hz; positivity
  have y1 : y = w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4 + w0 • V0 := by rw [hy]; abel
  have y2 : y = w2 • V2 + w3 • V3 + w4 • V4 + w0 • V0 + w1 • V1 := by rw [hy]; abel
  have y3 : y = w3 • V3 + w4 • V4 + w0 • V0 + w1 • V1 + w2 • V2 := by rw [hy]; abel
  have y4 : y = w4 • V4 + w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 := by rw [hy]; abel
  have c0 : 0 < cr2 (V0 - y) (V1 - y) := by
    rw [hy, cone_weights V0 V1 V2 V3 V4 hs]; exact pos3 _ _ _ _ _ _ h2 h3 h4 t1 t2 t3 e0
  have c1 : 0 < cr2 (V1 - y) (V2 - y) := by
    rw [y1, cone_weights V1 V2 V3 V4 V0 (by linarith)]; exact pos3 _ _ _ _ _ _ h3 h4 h0 t4 t5 t6 e1
  have c2 : 0 < cr2 (V2 - y) (V3 - y) := by
    rw [y2, cone_weights V2 V3 V4 V0 V1 (by linarith)]; exact pos3 _ _ _ _ _ _ h4 h0 h1 t7 t8 t9 e2
  have c3 : 0 < cr2 (V3 - y) (V4 - y) := by
    rw [y3, cone_weights V3 V4 V0 V1 V2 (by linarith)]; exact pos3 _ _ _ _ _ _ h0 h1 h2 t10 t11 t12 e3
  have c4 : 0 < cr2 (V4 - y) (V0 - y) := by
    rw [y4, cone_weights V4 V0 V1 V2 V3 (by linarith)]; exact pos3 _ _ _ _ _ _ h1 h2 h3 t13 t14 t15 e4
  have toV : ∀ V : ℝ × ℝ, y + (1 : ℝ) • (V - y) = V := fun V => by rw [one_smul]; abel
  apply chart_cover (n := 4) ![V0 - y, V1 - y, V2 - y, V3 - y, V4 - y]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
    · exact c3
    · exact c4
  · intro d
    refine cones_cover_of_balanced _ ![w0, w1, w2, w3, w4] (by intro i; fin_cases i <;> simpa) ?_ ?_ d
    · simp [Fin.sum_univ_five]; linarith
    · have e : w0 = 1 - w1 - w2 - w3 - w4 := by linarith
      ext <;> simp [Fin.sum_univ_five, hy, e] <;> ring
  · intro j; fin_cases j
    · exact ⟨P, hPU, cP, hyP, ⟨1, one_pos, by simpa using (toV V0).symm ▸ p0⟩, ⟨1, one_pos, by simpa using (toV V1).symm ▸ p1⟩⟩
    · exact ⟨P, hPU, cP, hyP, ⟨1, one_pos, by simpa using (toV V1).symm ▸ p1⟩, ⟨1, one_pos, by simpa using (toV V2).symm ▸ p2⟩⟩
    · exact ⟨P, hPU, cP, hyP, ⟨1, one_pos, by simpa using (toV V2).symm ▸ p2⟩, ⟨1, one_pos, by simpa using (toV V3).symm ▸ p3⟩⟩
    · exact ⟨P, hPU, cP, hyP, ⟨1, one_pos, by simpa using (toV V3).symm ▸ p3⟩, ⟨1, one_pos, by simpa using (toV V4).symm ▸ p4⟩⟩
    · exact ⟨P, hPU, cP, hyP, ⟨1, one_pos, by simpa using (toV V4).symm ▸ p4⟩, ⟨1, one_pos, by simpa using (toV V0).symm ▸ p0⟩⟩

/-- **the edge chart**: a point strictly inside the side `V0 V1`, the neighbour `N` across it -/
theorem edge_chart {U P N : Set (ℝ × ℝ)} {V0 V1 V2 V3 V4 Z : ℝ × ℝ} (hc : ConvexPos5 V0 V1 V2 V3 V4) (hPU : P ⊆ U)
    (cP : Convex ℝ P) (p0 : V0 ∈ P) (p1 : V1 ∈ P) (p2 : V2 ∈ P) (p3 : V3 ∈ P) (p4 : V4 ∈ P)
    (hNU : N ⊆ U) (cN : Convex ℝ N) (n0 : V0 ∈ N) (n1 : V1 ∈ N) (nZ : Z ∈ N) (hZ : cr2 (V1 - V0) (Z - V0) < 0)
    {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (V0 + t • (V1 - V0))‖ < ε → y' ∈ U := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  set y := V0 + t • (V1 - V0) with hy
  have c0 : 0 < cr2 (V1 - y) (V2 - y) := by
    have : cr2 (V1 - y) (V2 - y) = (1 - t) * cr2 (V2 - V1) (V0 - V1) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; exact mul_pos (by linarith) t6
  have c1 : 0 < cr2 (V2 - y) (V3 - y) := by
    have : cr2 (V2 - y) (V3 - y) = (1 - t) * cr2 (V3 - V2) (V0 - V2) + t * cr2 (V3 - V2) (V1 - V2) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; have := mul_pos ht0 t9; have : 0 ≤ (1 - t) * cr2 (V3 - V2) (V0 - V2) := mul_nonneg (by linarith) t8.le
    linarith
  have c2 : 0 < cr2 (V3 - y) (V4 - y) := by
    have : cr2 (V3 - y) (V4 - y) = (1 - t) * cr2 (V4 - V3) (V0 - V3) + t * cr2 (V4 - V3) (V1 - V3) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; have := mul_pos ht0 t11; have : 0 ≤ (1 - t) * cr2 (V4 - V3) (V0 - V3) := mul_nonneg (by linarith) t10.le
    linarith
  have c3 : 0 < cr2 (V4 - y) (V0 - y) := by
    have : cr2 (V4 - y) (V0 - y) = t * cr2 (V0 - V4) (V1 - V4) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; exact mul_pos ht0 t13
  have c4 : 0 < cr2 (V0 - y) (Z - y) := by
    have : cr2 (V0 - y) (Z - y) = t * -cr2 (V1 - V0) (Z - V0) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; exact mul_pos ht0 (by linarith)
  have c5 : 0 < cr2 (Z - y) (V1 - y) := by
    have : cr2 (Z - y) (V1 - y) = (1 - t) * -cr2 (V1 - V0) (Z - V0) := by
      simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]; ring
    rw [this]; exact mul_pos (by linarith) (by linarith)
  have yP : y ∈ P := seg_mem cP p0 p1 ht0.le ht1.le rfl
  have yN : y ∈ N := seg_mem cN n0 n1 ht0.le ht1.le rfl
  have toV : ∀ V : ℝ × ℝ, y + (1 : ℝ) • (V - y) = V := fun V => by rw [one_smul]; abel
  apply chart_cover (n := 5) ![V1 - y, V2 - y, V3 - y, V4 - y, V0 - y, Z - y]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
    · exact c3
    · exact c4
    · exact c5
  · intro d
    refine cones_cover_of_balanced _ ![t, 0, 0, 0, 1 - t, 0]
      (by intro i; fin_cases i <;> simp <;> linarith) (by simp [Fin.sum_univ_succ]) ?_ d
    ext <;> simp [Fin.sum_univ_succ, hy] <;> ring
  · intro j; fin_cases j
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV V1).symm ▸ p1⟩, ⟨1, one_pos, by simpa using (toV V2).symm ▸ p2⟩⟩
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV V2).symm ▸ p2⟩, ⟨1, one_pos, by simpa using (toV V3).symm ▸ p3⟩⟩
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV V3).symm ▸ p3⟩, ⟨1, one_pos, by simpa using (toV V4).symm ▸ p4⟩⟩
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV V4).symm ▸ p4⟩, ⟨1, one_pos, by simpa using (toV V0).symm ▸ p0⟩⟩
    · exact ⟨N, hNU, cN, yN, ⟨1, one_pos, by simpa using (toV V0).symm ▸ n0⟩, ⟨1, one_pos, by simpa using (toV Z).symm ▸ nZ⟩⟩
    · exact ⟨N, hNU, cN, yN, ⟨1, one_pos, by simpa using (toV Z).symm ▸ nZ⟩, ⟨1, one_pos, by simpa using (toV V1).symm ▸ n1⟩⟩

end PentaChart

end GoldbergRevisited
