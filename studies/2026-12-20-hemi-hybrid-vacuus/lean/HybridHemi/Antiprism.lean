import HybridHemi.Basic

/-!
# (B)(iv) The `n`-antiprisms, `n ≥ 4`, have no central polygon through a top edge

The `n`-antiprism (vertex configuration 3.3.3.n) has even vertex degree 4, so the parity argument
(`alternation_forces_even`) does not exclude it. Here we show, for every `n ≥ 4`, that it fails the
equator condition (b) of the Hybrid-Vacuus construction: in the plane through the centre `O` and the
top edge `t₀t₁` no polygon whose sides are hull edges passes through `t₀`.

Coordinates (`θ = π/n`, any height `h > 0`): top ring `t_k = (cos (2k-1)θ, sin (2k-1)θ, h)`, bottom
ring `b_k = (cos 2kθ, sin 2kθ, -h)`, `k ∈ ℤ` (indices are periodic mod `n`). The edges (classical,
cited) are the ring sides `t_k t_{k+1}`, `b_k b_{k+1}` and the lateral edges `t_k b_k`, `t_k b_{k-1}`.
The uniform antiprism is the case `4h² = 2 cos θ - 2 cos 2θ`; the result holds for every `h > 0`.
For `n = 3` (the octahedron) the statement is false (`antiprism_three_control`).
-/

namespace HybridHemi
open Real

/-- Top-ring vertex `t_k` of the `n`-antiprism of height `2h`. -/
noncomputable def top (n : ℕ) (h : ℝ) (k : ℤ) : ℝ × ℝ × ℝ :=
  (cos ((2 * k - 1) * (π / n)), sin ((2 * k - 1) * (π / n)), h)

/-- Bottom-ring vertex `b_k`. -/
noncomputable def bot (n : ℕ) (h : ℝ) (k : ℤ) : ℝ × ℝ × ℝ :=
  (cos (2 * k * (π / n)), sin (2 * k * (π / n)), -h)

/-- Directed edges of the antiprism (classical edge set). -/
def AEdge (n : ℕ) (h : ℝ) (p q : ℝ × ℝ × ℝ) : Prop :=
  ∃ k : ℤ, (p = top n h k ∧ q = top n h (k + 1)) ∨ (p = bot n h k ∧ q = bot n h (k + 1)) ∨
    (p = top n h k ∧ q = bot n h k) ∨ (p = top n h k ∧ q = bot n h (k - 1))

/-- Edges, either direction. -/
def AEdgeU (n : ℕ) (h : ℝ) (p q : ℝ × ℝ × ℝ) : Prop := AEdge n h p q ∨ AEdge n h q p

/-- `det3R u v w = 0` iff `O, u, v, w` are coplanar. -/
def det3R (u v w : ℝ × ℝ × ℝ) : ℝ :=
  (u.2.1 * v.2.2 - u.2.2 * v.2.1) * w.1 + (u.2.2 * v.1 - u.1 * v.2.2) * w.2.1 +
    (u.1 * v.2.1 - u.2.1 * v.1) * w.2.2

lemma cs_shift {A B A' B' : ℝ} (c : ℝ) (hc : cos A = cos B) (hs : sin A = sin B)
    (hA : A' = A + c) (hB : B' = B + c) : cos A' = cos B' ∧ sin A' = sin B' := by
  subst hA hB
  rw [cos_add, cos_add, sin_add, sin_add, hc, hs]
  exact ⟨rfl, rfl⟩

/-- If `t_k` is the vertex `t₀`, its neighbours are those of `t₀`. -/
lemma top_shift {n : ℕ} {h : ℝ} {k : ℤ} (hk : top n h k = top n h 0) :
    top n h (k + 1) = top n h 1 ∧ top n h (k - 1) = top n h (-1) ∧
    bot n h k = bot n h 0 ∧ bot n h (k - 1) = bot n h (-1) := by
  have hc : cos ((2 * (k : ℝ) - 1) * (π / n)) = cos ((2 * ((0 : ℤ) : ℝ) - 1) * (π / n)) :=
    congrArg Prod.fst hk
  have hs : sin ((2 * (k : ℝ) - 1) * (π / n)) = sin ((2 * ((0 : ℤ) : ℝ) - 1) * (π / n)) :=
    congrArg (fun p => p.2.1) hk
  refine ⟨Prod.ext ?_ (Prod.ext ?_ rfl), Prod.ext ?_ (Prod.ext ?_ rfl),
    Prod.ext ?_ (Prod.ext ?_ rfl), Prod.ext ?_ (Prod.ext ?_ rfl)⟩
  · exact (cs_shift (2 * (π / n)) hc hs (by push_cast; ring) (by push_cast; ring)).1
  · exact (cs_shift (2 * (π / n)) hc hs (by push_cast; ring) (by push_cast; ring)).2
  · exact (cs_shift (-(2 * (π / n))) hc hs (by push_cast; ring) (by push_cast; ring)).1
  · exact (cs_shift (-(2 * (π / n))) hc hs (by push_cast; ring) (by push_cast; ring)).2
  · exact (cs_shift (π / n) hc hs (by push_cast; ring) (by push_cast; ring)).1
  · exact (cs_shift (π / n) hc hs (by push_cast; ring) (by push_cast; ring)).2
  · exact (cs_shift (-(π / n)) hc hs (by push_cast; ring) (by push_cast; ring)).1
  · exact (cs_shift (-(π / n)) hc hs (by push_cast; ring) (by push_cast; ring)).2

/-- The plane through `O`, `t₀`, `t₁`: `det = 2 sin θ (z cos θ - h x)`. -/
lemma det_t0t1 (n : ℕ) (h : ℝ) (v : ℝ × ℝ × ℝ) :
    det3R (top n h 0) (top n h 1) v = 2 * sin (π / n) * (v.2.2 * cos (π / n) - h * v.1) := by
  have a0 : (2 * ((0 : ℤ) : ℝ) - 1) * (π / n) = -(π / n) := by push_cast; ring
  have a1 : (2 * ((1 : ℤ) : ℝ) - 1) * (π / n) = π / n := by push_cast; ring
  simp only [det3R, top, a0, a1, cos_neg, sin_neg]
  ring

lemma top_neg_one_eq (n : ℕ) (h : ℝ) :
    top n h (-1) = (cos (3 * (π / n)), -sin (3 * (π / n)), h) := by
  have a : (2 * ((-1 : ℤ) : ℝ) - 1) * (π / n) = -(3 * (π / n)) := by push_cast; ring
  simp only [top, a, cos_neg, sin_neg]

lemma bot_zero_eq (n : ℕ) (h : ℝ) : bot n h 0 = (1, 0, -h) := by
  have a : 2 * ((0 : ℤ) : ℝ) * (π / n) = 0 := by push_cast; ring
  simp only [bot, a, cos_zero, sin_zero]

lemma bot_neg_one_eq (n : ℕ) (h : ℝ) :
    bot n h (-1) = (cos (2 * (π / n)), -sin (2 * (π / n)), -h) := by
  have a : 2 * ((-1 : ℤ) : ℝ) * (π / n) = -(2 * (π / n)) := by push_cast; ring
  simp only [bot, a, cos_neg, sin_neg]

/-- For `n ≥ 4` and `h > 0` the only hull-edge neighbour of `t₀` in the plane through `O`, `t₀`,
`t₁` is `t₁`. -/
lemma nbr_in_plane {n : ℕ} (hn : 4 ≤ n) {h : ℝ} (hh : 0 < h) {x : ℝ × ℝ × ℝ}
    (hx : AEdgeU n h (top n h 0) x) (hp : det3R (top n h 0) (top n h 1) x = 0) :
    x = top n h 1 := by
  have hn' : (4 : ℝ) ≤ n := by exact_mod_cast hn
  have hθ : 0 < π / n := div_pos pi_pos (by linarith)
  have hθ4 : π / n ≤ π / 4 := by
    rw [div_le_div_iff₀ (by linarith) (by norm_num)]; nlinarith [pi_pos]
  have hsin : 0 < sin (π / n) := sin_pos_of_pos_of_lt_pi hθ (by linarith [pi_pos])
  have hcos : 0 < cos (π / n) := cos_pos_of_mem_Ioo ⟨by linarith, by linarith [pi_pos]⟩
  have hcos2 : 0 ≤ cos (2 * (π / n)) := cos_nonneg_of_mem_Icc ⟨by linarith, by linarith [pi_pos]⟩
  have hcos3 : cos (3 * (π / n)) < cos (π / n) :=
    cos_lt_cos_of_nonneg_of_le_pi hθ.le (by linarith [pi_pos]) (by linarith)
  have hT : det3R (top n h 0) (top n h 1) (top n h (-1)) ≠ 0 := by
    rw [det_t0t1, top_neg_one_eq]
    dsimp only
    have : 0 < h * (cos (π / n) - cos (3 * (π / n))) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have hB0 : det3R (top n h 0) (top n h 1) (bot n h 0) ≠ 0 := by
    rw [det_t0t1, bot_zero_eq]
    dsimp only
    have : 0 < h * (cos (π / n) + 1) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have hB1 : det3R (top n h 0) (top n h 1) (bot n h (-1)) ≠ 0 := by
    rw [det_t0t1, bot_neg_one_eq]
    dsimp only
    have : 0 < h * (cos (π / n) + cos (2 * (π / n))) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have zt : ∀ k, top n h 0 ≠ bot n h k := by
    intro k e
    have := congrArg (fun p => p.2.2) e
    simp only [top, bot] at this
    linarith
  rcases hx with ⟨k, hk⟩ | ⟨k, hk⟩
  · rcases hk with ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩
    · exact e2.trans (top_shift e1.symm).1
    · exact absurd e1 (zt k)
    · rw [e2, (top_shift e1.symm).2.2.1] at hp; exact absurd hp hB0
    · rw [e2, (top_shift e1.symm).2.2.2] at hp; exact absurd hp hB1
  · rcases hk with ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩
    · have := (top_shift (k := k + 1) e2.symm).2.1
      rw [add_sub_cancel_right] at this
      rw [e1, this] at hp; exact absurd hp hT
    · exact absurd e2 (zt (k + 1))
    · exact absurd e2 (zt k)
    · exact absurd e2 (zt (k - 1))

/-- **(B)(iv), every `n ≥ 4`.** `t₀t₁` is an edge of the `n`-antiprism, and no polygon whose
sides are edges of the antiprism lies in the plane through `O`, `t₀`, `t₁` and passes through `t₀`.
In particular the plane through `O` and the edge `t₀t₁` does not meet the vertex set in the corners
of such a polygon: condition (b) fails. -/
theorem antiprism_no_equator (n : ℕ) (hn : 4 ≤ n) (h : ℝ) (hh : 0 < h) :
    AEdge n h (top n h 0) (top n h 1) ∧
    ¬ ∃ C : List (ℝ × ℝ × ℝ), C.Nodup ∧ 3 ≤ C.length ∧ top n h 0 ∈ C ∧
      (∀ p ∈ C, det3R (top n h 0) (top n h 1) p = 0) ∧ ∀ s ∈ sides C, AEdgeU n h s.1 s.2 := by
  refine ⟨⟨0, Or.inl ⟨rfl, by simp⟩⟩, ?_⟩
  rintro ⟨C, hnd, h3, h0, hpl, hed⟩
  obtain ⟨x, y, hxy, hx, hy, hax, hay⟩ := two_nbrs C hnd h3 _ h0
  have key : ∀ z ∈ C, ((top n h 0, z) ∈ sides C ∨ (z, top n h 0) ∈ sides C) → z = top n h 1 := by
    intro z hz hs
    apply nbr_in_plane hn hh _ (hpl z hz)
    rcases hs with hs | hs
    · exact hed _ hs
    · exact Or.symm (hed _ hs)
  exact hxy ((key x hx hax).trans (key y hy hay).symm)

/-- Control: for `n = 3` (the octahedron as a 3-antiprism) the lateral neighbour `b₋₁` of `t₀`
lies in the plane through `O`, `t₀`, `t₁`, for every `h`; so the hypothesis `n ≥ 4` is needed. -/
theorem antiprism_three_control (h : ℝ) :
    AEdge 3 h (top 3 h 0) (bot 3 h (-1)) ∧ det3R (top 3 h 0) (top 3 h 1) (bot 3 h (-1)) = 0 := by
  refine ⟨⟨0, Or.inr (Or.inr (Or.inr ⟨rfl, by simp⟩))⟩, ?_⟩
  rw [det_t0t1, bot_neg_one_eq]
  dsimp only
  have h1 : cos (π / ((3 : ℕ) : ℝ)) = 1 / 2 := by
    rw [show ((3 : ℕ) : ℝ) = 3 by norm_num]; exact cos_pi_div_three
  have h2 : cos (2 * (π / ((3 : ℕ) : ℝ))) = -(1 / 2) := by
    rw [cos_two_mul, h1]; norm_num
  rw [h1, h2]
  ring

end HybridHemi
