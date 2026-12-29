
theorem c13U0_apply (i : Fin 8) (c : Fin 3) : toSp (c13U0 i) c = ((c13U0 i c : ℚ) : ℝ) := rfl

/-- a point within the bounds of the box is in the hull of its eight corners -/
theorem box13_sub (v : Space) (hx0 : @XL@ ≤ v 0) (hx1 : v 0 ≤ @XH@) (hy0 : @YL@ ≤ v 1) (hy1 : v 1 ≤ @YH@)
    (hz0 : -(1 : ℝ) ≤ v 2) (hz1 : v 2 ≤ 1) : v ∈ ratHull c13U0 := by
  have hS : Convex ℝ (ratHull c13U0) := convex_convexHull ℝ _
  have hc : ∀ i, toSp (c13U0 i) ∈ ratHull c13U0 := fun i => subset_convexHull ℝ _ ⟨i, rfl⟩
  have zstep : ∀ (i i' : Fin 8) (X Y : ℝ), (c13U0 i 0 : ℝ) = X → (c13U0 i' 0 : ℝ) = X → (c13U0 i 1 : ℝ) = Y →
      (c13U0 i' 1 : ℝ) = Y → (c13U0 i 2 : ℝ) = -1 → (c13U0 i' 2 : ℝ) = 1 → (!₂[X, Y, v 2] : Space) ∈ ratHull c13U0 := by
    intro i i' X Y e1 e2 e3 e4 e5 e6
    refine seg_coord hS 2 (hc i) (hc i') ?_ ?_ ?_ ?_
    · rw [c13U0_apply, c13U0_apply, e5, e6]; norm_num
    · rw [c13U0_apply, e5]; simpa using hz0
    · rw [c13U0_apply, e6]; simpa using hz1
    · intro j hj
      fin_cases j
      · exact ⟨by rw [c13U0_apply]; simpa using e1, by rw [c13U0_apply]; simpa using e2⟩
      · exact ⟨by rw [c13U0_apply]; simpa using e3, by rw [c13U0_apply]; simpa using e4⟩
      · exact absurd rfl hj
  have z00 := zstep 0 1 (@XL@) (@YL@) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0]) (by simp [c13U0])
  have z01 := zstep 2 3 (@XL@) (@YH@) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0]) (by simp [c13U0])
  have z10 := zstep 4 5 (@XH@) (@YL@) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0]) (by simp [c13U0])
  have z11 := zstep 6 7 (@XH@) (@YH@) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0] <;> norm_num) (by simp [c13U0]) (by simp [c13U0])
  have ystep : ∀ (X : ℝ), (!₂[X, @YL@, v 2] : Space) ∈ ratHull c13U0 → (!₂[X, @YH@, v 2] : Space) ∈ ratHull c13U0 →
      (!₂[X, v 1, v 2] : Space) ∈ ratHull c13U0 := by
    intro X ha hb
    refine seg_coord hS 1 ha hb (by simp; norm_num) (by simpa using hy0) (by simpa using hy1) ?_
    intro j hj
    fin_cases j
    · exact ⟨by simp, by simp⟩
    · exact absurd rfl hj
    · exact ⟨by simp, by simp⟩
  have y0 := ystep _ z00 z01
  have y1 := ystep _ z10 z11
  refine seg_coord hS 0 y0 y1 (by simp; norm_num) (by simpa using hx0) (by simpa using hx1) ?_
  intro j hj
  fin_cases j
  · exact absurd rfl hj
  · exact ⟨by simp, by simp⟩
  · exact ⟨by simp, by simp⟩

/-- the box: the bisector planes of the six translation neighbours -/
theorem C13_sub_box {x : Space} (hx : x ∈ C13) : x ∈ ratHull c13U0 := by
  have e : ∀ (l m n : ℤ), (oq13 0 l m n 0 : ℝ) = (l : ℝ) + @A@ ∧ (oq13 0 l m n 1 : ℝ) = (m : ℝ) + @B@ ∧
      (oq13 0 l m n 2 : ℝ) = 2 * (n : ℝ) := by
    intro l m n
    refine ⟨?_, ?_, ?_⟩
    · show (((l : ℚ) + tx13 0 : ℚ) : ℝ) = _
      simp [tx13]
    · show (((m : ℚ) + ty13 0 : ℚ) : ℝ) = _
      simp [ty13]
    · show ((((par4 0 + 2 * n : ℤ) : ℚ)) : ℝ) = _
      simp [par4]
  have key : ∀ (l m n : ℤ), 2 * (l : ℝ) * x 0 + 2 * (m : ℝ) * x 1 + 2 * (n : ℝ) * @D2@ * x 2 ≤
      ((l : ℝ) + @A@) ^ 2 + ((m : ℝ) + @B@) ^ 2 + (2 * (n : ℝ)) ^ 2 * @D@ - @PP@ := by
    intro l m n
    have h := hx 0 l m n
    obtain ⟨e0, e1, e2⟩ := e l m n
    rw [bis13, bd13_cast, e0, e1, e2] at h
    linarith
  have a1 := key 1 0 0
  have a2 := key (-1) 0 0
  have a3 := key 0 1 0
  have a4 := key 0 (-1) 0
  have a5 := key 0 0 1
  have a6 := key 0 0 (-1)
  norm_num at a1 a2 a3 a4 a5 a6
  exact box13_sub x (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)

theorem C13_sub {x : Space} (hx : x ∈ C13) : x ∈ ratHull c13U@N@ := by
  have h0 := C13_sub_box hx
@CHAIN@
  exact h@N@

theorem c13U_entry : ratHull c13U@N@ = @SOLID@ := by
  rw [← @PIECE@, Cert.piece, hullL, ratHull, show (fun i => toSp (c13U@N@ i)) = toSp ∘ c13U@N@ from rfl, Set.range_comp]
  congr 1
  simp only [@CERT@, @CORNERS@, cornerSet_cons, cornerSet_nil, insert_empty_eq, c13U@N@, Matrix.range_cons,
    Matrix.range_empty, Set.union_empty, Set.singleton_union, Set.image_insert_eq, Set.image_singleton]

/-! ### every corner is at least as near to `p` as to every point of the orbit -/

def rl13 : List ℤ := [-2, -1, 0, 1, 2]
def rn13 : List ℤ := [-4, -3, -2, -1, 0, 1, 2, 3, 4]
def chk13 : Bool := (List.finRange 4).all fun k => rl13.all fun l => rl13.all fun m => rn13.all fun n =>
  (List.finRange @NC@).all fun j => decide (dotQ (bn13 (oq13 k l m n)) (c13U@N@ j) ≤ bd13 (oq13 k l m n))

theorem chk13_ok : chk13 = true := by decide +kernel

theorem corner_box (j : Fin @NC@) : (@XL@ : ℚ) ≤ c13U@N@ j 0 ∧ c13U@N@ j 0 ≤ @XH@ ∧ (@YL@ : ℚ) ≤ c13U@N@ j 1 ∧ c13U@N@ j 1 ≤ @YH@ ∧
    -(1 : ℚ) ≤ c13U@N@ j 2 ∧ c13U@N@ j 2 ≤ 1 := by
  revert j; decide +kernel

theorem t13_box (k : Fin 4) : -(1/2 : ℚ) ≤ tx13 k ∧ tx13 k ≤ 1/2 ∧ -(1/2 : ℚ) ≤ ty13 k ∧ ty13 k ≤ 1/2 := by
  revert k; decide +kernel

/-- a far orbit point: farther from every point of the box than `p` is -/
theorem tail13 (o c : Q3) (hc : (@XL@ : ℚ) ≤ c 0 ∧ c 0 ≤ @XH@ ∧ (@YL@ : ℚ) ≤ c 1 ∧ c 1 ≤ @YH@ ∧ -(1 : ℚ) ≤ c 2 ∧ c 2 ≤ 1)
    (h : 3/2 ≤ o 0 - c 0 ∨ 3/2 ≤ c 0 - o 0 ∨ 3/2 ≤ o 1 - c 1 ∨ 3/2 ≤ c 1 - o 1 ∨ 8 ≤ o 2 - c 2 ∨ 8 ≤ c 2 - o 2) :
    dotQ (bn13 o) c ≤ bd13 o := by
  have e1 : dotQ (bn13 o) c = 2 * (o 0 - @A@) * c 0 + 2 * (o 1 - @B@) * c 1 + o 2 * @D2@ * c 2 := rfl
  have e2 : bd13 o = o 0 ^ 2 + o 1 ^ 2 + o 2 ^ 2 * @D@ - @PP@ := rfl
  rw [e1, e2]
  obtain ⟨c1, c2, c3, c4, c5, c6⟩ := hc
  have b0 : (c 0 - @A@) ^ 2 ≤ 1/4 := by nlinarith
  have b1 : (c 1 - @B@) ^ 2 ≤ 1/4 := by nlinarith
  have b2 : c 2 ^ 2 ≤ 1 := by nlinarith
  have s0 := sq_nonneg (c 0 - o 0)
  have s1 := sq_nonneg (c 1 - o 1)
  have s2 := sq_nonneg (c 2 - o 2)
  rcases h with h | h | h | h | h | h
  · have : 9/4 ≤ (c 0 - o 0) ^ 2 := by nlinarith
    nlinarith
  · have : 9/4 ≤ (c 0 - o 0) ^ 2 := by nlinarith
    nlinarith
  · have : 9/4 ≤ (c 1 - o 1) ^ 2 := by nlinarith
    nlinarith
  · have : 9/4 ≤ (c 1 - o 1) ^ 2 := by nlinarith
    nlinarith
  · have : 64 ≤ (c 2 - o 2) ^ 2 := by nlinarith
    nlinarith
  · have : 64 ≤ (c 2 - o 2) ^ 2 := by nlinarith
    nlinarith

theorem corner_near (j : Fin @NC@) (k : Fin 4) (l m n : ℤ) :
    dotQ (bn13 (oq13 k l m n)) (c13U@N@ j) ≤ bd13 (oq13 k l m n) := by
  by_cases hb : ((-2 ≤ l ∧ l ≤ 2) ∧ (-2 ≤ m ∧ m ≤ 2)) ∧ (-4 ≤ n ∧ n ≤ 4)
  · obtain ⟨⟨⟨l1, l2⟩, m1, m2⟩, n1, n2⟩ := hb
    have hl : l ∈ rl13 := by interval_cases l <;> decide
    have hm : m ∈ rl13 := by interval_cases m <;> decide
    have hn : n ∈ rn13 := by interval_cases n <;> decide
    have h := chk13_ok
    simp only [chk13, List.all_eq_true] at h
    exact of_decide_eq_true (h k (List.mem_finRange k) l hl m hm n hn j (List.mem_finRange j))
  · have hc := corner_box j
    obtain ⟨t1, t2, t3, t4⟩ := t13_box k
    have o0 : oq13 k l m n 0 = (l : ℚ) + tx13 k := rfl
    have o1 : oq13 k l m n 1 = (m : ℚ) + ty13 k := rfl
    have o2 : oq13 k l m n 2 = ((par4 k + 2 * n : ℤ) : ℚ) := rfl
    obtain ⟨c1, c2, c3, c4, c5, c6⟩ := hc
    have hp : (0 : ℚ) ≤ (par4 k : ℚ) ∧ (par4 k : ℚ) ≤ 1 := by
      rcases par4_cases k with h | h <;> rw [h] <;> norm_num
    refine tail13 _ _ ⟨c1, c2, c3, c4, c5, c6⟩ ?_
    rw [o0, o1, o2]
    push_cast
    by_cases hl : -2 ≤ l ∧ l ≤ 2
    · by_cases hm : -2 ≤ m ∧ m ≤ 2
      · have hn : ¬ (-4 ≤ n ∧ n ≤ 4) := fun h => hb ⟨⟨hl, hm⟩, h⟩
        rcases not_and_or.1 hn with h | h
        · have : (n : ℚ) ≤ -5 := by have : n ≤ -5 := by omega
                                    exact_mod_cast this
          right; right; right; right; right; linarith
        · have : (5 : ℚ) ≤ n := by have : 5 ≤ n := by omega
                                   exact_mod_cast this
          right; right; right; right; left; linarith
      · rcases not_and_or.1 hm with h | h
        · have : (m : ℚ) ≤ -3 := by have : m ≤ -3 := by omega
                                    exact_mod_cast this
          right; right; right; left; linarith
        · have : (3 : ℚ) ≤ m := by have : 3 ≤ m := by omega
                                   exact_mod_cast this
          right; right; left; linarith
    · rcases not_and_or.1 hl with h | h
      · have : (l : ℚ) ≤ -3 := by have : l ≤ -3 := by omega
                                  exact_mod_cast this
        right; left; linarith
      · have : (3 : ℚ) ≤ l := by have : 3 ≤ l := by omega
                                 exact_mod_cast this
        left; linarith

theorem C13_convex : Convex ℝ C13 := by
  have : C13 = ⋂ (k : Fin 4) (l : ℤ) (m : ℤ) (n : ℤ), {x | inner ℝ (toSp (bn13 (oq13 k l m n))) x ≤ ((bd13 (oq13 k l m n) : ℚ) : ℝ)} := by
    ext x; simp only [C13, mem_ofPred_eq, mem_iInter]
  rw [this]
  exact convex_iInter fun k => convex_iInter fun l => convex_iInter fun m => convex_iInter fun n =>
    convex_halfSpace_le (innerSL ℝ (toSp (bn13 (oq13 k l m n)))).isLinear _

/-- **the entry's 13-I is the Dirichlet region**, in the coordinates `(x, y, z/h)` -/
theorem @SOLID@_eq_C13 : @SOLID@ = C13 := by
  apply Set.Subset.antisymm
  · rw [← c13U_entry]
    refine convexHull_min ?_ C13_convex
    rintro _ ⟨j, rfl⟩ k l m n
    rw [inner_toSp13]
    exact_mod_cast corner_near j k l m n
  · intro x hx
    rw [← c13U_entry]; exact C13_sub hx

/-- **the entry's 13-I is the member `a = 1/6`, `h² = 1/20` of the family**, in true coordinates -/
theorem @SOLID@_dirichlet {h : ℝ} (hh : h ^ 2 = @D@) (v : Space) :
    v ∈ @SOLID@ ↔ (!₂[v 0, v 1, h * v 2] : Space) ∈ cell13 (@A@) h := by
  rw [@SOLID@_eq_C13]
  have key : ∀ (k : Fin 4) (l m n : ℤ),
      (inner ℝ (toSp (bn13 (oq13 k l m n))) v ≤ ((bd13 (oq13 k l m n) : ℚ) : ℝ)) ↔
      dist (!₂[v 0, v 1, h * v 2] : Space) (p13 (@A@)) ≤ dist (!₂[v 0, v 1, h * v 2] : Space) (g13 h (k, l, m, n) (p13 (@A@))) := by
    intro k l m n
    rw [dist_le_dist_iff_inner, g13_p, bis13, bd13_cast, ← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq, inner3,
      inner3, inner3]
    have o0 : (oq13 k l m n 0 : ℝ) = (l : ℝ) + cx4 k (@A@) := by
      show (((l : ℚ) + tx13 k : ℚ) : ℝ) = _
      fin_cases k <;> simp [tx13, cx4] <;> norm_num
    have o1 : (oq13 k l m n 1 : ℝ) = (m : ℝ) + cy4 k (@A@) := by
      show (((m : ℚ) + ty13 k : ℚ) : ℝ) = _
      fin_cases k <;> simp [ty13, cy4] <;> norm_num
    have o2 : (oq13 k l m n 2 : ℝ) = ((par4 k + 2 * n : ℤ) : ℝ) := by
      show ((((par4 k + 2 * n : ℤ) : ℚ)) : ℝ) = _
      push_cast; ring
    rw [o0, o1, o2]
    generalize ((par4 k + 2 * n : ℤ) : ℝ) = N
    generalize (l : ℝ) + cx4 k (@A@) = X
    generalize (m : ℝ) + cy4 k (@A@) = Y
    simp [p13]
    have e1 : h * N * (h * v 2) = N * v 2 * @D@ := by linear_combination (N * v 2) * hh
    have e2 : h * N * (h * N) = N ^ 2 * @D@ := by linear_combination (N ^ 2) * hh
    constructor <;> intro H <;> nlinarith [e1, e2]
  simp only [C13, cell13, dirichletCell, mem_ofPred_eq]
  constructor
  · rintro H ⟨k, l, m, n⟩
    exact (key k l m n).1 (H k l m n)
  · intro H k l m n
    exact (key k l m n).2 (H (k, l, m, n))

@NSEND@end GoldbergRevisited
