/-
# The outer surface of the filled build: face planes and corners, on the point set in space

Heptahedra counts paper, Section 8, Theorem 6. 1 January 2027. With Claude (Anthropic).

`filled B n` is the filled build of depth n as a subset of ℝ³, the union of its pieces (three times the paper's size, as in
`Gluing`). Its outer surface is the topological boundary `frontier (filled B n)`. For any set S of ℝ³:

* `FacePlane S P X`: the plane P is a face plane of the boundary of S at X: X is a limit of points near which the boundary
  is exactly the plane P.
* `IsCorner S X`: at least three different planes are face planes of the boundary of S at X.

Results, for every build (`IsBuild`) and every n:

* `cover`: the cones of the centre tetrahedra cover ℝ³.
* `frontier_eq`: the boundary of the filled build is the union of the surface cells of the cones (`cellIn`): the cut
  hexagons of the outermost moved pieces, their cut triangles, and the cut triangles of the outermost turned pieces.
* `facePlane_iff`: the face planes at X are the planes of the surface cells that contain X.
-/
import HeptaCounts.Filling
open Finset HeptaAngles Topology

namespace HeptaCells

variable {B : List Tet} {k : ℕ}

/-! ### Definitions, for any set of points -/

def pdot (u X : R3) : ℝ := u.1 * X.1 + u.2.1 * X.2.1 + u.2.2 * X.2.2
def planeOf (u : R3) (c : ℝ) : Set R3 := {X | pdot u X = c}
def IsPlane (P : Set R3) : Prop := ∃ u : R3, u ≠ 0 ∧ ∃ c, P = planeOf u c
/-- near its point Y the set A is the plane P -/
def FlatAt (A P : Set R3) (Y : R3) : Prop := Y ∈ A ∧ ∃ V, IsOpen V ∧ Y ∈ V ∧ A ∩ V = P ∩ V
/-- P is a face plane of the boundary of S at X -/
def FacePlane (S P : Set R3) (X : R3) : Prop := IsPlane P ∧ X ∈ closure {Y | FlatAt (frontier S) P Y}
/-- a corner of the boundary of S: at least three face planes meet there -/
def IsCorner (S : Set R3) (X : R3) : Prop :=
  ∃ P Q R, FacePlane S P X ∧ FacePlane S Q X ∧ FacePlane S R X ∧ P ≠ Q ∧ P ≠ R ∧ Q ≠ R
/-- the filled build of depth n -/
def filled (B : List Tet) (n : ℕ) : Set R3 := ⋃ q ∈ fpcs B n, solid q

theorem corner_mem_frontier {S : Set R3} {X : R3} (h : IsCorner S X) : X ∈ frontier S := by
  obtain ⟨P, -, -, hP, -⟩ := h
  exact closure_minimal (fun Y hY => hY.1) isClosed_frontier hP.2

/-! ### The cones cover space -/

theorem surj_L {T : Tet} (h : det T ≠ (0, 0)) : Function.Surjective (L T) := LinearMap.surjective_of_injective (L_inj h)

theorem cover (hB : IsBuild B k) (X : R3) : ∃ T ∈ B, ∃ a : R3, (∀ i, 0 ≤ g3 a i) ∧ X = L T a := by
  have hB' := hB
  obtain ⟨⟨w, Ry, hf⟩, hs, hcl⟩ := hB
  have hne : B.toFinset.Nonempty := by
    rw [nonempty_iff_ne_empty]; intro h
    have := hs.2 0; rw [cplx, h] at this; simp at this
  obtain ⟨T, hT, hmax⟩ := B.toFinset.exists_max_image (fun T => lf w T X / ev (det T) ^ 2) hne
  rw [List.mem_toFinset] at hT
  obtain ⟨a, rfl⟩ := surj_L (hf.2 T hT).1 X
  refine ⟨T, hT, a, fun i => ?_, rfl⟩
  obtain ⟨T', hT', hn, hsh, -⟩ := nbr_mem hB' hT i
  have hm := hmax T' (List.mem_toFinset.mpr hT')
  have d := det_sq_pos hf hT; have d' := det_sq_pos hf hT'
  simp only [lf_L, lf_self] at hm
  rw [div_le_div_iff₀ d' d] at hm
  have hx : ∀ j, lf w T' (evV (g3 T j)) ≤ ((g3 w j : ℤ) : ℝ) * ev (det T') ^ 2 := fun j => (fan_supp_aux hf hT' hT j).1
  have hi : lf w T' (evV (g3 T i)) < ((g3 w i : ℤ) : ℝ) * ev (det T') ^ 2 := by
    refine lt_of_le_of_ne (hx i) (fun h => hn ?_)
    refine (hcl.2 T hT T' hT' (fun j => ?_)).symm
    by_cases hj : j = i
    · subst hj; exact (fan_supp_aux hf hT' hT j).2 h
    · exact hsh j hj
  have hj : ∀ j, j ≠ i → lf w T' (evV (g3 T j)) = ((g3 w j : ℤ) : ℝ) * ev (det T') ^ 2 := by
    intro j hj
    obtain ⟨j', e⟩ := hsh j hj
    refine le_antisymm (hx j) ?_
    have h1 := (fan_supp_aux hf hT hT' j').1
    rw [← e, lf_self] at h1
    rw [e, lf_self]
    exact mul_le_mul_of_nonneg_right (le_of_mul_le_mul_right h1 d) d'.le
  have h0 : ∑ j, g3 a j * (((g3 w j : ℤ) : ℝ) * ev (det T') ^ 2 - lf w T' (evV (g3 T j)))
      = g3 a i * (((g3 w i : ℤ) : ℝ) * ev (det T') ^ 2 - lf w T' (evV (g3 T i))) := by
    refine Finset.sum_eq_single i (fun j _ h => by rw [hj j h]; ring) (by simp)
  have h1 : 0 ≤ ∑ j, g3 a j * (((g3 w j : ℤ) : ℝ) * ev (det T') ^ 2 - lf w T' (evV (g3 T j))) := by
    have e1 : ∑ j, g3 a j * (((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2) = (∑ j, g3 a j * ((g3 w j : ℤ) : ℝ)) * ev (det T) ^ 2 := by
      rw [Finset.sum_mul]; exact Finset.sum_congr rfl (fun _ _ => by ring)
    have e2 : ∑ j, g3 a j * (((g3 w j : ℤ) : ℝ) * ev (det T') ^ 2) = (∑ j, g3 a j * ((g3 w j : ℤ) : ℝ)) * ev (det T') ^ 2 := by
      rw [Finset.sum_mul]; exact Finset.sum_congr rfl (fun _ _ => by ring)
    simp only [mul_sub, Finset.sum_sub_distrib]
    rw [e1] at hm; rw [e2]
    have : (∑ j, g3 a j * lf w T' (evV (g3 T j))) * ev (det T) ^ 2 ≤
        ((∑ j, g3 a j * ((g3 w j : ℤ) : ℝ)) * ev (det T') ^ 2) * ev (det T) ^ 2 := by linarith
    linarith [le_of_mul_le_mul_right this d]
  rw [h0] at h1
  exact nonneg_of_mul_nonneg_left h1 (by linarith)

/-- a point of two cones: its coordinates are matched by a permutation that matches the common rays -/
theorem trans_cone (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) {a b : R3} (ha : ∀ i, 0 ≤ g3 a i)
    (hb : ∀ i, 0 ≤ g3 b i) (h : L T a = L T' b) :
    ∃ π : Equiv.Perm (Fin 3), a = act π b ∧ ∀ j, g3 b j ≠ 0 → g3 T (π j) = g3 T' j := by
  obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB
  obtain ⟨π, hπ⟩ := match_perm (T := T) (T' := T') (hf.2 T' hT').2.1
  exact ⟨π, fan_match hf hT hT' hπ ha hb h, fun j hj => hπ j (fan_supp hf hT hT' ha hb h j hj)⟩

/-! ### The filled build in the frame of a cone -/

def sm (a : R3) : ℝ := g3 a 0 + g3 a 1 + g3 a 2
def bx (m : P3) (a : R3) : Prop := ∀ i, 2 * ((g3 m i : ℕ) : ℝ) ≤ g3 a i ∧ g3 a i ≤ 2 * g3 m i + 2
def mv (m : P3) (a : R3) : Prop := bx m a ∧ sm a ≤ 2 * (s3 m : ℝ) + 3
def tu (m : P3) (a : R3) : Prop := bx m a ∧ 2 * (s3 m : ℝ) + 3 ≤ sm a
def U (n : ℕ) (a : R3) : Prop := ∃ m, (s3 m ≤ n ∧ mv m a) ∨ (s3 m + 1 ≤ n ∧ tu m a)
def high (n : ℕ) (a : R3) : Prop := ∃ m, (n + 1 ≤ s3 m ∧ mv m a) ∨ (n ≤ s3 m ∧ tu m a)

theorem s3_g (m : P3) : s3 m = g3 m 0 + g3 m 1 + g3 m 2 := rfl
theorem s3_gR (m : P3) : (s3 m : ℝ) = g3 m 0 + g3 m 1 + g3 m 2 := by rw [s3_g]; push_cast; rfl

theorem corn_box : ∀ b, ∀ c ∈ corn b, (∀ i, g3 c i ≤ 2) ∧ (if b then s3 c ≤ 3 else 3 ≤ s3 c) := by decide +kernel

theorem bx_of_hull {m : P3} {b : Bool} {a : R3} (h : a ∈ hull (tr (dbl m) (corn b))) : bx m a := by
  intro i
  have h1 := hull_ge (ei i) (v := 2 * g3 m i) (fun p hp => by
    obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
    rw [dz_ei, g3_add3, g3_dbl]; push_cast; omega) h
  have h2 := hull_le (ei i) (v := 2 * g3 m i + 2) (fun p hp => by
    obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
    have := (corn_box b q hq).1 i
    rw [dz_ei, g3_add3, g3_dbl]; push_cast; omega) h
  have e : dr (ei i) a = g3 a i := by fin_cases i <;> simp [dr, ei, mk3, g3]
  rw [e] at h1 h2; push_cast at h1 h2
  exact ⟨h1, h2⟩

theorem dr_sm (a : R3) : dr (1, 1, 1) a = sm a := by simp [dr, sm]
theorem dz_s3 (p : P3) : dz (1, 1, 1) p = s3 p := by simp [dz, s3]
theorem s3_dbl (p : P3) : s3 (dbl p) = 2 * s3 p := by simp only [s3, dbl]; ring

theorem hull_mv (m : P3) (a : R3) : a ∈ hull (tr (dbl m) (corn true)) ↔ mv m a := by
  constructor
  · intro h
    refine ⟨bx_of_hull h, ?_⟩
    have := hull_le (1, 1, 1) (v := 2 * s3 m + 3) (fun p hp => by
      obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
      have := (corn_box true q hq).2
      simp only [ite_true] at this
      rw [dz_s3, s3_add3, s3_dbl]; push_cast; omega) h
    rw [dr_sm] at this; exact_mod_cast this
  · rintro ⟨h, hs⟩
    have h0 := h 0; have h1 := h 1; have h2 := h 2
    rw [s3_gR] at hs
    simp only [g3_0, g3_1, g3_2, sm] at *
    exact mem_moved ⟨h0.1, h1.1, h2.1⟩ ⟨h0.2, h1.2, h2.2⟩ hs

theorem hull_tu (m : P3) (a : R3) : a ∈ hull (tr (dbl m) (corn false)) ↔ tu m a := by
  constructor
  · intro h
    refine ⟨bx_of_hull h, ?_⟩
    have := hull_ge (1, 1, 1) (v := 2 * s3 m + 3) (fun p hp => by
      obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
      have := (corn_box false q hq).2
      simp at this
      rw [dz_s3, s3_add3, s3_dbl]; push_cast; omega) h
    rw [dr_sm] at this; exact_mod_cast this
  · rintro ⟨h, hs⟩
    have h0 := h 0; have h1 := h 1; have h2 := h 2
    rw [s3_gR] at hs
    simp only [g3_0, g3_1, g3_2, sm] at *
    exact mem_turned ⟨h0.1, h1.1, h2.1⟩ ⟨h0.2, h1.2, h2.2⟩ hs

theorem bx_nonneg {m : P3} {a : R3} (h : bx m a) (i : Fin 3) : 0 ≤ g3 a i := le_trans (by positivity) (h i).1
theorem U_nonneg {n : ℕ} {a : R3} (h : U n a) (i : Fin 3) : 0 ≤ g3 a i := by
  obtain ⟨m, ⟨-, h, -⟩ | ⟨-, h, -⟩⟩ := h <;> exact bx_nonneg h i

theorem sum_act (π : Equiv.Perm (Fin 3)) (a : R3) : sm (act π a) = sm a := by
  have : ∀ a : R3, sm a = ∑ i, g3 a i := fun a => by simp [sm, Fin.sum_univ_three]
  rw [this, this]; simp only [g3_act]; exact Equiv.sum_comp π.symm (fun i => g3 a i)
theorem bx_act (π : Equiv.Perm (Fin 3)) {m : P3} {a : R3} (h : bx m a) : bx (act π m) (act π a) := by
  intro i; rw [g3_act, g3_act]; exact h _
theorem mv_act (π : Equiv.Perm (Fin 3)) {m : P3} {a : R3} (h : mv m a) : mv (act π m) (act π a) :=
  ⟨bx_act π h.1, by rw [sum_act, s3_act]; exact h.2⟩
theorem tu_act (π : Equiv.Perm (Fin 3)) {m : P3} {a : R3} (h : tu m a) : tu (act π m) (act π a) :=
  ⟨bx_act π h.1, by rw [sum_act, s3_act]; exact h.2⟩
theorem U_act (π : Equiv.Perm (Fin 3)) {n : ℕ} {a : R3} (h : U n a) : U n (act π a) := by
  obtain ⟨m, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩ := h
  · exact ⟨act π m, Or.inl ⟨by rw [s3_act]; exact h1, mv_act π h2⟩⟩
  · exact ⟨act π m, Or.inr ⟨by rw [s3_act]; exact h1, tu_act π h2⟩⟩
theorem high_act (π : Equiv.Perm (Fin 3)) {n : ℕ} {a : R3} (h : high n a) : high n (act π a) := by
  obtain ⟨m, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩ := h
  · exact ⟨act π m, Or.inl ⟨by rw [s3_act]; exact h1, mv_act π h2⟩⟩
  · exact ⟨act π m, Or.inr ⟨by rw [s3_act]; exact h1, tu_act π h2⟩⟩

theorem mem_filled {n : ℕ} {X : R3} : X ∈ filled B n ↔ ∃ T ∈ B, ∃ a, X = L T a ∧ U n a := by
  simp only [filled, Set.mem_iUnion₂]
  constructor
  · rintro ⟨⟨T, b, m⟩, hq, hX⟩
    have h := mem_fpcs.mp hq
    change X ∈ poly T _ at hX
    rw [poly_eq] at hX
    obtain ⟨a, ha, rfl⟩ := hX
    refine ⟨T, h.1, a, rfl, m, ?_⟩
    cases b
    · exact Or.inr ⟨by simpa using h.2, (hull_tu m a).mp ha⟩
    · exact Or.inl ⟨by simpa using h.2, (hull_mv m a).mp ha⟩
  · rintro ⟨T, hT, a, rfl, m, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · refine ⟨(T, true, m), mem_fpcs.mpr ⟨hT, by simpa using h1⟩, ?_⟩
      change _ ∈ poly T _; rw [poly_eq]; exact ⟨a, (hull_mv m a).mpr h2, rfl⟩
    · refine ⟨(T, false, m), mem_fpcs.mpr ⟨hT, by simpa using h1⟩, ?_⟩
      change _ ∈ poly T _; rw [poly_eq]; exact ⟨a, (hull_tu m a).mpr h2, rfl⟩

theorem mem_filled_frame (hB : IsBuild B k) {n : ℕ} {T : Tet} (hT : T ∈ B) {a : R3} (ha : ∀ i, 0 ≤ g3 a i) :
    L T a ∈ filled B n ↔ U n a := by
  rw [mem_filled]
  constructor
  · rintro ⟨T', hT', b, e, hU⟩
    obtain ⟨π, rfl, -⟩ := trans_cone hB hT hT' ha (U_nonneg hU) e
    exact U_act π hU
  · intro h; exact ⟨T, hT, a, rfl, h⟩

theorem filled_closed (B : List Tet) (n : ℕ) : IsClosed (filled B n) := by
  refine isClosed_biUnion_finset (fun q _ => ?_)
  exact (Set.Finite.isCompact_convexHull ℝ (Set.Finite.image _ (Finset.finite_toSet _))).isClosed

/-! ### The surface cells in the frame -/

/-- the surface cells in the frame of a cone. `none`: the cut hexagon of the moved piece at m, a + b + c = n; `some i, true`:
the cut triangle of that piece on tᵢ = 2mᵢ + 2; `some i, false`: the cut triangle on tᵢ = 2mᵢ + 2 of the turned piece at m,
a + b + c = n − 1. -/
def cellIn (n : ℕ) : Option (Fin 3) → Bool → P3 → R3 → Prop
  | none, _, m, a => s3 m = n ∧ bx m a ∧ sm a = 2 * (s3 m : ℝ) + 3
  | some i, true, m, a => s3 m = n ∧ bx m a ∧ g3 a i = 2 * g3 m i + 2 ∧ sm a ≤ 2 * (s3 m : ℝ) + 3
  | some i, false, m, a => s3 m + 1 = n ∧ bx m a ∧ g3 a i = 2 * g3 m i + 2 ∧ 2 * (s3 m : ℝ) + 5 ≤ sm a

def Act (n : ℕ) (τ : Option (Fin 3)) (a : R3) : Prop := ∃ b m, cellIn n τ b m a

theorem cell_bx {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : cellIn n τ b m a) : bx m a := by
  rcases τ with _ | i
  · exact h.2.1
  · cases b <;> exact h.2.1

theorem Act_nonneg {n : ℕ} {τ : Option (Fin 3)} {a : R3} (h : Act n τ a) (i : Fin 3) : 0 ≤ g3 a i := by
  obtain ⟨b, m, h⟩ := h; exact bx_nonneg (cell_bx h) i

theorem Act_act (π : Equiv.Perm (Fin 3)) {n : ℕ} {τ : Option (Fin 3)} {a : R3} (h : Act n τ a) :
    Act n (τ.map π) (act π a) := by
  obtain ⟨b, m, h⟩ := h
  refine ⟨b, act π m, ?_⟩
  rcases τ with _ | i
  · exact ⟨by rw [s3_act]; exact h.1, bx_act π h.2.1, by rw [s3_act, sum_act]; exact h.2.2⟩
  · cases b
    · exact ⟨by rw [s3_act]; exact h.1, bx_act π h.2.1, by rw [g3_act, g3_act, Equiv.symm_apply_apply]; exact h.2.2.1,
        by rw [s3_act, sum_act]; exact h.2.2.2⟩
    · exact ⟨by rw [s3_act]; exact h.1, bx_act π h.2.1, by rw [g3_act, g3_act, Equiv.symm_apply_apply]; exact h.2.2.1,
        by rw [s3_act, sum_act]; exact h.2.2.2⟩

/-- lower the i-th entry by one -/
def dec (i : Fin 3) (m : P3) : P3 := mk3 (fun j => if j = i then g3 m j - 1 else g3 m j)
theorem g3_dec (i : Fin 3) (m : P3) (j : Fin 3) : g3 (dec i m) j = if j = i then g3 m j - 1 else g3 m j := by simp [dec]
theorem s3_dec (i : Fin 3) (m : P3) (h : 1 ≤ g3 m i) : s3 (dec i m) + 1 = s3 m := by
  simp only [s3_g, g3_dec]; fin_cases i <;> simp at h ⊢ <;> omega

theorem bx_dec {i : Fin 3} {m : P3} {a : R3} (h : bx m a) (h1 : 1 ≤ g3 m i) (ha : g3 a i = 2 * g3 m i) :
    bx (dec i m) a := by
  intro j
  rw [g3_dec]
  split_ifs with e
  · subst e; rw [Nat.cast_sub h1]; push_cast; constructor <;> linarith
  · exact h j

/-- a point of an inner and of an outer half box lies on a surface cell -/
theorem act_of {n : ℕ} {a : R3} (hU : U n a) (hh : high n a) : ∃ τ, Act n τ a := by
  obtain ⟨m, hm⟩ := hU
  obtain ⟨m', hm'⟩ := hh
  have step : bx m a → bx m' a → s3 m < s3 m' → ∃ i, 1 ≤ g3 m' i ∧ g3 a i = 2 * g3 m' i ∧ g3 a i = 2 * g3 m i + 2 := by
    intro b b' hlt
    have : ∃ i, g3 m i < g3 m' i := by
      by_contra h; push Not at h
      have h0 := h 0; have h1 := h 1; have h2 := h 2
      rw [s3_g, s3_g] at hlt; omega
    obtain ⟨i, hi⟩ := this
    have h1 : ((g3 m i : ℕ) : ℝ) + 1 ≤ (g3 m' i : ℕ) := by exact_mod_cast hi
    have := (b i).2; have := (b' i).1
    exact ⟨i, by omega, by linarith, by linarith⟩
  rcases hm' with ⟨h1, b', hs'⟩ | ⟨h1, b', hs'⟩
  · -- the outer half box is a moved one
    have l' : 2 * (s3 m' : ℝ) ≤ sm a := by
      have h0 := (b' 0).1; have h1 := (b' 1).1; have h2 := (b' 2).1
      rw [s3_gR, sm]; linarith
    have hn : (n : ℝ) + 1 ≤ s3 m' := by exact_mod_cast h1
    have pit : sm a ≤ 2 * (n : ℝ) + 3 → s3 m < s3 m' → bx m a → ∃ τ, Act n τ a := by
      intro hle hlt b
      have e : s3 m' = n + 1 := by
        have : ((2 * s3 m' : ℕ) : ℝ) ≤ ((2 * n + 3 : ℕ) : ℝ) := by push_cast; linarith
        have : 2 * s3 m' ≤ 2 * n + 3 := by exact_mod_cast this
        omega
      obtain ⟨i, i1, i2, -⟩ := step b b' hlt
      have hd := s3_dec i m' i1
      refine ⟨some i, true, dec i m', by omega, bx_dec b' i1 i2, ?_, ?_⟩
      · rw [g3_dec, ite_eq_left rfl, Nat.cast_sub i1, i2]; push_cast; ring
      · have : s3 (dec i m') = n := by omega
        rw [this]; exact hle
    rcases hm with ⟨h2, b, hs⟩ | ⟨h2, b, hs⟩
    · have : (s3 m : ℝ) ≤ n := by exact_mod_cast h2
      exact pit (by linarith) (by omega) b
    · rcases le_total (sm a) (2 * (n : ℝ) + 3) with h | h
      · exact pit h (by omega) b
      · obtain ⟨i, i1, -, i3⟩ := step b b' (by omega)
        have hu : sm a ≤ 2 * (s3 m : ℝ) + 6 := by
          have h0 := (b 0).2; have h1 := (b 1).2; have h2 := (b 2).2
          rw [s3_gR, sm]; linarith
        have : ((2 * n + 3 : ℕ) : ℝ) ≤ ((2 * s3 m + 6 : ℕ) : ℝ) := by push_cast; linarith
        have : 2 * n + 3 ≤ 2 * s3 m + 6 := by exact_mod_cast this
        have hm1 : s3 m + 1 = n := by omega
        have hm2 : (s3 m : ℝ) + 1 = n := by exact_mod_cast hm1
        exact ⟨some i, false, m, hm1, b, i3, by linarith⟩
  · -- the outer half box is a turned one
    have hn : (n : ℝ) ≤ s3 m' := by exact_mod_cast h1
    rcases hm with ⟨h2, b, hs⟩ | ⟨h2, b, hs⟩
    · have h3 : (s3 m : ℝ) ≤ n := by exact_mod_cast h2
      have : s3 m = n := by
        have : ((2 * n + 3 : ℕ) : ℝ) ≤ ((2 * s3 m + 3 : ℕ) : ℝ) := by push_cast; linarith
        have : 2 * n + 3 ≤ 2 * s3 m + 3 := by exact_mod_cast this
        omega
      exact ⟨none, true, m, this, b, by rw [this] at hs ⊢; linarith⟩
    · obtain ⟨i, i1, -, i3⟩ := step b b' (by omega)
      have hu : sm a ≤ 2 * (s3 m : ℝ) + 6 := by
        have h0 := (b 0).2; have h1 := (b 1).2; have h2 := (b 2).2
        rw [s3_gR, sm]; linarith
      have : ((2 * n + 3 : ℕ) : ℝ) ≤ ((2 * s3 m + 6 : ℕ) : ℝ) := by push_cast; linarith
      have : 2 * n + 3 ≤ 2 * s3 m + 6 := by exact_mod_cast this
      have hm1 : s3 m + 1 = n := by omega
      have hm2 : (s3 m : ℝ) + 1 = n := by exact_mod_cast hm1
      exact ⟨some i, false, m, hm1, b, i3, by linarith⟩

/-! ### Near a point -/

theorem cont_g3 (i : Fin 3) : Continuous (fun a : R3 => g3 a i) := by
  fin_cases i
  · exact continuous_fst
  · exact continuous_fst.comp continuous_snd
  · exact continuous_snd.comp continuous_snd
theorem cont_sm : Continuous sm := ((cont_g3 0).add (cont_g3 1)).add (cont_g3 2)

theorem bx_closed (m : P3) : IsClosed {a | bx m a} := by
  simp only [bx, Set.ofPred_forall]
  refine isClosed_iInter (fun i => ?_)
  exact (isClosed_le continuous_const (cont_g3 i)).inter (isClosed_le (cont_g3 i) continuous_const)
theorem mv_closed (m : P3) : IsClosed {a | mv m a} := (bx_closed m).inter (isClosed_le cont_sm continuous_const)
theorem tu_closed (m : P3) : IsClosed {a | tu m a} := (bx_closed m).inter (isClosed_le continuous_const cont_sm)

theorem U_or_high (n : ℕ) {a : R3} (ha : ∀ i, 0 ≤ g3 a i) : U n a ∨ high n a := by
  have fl : ∀ i, ∃ m : ℕ, 2 * (m : ℝ) ≤ g3 a i ∧ g3 a i ≤ 2 * m + 2 := fun i =>
    ⟨⌊g3 a i / 2⌋₊, by have := Nat.floor_le (div_nonneg (ha i) (by norm_num : (0 : ℝ) ≤ 2)); linarith,
      by have := Nat.lt_floor_add_one (g3 a i / 2); linarith⟩
  choose f hf using fl
  have b : bx (mk3 f) a := fun i => by rw [g3_mk3]; exact hf i
  rcases le_total (sm a) (2 * (s3 (mk3 f) : ℝ) + 3) with h | h
  · rcases Nat.lt_or_ge n (s3 (mk3 f)) with h' | h'
    · exact Or.inr ⟨_, Or.inl ⟨h', b, h⟩⟩
    · exact Or.inl ⟨_, Or.inl ⟨h', b, h⟩⟩
  · rcases Nat.lt_or_ge (s3 (mk3 f)) n with h' | h'
    · exact Or.inl ⟨_, Or.inr ⟨h', b, h⟩⟩
    · exact Or.inr ⟨_, Or.inr ⟨h', b, h⟩⟩

theorem near_U {n : ℕ} {a : R3} (h : ¬ high n a) : ∀ᶠ b in 𝓝 a, (∀ i, 0 ≤ g3 b i) → U n b := by
  obtain ⟨M, hM⟩ : ∃ M : ℕ, ∀ i, g3 a i < M := by
    obtain ⟨M, hM⟩ := exists_nat_gt (max (g3 a 0) (max (g3 a 1) (g3 a 2)))
    refine ⟨M, fun i => lt_of_le_of_lt ?_ hM⟩
    fin_cases i
    · exact le_max_left _ _
    · exact (le_max_left _ _).trans (le_max_right _ _)
    · exact (le_max_right _ _).trans (le_max_right _ _)
  let H : Set R3 := ⋃ m ∈ simplex (3 * M), ({b | n + 1 ≤ s3 m ∧ mv m b} ∪ {b | n ≤ s3 m ∧ tu m b})
  have hH : IsClosed H := by
    refine isClosed_biUnion_finset (fun m _ => IsClosed.union ?_ ?_)
    · by_cases e : n + 1 ≤ s3 m
      · simp only [e, true_and]; exact mv_closed m
      · simp [e]
    · by_cases e : n ≤ s3 m
      · simp only [e, true_and]; exact tu_closed m
      · simp [e]
  have ha : a ∉ H := by
    intro ha
    obtain ⟨m, -, hm⟩ := Set.mem_iUnion₂.mp ha
    exact h ⟨m, hm⟩
  have h1 : ∀ᶠ b in 𝓝 a, b ∉ H := hH.isOpen_compl.mem_nhds ha
  have h2 : ∀ᶠ b in 𝓝 a, ∀ i, g3 b i < (M : ℝ) := Filter.eventually_all.mpr (fun i =>
    (cont_g3 i).continuousAt.eventually_lt continuousAt_const (hM i))
  filter_upwards [h1, h2] with b b1 b2 b3
  rcases U_or_high n b3 with h' | ⟨m, h'⟩
  · exact h'
  · refine absurd (Set.mem_iUnion₂.mpr ⟨m, ?_, h'⟩) b1
    have hb : bx m b := by rcases h' with ⟨-, h, -⟩ | ⟨-, h, -⟩ <;> exact h
    have hi : ∀ i, g3 m i ≤ M := fun i => by
      have := (hb i).1; have := b2 i
      have h0 : (0 : ℝ) ≤ g3 m i := by positivity
      have : ((g3 m i : ℕ) : ℝ) ≤ M := by linarith
      exact_mod_cast this
    have h0 := hi 0; have h1 := hi 1; have h2 := hi 2
    rw [mem_simplex', s3_g]; omega

/-- the frame of a cone as a linear homeomorphism of space -/
noncomputable def E (T : Tet) (h : det T ≠ (0, 0)) : R3 ≃L[ℝ] R3 :=
  (LinearEquiv.ofInjectiveEndo (L T) (L_inj h)).toContinuousLinearEquiv
theorem E_apply (T : Tet) (h : det T ≠ (0, 0)) (a : R3) : E T h a = L T a := rfl
theorem E_symm_L (T : Tet) (h : det T ≠ (0, 0)) (a : R3) : (E T h).symm (L T a) = a := by
  rw [← E_apply T h, ContinuousLinearEquiv.symm_apply_apply]
theorem L_E_symm (T : Tet) (h : det T ≠ (0, 0)) (X : R3) : L T ((E T h).symm X) = X := by
  rw [← E_apply T h, ContinuousLinearEquiv.apply_symm_apply]

/-- the boundary of the filled build lies on the surface cells -/
theorem frontier_sub (hB : IsBuild B k) {n : ℕ} {X : R3} (hX : X ∈ frontier (filled B n)) :
    ∃ T ∈ B, ∃ a, X = L T a ∧ ∃ τ, Act n τ a := by
  have hS : X ∈ filled B n := (filled_closed B n).frontier_subset hX
  obtain ⟨T, hT, a, rfl, hU⟩ := mem_filled.mp hS
  by_cases hh : high n a
  · exact ⟨T, hT, a, rfl, act_of hU hh⟩
  exfalso
  refine hX.2 (mem_interior_iff_mem_nhds.mpr ?_)
  have key : ∀ᶠ Y in 𝓝 (L T a), ∀ T' ∈ B.toFinset, ∀ b, (∀ i, 0 ≤ g3 b i) → Y = L T' b → U n b := by
    rw [Filter.eventually_all_finset]
    intro T' hT'
    rw [List.mem_toFinset] at hT'
    have hd := build_det hB hT'
    have hc : Filter.Tendsto (E T' hd).symm (𝓝 (L T a)) (𝓝 ((E T' hd).symm (L T a))) := (E T' hd).symm.continuous.tendsto _
    by_cases hb : ∀ i, 0 ≤ g3 ((E T' hd).symm (L T a)) i
    · have e : L T' ((E T' hd).symm (L T a)) = L T a := L_E_symm T' hd _
      obtain ⟨π, h1, -⟩ := trans_cone hB hT' hT hb (U_nonneg hU) e
      have hn : ¬ high n ((E T' hd).symm (L T a)) := by
        rw [h1]; intro h
        have := high_act π.symm h
        rw [act_symm] at this; exact hh this
      filter_upwards [hc.eventually (near_U hn)] with Y hY b hb e
      rw [e, E_symm_L] at hY; exact hY hb
    · push Not at hb
      obtain ⟨i, hi⟩ := hb
      have h0 : ∀ᶠ b in 𝓝 ((E T' hd).symm (L T a)), g3 b i < 0 := (cont_g3 i).continuousAt.eventually_lt continuousAt_const hi
      filter_upwards [hc.eventually h0] with Y hY b hb e
      rw [e, E_symm_L] at hY; exact absurd (hb i) (not_le.mpr hY)
  filter_upwards [key] with Y hY
  obtain ⟨T', hT', b, hb, e⟩ := cover hB Y
  exact mem_filled.mpr ⟨T', hT', b, e, hY T' (List.mem_toFinset.mpr hT') b hb e⟩

/-! ### The planes of the cells -/

/-- the linear form of a kind of cell: tᵢ, or t₁ + t₂ + t₃ -/
def hv : Option (Fin 3) → ℤ × ℤ × ℤ
  | none => (1, 1, 1)
  | some i => ei i
def lval (τ : Option (Fin 3)) (a : R3) : ℝ := match τ with | none => sm a | some i => g3 a i
theorem dr_hv (τ : Option (Fin 3)) (a : R3) : dr (hv τ) a = lval τ a := by
  rcases τ with _ | i
  · exact dr_sm a
  · fin_cases i <;> simp [dr, hv, ei, mk3, g3, lval]

/-- the normal of the plane on which the form of kind τ is constant, in the cone of T -/
noncomputable def nrmv (T : Tet) (τ : Option (Fin 3)) : R3 := evV (cov (hv τ) T)
/-- that plane through X -/
def pl (T : Tet) (τ : Option (Fin 3)) (X : R3) : Set R3 := planeOf (nrmv T τ) (pdot (nrmv T τ) X)

theorem pdot_L (w : ℤ × ℤ × ℤ) (T : Tet) (a : R3) : pdot (evV (cov w T)) (L T a) = ev (det T) * dr w a := by
  simp [pdot, cov, det, evV, zvDot, zvCross, zvAdd, zvZsmul, ev_add, ev_mul, ev_sub, ev_zsmul, L, dr]; ring

theorem pdot_nrm (T : Tet) (τ : Option (Fin 3)) (a : R3) : pdot (nrmv T τ) (L T a) = ev (det T) * lval τ a := by
  rw [nrmv, pdot_L, dr_hv]

theorem ev_det_ne {T : Tet} (h : det T ≠ (0, 0)) : ev (det T) ≠ 0 := fun h' => h ((ev_eq_zero_iff _).mp h')

theorem nrm_ne {T : Tet} (h : det T ≠ (0, 0)) (τ : Option (Fin 3)) : nrmv T τ ≠ 0 := by
  intro h0
  have h1 := pdot_nrm T τ (1, 1, 1)
  rw [h0] at h1
  have : lval τ ((1, 1, 1) : R3) ≠ 0 := by
    rcases τ with _ | i
    · simp [lval, sm]; norm_num
    · fin_cases i <;> simp [lval]
  simp [pdot, ev_det_ne h, this] at h1

theorem pl_isPlane {T : Tet} (h : det T ≠ (0, 0)) (τ : Option (Fin 3)) (X : R3) : IsPlane (pl T τ X) :=
  ⟨_, nrm_ne h τ, _, rfl⟩

theorem mem_pl {T : Tet} (h : det T ≠ (0, 0)) {τ : Option (Fin 3)} {a b : R3} :
    L T b ∈ pl T τ (L T a) ↔ lval τ b = lval τ a := by
  change pdot _ _ = pdot _ _ ↔ _
  rw [pdot_nrm, pdot_nrm]; exact mul_right_inj' (ev_det_ne h)

theorem pl_congr {T : Tet} {τ : Option (Fin 3)} {a b : R3} (e : lval τ b = lval τ a) : pl T τ (L T b) = pl T τ (L T a) := by
  simp only [pl, pdot_nrm, e]

theorem cont_lval (τ : Option (Fin 3)) : Continuous (lval τ) := by
  rcases τ with _ | i
  · exact cont_sm
  · exact cont_g3 i

/-! ### The inner points of the cells are flat -/

/-- the inner points of a cell -/
def ocell (n : ℕ) : Option (Fin 3) → Bool → P3 → R3 → Prop
  | none, _, m, a => s3 m = n ∧ (∀ i, 2 * ((g3 m i : ℕ) : ℝ) < g3 a i ∧ g3 a i < 2 * g3 m i + 2) ∧ sm a = 2 * (s3 m : ℝ) + 3
  | some i, true, m, a => s3 m = n ∧ (∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 a j ∧ (j ≠ i → g3 a j < 2 * g3 m j + 2)) ∧
      g3 a i = 2 * g3 m i + 2 ∧ sm a < 2 * (s3 m : ℝ) + 3
  | some i, false, m, a => s3 m + 1 = n ∧ (∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 a j ∧ (j ≠ i → g3 a j < 2 * g3 m j + 2)) ∧
      g3 a i = 2 * g3 m i + 2 ∧ 2 * (s3 m : ℝ) + 5 < sm a

theorem nat_le_of {m' m : ℕ} {x : ℝ} (h1 : 2 * (m' : ℝ) ≤ x) (h2 : x < 2 * m + 2) : m' ≤ m := by
  have : ((m' : ℕ) : ℝ) < ((m + 1 : ℕ) : ℝ) := by push_cast; linarith
  have : m' < m + 1 := by exact_mod_cast this
  omega

theorem local_U {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : ocell n τ b m a) :
    ∀ᶠ c in 𝓝 a, (∀ i, 0 < g3 c i) ∧ (U n c ↔ lval τ c ≤ lval τ a) := by
  have up : ∀ i (v : ℝ), g3 a i < v → ∀ᶠ c in 𝓝 a, g3 c i < v := fun i v hv =>
    (cont_g3 i).continuousAt.eventually_lt continuousAt_const hv
  have lo : ∀ i (v : ℝ), v < g3 a i → ∀ᶠ c in 𝓝 a, v < g3 c i := fun i v hv =>
    continuousAt_const.eventually_lt (cont_g3 i).continuousAt hv
  rcases τ with _ | i
  · -- the cut hexagon
    obtain ⟨h1, h2, h3⟩ := h
    have e1 : ∀ᶠ c in 𝓝 a, ∀ i, 2 * ((g3 m i : ℕ) : ℝ) < g3 c i := Filter.eventually_all.mpr (fun i => lo i _ (h2 i).1)
    have e2 : ∀ᶠ c in 𝓝 a, ∀ i, g3 c i < 2 * ((g3 m i : ℕ) : ℝ) + 2 := Filter.eventually_all.mpr (fun i => up i _ (h2 i).2)
    filter_upwards [e1, e2] with c c1 c2
    refine ⟨fun i => lt_of_le_of_lt (by positivity) (c1 i), ?_⟩
    simp only [lval]; rw [h3]
    constructor
    · rintro ⟨m', ⟨q1, b', q2⟩ | ⟨q1, b', q2⟩⟩
      · have : (s3 m' : ℝ) ≤ s3 m := by rw [h1]; exact_mod_cast q1
        linarith
      · exfalso
        have hi : ∀ i, g3 m i ≤ g3 m' i := fun i => nat_le_of (c1 i).le (lt_of_le_of_ne (b' i).2 (fun e => by
          have hh := nat_le_of (m' := g3 m' i + 1) (m := g3 m i) (by push_cast; linarith) (c2 i)
          have hh2 : g3 m' i + 1 ≤ g3 m i := hh
          have h4 : ((g3 m' i : ℕ) : ℝ) + 1 ≤ (g3 m i : ℕ) := by exact_mod_cast hh2
          have := c1 i; linarith))
        have h0 := hi 0; have h1' := hi 1; have h2' := hi 2
        rw [s3_g] at q1 h1; omega
    · intro hc
      exact ⟨m, Or.inl ⟨h1.le, fun i => ⟨(c1 i).le, (c2 i).le⟩, hc⟩⟩
  · have main : ∀ c : R3, (∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 c j) → (2 * ((g3 m i : ℕ) : ℝ) + 2 < g3 c i) →
        ∀ m', bx m' c → s3 m + 1 ≤ s3 m' := by
      intro c c1 c2 m' b'
      have hi : ∀ j, g3 m j + (if j = i then 1 else 0) ≤ g3 m' j := by
        intro j
        by_contra hj
        have h5 : g3 m' j + 1 ≤ g3 m j + (if j = i then 1 else 0) := by omega
        have h6 : ((g3 m' j : ℕ) : ℝ) + 1 ≤ (g3 m j : ℕ) + (if j = i then 1 else 0) := by
          have : ((g3 m' j + 1 : ℕ) : ℝ) ≤ ((g3 m j + (if j = i then 1 else 0) : ℕ) : ℝ) := Nat.cast_le.mpr h5
          push_cast at this; exact this
        have h7 := (b' j).2
        split_ifs at h6 with e
        · subst e; linarith
        · have := c1 j; linarith
      have h0 := hi 0; have h1 := hi 1; have h2 := hi 2
      rw [s3_g, s3_g]; fin_cases i <;> simp at h0 h1 h2 ⊢ <;> omega
    cases b
    · obtain ⟨h1, h2, h3, h4⟩ := h
      have e1 : ∀ᶠ c in 𝓝 a, ∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 c j := Filter.eventually_all.mpr (fun j => lo j _ (h2 j).1)
      have e2 : ∀ᶠ c in 𝓝 a, ∀ j, j ≠ i → g3 c j < 2 * ((g3 m j : ℕ) : ℝ) + 2 := Filter.eventually_all.mpr (fun j => by
        by_cases e : j = i
        · simp [e]
        · filter_upwards [up j _ ((h2 j).2 e)] with c hc _ using hc)
      have e3 : ∀ᶠ c in 𝓝 a, 2 * (s3 m : ℝ) + 5 < sm c := continuousAt_const.eventually_lt cont_sm.continuousAt h4
      filter_upwards [e1, e2, e3] with c c1 c2 c3
      refine ⟨fun i => lt_of_le_of_lt (by positivity) (c1 i), ?_⟩
      simp only [lval]; rw [h3]
      constructor
      · rintro ⟨m', hm'⟩
        by_contra hc; push Not at hc
        rcases hm' with ⟨q1, b', q2⟩ | ⟨q1, b', q2⟩
        · have := main c c1 hc m' b'
          have e : s3 m' = s3 m + 1 := by omega
          rw [e] at q2; push_cast at q2; linarith
        · have := main c c1 hc m' b'; omega
      · intro hc
        refine ⟨m, Or.inr ⟨h1.le, fun j => ⟨(c1 j).le, ?_⟩, by linarith⟩⟩
        by_cases e : j = i
        · subst e; exact hc
        · exact (c2 j e).le
    · obtain ⟨h1, h2, h3, h4⟩ := h
      have e1 : ∀ᶠ c in 𝓝 a, ∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 c j := Filter.eventually_all.mpr (fun j => lo j _ (h2 j).1)
      have e2 : ∀ᶠ c in 𝓝 a, ∀ j, j ≠ i → g3 c j < 2 * ((g3 m j : ℕ) : ℝ) + 2 := Filter.eventually_all.mpr (fun j => by
        by_cases e : j = i
        · simp [e]
        · filter_upwards [up j _ ((h2 j).2 e)] with c hc _ using hc)
      have e3 : ∀ᶠ c in 𝓝 a, sm c < 2 * (s3 m : ℝ) + 3 := cont_sm.continuousAt.eventually_lt continuousAt_const h4
      filter_upwards [e1, e2, e3] with c c1 c2 c3
      refine ⟨fun i => lt_of_le_of_lt (by positivity) (c1 i), ?_⟩
      simp only [lval]; rw [h3]
      constructor
      · rintro ⟨m', hm'⟩
        by_contra hc; push Not at hc
        rcases hm' with ⟨q1, b', q2⟩ | ⟨q1, b', q2⟩ <;> (have := main c c1 hc m' b'; omega)
      · intro hc
        refine ⟨m, Or.inl ⟨h1.le, fun j => ⟨(c1 j).le, ?_⟩, by linarith⟩⟩
        by_cases e : j = i
        · subst e; exact hc
        · exact (c2 j e).le

theorem frontier_half {T : Tet} (hd : det T ≠ (0, 0)) (τ : Option (Fin 3)) (v : ℝ) :
    frontier {Y | lval τ ((E T hd).symm Y) ≤ v} = {Y | lval τ ((E T hd).symm Y) = v} := by
  have ho : IsOpenMap (lval τ) := by
    have e : lval τ = dr (hv τ) := funext (fun a => (dr_hv τ a).symm)
    rw [e]
    refine LinearMap.isOpenMap_of_finiteDimensional _ (fun y => ?_)
    rcases τ with _ | i
    · exact ⟨(y, 0, 0), by rw [dr_hv]; simp [lval, sm]⟩
    · exact ⟨(y, y, y), by rw [dr_hv]; fin_cases i <;> simp [lval]⟩
  have h1 : IsOpenMap (fun Y => lval τ ((E T hd).symm Y)) := ho.comp (E T hd).symm.toHomeomorph.isOpenMap
  have h2 : Continuous (fun Y => lval τ ((E T hd).symm Y)) := (cont_lval τ).comp (E T hd).symm.continuous
  have := h1.preimage_frontier_eq_frontier_preimage h2 (Set.Iic v)
  rw [frontier_Iic] at this
  exact this.symm

theorem flat_of_ocell (hB : IsBuild B k) {n : ℕ} {T : Tet} (hT : T ∈ B) {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3}
    (h : ocell n τ b m a) : FlatAt (frontier (filled B n)) (pl T τ (L T a)) (L T a) := by
  have hd := build_det hB hT
  have hc : Filter.Tendsto (E T hd).symm (𝓝 (L T a)) (𝓝 a) := by
    have := (E T hd).symm.continuous.tendsto (L T a); rwa [E_symm_L] at this
  obtain ⟨V, hV, hVo, haV⟩ := eventually_nhds_iff.mp (hc.eventually (local_U h))
  let H : Set R3 := {Y | lval τ ((E T hd).symm Y) ≤ lval τ a}
  have e1 : filled B n ∩ V = H ∩ V := by
    ext Y
    refine and_congr_left (fun hY => ?_)
    obtain ⟨h1, h2⟩ := hV Y hY
    have h3 := mem_filled_frame hB (n := n) hT (fun i => (h1 i).le)
    rw [L_E_symm] at h3
    rw [h3, h2]; rfl
  have e2 : frontier (filled B n) ∩ V = frontier H ∩ V := by
    rw [← frontier_inter_open_inter hVo, e1, frontier_inter_open_inter hVo]
  have e3 : frontier H = pl T τ (L T a) := by
    rw [frontier_half hd τ]
    ext Y
    obtain ⟨y, rfl⟩ := surj_L hd Y
    rw [Set.mem_ofPred_eq, E_symm_L, mem_pl hd]
  rw [e3] at e2
  refine ⟨?_, V, hVo, haV, e2⟩
  have : L T a ∈ pl T τ (L T a) ∩ V := ⟨rfl, haV⟩
  rw [← e2] at this; exact this.1

/-- every cell has an inner point -/
theorem exists_centre {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : cellIn n τ b m a) :
    ∃ c, ocell n τ b m c := by
  rcases τ with _ | i
  · refine ⟨mk3 (fun i => 2 * ((g3 m i : ℕ) : ℝ) + 1), h.1, fun i => ?_, ?_⟩
    · rw [g3_mk3]; constructor <;> linarith
    · simp only [sm, g3_mk3]; rw [s3_gR]; ring
  · cases b
    · refine ⟨mk3 (fun j => if j = i then 2 * ((g3 m j : ℕ) : ℝ) + 2 else 2 * g3 m j + 7 / 4), h.1, fun j => ?_, ?_, ?_⟩
      · rw [g3_mk3]; split_ifs with e
        · exact ⟨by linarith, fun h => absurd e h⟩
        · exact ⟨by linarith, fun _ => by linarith⟩
      · rw [g3_mk3, ite_eq_left rfl]
      · simp only [sm, g3_mk3]; rw [s3_gR]; fin_cases i <;> simp <;> linarith
    · refine ⟨mk3 (fun j => if j = i then 2 * ((g3 m j : ℕ) : ℝ) + 2 else 2 * g3 m j + 1 / 4), h.1, fun j => ?_, ?_, ?_⟩
      · rw [g3_mk3]; split_ifs with e
        · exact ⟨by linarith, fun h => absurd e h⟩
        · exact ⟨by linarith, fun _ => by linarith⟩
      · rw [g3_mk3, ite_eq_left rfl]
      · simp only [sm, g3_mk3]; rw [s3_gR]; fin_cases i <;> simp <;> linarith

theorem ocell_mix {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a c : R3} (ha : cellIn n τ b m a) (hc : ocell n τ b m c)
    {t : ℝ} (h0 : 0 < t) (h1 : t ≤ 1) : ocell n τ b m (a + t • (c - a)) := by
  have g : ∀ i, g3 (a + t • (c - a)) i = (1 - t) * g3 a i + t * g3 c i := by
    intro i; fin_cases i <;> simp [g3] <;> ring
  have s : sm (a + t • (c - a)) = (1 - t) * sm a + t * sm c := by simp only [sm, g]; ring
  have t1 : 0 ≤ 1 - t := by linarith
  have L1 : ∀ {x y v : ℝ}, v ≤ x → v < y → v < (1 - t) * x + t * y := fun {x y v} hx hy => by
    nlinarith [mul_nonneg t1 (sub_nonneg.mpr hx), mul_pos h0 (sub_pos.mpr hy)]
  have L2 : ∀ {x y v : ℝ}, x ≤ v → y < v → (1 - t) * x + t * y < v := fun {x y v} hx hy => by
    nlinarith [mul_nonneg t1 (sub_nonneg.mpr hx), mul_pos h0 (sub_pos.mpr hy)]
  rcases τ with _ | i
  · refine ⟨ha.1, fun i => ?_, ?_⟩
    · rw [g]; exact ⟨L1 (ha.2.1 i).1 (hc.2.1 i).1, L2 (ha.2.1 i).2 (hc.2.1 i).2⟩
    · rw [s, ha.2.2, hc.2.2]; ring
  · cases b
    · refine ⟨ha.1, fun j => ?_, ?_, ?_⟩
      · rw [g]; exact ⟨L1 (ha.2.1 j).1 (hc.2.1 j).1, fun e => L2 (ha.2.1 j).2 ((hc.2.1 j).2 e)⟩
      · rw [g, ha.2.2.1, hc.2.2.1]; ring
      · rw [s]; exact L1 ha.2.2.2 hc.2.2.2
    · refine ⟨ha.1, fun j => ?_, ?_, ?_⟩
      · rw [g]; exact ⟨L1 (ha.2.1 j).1 (hc.2.1 j).1, fun e => L2 (ha.2.1 j).2 ((hc.2.1 j).2 e)⟩
      · rw [g, ha.2.2.1, hc.2.2.1]; ring
      · rw [s]; exact L2 ha.2.2.2 hc.2.2.2

/-- the value of the form of kind τ on a cell -/
def cval : Option (Fin 3) → P3 → ℝ
  | none, m => 2 * (s3 m : ℝ) + 3
  | some i, m => 2 * ((g3 m i : ℕ) : ℝ) + 2
theorem cell_val {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : cellIn n τ b m a) : lval τ a = cval τ m := by
  rcases τ with _ | i
  · exact h.2.2
  · cases b <;> exact h.2.2.1
theorem ocell_val {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : ocell n τ b m a) : lval τ a = cval τ m := by
  rcases τ with _ | i
  · exact h.2.2
  · cases b <;> exact h.2.2.1

/-- the plane of a surface cell is a face plane at each of its points -/
theorem facePlane_of_cell (hB : IsBuild B k) {n : ℕ} {T : Tet} (hT : T ∈ B) {τ : Option (Fin 3)} {a : R3}
    (h : Act n τ a) : FacePlane (filled B n) (pl T τ (L T a)) (L T a) := by
  obtain ⟨b, m, h⟩ := h
  refine ⟨pl_isPlane (build_det hB hT) τ _, ?_⟩
  obtain ⟨c, hc⟩ := exists_centre h
  have hcont : Continuous (fun t : ℝ => L T (a + t • (c - a))) :=
    (LinearMap.continuous_of_finiteDimensional (L T)).comp (by fun_prop)
  have ht : Filter.Tendsto (fun t : ℝ => L T (a + t • (c - a))) (𝓝[>] 0) (𝓝 (L T a)) := by
    have := (hcont.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi 0))
    simpa using this
  refine mem_closure_of_tendsto ht ?_
  have h01 : ∀ᶠ t : ℝ in 𝓝[>] 0, t ∈ Set.Ioc (0 : ℝ) 1 := Ioc_mem_nhdsGT one_pos
  filter_upwards [h01] with t ht
  have ho := ocell_mix h hc ht.1 ht.2
  have := flat_of_ocell hB hT ho
  rwa [pl_congr ((ocell_val ho).trans (cell_val h).symm)] at this

/-! ### No other face planes -/

theorem pdot_add (u X Y : R3) : pdot u (X + Y) = pdot u X + pdot u Y := by simp [pdot]; ring
theorem pdot_smul (u : R3) (t : ℝ) (X : R3) : pdot u (t • X) = t * pdot u X := by simp [pdot]; ring
theorem smul_pdot (u : R3) (t : ℝ) (X : R3) : pdot (t • u) X = t * pdot u X := by simp [pdot]; ring

/-- two directions of the plane with normal v: a normal that kills both is a multiple of v -/
theorem dirs {v : R3} (hv : v ≠ 0) : ∃ p q : R3, pdot v p = 0 ∧ pdot v q = 0 ∧
    ∀ u, pdot u p = 0 → pdot u q = 0 → ∃ l : ℝ, u = l • v := by
  obtain ⟨v1, v2, v3⟩ := v
  by_cases h1 : v1 = 0
  · by_cases h2 : v2 = 0
    · have h3 : v3 ≠ 0 := by rintro rfl; exact hv (by rw [h1, h2]; rfl)
      refine ⟨(1, 0, 0), (0, 1, 0), by simp [pdot, h1], by simp [pdot, h2], ?_⟩
      rintro ⟨u1, u2, u3⟩ e1 e2
      simp [pdot] at e1 e2
      exact ⟨u3 / v3, by ext <;> simp [e1, e2, h1, h2, h3]⟩
    · refine ⟨(1, 0, 0), (0, v3, -v2), by simp [pdot, h1], by simp [pdot]; ring, ?_⟩
      rintro ⟨u1, u2, u3⟩ e1 e2
      simp [pdot] at e1 e2
      refine ⟨u2 / v2, ?_⟩
      ext
      · simp [e1, h1]
      · simp [h2]
      · simp; field_simp; linarith
  · refine ⟨(v2, -v1, 0), (v3, 0, -v1), by simp [pdot]; ring, by simp [pdot]; ring, ?_⟩
    rintro ⟨u1, u2, u3⟩ e1 e2
    simp [pdot] at e1 e2
    refine ⟨u1 / v1, ?_⟩
    ext
    · simp [h1]
    · simp; field_simp; linarith
    · simp; field_simp; linarith

/-- a quadratic that is not zero has no zeros near 0, except perhaps 0 itself -/
theorem quad_ne {x y z : ℝ} (h : ¬ (x = 0 ∧ y = 0 ∧ z = 0)) : ∀ᶠ s in 𝓝[≠] (0 : ℝ), x + s * y + s ^ 2 * z ≠ 0 := by
  by_cases hx : x = 0
  · subst hx
    by_cases hy : y = 0
    · subst hy
      have hz : z ≠ 0 := fun hz => h ⟨rfl, rfl, hz⟩
      filter_upwards [self_mem_nhdsWithin] with s hs
      have : s ≠ 0 := hs
      simp [this, hz]
    · have h1 : ∀ᶠ s in 𝓝 (0 : ℝ), y + s * z ≠ 0 := by
        have hc : Continuous (fun s : ℝ => y + s * z) := by fun_prop
        exact hc.continuousAt.eventually_ne (by simpa using hy)
      filter_upwards [self_mem_nhdsWithin, h1.filter_mono nhdsWithin_le_nhds] with s hs h2
      have : s ≠ 0 := hs
      have e : 0 + s * y + s ^ 2 * z = s * (y + s * z) := by ring
      rw [e]; exact mul_ne_zero this h2
  · have hc : Continuous (fun s : ℝ => x + s * y + s ^ 2 * z) := by fun_prop
    exact (hc.continuousAt.eventually_ne (by simpa using hx)).filter_mono nhdsWithin_le_nhds

theorem plane_eq {u v : R3} {c d l : ℝ} {Y : R3} (hu : u ≠ 0) (e : u = l • v) (h1 : pdot u Y = c) (h2 : pdot v Y = d) :
    planeOf u c = planeOf v d := by
  have hl : l ≠ 0 := by rintro rfl; exact hu (by rw [e, zero_smul])
  ext X
  change pdot u X = c ↔ pdot v X = d
  rw [← h1, ← h2, e, smul_pdot, smul_pdot]; exact mul_right_inj' hl

/-- a piece of a plane covered by finitely many closed pieces of planes: each of its points lies in one in the same plane -/
theorem flat_mem {ι : Type*} (I : Finset ι) (K : ι → Set R3) (u : ι → R3) (c : ι → ℝ) (hK : ∀ i ∈ I, IsClosed (K i))
    (hu : ∀ i ∈ I, u i ≠ 0) (hs : ∀ i ∈ I, K i ⊆ planeOf (u i) (c i)) {v : R3} {d : ℝ} (hv : v ≠ 0) {Y : R3}
    (hY : Y ∈ planeOf v d) {V : Set R3} (hV : IsOpen V) (hYV : Y ∈ V) (hc : planeOf v d ∩ V ⊆ ⋃ i ∈ I, K i) :
    ∃ i ∈ I, Y ∈ K i ∧ planeOf (u i) (c i) = planeOf v d := by
  by_contra hno
  push Not at hno
  obtain ⟨p, q, hp, hq, hpq⟩ := dirs hv
  let γ : ℝ → R3 := fun s => Y + s • p + s ^ 2 • q
  have hγ : Filter.Tendsto γ (𝓝[≠] 0) (𝓝 Y) := by
    have : Continuous γ := by fun_prop
    have := (this.tendsto 0).mono_left (nhdsWithin_le_nhds (s := {0}ᶜ))
    simpa [γ] using this
  have hP : ∀ s, γ s ∈ planeOf v d := fun s => by
    change pdot v _ = d
    simp only [γ, pdot_add, pdot_smul, hp, hq, mul_zero, add_zero]; exact hY
  have h1 : ∀ᶠ s in 𝓝[≠] (0 : ℝ), ∀ i ∈ I, γ s ∉ K i := by
    rw [Filter.eventually_all_finset]
    intro i hi
    by_cases e : planeOf (u i) (c i) = planeOf v d
    · exact hγ.eventually ((hK i hi).isOpen_compl.mem_nhds (fun h => hno i hi h e))
    · have : ¬ (pdot (u i) Y - c i = 0 ∧ pdot (u i) p = 0 ∧ pdot (u i) q = 0) := by
        rintro ⟨a1, a2, a3⟩
        obtain ⟨l, hl⟩ := hpq _ a2 a3
        exact e (plane_eq (hu i hi) hl (sub_eq_zero.mp a1) hY)
      filter_upwards [quad_ne this] with s hs' hk
      have := hs i hi hk
      change pdot _ _ = _ at this
      simp only [γ, pdot_add, pdot_smul] at this
      exact hs' (by linarith)
  obtain ⟨s, hs1, hs2⟩ := (h1.and (hγ.eventually (hV.mem_nhds hYV))).exists
  obtain ⟨i, hi, hk⟩ := Set.mem_iUnion₂.mp (hc ⟨hP s, hs2⟩)
  exact hs1 i hi hk

theorem cell_closed (n : ℕ) (τ : Option (Fin 3)) (b : Bool) (m : P3) : IsClosed {a | cellIn n τ b m a} := by
  have c : ∀ (p : Prop) (s : Set R3), IsClosed s → IsClosed {a | p ∧ a ∈ s} := fun p s hs => by
    by_cases h : p
    · simpa [h] using hs
    · simp [h]
  rcases τ with _ | i
  · exact c _ _ ((bx_closed m).inter (isClosed_eq cont_sm continuous_const))
  · cases b
    · exact c _ _ ((bx_closed m).inter ((isClosed_eq (cont_g3 i) continuous_const).inter (isClosed_le continuous_const cont_sm)))
    · exact c _ _ ((bx_closed m).inter ((isClosed_eq (cont_g3 i) continuous_const).inter (isClosed_le cont_sm continuous_const)))

theorem cell_s3 {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : cellIn n τ b m a) : s3 m ≤ n := by
  rcases τ with _ | i
  · exact h.1.le
  · cases b
    · have := h.1; omega
    · exact h.1.le

/-- **The boundary of the filled build is the union of its surface cells.** -/
theorem frontier_eq (hB : IsBuild B k) (n : ℕ) :
    frontier (filled B n) = {X | ∃ T ∈ B, ∃ a, X = L T a ∧ ∃ τ, Act n τ a} := by
  ext X
  constructor
  · exact frontier_sub hB
  · rintro ⟨T, hT, a, rfl, τ, h⟩
    exact closure_minimal (fun Y hY => hY.1) isClosed_frontier (facePlane_of_cell hB hT h).2

/-- **The face planes at a point are the planes of the surface cells that contain it.** -/
theorem facePlane_iff (hB : IsBuild B k) (n : ℕ) (P : Set R3) (X : R3) : FacePlane (filled B n) P X ↔
    ∃ T ∈ B, ∃ a, X = L T a ∧ ∃ τ, Act n τ a ∧ P = pl T τ X := by
  constructor
  · rintro ⟨⟨v, hv, d, rfl⟩, hX⟩
    let I := (B.toFinset ×ˢ (univ : Finset (Option (Fin 3)))) ×ˢ ((univ : Finset Bool) ×ˢ simplex n)
    let K : (Tet × Option (Fin 3)) × (Bool × P3) → Set R3 := fun x => L x.1.1 '' {a | cellIn n x.1.2 x.2.1 x.2.2 a}
    let u : (Tet × Option (Fin 3)) × (Bool × P3) → R3 := fun x => nrmv x.1.1 x.1.2
    let c : (Tet × Option (Fin 3)) × (Bool × P3) → ℝ := fun x => ev (det x.1.1) * cval x.1.2 x.2.2
    have hI : ∀ x ∈ I, x.1.1 ∈ B := fun x hx => by
      simp only [I, mem_product, List.mem_toFinset] at hx; exact hx.1.1
    have hK : ∀ x ∈ I, IsClosed (K x) := fun x hx => by
      have hd := build_det hB (hI x hx)
      exact (E _ hd).toHomeomorph.isClosedMap _ (cell_closed n x.1.2 x.2.1 x.2.2)
    have hsub : ∀ x ∈ I, K x ⊆ planeOf (u x) (c x) := by
      rintro x hx _ ⟨a, ha, rfl⟩
      change pdot _ _ = _
      rw [pdot_nrm, cell_val ha]
    have hcov : frontier (filled B n) ⊆ ⋃ x ∈ I, K x := by
      intro Y hY
      obtain ⟨T, hT, a, rfl, τ, b, m, h⟩ := frontier_sub hB hY
      refine Set.mem_iUnion₂.mpr ⟨((T, τ), (b, m)), ?_, a, h, rfl⟩
      simp only [I, mem_product, List.mem_toFinset, mem_univ, and_true, true_and]
      exact ⟨hT, mem_simplex'.mpr (cell_s3 h)⟩
    classical
    let J := I.filter (fun x => planeOf (u x) (c x) = planeOf v d)
    have hJ : {Y | FlatAt (frontier (filled B n)) (planeOf v d) Y} ⊆ ⋃ x ∈ J, K x := by
      rintro Y ⟨hY, V, hVo, hYV, e⟩
      have hYP : Y ∈ planeOf v d := by
        have : Y ∈ frontier (filled B n) ∩ V := ⟨hY, hYV⟩
        rw [e] at this; exact this.1
      obtain ⟨x, hx, h1, h2⟩ := flat_mem I K u c hK (fun x hx => nrm_ne (build_det hB (hI x hx)) _) hsub hv hYP hVo hYV
        (fun Z hZ => hcov (by rw [← e] at hZ; exact hZ.1))
      exact Set.mem_iUnion₂.mpr ⟨x, mem_filter.mpr ⟨hx, h2⟩, h1⟩
    have hcl : IsClosed (⋃ x ∈ J, K x) := isClosed_biUnion_finset (fun x hx => hK x (mem_filter.mp hx).1)
    obtain ⟨x, hx, a, ha, rfl⟩ := Set.mem_iUnion₂.mp (closure_minimal hJ hcl hX)
    obtain ⟨hx, e⟩ := mem_filter.mp hx
    refine ⟨x.1.1, hI x hx, a, rfl, x.1.2, ⟨x.2.1, x.2.2, ha⟩, ?_⟩
    rw [← e, pl, pdot_nrm, cell_val ha]
  · rintro ⟨T, hT, a, rfl, τ, h, rfl⟩
    exact facePlane_of_cell hB hT h

end HeptaCells

#print axioms HeptaCells.cover
#print axioms HeptaCells.frontier_eq
#print axioms HeptaCells.facePlane_iff
