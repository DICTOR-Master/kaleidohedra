module

public import GoldbergRevisited.P6Bee0
public import GoldbergRevisited.P4TruncOct
public import GoldbergRevisited.P4Pencil
public import GoldbergRevisited.P4Trap12V
public import GoldbergRevisited.P4Cell12
public import GoldbergRevisited.P4Tod

@[expose] public section

/-!
# Goldberg's decahedra (Part VI): halves and sectors of known space-fillers

M. Goldberg, "On the space-filling decahedra", Structural Topology 7 (1982) 39-44. Each piece below is the part of a parent
whose tiling the library already proves, cut off by planes through its centre; a symmetry of the parent exchanges the parts
(`fillsSpace_half`), or a group of symmetries carries a sector onto the others (`fillsSpace_inter_of_cover`). The statements
hold for every plane of the family named; which planes give Goldberg's decahedron is checked exactly by the scripts of the
Part VI study (`exact_cuts.py`, `exact_halves.py`, `bee_halves.py`, `gen_bee0.py`).

* `p6_toHalf`: every central half of the truncated octahedron (10-XXII, 10-XXVI and others).
* `p6_pencilHalf`: every central half of the pencil cube 12-I (10-XIII for planes through the axis).
* `p6_trapHalf`: every half of the trapezoidal cell 12-V by a plane through its horizontal 2-fold axis (10-XX).
* `p6_beeHalfAxis`, `p6_beeMirror`: halves of the double bee-cell 12-VI by planes through a 2-fold axis and by its mirror
  plane (10-XV, 10-XVI, 10-XVII).
* `p6_10XVIII_fillsSpace`: a quarter of the truncated octahedron (three sign changes carry it onto the other three).
* `p6_10XIX_fillsSpace`: a third of the truncated octahedron between half-planes at 120 degrees from a 3-fold axis, for
  every direction of the first half-plane.
* `RowCounts`: the counts every polyhedron obeys (faces, twice the edges by sides and by vertex degrees, Euler); Goldberg's
  printed rows for 10-X and 10-XXIV fail them, his other rows pass.
-/

namespace GoldbergRevisited

open Set MeasureTheory

section DecaHalves

/-! ## central halves through the point reflection -/

/-- the point reflection `z ↦ -z` -/
noncomputable def p6Neg : Space ≃ᵃⁱ[ℝ] Space := isoR p4XVIIIm5 p4XVIIIm5_ortho 0

theorem p6Neg_apply (z : Space) : p6Neg z = -z := by
  rw [p6Neg, p4XVIIIm5_apply]; ext i; fin_cases i <;> simp

theorem p6Neg_invol (z : Space) : p6Neg (p6Neg z) = z := by simp [p6Neg_apply]

/-- every central half of a centrally symmetric space-filler fills space -/
theorem p6_half_of_neg {Q : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q) (hQv : Convex ℝ Q)
    (hs : p6Neg '' Q ⊆ Q) {n : Space} (hn : n ≠ 0) : FillsSpace (Q ∩ {z | inner ℝ n z ≤ 0}) :=
  fillsSpace_half hQ hQc hQv p6Neg (image_eq_of_invol p6Neg_invol hs) p6Neg_invol hn 0
    (fun z => by rw [p6Neg_apply, inner_neg_right]; ring)

theorem isCompact_truncOct6 : IsCompact truncOct := by
  rw [truncOct, toPts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

/-- **10-XXII, 10-XXVI**: every central half of the truncated octahedron fills space -/
theorem p6_toHalf {n : Space} (hn : n ≠ 0) : FillsSpace (truncOct ∩ {z | inner ℝ n z ≤ 0}) :=
  p6_half_of_neg truncOct_fillsSpace isCompact_truncOct6 (convex_convexHull ℝ _) p4XVIIIm5_sub hn

theorem p6Neg_pencil : p6Neg '' pencil ⊆ pencil := by
  refine pencil_sub_of fun v hv => ?_
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rw [pencil]; apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p6Neg, p4XVIIIm5_pt] <;> norm_num

/-- **10-XIII**: every central half of the pencil cube fills space -/
theorem p6_pencilHalf {n : Space} (hn : n ≠ 0) : FillsSpace (pencil ∩ {z | inner ℝ n z ≤ 0}) :=
  p6_half_of_neg pencil_fillsSpace isCompact_pencil convex_pencil p6Neg_pencil hn

/-! ## halves through a 2-fold axis or a mirror -/

/-- the half-turn about the `y`-axis -/
def p6HyM : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]]
theorem p6HyM_ortho : OrthoR p6HyM := by simp only [OrthoR, p6HyM]; norm_num
noncomputable def p6Hy : Space ≃ᵃⁱ[ℝ] Space := isoR p6HyM p6HyM_ortho 0
theorem p6Hy_apply (z : Space) : p6Hy z = !₂[-z 0, z 1, -z 2] := by
  ext i; fin_cases i <;> simp [p6Hy, isoR_coord, p6HyM]
theorem p6Hy_invol (z : Space) : p6Hy (p6Hy z) = z := by
  rw [p6Hy_apply, p6Hy_apply]; ext i; fin_cases i <;> simp

set_option maxHeartbeats 4000000 in
theorem p6Hy_trap : p6Hy '' trap12V ⊆ trap12V := by
  rw [trap12V, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [p6Hy_apply, trapPts] <;> norm_num

/-- **10-XX**: every half of the trapezoidal cell 12-V by a plane through its horizontal 2-fold axis (the `y`-axis) -/
theorem p6_trapHalf {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (trap12V ∩ {z | inner ℝ (!₂[a, 0, b] : Space) z ≤ 0}) := by
  have hne : (!₂[a, 0, b] : Space) ≠ 0 := by
    intro h; apply hn
    have h0 := congrArg (fun z : Space => z 0) h; have h2 := congrArg (fun z : Space => z 2) h
    simp at h0 h2; exact ⟨h0, h2⟩
  refine fillsSpace_half trap12V_fillsSpace isCompact_trap12V convex_trap12V p6Hy (image_eq_of_invol p6Hy_invol p6Hy_trap)
    p6Hy_invol hne 0 ?_
  intro z; rw [p6Hy_apply]; simp [inner3]; ring

set_option maxHeartbeats 4000000 in
theorem p6Ht_bee : p6Ht '' bee ⊆ bee := by
  rw [bee, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [p6Ht_apply, beePts] <;> norm_num

set_option maxHeartbeats 4000000 in
theorem p6Mir_bee : p6Mir '' bee ⊆ bee := by
  rw [bee, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [p6Mir_apply, beePts] <;> norm_num

/-- **10-XV, 10-XVI, 10-XVII**: every half of the double bee-cell by a plane through its 2-fold axis `(-2, 1, 1)` -/
theorem p6_beeHalfAxis {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (bee ∩ {z | inner ℝ (!₂[a, b, 2 * a - b] : Space) z ≤ 0}) := by
  have hne : (!₂[a, b, 2 * a - b] : Space) ≠ 0 := by
    intro h; apply hn
    have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
    simp at h0 h1; exact ⟨h0, h1⟩
  refine fillsSpace_half bee_fillsSpace isCompact_bee convex_bee p6Ht (image_eq_of_invol p6Ht_invol p6Ht_bee)
    p6Ht_invol hne 0 ?_
  intro z; rw [p6Ht_apply]; simp [inner3]; ring

/-- **10-XVI**: the half of the double bee-cell by its mirror plane `x + y + z = 0` -/
theorem p6_beeMirror : FillsSpace (bee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}) := by
  refine fillsSpace_half bee_fillsSpace isCompact_bee convex_bee p6Mir (image_eq_of_invol p6Mir_invol p6Mir_bee)
    p6Mir_invol (ne_zero_of_coord 0 (by simp)) 0 ?_
  intro z; rw [p6Mir_apply]; simp [inner3]; ring

/-! ## 10-XVIII: a quarter of the truncated octahedron -/

/-- the signs of the three half-turns about the axes, and the identity -/
def p6Sg : Fin 4 → Fin 3 → ℝ := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1], ![-1, -1, 1]]
def p6KM (j : Fin 4) : Fin 3 → Fin 3 → ℝ := ![![p6Sg j 0, 0, 0], ![0, p6Sg j 1, 0], ![0, 0, p6Sg j 2]]
theorem p6KM_ortho (j : Fin 4) : OrthoR (p6KM j) := by
  fin_cases j <;> simp [OrthoR, p6KM, p6Sg]
noncomputable def p6K (j : Fin 4) : Space ≃ᵃⁱ[ℝ] Space := isoR (p6KM j) (p6KM_ortho j) 0
theorem p6K_apply (j : Fin 4) (z : Space) : p6K j z = !₂[p6Sg j 0 * z 0, p6Sg j 1 * z 1, p6Sg j 2 * z 2] := by
  ext i; fin_cases i <;> simp [p6K, isoR_coord, p6KM]
theorem p6K_invol (j : Fin 4) (z : Space) : p6K j (p6K j z) = z := by
  rw [p6K_apply, p6K_apply]; ext i; fin_cases j <;> fin_cases i <;> simp [p6Sg]

set_option maxHeartbeats 8000000 in
theorem p6K_sub (j : Fin 4) : p6K j '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  rw [p6K_apply]
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl <;> fin_cases j <;> simp [p6Sg, toPts] <;> norm_num

/-- the cone of 10-XVIII: `x + y ≥ 0`, `y + z ≥ 0`, `x + z ≥ 0` -/
def p6XVIIIcone : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[1, 1, 0] : Space) z} ∩ {z | 0 ≤ inner ℝ (!₂[0, 1, 1] : Space) z} ∩
    {z | 0 ≤ inner ℝ (!₂[1, 0, 1] : Space) z}

theorem isClosed_p6XVIIIcone : IsClosed p6XVIIIcone :=
  ((isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))).inter
    (isClosed_le continuous_const (by fun_prop))

theorem convex_p6XVIIIcone : Convex ℝ p6XVIIIcone :=
  ((convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)).inter
    (convex_halfSpace_ge (isLinearMap_inner _) 0)

theorem p6XVIII_cover : ∀ z ∈ truncOct, ∃ j, ∃ c ∈ truncOct ∩ p6XVIIIcone, p6K j c = z := by
  intro z hz
  have key : ∀ j, (0 ≤ p6Sg j 0 * z 0 + p6Sg j 1 * z 1 ∧ 0 ≤ p6Sg j 1 * z 1 + p6Sg j 2 * z 2 ∧
      0 ≤ p6Sg j 0 * z 0 + p6Sg j 2 * z 2) → ∃ j, ∃ c ∈ truncOct ∩ p6XVIIIcone, p6K j c = z := by
    intro j ⟨h1, h2, h3⟩
    refine ⟨j, p6K j z, ⟨p6K_sub j ⟨z, hz, rfl⟩, ?_⟩, p6K_invol j z⟩
    simp only [p6XVIIIcone, mem_inter_iff, mem_setOf_eq, p6K_apply, inner3]
    simp only [PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
      Matrix.tail_cons]
    refine ⟨⟨?_, ?_⟩, ?_⟩ <;> linarith
  rcases le_total 0 (z 0 + z 1) with a | a <;> rcases le_total 0 (z 1 + z 2) with b | b <;>
    rcases le_total 0 (z 0 + z 2) with c | c <;> rcases le_total (z 1) (z 0) with u | u <;>
    rcases le_total (z 2) (z 0) with v | v <;> rcases le_total (z 2) (z 1) with w | w <;>
    first
    | (refine key 0 ?_; norm_num [p6Sg]; (try constructorm* _ ∧ _) <;> linarith)
    | (refine key 1 ?_; norm_num [p6Sg]; (try constructorm* _ ∧ _) <;> linarith)
    | (refine key 2 ?_; norm_num [p6Sg]; (try constructorm* _ ∧ _) <;> linarith)
    | (refine key 3 ?_; norm_num [p6Sg]; (try constructorm* _ ∧ _) <;> linarith)

/-- the separating plane of the images of the cone under `p6K j` and `p6K k` (`k < j`): `p6K j` on the side `≤ 0` -/
def p6XVIIIsep : Fin 4 → Fin 4 → Space := fun j k =>
  ![![0, 0, 0, 0], ![!₂[0, 1, 1], 0, 0, 0], ![!₂[1, 0, 1], !₂[1, -1, 0], 0, 0], ![!₂[1, 1, 0], !₂[1, 0, -1], !₂[0, 1, -1], 0]] j k

theorem p6XVIII_side (j k : Fin 4) (h : k < j) :
    Disjoint (interior (p6K j '' p6XVIIIcone)) (interior (p6K k '' p6XVIIIcone)) := by
  refine disjoint_interior_of_sides (N := p6XVIIIsep j k) ?_ (c := 0) ?_ ?_
  · intro h0
    have h1 := congrArg (fun z : Space => z 0 ^ 2 + z 1 ^ 2 + z 2 ^ 2) h0
    fin_cases j <;> fin_cases k <;> simp at h <;> norm_num [p6XVIIIsep] at h1
  · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
    simp only [mem_setOf_eq, inner3] at h1 h2 h3
    rw [p6K_apply, inner3]
    fin_cases j <;> fin_cases k <;> simp at h <;> simp [p6XVIIIsep, p6Sg] at h1 h2 h3 ⊢ <;> linarith
  · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
    simp only [mem_setOf_eq, inner3] at h1 h2 h3
    rw [p6K_apply, inner3]
    fin_cases j <;> fin_cases k <;> simp at h <;> simp [p6XVIIIsep, p6Sg] at h1 h2 h3 ⊢ <;> linarith

theorem p6XVIII_disj : Pairwise fun j k => Disjoint (interior (p6K j '' p6XVIIIcone)) (interior (p6K k '' p6XVIIIcone)) := by
  intro j k hjk
  rcases lt_or_gt_of_ne hjk with h | h
  · exact (p6XVIII_side k j h).symm
  · exact p6XVIII_side j k h

/-- **10-XVIII**: the quarter of the truncated octahedron in the cone `x + y, y + z, x + z ≥ 0` fills space -/
theorem p6_10XVIII_fillsSpace : FillsSpace (truncOct ∩ p6XVIIIcone) :=
  fillsSpace_inter_of_cover truncOct_fillsSpace isCompact_truncOct6 (convex_convexHull ℝ _) isClosed_p6XVIIIcone
    convex_p6XVIIIcone p6K p6K_sub p6XVIII_cover p6XVIII_disj

/-! ## 10-XIX: a third of the truncated octahedron -/

/-- the cyclic permutations of the coordinates (turns about the 3-fold axis `(1, 1, 1)`) -/
def p6RM : Fin 3 → Fin 3 → Fin 3 → ℝ :=
  ![![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]]
theorem p6RM_ortho (j : Fin 3) : OrthoR (p6RM j) := by
  fin_cases j <;> simp [OrthoR, p6RM]
noncomputable def p6R (j : Fin 3) : Space ≃ᵃⁱ[ℝ] Space := isoR (p6RM j) (p6RM_ortho j) 0
theorem p6R0 (z : Space) : p6R 0 z = !₂[z 0, z 1, z 2] := by ext i; fin_cases i <;> simp [p6R, isoR_coord, p6RM]
theorem p6R1 (z : Space) : p6R 1 z = !₂[z 2, z 0, z 1] := by ext i; fin_cases i <;> simp [p6R, isoR_coord, p6RM]
theorem p6R2 (z : Space) : p6R 2 z = !₂[z 1, z 2, z 0] := by ext i; fin_cases i <;> simp [p6R, isoR_coord, p6RM]

set_option maxHeartbeats 8000000 in
theorem p6R_sub (j : Fin 3) : p6R j '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  fin_cases j <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, p6R0, p6R1, p6R2] <;>
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl <;> simp [toPts] <;> norm_num

/-- the wedge of 10-XIX between the half-planes from the axis `(1, 1, 1)` in the directions `d = (1, t, -1 - t)` and its
turn `(-1 - t, 1, t)`; its boundary planes have normals `(1, 1, 1) × d` and its turn -/
def p6XIXcone (t : ℝ) : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[-1 - 2 * t, 2 + t, t - 1] : Space) z} ∩ {z | inner ℝ (!₂[t - 1, -1 - 2 * t, 2 + t] : Space) z ≤ 0}

theorem isClosed_p6XIXcone (t : ℝ) : IsClosed (p6XIXcone t) :=
  (isClosed_le continuous_const (by fun_prop)).inter (isClosed_le (by fun_prop) continuous_const)

theorem convex_p6XIXcone (t : ℝ) : Convex ℝ (p6XIXcone t) :=
  (convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_le (isLinearMap_inner _) 0)

theorem p6XIX_cover (t : ℝ) : ∀ z ∈ truncOct, ∃ j, ∃ c ∈ truncOct ∩ p6XIXcone t, p6R j c = z := by
  intro z hz
  set s0 := (-1 - 2 * t) * z 0 + (2 + t) * z 1 + (t - 1) * z 2
  set s1 := (t - 1) * z 0 + (-1 - 2 * t) * z 1 + (2 + t) * z 2
  set s2 := (2 + t) * z 0 + (t - 1) * z 1 + (-1 - 2 * t) * z 2
  have hs : s0 + s1 + s2 = 0 := by ring
  have k0 : 0 ≤ s0 → s1 ≤ 0 → ∃ j, ∃ c ∈ truncOct ∩ p6XIXcone t, p6R j c = z := fun h1 h2 =>
    ⟨0, p6R 0 z, ⟨p6R_sub 0 ⟨z, hz, rfl⟩, by simp only [p6XIXcone, mem_inter_iff, mem_setOf_eq, p6R0, inner3]; simp; exact ⟨h1, h2⟩⟩,
      by rw [p6R0, p6R0]; ext i; fin_cases i <;> simp⟩
  have k1 : 0 ≤ s1 → s2 ≤ 0 → ∃ j, ∃ c ∈ truncOct ∩ p6XIXcone t, p6R j c = z := fun h1 h2 =>
    ⟨1, p6R 2 z, ⟨p6R_sub 2 ⟨z, hz, rfl⟩, by
        simp only [p6XIXcone, mem_inter_iff, mem_setOf_eq, p6R2, inner3]; simp; constructor <;> linarith⟩,
      by rw [p6R2, p6R1]; ext i; fin_cases i <;> simp⟩
  have k2 : 0 ≤ s2 → s0 ≤ 0 → ∃ j, ∃ c ∈ truncOct ∩ p6XIXcone t, p6R j c = z := fun h1 h2 =>
    ⟨2, p6R 1 z, ⟨p6R_sub 1 ⟨z, hz, rfl⟩, by
        simp only [p6XIXcone, mem_inter_iff, mem_setOf_eq, p6R1, inner3]; simp; constructor <;> linarith⟩,
      by rw [p6R1, p6R2]; ext i; fin_cases i <;> simp⟩
  rcases le_total 0 s0 with a | a <;> rcases le_total 0 s1 with b | b <;> rcases le_total 0 s2 with c | c
  · exact k0 a (by linarith)
  · exact k1 b c
  · exact k0 a b
  · exact k0 a b
  · exact k2 c a
  · exact k1 b c
  · exact k2 c a
  · exact k0 (by linarith) b

theorem p6XIX_ne (t : ℝ) (p q r : ℝ) (hp : p = -1 - 2 * t) (hq : q = 2 + t) : (!₂[p, q, r] : Space) ≠ 0 := by
  intro h
  have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
  simp at h0 h1; subst hp hq; linarith

theorem p6XIX_disj (t : ℝ) :
    Pairwise fun j k => Disjoint (interior (p6R j '' p6XIXcone t)) (interior (p6R k '' p6XIXcone t)) := by
  have d01 : Disjoint (interior (p6R 0 '' p6XIXcone t)) (interior (p6R 1 '' p6XIXcone t)) := by
    refine disjoint_interior_of_sides (N := !₂[t - 1, -1 - 2 * t, 2 + t]) ?_ (c := 0) ?_ ?_
    · intro h; have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
      simp at h0 h1; linarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R0, inner3]; simp at h1 h2 ⊢; linarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R1, inner3]; simp at h1 h2 ⊢; linarith
  have d20 : Disjoint (interior (p6R 2 '' p6XIXcone t)) (interior (p6R 0 '' p6XIXcone t)) := by
    refine disjoint_interior_of_sides (N := !₂[-1 - 2 * t, 2 + t, t - 1]) (p6XIX_ne t _ _ _ rfl rfl) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R2, inner3]; simp at h1 h2 ⊢; linarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R0, inner3]; simp at h1 h2 ⊢; linarith
  have d12 : Disjoint (interior (p6R 1 '' p6XIXcone t)) (interior (p6R 2 '' p6XIXcone t)) := by
    refine disjoint_interior_of_sides (N := !₂[2 + t, t - 1, -1 - 2 * t]) ?_ (c := 0) ?_ ?_
    · intro h; have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
      simp at h0 h1; linarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R1, inner3]; simp at h1 h2 ⊢; linarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩; simp only [mem_setOf_eq, inner3] at h1 h2; rw [p6R2, inner3]; simp at h1 h2 ⊢; linarith
  intro j k hjk
  fin_cases j <;> fin_cases k
  · exact absurd rfl hjk
  · exact d01
  · exact d20.symm
  · exact d01.symm
  · exact absurd rfl hjk
  · exact d12
  · exact d20
  · exact d12.symm
  · exact absurd rfl hjk

/-- **10-XIX**: the third of the truncated octahedron between two half-planes at 120 degrees from a 3-fold axis fills
space, for every direction `(1, t, -1 - t)` of the first half-plane -/
theorem p6_10XIX_fillsSpace (t : ℝ) : FillsSpace (truncOct ∩ p6XIXcone t) :=
  fillsSpace_inter_of_cover truncOct_fillsSpace isCompact_truncOct6 (convex_convexHull ℝ _) (isClosed_p6XIXcone t)
    (convex_p6XIXcone t) p6R p6R_sub (p6XIX_cover t) (p6XIX_disj t)

end DecaHalves

/-! ## the printed rows: counts every polyhedron obeys -/

section DecaCounts

/-- `Σ k · n` over a list of pairs `(k, n)` -/
def sidesSum (l : List (ℕ × ℕ)) : ℕ := (l.map fun p => p.1 * p.2).sum

/-- `Σ n` over a list of pairs `(k, n)` -/
def countSum (l : List (ℕ × ℕ)) : ℕ := (l.map Prod.snd).sum

/-- a printed row with faces `fs` (pairs: sides, number), vertices `vs` (pairs: degree, number), `F` faces and `E` edges
obeys the counts of every convex polyhedron: `F` faces; the sides of the faces and the degrees of the vertices each count
every edge twice; Euler's `V + F = E + 2` -/
def RowCounts (fs vs : List (ℕ × ℕ)) (F E : ℕ) : Prop :=
  countSum fs = F ∧ sidesSum fs = 2 * E ∧ sidesSum vs = 2 * E ∧ countSum vs + F = E + 2

/-- **correction (10-X)**: the printed row `541-3(10)`, 21 edges, fails the counts for every number of edges: the faces
`5 4 1` count 44 sides (22 edges) and the vertices `3 (10)` count 42 (21 edges) -/
theorem p6_10X_printed : ¬ ∃ E, RowCounts [(5, 5), (4, 4), (3, 1)] [(4, 3), (3, 10)] 10 E := by
  rintro ⟨E, h1, h2, h3, h4⟩; simp [sidesSum, countSum] at h1 h2 h3 h4; omega

/-- control for 10-X: the printed vertex formula alone agrees with the printed 21 edges -/
theorem p6_10X_control : sidesSum [(4, 3), (3, 10)] = 2 * 21 ∧ countSum [(4, 3), (3, 10)] + 10 = 21 + 2 := by
  decide

/-- **correction (10-XXIV)**: the printed row `11251-(15)`, 23 edges, fails the counts: fifteen vertices of degree three
count 45, an odd number -/
theorem p6_10XXIV_printed : ¬ ∃ E, RowCounts [(7, 1), (6, 1), (5, 2), (4, 5), (3, 1)] [(3, 15)] 10 E := by
  rintro ⟨E, h1, h2, h3, h4⟩; simp [sidesSum, countSum] at h1 h2 h3 h4; omega

/-- control for 10-XXIV: the vertex formula `1(14)` (one vertex of degree four) passes with 23 edges -/
theorem p6_10XXIV_control : RowCounts [(7, 1), (6, 1), (5, 2), (4, 5), (3, 1)] [(4, 1), (3, 14)] 10 23 := by
  unfold RowCounts sidesSum countSum; decide

/-- **correction (the Löckenhoff-Hellner 18-hedron as printed, `6000(12)0-32`)**: read by Goldberg's rule, `32` is three
vertices of degree four and two of degree three, which fails the counts; `(32)`, thirty-two of degree three, passes with
48 edges -/
theorem p6_LH_printed : ¬ ∃ E, RowCounts [(8, 6), (7, 0), (6, 0), (5, 0), (4, 12), (3, 0)] [(4, 3), (3, 2)] 18 E := by
  rintro ⟨E, h1, h2, h3, h4⟩; simp [sidesSum, countSum] at h1 h2 h3 h4; omega

theorem p6_LH_control : RowCounts [(8, 6), (7, 0), (6, 0), (5, 0), (4, 12), (3, 0)] [(3, 32)] 18 48 := by
  unfold RowCounts sidesSum countSum; decide

/-- control: every other printed row of Goldberg's decahedron table (10-I, 10-II, 10-III, 10-IV, 10-V, 10-VI, 10-VII, 10-VIII, 10-IX, 10-XI, 10-XII, 10-XIII, 10-XIV, 10-XV, 10-XVI, 10-XVII, 10-XVIII, 10-XIX, 10-XX, 10-XXI, 10-XXII, 10-XXIII, 10-XXV, 10-XXVI) passes -/
theorem p6_rows_pass :
    RowCounts [(4, 2), (3, 8)] [(5, 1), (4, 6), (3, 1)] 10 16 ∧
    RowCounts [(4, 2), (3, 8)] [(5, 4), (4, 0), (3, 4)] 10 16 ∧
    RowCounts [(4, 4), (3, 6)] [(4, 7), (3, 2)] 10 17 ∧
    RowCounts [(4, 6), (3, 4)] [(5, 1), (4, 4), (3, 5)] 10 18 ∧
    RowCounts [(4, 6), (3, 4)] [(5, 2), (4, 2), (3, 6)] 10 18 ∧
    RowCounts [(5, 2), (4, 4), (3, 4)] [(4, 5), (3, 6)] 10 19 ∧
    RowCounts [(5, 2), (4, 4), (3, 4)] [(5, 1), (4, 3), (3, 7)] 10 19 ∧
    RowCounts [(5, 2), (4, 4), (3, 4)] [(5, 1), (4, 3), (3, 7)] 10 19 ∧
    RowCounts [(4, 10), (3, 0)] [(4, 4), (3, 8)] 10 20 ∧
    RowCounts [(5, 6), (4, 4), (3, 0)] [(4, 1), (3, 14)] 10 23 ∧
    RowCounts [(6, 1), (5, 0), (4, 3), (3, 6)] [(4, 6), (3, 4)] 10 18 ∧
    RowCounts [(6, 1), (5, 0), (4, 3), (3, 6)] [(4, 6), (3, 4)] 10 18 ∧
    RowCounts [(6, 1), (5, 0), (4, 5), (3, 4)] [(4, 5), (3, 6)] 10 19 ∧
    RowCounts [(6, 1), (5, 0), (4, 7), (3, 2)] [(4, 4), (3, 8)] 10 20 ∧
    RowCounts [(6, 1), (5, 0), (4, 9), (3, 0)] [(4, 3), (3, 10)] 10 21 ∧
    RowCounts [(6, 1), (5, 1), (4, 5), (3, 3)] [(4, 4), (3, 8)] 10 20 ∧
    RowCounts [(6, 1), (5, 6), (4, 3), (3, 0)] [(3, 16)] 10 24 ∧
    RowCounts [(6, 1), (5, 6), (4, 3), (3, 0)] [(3, 16)] 10 24 ∧
    RowCounts [(6, 2), (5, 2), (4, 6), (3, 0)] [(4, 1), (3, 14)] 10 23 ∧
    RowCounts [(6, 3), (5, 0), (4, 5), (3, 2)] [(4, 2), (3, 12)] 10 22 ∧
    RowCounts [(6, 3), (5, 2), (4, 5), (3, 0)] [(3, 16)] 10 24 ∧
    RowCounts [(7, 1), (6, 0), (5, 1), (4, 4), (3, 4)] [(4, 4), (3, 8)] 10 20 ∧
    RowCounts [(8, 1), (7, 0), (6, 0), (5, 0), (4, 5), (3, 4)] [(5, 2), (4, 0), (3, 10)] 10 20 ∧
    RowCounts [(8, 1), (7, 0), (6, 4), (5, 0), (4, 1), (3, 4)] [(3, 16)] 10 24 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (unfold RowCounts sidesSum countSum; decide)

end DecaCounts

end GoldbergRevisited
