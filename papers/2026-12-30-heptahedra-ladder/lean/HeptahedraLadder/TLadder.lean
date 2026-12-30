module

public import Mathlib
public import HeptahedraLadder.Regroup

@[expose] public section

/-!
# The tetrahedron's pieces on the ladder: the T part of Theorem 2 and Proposition 4(b), (c) of "From Cube to C60"

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 3. Exact counterpart of `fcc_bcc_one_piece.py`.

Frame: `d₁, …, d₄` the body diagonals (`d 0, …, d 3` here); `R_i` the rhombohedron on the `d_j`, `j ≠ i`, with
corner `0` and far corner `−d_i`, halved by the plane through its centre (#126's `half1`, `half2`): `tHalf i false`
is the half at the corner `0`, `tHalf i true` the half at the three-valent corner `−d_i`. `R4 = R_4` (index 3).

**Theorem 2, T part.**
* `R4_eq_union`, `R4_half2_eq_refl`: two pieces make the rhombohedron `R4`, the second the point reflection of the
  first;
* `d_basis_B`: `d₁, d₂, d₃` (the edges of `R4`) are a basis of `B`; `R4_cover`, `R4_interior_disjoint`: the
  translates `b + R4`, `b ∈ B`, cover space and have disjoint interiors: `R4` is a primitive cell of `B`;
* `RD_eq_iUnion`, `tHalf_interior_disjoint`: the eight halves of `R1, …, R4` make the rhombic dodecahedron
  `RD = {|x_a ± x_b| ≤ 2}`, with disjoint interiors;
* `RD_eq_voronoi`: `RD` is the Voronoi cell of `F`.

**Proposition 4(b)** (`rd_not_regrouping`): the rhombic-dodecahedron tiling by T pieces (the halves `tHalf i b`
translated by `F`, the whole tiling placed anywhere, `c + F`) is not a regrouping of T's pair-hull tiling (the halves
of `R4` translated by `B`): some piece of the first is no piece of the second. Indeed no half of `R1`, in any
position, is a half of any translate of `R4` (`R1_half_ne_hull`): the values of `d₁ · x` fill an interval of length at
 most `3/2` on a half of `R1` and one of length `9/2` on a half of `R4`.

**Proposition 4(c)** (`Bstar_eq`, `Z3_ne_smul_Bstar`): `B* = F/4`, and `ℤ³` is no multiple `λ B*` of it.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set DictoHeptahedra

/-- The body diagonals as points of `ℝ³`. -/
noncomputable def dR (i : Fin 4) : R3 := castZ (d i)

/-- The three diagonals other than `d_i`, in increasing order. -/
def others : Fin 4 → Fin 3 → Fin 4 := ![![1, 2, 3], ![0, 2, 3], ![0, 1, 3], ![0, 1, 2]]

/-- The rhombohedron `R_i` on the `d_j`, `j ≠ i`, with corner `0`. -/
noncomputable def Rh (i : Fin 4) : Set R3 := par 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))

/-- `R4`: the rhombohedron on `d₁, d₂, d₃`. -/
noncomputable abbrev R4 : Set R3 := Rh 3

/-- The two halves of `R_i`: `false` at the corner `0`, `true` at the three-valent corner `−d_i`. -/
noncomputable def tHalf (i : Fin 4) (b : Bool) : Set R3 :=
  if b then half2 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))
  else half1 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))

/-- The rhombic dodecahedron `{|x_a ± x_b| ≤ 2}`. -/
def RD : Set R3 := {x | ∀ a b : Fin 3, a ≠ b → |x a + x b| ≤ 2 ∧ |x a - x b| ≤ 2}

/-! ### Two pieces make R4, a primitive cell of B -/

/-- **Two T pieces make `R4`** … -/
theorem R4_eq_union : R4 = tHalf 3 false ∪ tHalf 3 true := by
  simp only [R4, Rh, tHalf, if_false, if_true]
  exact par_eq_union _ _ _ _

/-- … **the second the point reflection of the first** (so the two are congruent). -/
theorem R4_half2_eq_refl : tHalf 3 true = refl 0 (dR 0) (dR 1) (dR 2) '' tHalf 3 false := by
  simp only [tHalf, if_false, if_true, others]
  exact half2_eq_refl _ _ _ _

/-- **`d₁, d₂, d₃` are a basis of `B`**: every point of `B` is a unique integer combination of them. -/
theorem d_basis_B (x : Z3) (hx : x ∈ B) : ∃! c : Fin 3 → ℤ, x = c 0 • d 0 + c 1 • d 1 + c 2 • d 2 := by
  rw [mem_B] at hx
  refine ⟨![(x 0 + x 1) / 2, (x 0 - x 2) / 2, (x 1 - x 2) / 2], ?_, ?_⟩
  · funext i; fin_cases i <;> simp [d] <;> omega
  · intro c hc
    have h0 := congrFun hc 0; have h1 := congrFun hc 1; have h2 := congrFun hc 2
    simp [d] at h0 h1 h2
    funext i; fin_cases i <;> simp <;> omega

/-- Points of `R4` in coordinates. -/
lemma mem_R4 {x : R3} : x ∈ R4 ↔ ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧
    x = ![s + t - r, s - t + r, s - t - r] := by
  simp only [R4, Rh, par, pt, others]
  constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩
    refine ⟨s, t, r, h1, h2, h3, h4, h5, h6, ?_⟩
    funext i; fin_cases i <;> simp [dR, castZ, d] <;> ring
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩
    refine ⟨s, t, r, h1, h2, h3, h4, h5, h6, ?_⟩
    funext i; fin_cases i <;> simp [dR, castZ, d] <;> ring

/-- The translate `b + R4`. -/
def R4at (b : Z3) : Set R3 := {x | x - castZ b ∈ R4}

/-- The coordinates of `x` in the basis `d₁, d₂, d₃`. -/
noncomputable def crd (x : R3) : Fin 3 → ℝ := ![(x 0 + x 1) / 2, (x 0 - x 2) / 2, (x 1 - x 2) / 2]

lemma mem_R4_iff_crd {x : R3} : x ∈ R4 ↔ ∀ k, 0 ≤ crd x k ∧ crd x k ≤ 1 := by
  rw [mem_R4]
  constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩ k
    fin_cases k <;> simp [crd] <;> constructor <;> linarith
  · intro h
    have a := h 0; have b := h 1; have c := h 2
    simp only [crd] at a b c
    simp at a b c
    refine ⟨(x 0 + x 1) / 2, (x 0 - x 2) / 2, (x 1 - x 2) / 2, a.1, a.2, b.1, b.2, c.1, c.2, ?_⟩
    funext i; fin_cases i <;> simp <;> ring

/-- **The translates `b + R4`, `b ∈ B`, cover space.** -/
theorem R4_cover (x : R3) : ∃ b ∈ B, x ∈ R4at b := by
  set s := ⌊(x 0 + x 1) / 2⌋
  set t := ⌊(x 0 - x 2) / 2⌋
  set r := ⌊(x 1 - x 2) / 2⌋
  refine ⟨s • d 0 + t • d 1 + r • d 2, ?_, ?_⟩
  · exact B.add_mem (B.add_mem (B.zsmul_mem (by simp [mem_B, d]) _) (B.zsmul_mem (by simp [mem_B, d]) _))
      (B.zsmul_mem (by simp [mem_B, d]) _)
  · show x - castZ _ ∈ R4
    rw [mem_R4_iff_crd]
    have a1 := Int.floor_le ((x 0 + x 1) / 2); have a2 := Int.lt_floor_add_one ((x 0 + x 1) / 2)
    have b1 := Int.floor_le ((x 0 - x 2) / 2); have b2 := Int.lt_floor_add_one ((x 0 - x 2) / 2)
    have c1 := Int.floor_le ((x 1 - x 2) / 2); have c2 := Int.lt_floor_add_one ((x 1 - x 2) / 2)
    intro k
    fin_cases k <;> simp [crd, castZ, d] <;> push_cast <;> constructor <;> linarith

lemma crd_int (b : Z3) (hb : b ∈ B) (k : Fin 3) : ∃ n : ℤ, crd (castZ b) k = n := by
  rw [mem_B] at hb
  fin_cases k
  · exact ⟨(b 0 + b 1) / 2, by simp [crd, castZ]; rw [div_eq_iff (by norm_num)]; norm_cast; omega⟩
  · exact ⟨(b 0 - b 2) / 2, by simp [crd, castZ]; rw [div_eq_iff (by norm_num)]; norm_cast; omega⟩
  · exact ⟨(b 1 - b 2) / 2, by simp [crd, castZ]; rw [div_eq_iff (by norm_num)]; norm_cast; omega⟩

lemma crd_sub' (x y : R3) (k : Fin 3) : crd (x - y) k = crd x k - crd y k := by
  fin_cases k <;> simp [crd] <;> ring

lemma crd_lin (k : Fin 3) : ∃ c : R3, c ≠ 0 ∧ ∀ x, crd x k = c 0 * x 0 + c 1 * x 1 + c 2 * x 2 := by
  fin_cases k
  · exact ⟨![1 / 2, 1 / 2, 0], by intro h; have := congrFun h 0; simp at this,
      fun x => by simp [crd]; ring⟩
  · exact ⟨![1 / 2, 0, -1 / 2], by intro h; have := congrFun h 0; simp at this,
      fun x => by simp [crd]; ring⟩
  · exact ⟨![0, 1 / 2, -1 / 2], by intro h; have := congrFun h 1; simp at this,
      fun x => by simp [crd]; ring⟩

/-- **Two different translates `b + R4`, `b ∈ B`, have disjoint interiors.** -/
theorem R4_interior_disjoint {b b' : Z3} (hb : b ∈ B) (hb' : b' ∈ B) (hne : b ≠ b') :
    Disjoint (interior (R4at b)) (interior (R4at b')) := by
  -- some coordinate of `b` and `b'` in the basis differs
  have : ∃ k, crd (castZ b) k ≠ crd (castZ b') k := by
    by_contra h; push Not at h
    apply hne
    have e0 := h 0; have e1 := h 1; have e2 := h 2
    simp only [crd, castZ] at e0 e1 e2
    simp at e0 e1 e2
    have f0 : (b 0 : ℝ) = b' 0 := by linarith
    have f1 : (b 1 : ℝ) = b' 1 := by linarith
    have f2 : (b 2 : ℝ) = b' 2 := by linarith
    funext i; fin_cases i <;> [exact_mod_cast f0; exact_mod_cast f1; exact_mod_cast f2]
  obtain ⟨k, hk⟩ := this
  obtain ⟨n, hn⟩ := crd_int b hb k
  obtain ⟨n', hn'⟩ := crd_int b' hb' k
  obtain ⟨c, hc, hcx⟩ := crd_lin k
  obtain ⟨l, hl⟩ : ∃ l, c l ≠ 0 := by by_contra h; push Not at h; exact hc (funext h)
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane c ((max n n' : ℤ) : ℝ) hl)
  rintro x ⟨h1, h2⟩
  have a := (mem_R4_iff_crd.mp h1) k
  have a' := (mem_R4_iff_crd.mp h2) k
  rw [crd_sub', hn] at a; rw [crd_sub', hn'] at a'
  have hnn : n ≠ n' := fun h => hk (by rw [hn, hn', h])
  simp only [mem_ofPred_eq, ← hcx]
  rcases lt_or_gt_of_ne hnn with hlt | hlt
  · have e : (n : ℝ) + 1 ≤ n' := by exact_mod_cast hlt
    rw [max_eq_right hlt.le]; linarith [a.2, a'.1]
  · have e : (n' : ℝ) + 1 ≤ n := by exact_mod_cast hlt
    rw [max_eq_left hlt.le]; linarith [a.1, a'.2]

/-! ### Eight pieces make the rhombic dodecahedron -/

lemma mem_RD {x : R3} : x ∈ RD ↔ |x 0 + x 1| ≤ 2 ∧ |x 0 - x 1| ≤ 2 ∧ |x 0 + x 2| ≤ 2 ∧ |x 0 - x 2| ≤ 2 ∧
    |x 1 + x 2| ≤ 2 ∧ |x 1 - x 2| ≤ 2 := by
  constructor
  · intro h
    exact ⟨(h 0 1 (by decide)).1, (h 0 1 (by decide)).2, (h 0 2 (by decide)).1, (h 0 2 (by decide)).2,
      (h 1 2 (by decide)).1, (h 1 2 (by decide)).2⟩
  · rintro ⟨h1, h2, h3, h4, h5, h6⟩ a b hab
    fin_cases a <;> fin_cases b <;> simp at hab ⊢
    all_goals first
      | exact ⟨h1, h2⟩ | exact ⟨h3, h4⟩ | exact ⟨h5, h6⟩
      | exact ⟨by rw [add_comm]; exact h1, by rw [abs_sub_comm]; exact h2⟩
      | exact ⟨by rw [add_comm]; exact h3, by rw [abs_sub_comm]; exact h4⟩
      | exact ⟨by rw [add_comm]; exact h5, by rw [abs_sub_comm]; exact h6⟩

/-- `d_i · x`. -/
noncomputable def yv (x : R3) (i : Fin 4) : ℝ := dotR (dR i) x

lemma half_mem {a b c : R3} {b' : Bool} {x : R3}
    (h : x ∈ (if b' then half2 0 a b c else half1 0 a b c)) :
    ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧
      (b' = false → s + t + r ≤ 3 / 2) ∧ (b' = true → 3 / 2 ≤ s + t + r) ∧ x = s • a + t • b + r • c := by
  cases b'
  · simp only [Bool.false_eq_true, if_false] at h
    obtain ⟨s, t, r, h1, h3, h5, h7, h2, h4, h6, rfl⟩ := h
    exact ⟨s, t, r, h1, h2, h3, h4, h5, h6, fun _ => h7, fun h => absurd h (by decide), by simp [pt]⟩
  · simp only [if_true] at h
    obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩ := h
    exact ⟨s, t, r, h1, h2, h3, h4, h5, h6, fun h => absurd h (by decide), fun _ => h7, by simp [pt]⟩

/-- The inequalities that hold on a half of `R_i`: `d_i · x` is the least of the four `d_j · x`, and it is
`≥ −3/2` on the half at `0`, `≤ −3/2` on the half at `−d_i`. -/
theorem tHalf_ineq {i : Fin 4} {b : Bool} {x : R3} (hx : x ∈ tHalf i b) :
    (∀ j, yv x i ≤ yv x j) ∧ (b = false → -3 / 2 ≤ yv x i) ∧ (b = true → yv x i ≤ -3 / 2) := by
  obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, hf, ht, rfl⟩ := half_mem hx
  refine ⟨fun j => ?_, fun hb => ?_, fun hb => ?_⟩
  · fin_cases i <;> fin_cases j <;> simp [yv, dotR, dR, castZ, d, others] <;> linarith
  · have := hf hb; fin_cases i <;> simp [yv, dotR, dR, castZ, d, others] <;> linarith
  · have := ht hb; fin_cases i <;> simp [yv, dotR, dR, castZ, d, others] <;> linarith

/-- Every half lies in `RD`. -/
theorem tHalf_subset_RD (i : Fin 4) (b : Bool) : tHalf i b ⊆ RD := by
  intro x hx
  obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, -, -, rfl⟩ := half_mem hx
  rw [mem_RD]
  fin_cases i <;> simp [dR, castZ, d, others] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    rw [abs_le] <;> constructor <;> linarith

/-- **The eight halves of `R1, …, R4` make the rhombic dodecahedron.** -/
theorem RD_eq_iUnion : RD = ⋃ (i : Fin 4) (b : Bool), tHalf i b := by
  ext x
  constructor
  · intro hx
    obtain ⟨h1, h2, h3, h4, h5, h6⟩ := mem_RD.mp hx
    rw [abs_le] at h1 h2 h3 h4 h5 h6
    obtain ⟨i, -, hi⟩ := Finset.exists_min_image Finset.univ (yv x) Finset.univ_nonempty
    have m := fun j => hi j (Finset.mem_univ j)
    simp only [mem_iUnion]
    -- the coordinates of `x` in the three diagonals other than `d_i`: `(d_j − d_i) · x / 4`
    have key : ∀ (j k l : Fin 4), others i = ![j, k, l] →
        (x = ((yv x j - yv x i) / 4) • dR j + ((yv x k - yv x i) / 4) • dR k + ((yv x l - yv x i) / 4) • dR l) →
        ∃ b, x ∈ tHalf i b := by
      intro j k l ho hxe
      have mj := m j; have mk := m k; have ml := m l
      have bnd : ∀ n : Fin 4, yv x n - yv x i ≤ 4 := by
        intro n
        fin_cases i <;> fin_cases n <;> simp [yv, dotR, dR, castZ, d] <;> linarith
      have bj := bnd j; have bk := bnd k; have bl := bnd l
      by_cases hs : (yv x j - yv x i) / 4 + (yv x k - yv x i) / 4 + (yv x l - yv x i) / 4 ≤ 3 / 2
      · refine ⟨false, ?_⟩
        simp only [tHalf, Bool.false_eq_true, if_false, ho]
        refine ⟨(yv x j - yv x i) / 4, (yv x k - yv x i) / 4, (yv x l - yv x i) / 4, by linarith, by linarith, by linarith, hs, by linarith, by linarith, by linarith, ?_⟩
        simp only [pt, zero_add]
        simpa using hxe
      · refine ⟨true, ?_⟩
        simp only [tHalf, if_true, ho]
        refine ⟨(yv x j - yv x i) / 4, (yv x k - yv x i) / 4, (yv x l - yv x i) / 4, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith,
          by linarith, ?_⟩
        simp only [pt, zero_add]
        simpa using hxe
    obtain ⟨b, hb⟩ : ∃ b, x ∈ tHalf i b := by
      fin_cases i
      · exact key 1 2 3 rfl (by funext n; fin_cases n <;> simp [yv, dotR, dR, castZ, d] <;> ring)
      · exact key 0 2 3 rfl (by funext n; fin_cases n <;> simp [yv, dotR, dR, castZ, d] <;> ring)
      · exact key 0 1 3 rfl (by funext n; fin_cases n <;> simp [yv, dotR, dR, castZ, d] <;> ring)
      · exact key 0 1 2 rfl (by funext n; fin_cases n <;> simp [yv, dotR, dR, castZ, d] <;> ring)
    exact ⟨i, b, hb⟩
  · intro hx
    simp only [mem_iUnion] at hx
    obtain ⟨i, b, hb⟩ := hx
    exact tHalf_subset_RD i b hb

lemma d_inj : Function.Injective d := by decide

/-- **The eight halves have pairwise disjoint interiors.** -/
theorem tHalf_interior_disjoint {i i' : Fin 4} {b b' : Bool} (h : (i, b) ≠ (i', b')) :
    Disjoint (interior (tHalf i b)) (interior (tHalf i' b')) := by
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  by_cases hi : i = i'
  · subst hi
    have hb : b ≠ b' := fun e => h (by rw [e])
    refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (dR i) (-3 / 2) (i := 0)
      (by fin_cases i <;> simp [dR, castZ, d]))
    rintro x ⟨h1, h2⟩
    have a := tHalf_ineq h1; have a' := tHalf_ineq h2
    simp only [mem_ofPred_eq]
    have : yv x i = -3 / 2 := by
      cases b <;> cases b' <;> simp at hb
      · linarith [a.2.1 rfl, a'.2.2 rfl]
      · linarith [a.2.2 rfl, a'.2.1 rfl]
    simpa [yv, dotR] using this
  · obtain ⟨l, hl0⟩ := Function.ne_iff.mp (d_inj.ne hi)
    have hl : dR i l - dR i' l ≠ 0 := by
      simp only [dR, castZ]; exact sub_ne_zero.mpr (by exact_mod_cast hl0)
    refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (dR i - dR i') 0 hl)
    rintro x ⟨h1, h2⟩
    have a := (tHalf_ineq h1).1 i'; have a' := (tHalf_ineq h2).1 i
    simp only [mem_ofPred_eq]
    have : yv x i = yv x i' := le_antisymm a a'
    simp only [yv, dotR, Pi.sub_apply] at this ⊢
    linarith

/-! ### The rhombic dodecahedron is the Voronoi cell of F -/

lemma coord_even (t : ℝ) (m : ℤ) (ht : |t| ≤ 2) (hm : m % 2 = 0) : t * m ≤ (m : ℝ) ^ 2 := by
  obtain ⟨k, rfl⟩ : ∃ k, m = 2 * k := ⟨m / 2, by omega⟩
  have h1 := int_abs_le_sq k
  have h2 : t * k ≤ |t| * |(k : ℝ)| := by rw [← abs_mul]; exact le_abs_self _
  have h3 : |t| * |(k : ℝ)| ≤ 2 * |(k : ℝ)| := mul_le_mul_of_nonneg_right ht (abs_nonneg _)
  push_cast; nlinarith

lemma coord_odd (t : ℝ) (m : ℤ) (ht : |t| ≤ 2) (hm : m % 2 = 1) : t * m ≤ (m : ℝ) ^ 2 - 1 + |t| := by
  have hm1 : (1 : ℤ) ≤ |m| := Int.one_le_abs (by omega)
  have ha : (1 : ℝ) ≤ |(m : ℝ)| := by exact_mod_cast hm1
  have h2 : t * m ≤ |t| * |(m : ℝ)| := by rw [← abs_mul]; exact le_abs_self _
  have hsq : (m : ℝ) ^ 2 = |(m : ℝ)| ^ 2 := (sq_abs _).symm
  have := abs_nonneg t
  nlinarith [mul_nonneg (sub_nonneg.mpr ha) (by linarith : (0 : ℝ) ≤ |(m : ℝ)| + 1 - |t|)]

lemma abs_add_abs_le {a b : ℝ} (h1 : |a + b| ≤ 2) (h2 : |a - b| ≤ 2) : |a| + |b| ≤ 2 := by
  rw [abs_le] at h1 h2
  rcases le_total 0 a with ha | ha <;> rcases le_total 0 b with hb | hb <;>
    simp only [abs_of_nonneg, abs_of_nonpos, ha, hb] <;> linarith

/-- **The rhombic dodecahedron is the Voronoi cell of the fcc lattice F.** -/
theorem RD_eq_voronoi : RD = {x : R3 | ∀ q ∈ F, dotR x x ≤ dotR (x - castZ q) (x - castZ q)} := by
  ext x
  have expand : ∀ q : Z3, dotR (x - castZ q) (x - castZ q) =
      dotR x x - 2 * dotR x (castZ q) + dotR (castZ q) (castZ q) := by
    intro q; simp only [dotR, Pi.sub_apply]; ring
  simp only [mem_ofPred_eq, expand]
  constructor
  · intro hx q hq
    obtain ⟨h1, h2, h3, h4, h5, h6⟩ := mem_RD.mp hx
    have p01 := abs_add_abs_le h1 h2
    have p02 := abs_add_abs_le h3 h4
    have p12 := abs_add_abs_le h5 h6
    have b0 : |x 0| ≤ 2 := by linarith [abs_nonneg (x 1)]
    have b1 : |x 1| ≤ 2 := by linarith [abs_nonneg (x 0)]
    have b2 : |x 2| ≤ 2 := by linarith [abs_nonneg (x 0)]
    rw [mem_F] at hq
    obtain ⟨m0, e0⟩ : ∃ m, q 0 = 2 * m := ⟨q 0 / 2, by omega⟩
    obtain ⟨m1, e1⟩ : ∃ m, q 1 = 2 * m := ⟨q 1 / 2, by omega⟩
    obtain ⟨m2, e2⟩ : ∃ m, q 2 = 2 * m := ⟨q 2 / 2, by omega⟩
    have hpar : (m0 + m1 + m2) % 2 = 0 := by omega
    have goal : x 0 * m0 + x 1 * m1 + x 2 * m2 ≤ (m0 : ℝ) ^ 2 + (m1 : ℝ) ^ 2 + (m2 : ℝ) ^ 2 := by
      rcases Int.emod_two_eq_zero_or_one m0 with a0 | a0 <;>
        rcases Int.emod_two_eq_zero_or_one m1 with a1 | a1 <;>
        rcases Int.emod_two_eq_zero_or_one m2 with a2 | a2
      · linarith [coord_even _ _ b0 a0, coord_even _ _ b1 a1, coord_even _ _ b2 a2]
      · exfalso; omega
      · exfalso; omega
      · linarith [coord_even _ _ b0 a0, coord_odd _ _ b1 a1, coord_odd _ _ b2 a2]
      · exfalso; omega
      · linarith [coord_odd _ _ b0 a0, coord_even _ _ b1 a1, coord_odd _ _ b2 a2]
      · linarith [coord_odd _ _ b0 a0, coord_odd _ _ b1 a1, coord_even _ _ b2 a2]
      · exfalso; omega
    simp only [dotR, castZ, e0, e1, e2]; push_cast; nlinarith
  · intro h
    have hq : ∀ q : Z3, q ∈ F → 2 * dotR x (castZ q) ≤ dotR (castZ q) (castZ q) := by
      intro q hq; have := h q hq; linarith
    rw [mem_RD]
    have t := fun (a b c : ℤ) (hF : (![a, b, c] : Z3) ∈ F) => hq _ hF
    have v1 := t 2 2 0 (by simp [mem_F]); have v2 := t (-2) (-2) 0 (by simp [mem_F])
    have v3 := t 2 (-2) 0 (by simp [mem_F]); have v4 := t (-2) 2 0 (by simp [mem_F])
    have v5 := t 2 0 2 (by simp [mem_F]); have v6 := t (-2) 0 (-2) (by simp [mem_F])
    have v7 := t 2 0 (-2) (by simp [mem_F]); have v8 := t (-2) 0 2 (by simp [mem_F])
    have v9 := t 0 2 2 (by simp [mem_F]); have v10 := t 0 (-2) (-2) (by simp [mem_F])
    have v11 := t 0 2 (-2) (by simp [mem_F]); have v12 := t 0 (-2) 2 (by simp [mem_F])
    simp only [dotR, castZ] at v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 v11 v12
    norm_num at v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 v11 v12
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> rw [abs_le] <;> constructor <;> linarith

/-! ### Proposition 4(b): the rhombic-dodecahedron tiling is not a regrouping of the pair-hull tiling -/

/-- The direction `d₁ = (1,1,1)`. -/
noncomputable def w1 (x : R3) : ℝ := x 0 + x 1 + x 2

/-- On a half of `R1`, translated anywhere, `d₁ · x` ranges over an interval of length at most `3/2`. -/
lemma R1_width {b : Bool} {c x y : R3} (hx : x ∈ (fun z => z + c) '' tHalf 0 b)
    (hy : y ∈ (fun z => z + c) '' tHalf 0 b) : w1 x - w1 y ≤ 3 / 2 := by
  obtain ⟨x', hx', rfl⟩ := hx
  obtain ⟨y', hy', rfl⟩ := hy
  obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, hf, ht, rfl⟩ := half_mem hx'
  obtain ⟨s', t', r', g1, g2, g3, g4, g5, g6, gf, gt, rfl⟩ := half_mem hy'
  simp only [w1, others, dR, castZ, d, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  simp
  cases b
  · have := hf rfl; have := gf rfl; linarith
  · have := ht rfl; have := gt rfl; linarith

/-- **No half of `R1`, in any position, is a half of any translate of `R4`.** On a half of `R4` the values of
`d₁ · x` span an interval of length `9/2`. -/
theorem R1_half_ne_hull (c : R3) (b b' : Bool) (v : R3) :
    (fun z => z + c) '' tHalf 0 b ≠ (fun z => z + v) '' tHalf 3 b' := by
  intro h
  -- two points of the half of `R4` with `d₁ · x` differing by `9/2`
  obtain ⟨p, q, hp, hq, hd⟩ : ∃ p q : R3, p ∈ tHalf 3 b' ∧ q ∈ tHalf 3 b' ∧ w1 p - w1 q = 9 / 2 := by
    cases b'
    · refine ⟨pt 0 (dR 0) (dR 1) (dR 2) 1 0 0, pt 0 (dR 0) (dR 1) (dR 2) 0 1 (1 / 2), ?_, ?_, ?_⟩
      · simp only [tHalf, Bool.false_eq_true, if_false, others]
        exact ⟨1, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
          by simp⟩
      · simp only [tHalf, Bool.false_eq_true, if_false, others]
        exact ⟨0, 1, 1 / 2, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
          by norm_num, by simp⟩
      · simp [w1, pt, dR, castZ, d]; norm_num
    · refine ⟨pt 0 (dR 0) (dR 1) (dR 2) 1 (1 / 2) 0, pt 0 (dR 0) (dR 1) (dR 2) 0 1 1, ?_, ?_, ?_⟩
      · simp only [tHalf, if_true, others]
        exact ⟨1, 1 / 2, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
          by norm_num, by simp⟩
      · simp only [tHalf, if_true, others]
        exact ⟨0, 1, 1, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
          by norm_num, by simp⟩
      · simp [w1, pt, dR, castZ, d]; norm_num
  have hp' : p + v ∈ (fun z => z + c) '' tHalf 0 b := h ▸ ⟨p, hp, rfl⟩
  have hq' : q + v ∈ (fun z => z + c) '' tHalf 0 b := h ▸ ⟨q, hq, rfl⟩
  have := R1_width hp' hq'
  simp only [w1, Pi.add_apply] at this hd
  linarith

/-- The pieces of the rhombic-dodecahedron tiling, placed at `c + F`. -/
noncomputable def rdPieces (c : R3) : Set (Set R3) :=
  {P | ∃ f ∈ F, ∃ (i : Fin 4) (b : Bool), P = (fun z => z + (c + castZ f)) '' tHalf i b}

/-- The pieces of T's pair-hull tiling: the halves of `b + R4`, `b ∈ B`. -/
noncomputable def hullPieces : Set (Set R3) :=
  {P | ∃ q ∈ B, ∃ b : Bool, P = (fun z => z + castZ q) '' tHalf 3 b}

/-- **Proposition 4(b): the rhombic-dodecahedron tiling by T pieces is not a regrouping of T's pair-hull tiling**:
wherever it is placed, some of its pieces are not pieces of the pair-hull tiling. -/
theorem rd_not_regrouping (c : R3) : ¬ rdPieces c ⊆ hullPieces := by
  intro h
  obtain ⟨q, -, b', hq⟩ := h ⟨0, F.zero_mem, 0, false, rfl⟩
  exact R1_half_ne_hull _ false b' _ hq

/-! ### Proposition 4(c): B* = F/4, and ℤ³ is no multiple of it -/

/-- The dual lattice `B* = {y : y · b ∈ ℤ for all b ∈ B}`. -/
def Bstar : Set R3 := {y | ∀ b ∈ B, ∃ k : ℤ, dotR (castZ b) y = k}

/-- **`B* = F/4`.** -/
theorem Bstar_eq (y : R3) : y ∈ Bstar ↔ ∃ f ∈ F, (4 : ℝ) • y = castZ f := by
  rw [← F_eq_four_dual_B]
  constructor
  · intro h b hb
    obtain ⟨k, hk⟩ := h b hb
    exact ⟨k, by simp only [dotR, Pi.smul_apply, smul_eq_mul] at hk ⊢; linarith⟩
  · intro h b hb
    obtain ⟨k, hk⟩ := h b hb
    exact ⟨k, by simp only [dotR, Pi.smul_apply, smul_eq_mul] at hk ⊢; linarith⟩

/-- **Proposition 4(c): `ℤ³` is no multiple of `B*`**: for no real `λ` is `ℤ³ = λ B*`. -/
theorem Z3_ne_smul_Bstar (lam : ℝ) : Set.range castZ ≠ (fun y => lam • y) '' Bstar := by
  intro h
  -- `(1/2, 1/2, 0) ∈ B*`, so `λ/2 ∈ ℤ`
  have hh : (![1 / 2, 1 / 2, 0] : R3) ∈ Bstar := by
    intro b hb
    rw [mem_B] at hb
    refine ⟨(b 0 + b 1) / 2, ?_⟩
    simp only [dotR, castZ]
    simp
    have : (b 0 + b 1) % 2 = 0 := by omega
    have e : ((((b 0 + b 1) / 2 : ℤ)) : ℝ) * 2 = b 0 + b 1 := by
      have := Int.ediv_mul_cancel (show (2 : ℤ) ∣ b 0 + b 1 from Int.dvd_of_emod_eq_zero this)
      exact_mod_cast this
    linarith
  obtain ⟨z, hz⟩ : lam • (![1 / 2, 1 / 2, 0] : R3) ∈ Set.range castZ := h ▸ ⟨_, hh, rfl⟩
  have hz0 := congrFun hz 0
  simp [castZ] at hz0
  -- `e₁ = λ y` with `y ∈ B*`
  obtain ⟨y, hy, hye⟩ : castZ ![1, 0, 0] ∈ (fun y => lam • y) '' Bstar := h ▸ ⟨_, rfl⟩
  have e0 := congrFun hye 0; have e1 := congrFun hye 1; have e2 := congrFun hye 2
  simp [castZ] at e0 e1 e2
  have hl : lam ≠ 0 := by rintro rfl; simp at e0
  have y1 : y 1 = 0 := by rcases e1 with h | h; exact absurd h hl; exact h
  have y2 : y 2 = 0 := by rcases e2 with h | h; exact absurd h hl; exact h
  obtain ⟨k, hk⟩ := hy ![1, 1, 1] (by simp [mem_B])
  simp [dotR, castZ, y1, y2] at hk
  -- `λ = 2 z₀` and `λ y₀ = 1` with `y₀ = k ∈ ℤ`: `2 z₀ k = 1`, impossible
  have : ((2 * z 0 * k : ℤ) : ℝ) = 1 := by push_cast; rw [← hk, hz0]; linear_combination e0
  have : 2 * z 0 * k = 1 := by exact_mod_cast this
  have h2 : (2 : ℤ) ∣ 1 := ⟨z 0 * k, by rw [← this]; ring⟩
  norm_num at h2

end HeptahedraLadder
