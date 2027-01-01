/-
# The angle deficits at the corners of the surface of the filled build

Heptahedra counts paper, Section 8, Theorem 6. 1 January 2027. With Claude (Anthropic).

* `sCells B n`: the surface cells in space, as sets of points: the triangles and hexagons of `Surface`, each once; their union
  is the boundary of the filled build (`sCells_cover`), and no inner point of one lies on another (`ocell_cell`).
* `angAt K X`: the angle of the convex polygon K at its point X, the largest angle YXZ with Y, Z in K.
* `deficit B n X`: 2π less the sum of the angles at X of the surface cells that contain X.
* `cells_sum`: in the frame of one cone, the sum of these angles at a corner point, read off its pattern (`angS`).
* `deficit_cand`: the deficit at a corner point, in terms of one cone and the number of cones at the point.
-/
import HeptaCounts.SurfaceCorners
open Finset HeptaAngles
open scoped Real

namespace HeptaCells

variable {B : List Tet} {k : ℕ}

/-! ### Angles of point sets -/

/-- ℝ³ with its Euclidean length -/
noncomputable def e3 : R3 →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) where
  toFun X := !₂[X.1, X.2.1, X.2.2]
  map_add' X Y := by ext i; fin_cases i <;> simp
  map_smul' c X := by ext i; fin_cases i <;> simp
theorem e3_eq_zero {X : R3} : e3 X = 0 ↔ X = 0 := by
  constructor
  · intro h
    have h0 := congrArg (fun v => v 0) h; have h1 := congrArg (fun v => v 1) h; have h2 := congrArg (fun v => v 2) h
    simp [e3] at h0 h1 h2
    exact Prod.ext h0 (Prod.ext h1 h2)
  · rintro rfl; exact map_zero _
theorem e3_inner (X Y : R3) : inner ℝ (e3 X) (e3 Y) = pdot X Y := by
  simp [e3, PiLp.inner_apply, Fin.sum_univ_three, pdot]; ring

/-- the Euclidean angle between two vectors of ℝ³ -/
noncomputable def angR (u v : R3) : ℝ := InnerProductGeometry.angle (e3 u) (e3 v)
/-- the angle of K at X: the largest angle YXZ with Y, Z in K -/
noncomputable def angAt (K : Set R3) (X : R3) : ℝ :=
  sSup {θ | ∃ Y ∈ K, ∃ Z ∈ K, Y ≠ X ∧ Z ≠ X ∧ θ = angR (Y - X) (Z - X)}

section cone
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
open InnerProductGeometry

theorem span_mem {x z y : V} {s t : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (h : y = s • x + t • z) :
    y ∈ Submodule.span NNReal ({x, z} : Set V) :=
  Submodule.mem_span_pair.mpr ⟨⟨s, hs⟩, ⟨t, ht⟩, by rw [h]; rfl⟩

theorem ang_cone_aux {u v x y : V} {s t s' t' : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hs' : 0 ≤ s') (ht' : 0 ≤ t')
    (hx : x = s • u + t • v) (hy : y = s' • u + t' • v) (hx0 : x ≠ 0) (hy0 : y ≠ 0) (h : s' * t ≤ s * t') :
    angle x y ≤ angle u v := by
  have h1 : angle u v = angle u x + angle x v := angle_eq_angle_add_add_angle_add_of_mem_span hx0 (span_mem hs ht hx)
  have h2 : y ∈ Submodule.span NNReal ({x, v} : Set V) := by
    rcases eq_or_lt_of_le hs with h0 | h0
    · have ht0 : t ≠ 0 := by rintro rfl; exact hx0 (by rw [hx, ← h0]; simp)
      have : s' = 0 := by
        rw [← h0, zero_mul] at h
        have := mul_nonneg hs' ht
        rcases mul_eq_zero.mp (le_antisymm h this) with h | h
        · exact h
        · exact absurd h ht0
      exact span_mem le_rfl ht' (by rw [hy, this]; simp)
    · refine span_mem (s := s' / s) (t := t' - s' * t / s) (div_nonneg hs' hs) ?_ ?_
      · rw [sub_nonneg, div_le_iff₀ h0]; linarith
      · rw [hy, hx, smul_add, smul_smul, smul_smul, div_mul_cancel₀ _ h0.ne', sub_smul]
        have : s' / s * t = s' * t / s := by ring
        rw [this]; abel
  have h3 : angle x v = angle x y + angle y v := angle_eq_angle_add_add_angle_add_of_mem_span hy0 h2
  have := angle_nonneg u x; have := angle_nonneg y v
  linarith

/-- two vectors in the cone of u and v make at most the angle of u and v -/
theorem ang_cone {u v x y : V} {s t s' t' : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hs' : 0 ≤ s') (ht' : 0 ≤ t')
    (hx : x = s • u + t • v) (hy : y = s' • u + t' • v) (hx0 : x ≠ 0) (hy0 : y ≠ 0) : angle x y ≤ angle u v := by
  rcases le_total (s' * t) (s * t') with h | h
  · exact ang_cone_aux hs ht hs' ht' hx hy hx0 hy0 h
  · rw [angle_comm]; exact ang_cone_aux hs' ht' hs ht hy hx hy0 hx0 h
end cone

/-- the angle of a set at X whose points all lie in the cone X + su + tv, s, t ≥ 0, and which holds X + u and X + v -/
theorem angAt_eq {K : Set R3} {X u v : R3} (hu : X + u ∈ K) (hv : X + v ∈ K) (hu0 : u ≠ 0) (hv0 : v ≠ 0)
    (hK : ∀ Y ∈ K, ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ Y - X = s • u + t • v) : angAt K X = angR u v := by
  refine IsGreatest.csSup_eq ⟨⟨X + u, hu, X + v, hv, by simpa using hu0, by simpa using hv0, by simp⟩, ?_⟩
  rintro _ ⟨Y, hY, Z, hZ, h1, h2, rfl⟩
  obtain ⟨s, t, hs, ht, e⟩ := hK Y hY
  obtain ⟨s', t', hs', ht', e'⟩ := hK Z hZ
  refine ang_cone hs ht hs' ht' (by rw [e]; simp) (by rw [e']; simp) ?_ ?_
  · rw [Ne, e3_eq_zero, sub_eq_zero]; exact h1
  · rw [Ne, e3_eq_zero, sub_eq_zero]; exact h2

/-! ### The surface cells in space -/

abbrev Ix := Option (Fin 3) × Bool × P3
/-- the surface cells of one cone, each once: a hexagon and three triangles for each m with a + b + c = n, three triangles for
each m with a + b + c = n − 1 -/
def idx (n : ℕ) : Finset Ix := (univ ×ˢ ({true} ×ˢ layer n)) ∪ ((univ.image some) ×ˢ ({false} ×ˢ layerD n))
/-- the surface cell x of the cone of T, as a set of points of space -/
def cellS (n : ℕ) (T : Tet) (x : Ix) : Set R3 := L T '' {a | cellIn n x.1 x.2.1 x.2.2 a}
open scoped Classical in
/-- the surface cells of the filled build in space -/
noncomputable def sCells (B : List Tet) (n : ℕ) : Finset (Set R3) := (B.toFinset ×ˢ idx n).image (fun x => cellS n x.1 x.2)
open scoped Classical in
/-- the angle deficit at X: 2π less the angles at X of the surface cells that contain X -/
noncomputable def deficit (B : List Tet) (n : ℕ) (X : R3) : ℝ := 2 * π - ∑ K ∈ (sCells B n).filter (fun K => X ∈ K), angAt K X

theorem mem_idx {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} : (τ, b, m) ∈ idx n ↔
    (b = true ∧ s3 m = n) ∨ (b = false ∧ τ ≠ none ∧ s3 m + 1 = n) := by
  simp only [idx, mem_union, mem_product, mem_univ, true_and, mem_singleton, mem_layer', mem_image, mem_layerD']
  constructor
  · rintro (h | ⟨⟨i, rfl⟩, h⟩)
    · exact Or.inl h
    · exact Or.inr ⟨h.1, by simp, h.2⟩
  · rintro (h | ⟨h1, h2, h3⟩)
    · exact Or.inl h
    · obtain ⟨i, rfl⟩ := Option.ne_none_iff_exists'.mp h2
      exact Or.inr ⟨⟨i, rfl⟩, h1, h3⟩

theorem idx_of_cell {n : ℕ} {τ : Option (Fin 3)} {b : Bool} {m : P3} {a : R3} (h : cellIn n τ b m a) :
    ∃ b', (τ, b', m) ∈ idx n ∧ cellIn n τ b' m a := by
  rcases τ with _ | i
  · exact ⟨true, mem_idx.mpr (Or.inl ⟨rfl, h.1⟩), h⟩
  · cases b
    · exact ⟨false, mem_idx.mpr (Or.inr ⟨rfl, by simp, h.1⟩), h⟩
    · exact ⟨true, mem_idx.mpr (Or.inl ⟨rfl, h.1⟩), h⟩

/-- **The surface cells cover exactly the boundary of the filled build.** -/
theorem sCells_cover (hB : IsBuild B k) (n : ℕ) : ⋃ K ∈ sCells B n, K = frontier (filled B n) := by
  classical
  rw [frontier_eq hB]
  ext X
  simp only [Set.mem_iUnion₂, sCells, mem_image, mem_product, List.mem_toFinset]
  constructor
  · rintro ⟨_, ⟨⟨T, τ, b, m⟩, ⟨hT, -⟩, rfl⟩, a, ha, rfl⟩
    exact ⟨T, hT, a, rfl, τ, b, m, ha⟩
  · rintro ⟨T, hT, a, rfl, τ, b, m, h⟩
    obtain ⟨b', h1, h2⟩ := idx_of_cell h
    exact ⟨_, ⟨⟨T, τ, b', m⟩, ⟨hT, h1⟩, rfl⟩, a, h2, rfl⟩

theorem nat_eq_of {m' m : ℕ} {x : ℝ} (h1 : 2 * (m : ℝ) < x) (h2 : x < 2 * m + 2) (h3 : 2 * (m' : ℝ) ≤ x) (h4 : x ≤ 2 * m' + 2) :
    m' = m := by
  have a := nat_le_of h3 h2
  have : (m : ℝ) < ((m' + 1 : ℕ) : ℝ) := by push_cast; linarith
  have : m < m' + 1 := by exact_mod_cast this
  omega

/-- an inner point of one surface cell of a cone lies on no other -/
theorem ocell_cell {n : ℕ} {x y : Ix} (hx : x ∈ idx n) (hy : y ∈ idx n) {a : R3} (h : ocell n x.1 x.2.1 x.2.2 a)
    (h' : cellIn n y.1 y.2.1 y.2.2 a) : y = x := by
  obtain ⟨τ, b, m⟩ := x; obtain ⟨τ', b', m'⟩ := y
  simp only at h h'
  have hb := cell_bx h'
  rcases τ with _ | i
  · have e : m' = m := g3_ext (fun i => nat_eq_of (h.2.1 i).1 (h.2.1 i).2 (hb i).1 (hb i).2)
    subst e
    rcases τ' with _ | i'
    · rcases mem_idx.mp hx with ⟨rfl, -⟩ | ⟨-, h0, -⟩
      · rcases mem_idx.mp hy with ⟨rfl, -⟩ | ⟨-, h0, -⟩
        · rfl
        · exact absurd rfl h0
      · exact absurd rfl h0
    · exfalso
      have := (h.2.1 i').2
      cases b' <;> have := h'.2.2.1 <;> linarith
  · have hs : (∀ j, 2 * ((g3 m j : ℕ) : ℝ) < g3 a j ∧ (j ≠ i → g3 a j < 2 * (g3 m j : ℕ) + 2)) ∧ g3 a i = 2 * (g3 m i : ℕ) + 2 := by
      cases b <;> exact ⟨h.2.1, h.2.2.1⟩
    have e : ∀ j, j ≠ i → g3 m' j = g3 m j := fun j hj => nat_eq_of (hs.1 j).1 ((hs.1 j).2 hj) (hb j).1 (hb j).2
    rcases τ' with _ | i'
    · exfalso
      have h1 := h'.1; have h2 := h'.2.2
      rw [h1] at h2
      cases b
      · have h3 := h.2.2.2
        have : (s3 m : ℝ) + 1 = n := by exact_mod_cast h.1
        linarith
      · have h3 := h.2.2.2
        have : (s3 m : ℝ) = n := by exact_mod_cast h.1
        linarith
    · have hs' : g3 a i' = 2 * (g3 m' i' : ℕ) + 2 := by cases b' <;> exact h'.2.2.1
      have ei : i' = i := by
        by_contra hne
        have := (hs.1 i').2 hne
        rw [hs', e i' hne] at this; linarith
      subst ei
      have e0 : g3 m' i' = g3 m i' := by
        have : ((g3 m' i' : ℕ) : ℝ) = (g3 m i' : ℕ) := by linarith [hs.2]
        exact_mod_cast this
      have em : m' = m := g3_ext (fun j => by
        by_cases hj : j = i'
        · rw [hj, e0]
        · exact e j hj)
      subst em
      have : b' = b := by
        cases b <;> cases b' <;> first | rfl | (exfalso; have h1 := h.1; have h2 := h'.1; omega)
      rw [this]

theorem idx_centre {n : ℕ} {x : Ix} (hx : x ∈ idx n) : ∃ a, ocell n x.1 x.2.1 x.2.2 a := by
  obtain ⟨τ, b, m⟩ := x
  simp only
  have key : ∀ i : Fin 3, s3 m = n ∨ s3 m + 1 = n → ∀ b, (if b then s3 m = n else s3 m + 1 = n) →
      cellIn n (some i) b m (mk3 (fun j => if j = i then 2 * ((g3 m j : ℕ) : ℝ) + 2 else if b then 2 * (g3 m j : ℕ) else 2 * (g3 m j : ℕ) + 2)) := by
    intro i _ b hb
    cases b
    · refine ⟨by simpa using hb, fun j => ?_, ?_, ?_⟩
      · rw [g3_mk3]; simp only [Bool.false_eq_true, ite_false, ite_self]; constructor <;> linarith
      · rw [g3_mk3, ite_eq_left rfl]
      · simp only [sm, g3_mk3, Bool.false_eq_true, ite_false, ite_self]; rw [s3_gR]; linarith
    · refine ⟨by simpa using hb, fun j => ?_, ?_, ?_⟩
      · rw [g3_mk3]; simp only [ite_true]; split_ifs <;> constructor <;> linarith
      · rw [g3_mk3, ite_eq_left rfl]
      · simp only [sm, g3_mk3, ite_true]; rw [s3_gR]; fin_cases i <;> simp <;> linarith
  rcases τ with _ | i
  · rcases mem_idx.mp hx with ⟨rfl, h⟩ | ⟨-, h0, -⟩
    · refine ⟨mk3 (fun i => 2 * ((g3 m i : ℕ) : ℝ) + 1), h, fun i => ?_, ?_⟩
      · rw [g3_mk3]; constructor <;> linarith
      · simp only [sm, g3_mk3]; rw [s3_gR]; ring
    · exact absurd rfl h0
  · rcases mem_idx.mp hx with ⟨rfl, h⟩ | ⟨rfl, -, h⟩
    · exact exists_centre (key i (Or.inl h) true (by simpa using h))
    · exact exists_centre (key i (Or.inr h) false (by simpa using h))

theorem ocell_sub {n : ℕ} {x : Ix} {a : R3} (h : ocell n x.1 x.2.1 x.2.2 a) : cellIn n x.1 x.2.1 x.2.2 a ∧ ∀ i, 0 < g3 a i := by
  obtain ⟨τ, b, m⟩ := x
  rcases τ with _ | i
  · exact ⟨⟨h.1, fun i => ⟨(h.2.1 i).1.le, (h.2.1 i).2.le⟩, h.2.2⟩, fun i => lt_of_le_of_lt (by positivity) (h.2.1 i).1⟩
  · cases b
    · refine ⟨⟨h.1, fun j => ⟨(h.2.1 j).1.le, ?_⟩, h.2.2.1, h.2.2.2.le⟩, fun i => lt_of_le_of_lt (by positivity) (h.2.1 i).1⟩
      by_cases e : j = i
      · rw [e]; exact h.2.2.1.le
      · exact ((h.2.1 j).2 e).le
    · refine ⟨⟨h.1, fun j => ⟨(h.2.1 j).1.le, ?_⟩, h.2.2.1, h.2.2.2.le⟩, fun i => lt_of_le_of_lt (by positivity) (h.2.1 i).1⟩
      by_cases e : j = i
      · rw [e]; exact h.2.2.1.le
      · exact ((h.2.1 j).2 e).le

/-- an inner point of a surface cell lies in one cone only -/
theorem pos_cone (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) {a b : R3} (ha : ∀ i, 0 < g3 a i)
    (hb : ∀ i, 0 ≤ g3 b i) (e : L T a = L T' b) : T = T' := by
  by_contra hne
  obtain ⟨i, hi⟩ := missing_ray hB hT hT' hne
  exact (ha i).ne' (cross_zero hB hT hT' (fun i => (ha i).le) hb e hi)

theorem cellS_inj (hB : IsBuild B k) (n : ℕ) : Set.InjOn (fun x : Tet × Ix => cellS n x.1 x.2) (B.toFinset ×ˢ idx n : Finset (Tet × Ix)) := by
  rintro ⟨T, x⟩ hx ⟨T', x'⟩ hx' e
  simp only [coe_product, Set.mem_prod, mem_coe, List.mem_toFinset] at hx hx'
  simp only at e
  obtain ⟨a, ha⟩ := idx_centre hx.2
  obtain ⟨h1, h2⟩ := ocell_sub ha
  have : L T a ∈ cellS n T' x' := by rw [← e]; exact ⟨a, h1, rfl⟩
  obtain ⟨b, hb, e'⟩ := this
  have hT := pos_cone hB hx.1 hx'.1 h2 (bx_nonneg (cell_bx hb)) e'.symm
  subst hT
  have := L_inj (build_det hB hx.1) e'; subst this
  rw [ocell_cell hx.2 hx'.2 ha hb]

/-! ### The cells round a corner point, in one cone -/

/-- the third index -/
def thd (i j : Fin 3) : Fin 3 := (![![0, 2, 1], ![2, 1, 0], ![1, 0, 2]] : Fin 3 → Fin 3 → Fin 3) i j
theorem nx_ne : ∀ i : Fin 3, i + 1 ≠ i ∧ i + 2 ≠ i := by decide
theorem thd_spec : ∀ i j : Fin 3, i ≠ j → thd i j ≠ i ∧ thd i j ≠ j ∧ thd i (thd i j) = j ∧ ∀ l, l = i ∨ l = j ∨ l = thd i j := by
  decide +kernel

noncomputable def ray (T : Tet) (i : Fin 3) : R3 := evV (g3 T i)
/-- the angles of the cells: a triangle at its tip, a triangle at its two other corners, a hexagon -/
noncomputable def oA (T : Tet) (i : Fin 3) : ℝ := angR (ray T (i + 1)) (ray T (i + 2))
noncomputable def bA (T : Tet) (i k : Fin 3) : ℝ := angR (-ray T i) (ray T k - ray T i)
noncomputable def hA (T : Tet) (i j k : Fin 3) : ℝ := angR (ray T i - ray T j) (ray T k - ray T i)

/-- the sum of the angles in one cone at a corner point with the pattern q -/
noncomputable def angS (T : Tet) (q : P3) : ℝ :=
  if ∃ i, g3 q i = 1 then
    ∑ i, if g3 q i = 1 then ∑ j, (if j ≠ i ∧ g3 q j = 2 then
      hA T i j (thd i j) + bA T i (thd i j) + (if g3 q (thd i j) = 2 then bA T i (thd i j) else 0) else 0) else 0
  else ∑ i, if g3 q i = 2 then oA T i else 0

def un (i : Fin 3) : R3 := mk3 (fun j => if j = i then 1 else 0)
theorem g3_un (i j : Fin 3) : g3 (un i) j = if j = i then 1 else 0 := by simp [un]
theorem L_un (T : Tet) (i : Fin 3) : L T (un i) = ray T i := by
  rw [L_apply, Finset.sum_eq_single i]
  · rw [g3_un, ite_eq_left rfl, one_smul]; rfl
  · intro j _ h; rw [g3_un, ite_eq_right h, zero_smul]
  · simp
theorem g3_add (u v : R3) (i : Fin 3) : g3 (u + v) i = g3 u i + g3 v i := by fin_cases i <;> simp [g3]
theorem g3_sub (u v : R3) (i : Fin 3) : g3 (u - v) i = g3 u i - g3 v i := by fin_cases i <;> simp [g3]
theorem g3_neg (u : R3) (i : Fin 3) : g3 (-u) i = - g3 u i := by fin_cases i <;> simp [g3]
theorem g3_smul (c : ℝ) (u : R3) (i : Fin 3) : g3 (c • u) i = c * g3 u i := by fin_cases i <;> simp [g3]

/-- the angle of a cell at a point, from the two edges there in the frame -/
theorem ang_cell {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {x : Ix} {p u v : R3} (hu : cellIn n x.1 x.2.1 x.2.2 (p + u))
    (hv : cellIn n x.1 x.2.1 x.2.2 (p + v)) (hu0 : u ≠ 0) (hv0 : v ≠ 0)
    (h : ∀ a, cellIn n x.1 x.2.1 x.2.2 a → ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ ∀ i, g3 a i - g3 p i = s * g3 u i + t * g3 v i) :
    angAt (cellS n T x) (L T p) = angR (L T u) (L T v) := by
  have inj := L_inj hT
  refine angAt_eq ⟨p + u, hu, map_add _ _ _⟩ ⟨p + v, hv, map_add _ _ _⟩ (fun h => hu0 (inj (by rw [h, map_zero])))
    (fun h => hv0 (inj (by rw [h, map_zero]))) ?_
  rintro _ ⟨a, ha, rfl⟩
  obtain ⟨s, t, hs, ht, e⟩ := h a ha
  refine ⟨s, t, hs, ht, ?_⟩
  rw [← map_sub, ← map_smul, ← map_smul, ← map_add]
  congr 1
  exact g3_ext (fun i => by rw [g3_sub, g3_add, g3_smul, g3_smul]; exact e i)

theorem g3_ray (T : Tet) (i j : Fin 3) : L T (un i - un j) = ray T i - ray T j := by rw [map_sub, L_un, L_un]

theorem un_ne (i : Fin 3) : un i ≠ 0 := fun h => by
  have := congrArg (fun v => g3 v i) h; simp [g3_un] at this; fin_cases i <;> simp [g3] at this
theorem un_sub_ne {i j : Fin 3} (h : i ≠ j) : un i - un j ≠ 0 := fun e => by
  have := congrArg (fun v => g3 v i) e
  simp only [g3_sub, g3_un, ite_true, ite_eq_right h] at this
  fin_cases i <;> simp [g3] at this

/-- a cut triangle of a moved piece, at its tip (an even point) -/
theorem ang_A {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {m : P3} {p : R3} {i : Fin 3} (hm : s3 m = n)
    (h1 : g3 p i = 2 * (g3 m i : ℕ) + 2) (h2 : ∀ l, l ≠ i → g3 p l = 2 * (g3 m l : ℕ)) :
    angAt (cellS n T (some i, true, m)) (L T p) = oA T i := by
  have hs := s3_gR m
  refine (ang_cell hT (u := un (i + 1)) (v := un (i + 2)) ?_ ?_ (un_ne _) (un_ne _) ?_).trans (by rw [L_un, L_un, oA])
  · fin_cases i <;> (have h3 := h2 0; have h4 := h2 1; have h5 := h2 2; simp at h1 h3 h4 h5) <;>
      refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;> simp [un, mk3, sm] <;> simp at hs <;>
      (try constructor) <;> linarith
  · fin_cases i <;> (have h3 := h2 0; have h4 := h2 1; have h5 := h2 2; simp at h1 h3 h4 h5) <;>
      refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;> simp [un, mk3, sm] <;> simp at hs <;>
      (try constructor) <;> linarith
  · rintro a ⟨-, hb, he, -⟩
    refine ⟨g3 a (i + 1) - g3 p (i + 1), g3 a (i + 2) - g3 p (i + 2), ?_, ?_, fun l => ?_⟩
    · rw [h2 _ (nx_ne i).1]; linarith [(hb (i + 1)).1]
    · rw [h2 _ (nx_ne i).2]; linarith [(hb (i + 2)).1]
    · fin_cases i <;> fin_cases l <;> simp [un, mk3] at h1 he ⊢ <;> linarith

/-- a cut triangle of a turned piece, at its tip (an even point) -/
theorem ang_C {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {m : P3} {p : R3} {i : Fin 3} (hm : s3 m + 1 = n)
    (h2 : ∀ l, g3 p l = 2 * (g3 m l : ℕ) + 2) : angAt (cellS n T (some i, false, m)) (L T p) = oA T i := by
  have hs := s3_gR m
  have h3 := h2 0; have h4 := h2 1; have h5 := h2 2
  simp at h3 h4 h5 hs
  refine (ang_cell hT (u := - un (i + 1)) (v := - un (i + 2)) ?_ ?_ (neg_ne_zero.mpr (un_ne _)) (neg_ne_zero.mpr (un_ne _)) ?_).trans
    (by rw [map_neg, map_neg, L_un, L_un, oA, angR, angR, map_neg, map_neg, InnerProductGeometry.angle_neg_neg])
  · fin_cases i <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;> simp [un, mk3, sm] <;>
      (try constructor) <;> linarith
  · fin_cases i <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;> simp [un, mk3, sm] <;>
      (try constructor) <;> linarith
  · rintro a ⟨-, hb, he, -⟩
    refine ⟨g3 p (i + 1) - g3 a (i + 1), g3 p (i + 2) - g3 a (i + 2), ?_, ?_, fun l => ?_⟩
    · rw [h2]; linarith [(hb (i + 1)).2]
    · rw [h2]; linarith [(hb (i + 2)).2]
    · have := h2 i
      fin_cases i <;> fin_cases l <;> simp [un, mk3] at this he ⊢ <;> linarith

/-- a cut triangle of a moved piece, at a point with one odd entry -/
theorem ang_A' {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {m : P3} {p : R3} {i j : Fin 3} (hij : i ≠ j) (hm : s3 m = n)
    (h1 : g3 p j = 2 * (g3 m j : ℕ) + 2) (h2 : g3 p i = 2 * (g3 m i : ℕ) + 1) (h3 : g3 p (thd i j) = 2 * (g3 m (thd i j) : ℕ)) :
    angAt (cellS n T (some j, true, m)) (L T p) = bA T i (thd i j) := by
  have hs := s3_gR m
  have hk := (thd_spec i j hij).1
  refine (ang_cell hT (u := - un i) (v := un (thd i j) - un i) ?_ ?_ (neg_ne_zero.mpr (un_ne _)) (un_sub_ne hk) ?_).trans
    (by rw [map_neg, L_un, g3_ray, bA])
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm] <;> (try constructor) <;> linarith
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm, thd] <;> (try constructor) <;> linarith
  · rintro a ⟨-, hb, he, hS⟩
    have hb0 := hb 0; have hb1 := hb 1; have hb2 := hb 2
    refine ⟨-(g3 a i - g3 p i) - (g3 a (thd i j) - g3 p (thd i j)), g3 a (thd i j) - g3 p (thd i j), ?_, ?_, fun l => ?_⟩
    · simp only [sm] at hS
      fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs he hS ⊢ <;> linarith
    · linarith [(hb (thd i j)).1]
    · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 he <;> fin_cases l <;> simp [un, mk3, thd] <;> linarith

/-- a cut triangle of a turned piece, at a point with one odd entry -/
theorem ang_C' {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {m : P3} {p : R3} {i j : Fin 3} (hij : i ≠ j) (hm : s3 m + 1 = n)
    (h1 : g3 p j = 2 * (g3 m j : ℕ) + 2) (h2 : g3 p i = 2 * (g3 m i : ℕ) + 1) (h3 : g3 p (thd i j) = 2 * (g3 m (thd i j) : ℕ) + 2) :
    angAt (cellS n T (some j, false, m)) (L T p) = bA T i (thd i j) := by
  have hs := s3_gR m
  have hk := (thd_spec i j hij).1
  refine (ang_cell hT (u := un i) (v := un i - un (thd i j)) ?_ ?_ (un_ne _) (un_sub_ne hk.symm) ?_).trans ?_
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm] <;> (try constructor) <;> linarith
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm, thd] <;> (try constructor) <;> linarith
  · rintro a ⟨-, hb, he, hS⟩
    have hb0 := hb 0; have hb1 := hb 1; have hb2 := hb 2
    refine ⟨(g3 a i - g3 p i) + (g3 a (thd i j) - g3 p (thd i j)), -(g3 a (thd i j) - g3 p (thd i j)), ?_, ?_, fun l => ?_⟩
    · simp only [sm] at hS
      fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs he hS ⊢ <;> linarith
    · linarith [(hb (thd i j)).2]
    · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 he <;> fin_cases l <;> simp [un, mk3, thd] <;> linarith
  · rw [L_un, g3_ray, bA, angR, angR, ← InnerProductGeometry.angle_neg_neg, ← map_neg, ← map_neg, neg_sub]

/-- a cut hexagon, at a corner -/
theorem ang_H {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {m : P3} {p : R3} {i j : Fin 3} (hij : i ≠ j) (hm : s3 m = n)
    (h1 : g3 p j = 2 * (g3 m j : ℕ) + 2) (h2 : g3 p i = 2 * (g3 m i : ℕ) + 1) (h3 : g3 p (thd i j) = 2 * (g3 m (thd i j) : ℕ)) :
    angAt (cellS n T (none, true, m)) (L T p) = hA T i j (thd i j) := by
  have hs := s3_gR m
  have hk := (thd_spec i j hij).1
  refine (ang_cell hT (u := un i - un j) (v := un (thd i j) - un i) ?_ ?_ (un_sub_ne hij) (un_sub_ne hk) ?_).trans
    (by rw [g3_ray, g3_ray, hA])
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm] <;> (try constructor) <;> linarith
  · fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs <;> refine ⟨hm, fun l => ?_, ?_⟩ <;> (try fin_cases l) <;>
      simp [un, mk3, sm, thd] <;> (try constructor) <;> linarith
  · rintro a ⟨-, hb, hS⟩
    refine ⟨-(g3 a j - g3 p j), g3 a (thd i j) - g3 p (thd i j), ?_, ?_, fun l => ?_⟩
    · linarith [(hb j).2]
    · linarith [(hb (thd i j)).1]
    · simp only [sm] at hS
      fin_cases i <;> fin_cases j <;> simp [thd] at hij h1 h2 h3 hs hS <;> fin_cases l <;> simp [un, mk3, thd] <;> linarith

def hf (p : P3) : P3 := (p.1 / 2, p.2.1 / 2, p.2.2 / 2)
theorem g3_hf (p : P3) (i : Fin 3) : g3 (hf p) i = g3 p i / 2 := by fin_cases i <;> rfl

theorem castR {p m : P3} {l : Fin 3} {c : ℕ} (h : g3 p l = 2 * g3 m l + c) : g3 (toR p) l = 2 * ((g3 m l : ℕ) : ℝ) + c := by
  rw [g3_toR, h]; push_cast; ring

set_option maxHeartbeats 4000000 in
open scoped Classical in
/-- **The sum of the angles of the surface cells of one cone at a corner point.** -/
theorem cells_sum {n : ℕ} {T : Tet} (hT : det T ≠ (0, 0)) {p : P3} (hp : isC n p) :
    ∑ x ∈ (idx n).filter (fun x => cellIn n x.1 x.2.1 x.2.2 (toR p)), angAt (cellS n T x) (L T (toR p)) = angS T (pat p) := by
  have q2 : ∀ i, g3 (pat p) i = 2 ↔ g3 p i % 2 = 0 ∧ 2 ≤ g3 p i := fun i => by rw [g3_pat, rd2]
  have q1 : ∀ i, g3 (pat p) i = 1 ↔ g3 p i % 2 = 1 := fun i => by rw [g3_pat, rd1]
  have hp' := (isC_g n p).mp hp
  have hs := s3_g p
  rcases hp' with ⟨he, hl⟩ | ⟨ho, hl, hb⟩ | ⟨he, hl, h2⟩
  · -- level 2n + 2
    have h0 := he 0; have h1 := he 1; have h2 := he 2
    have hno : ¬ ∃ i, g3 (pat p) i = 1 := by rintro ⟨i, hi⟩; have := he i; rw [q1] at hi; omega
    have F : (idx n).filter (fun x => cellIn n x.1 x.2.1 x.2.2 (toR p)) =
        (univ.filter (fun i => g3 (pat p) i = 2)).image (fun i => ((some i, true, dec i (hf p)) : Ix)) := by
      ext ⟨τ, b, m⟩
      simp only [mem_filter, mem_image, mem_univ, true_and, Prod.mk.injEq]
      have hm := s3_g m
      constructor
      · rintro ⟨-, hc⟩
        rcases τ with _ | i
        · have := cell_none.mp hc; omega
        · cases b
          · have := cell_false.mp hc; omega
          · obtain ⟨c1, c2, c3, c4⟩ := cell_true.mp hc
            have d0 := c2 0; have d1 := c2 1; have d2 := c2 2
            refine ⟨i, (q2 i).mpr ⟨he i, by omega⟩, rfl, rfl, g3_ext (fun l => ?_)⟩
            rw [g3_dec, g3_hf]
            fin_cases i <;> fin_cases l <;> simp at * <;> omega
      · rintro ⟨i, hi, rfl, rfl, rfl⟩
        have hi := (q2 i).mp hi
        have h3 := s3_dec i (hf p) (by rw [g3_hf]; omega)
        have h4 := s3_g (hf p)
        simp only [g3_hf] at h4
        refine ⟨mem_idx.mpr (Or.inl ⟨rfl, by omega⟩), cell_true.mpr ⟨by omega, fun l => ?_, ?_, by omega⟩⟩
        · have := he l
          rw [g3_dec, g3_hf]; split_ifs with e
          · subst e; omega
          · omega
        · rw [g3_dec, ite_eq_left rfl, g3_hf]; omega
    rw [F, sum_image (by intro i _ j _ h; simpa using (Prod.mk.inj h).1), angS, ite_eq_right hno, sum_filter]
    refine sum_congr rfl (fun i _ => ?_)
    split_ifs with hi
    · have hi := (q2 i).mp hi
      have h3 := s3_dec i (hf p) (by rw [g3_hf]; omega)
      have h4 := s3_g (hf p)
      simp only [g3_hf] at h4
      refine ang_A hT (by omega) ?_ (fun l hl => ?_)
      · exact_mod_cast castR (c := 2) (by rw [g3_dec, ite_eq_left rfl, g3_hf]; omega)
      · have := he l
        have := castR (p := p) (m := dec i (hf p)) (l := l) (c := 0) (by rw [g3_dec, ite_eq_right hl, g3_hf]; omega)
        simpa using this
    · rfl
  · -- level 2n + 3, one odd entry
    obtain ⟨i, hi, hev⟩ : ∃ i, g3 p i % 2 = 1 ∧ ∀ l, l ≠ i → g3 p l % 2 = 0 := by
      rw [Fin.sum_univ_three] at ho
      rcases Nat.mod_two_eq_zero_or_one (g3 p 0) with a | a <;> rcases Nat.mod_two_eq_zero_or_one (g3 p 1) with b | b
      · exact ⟨2, by omega, fun l hl => by fin_cases l <;> simp at hl a b ⊢ <;> omega⟩
      · exact ⟨1, b, fun l hl => by fin_cases l <;> simp at hl a b ho ⊢ <;> omega⟩
      · exact ⟨0, a, fun l hl => by fin_cases l <;> simp at hl a b ho ⊢ <;> omega⟩
      · omega
    have hyes : ∃ i, g3 (pat p) i = 1 := ⟨i, (q1 i).mpr hi⟩
    have huni : ∀ l, g3 (pat p) l = 1 ↔ l = i := fun l => by
      rw [q1]; constructor
      · intro h; by_contra hne; have := hev l hne; omega
      · rintro rfl; exact hi
    have hh : s3 (hf p) = n + 1 := by
      rw [s3_g, g3_hf, g3_hf, g3_hf]
      have e0 := hev 0; have e1 := hev 1; have e2 := hev 2
      fin_cases i <;> simp at hi e0 e1 e2 hs ⊢ <;> omega
    have F : (idx n).filter (fun x => cellIn n x.1 x.2.1 x.2.2 (toR p)) =
        ((univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((none, true, dec j (hf p)) : Ix)) ∪
        (univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((some j, true, dec j (hf p)) : Ix))) ∪
        (univ.filter (fun j => (j ≠ i ∧ g3 (pat p) j = 2) ∧ g3 (pat p) (thd i j) = 2)).image
          (fun j => ((some j, false, dec (thd i j) (dec j (hf p))) : Ix)) := by
      have e0 := hev 0; have e1 := hev 1; have e2 := hev 2
      have h4 := s3_g (hf p)
      simp only [g3_hf] at h4
      ext ⟨τ, b, m⟩
      simp only [mem_filter, mem_union, mem_image, mem_univ, true_and, Prod.mk.injEq]
      have hm := s3_g m
      constructor
      · rintro ⟨hx, hc⟩
        rcases τ with _ | j
        · obtain ⟨c1, c2, c3⟩ := cell_none.mp hc
          have hbt : b = true := by
            rcases mem_idx.mp hx with ⟨rfl, -⟩ | ⟨-, h, -⟩
            · rfl
            · exact absurd rfl h
          subst hbt
          have d0 := c2 0; have d1 := c2 1; have d2 := c2 2
          have : ∃ j, j ≠ i ∧ g3 p j = 2 * g3 m j + 2 := by
            by_contra hno; push Not at hno
            have f0 := hno 0; have f1 := hno 1; have f2 := hno 2
            fin_cases i <;> simp at * <;> omega
          obtain ⟨j, hj, hj2⟩ := this
          refine Or.inl (Or.inl ⟨j, ⟨hj, (q2 j).mpr ⟨hev j hj, by omega⟩⟩, rfl, rfl, g3_ext (fun l => ?_)⟩)
          rw [g3_dec, g3_hf]
          fin_cases i <;> fin_cases j <;> simp at hj <;> fin_cases l <;> simp at * <;> omega
        · cases b
          · obtain ⟨c1, c2, c3, c4⟩ := cell_false.mp hc
            have d0 := c2 0; have d1 := c2 1; have d2 := c2 2
            have hj : j ≠ i := by rintro rfl; omega
            have hk := (thd_spec i j (Ne.symm hj)).1
            have hk2 : g3 p (thd i j) = 2 * g3 m (thd i j) + 2 := by
              have := hev _ hk
              fin_cases i <;> fin_cases j <;> simp [thd] at * <;> omega
            refine Or.inr ⟨j, ⟨⟨hj, (q2 j).mpr ⟨hev j hj, by omega⟩⟩, (q2 _).mpr ⟨hev _ hk, by omega⟩⟩, rfl, rfl, g3_ext (fun l => ?_)⟩
            rw [g3_dec, g3_dec, g3_hf]
            fin_cases i <;> fin_cases j <;> simp at hj <;> fin_cases l <;> simp [thd] at * <;> omega
          · obtain ⟨c1, c2, c3, c4⟩ := cell_true.mp hc
            have d0 := c2 0; have d1 := c2 1; have d2 := c2 2
            have hj : j ≠ i := by rintro rfl; omega
            refine Or.inl (Or.inr ⟨j, ⟨hj, (q2 j).mpr ⟨hev j hj, by omega⟩⟩, rfl, rfl, g3_ext (fun l => ?_)⟩)
            rw [g3_dec, g3_hf]
            fin_cases i <;> fin_cases j <;> simp at hj <;> fin_cases l <;> simp at * <;> omega
      · rintro ((⟨j, ⟨hj, hj2⟩, rfl, rfl, rfl⟩ | ⟨j, ⟨hj, hj2⟩, rfl, rfl, rfl⟩) | ⟨j, ⟨⟨hj, hj2⟩, hk2⟩, rfl, rfl, rfl⟩)
        all_goals
          have hj2 := (q2 j).mp hj2
          have h3 := s3_dec j (hf p) (by rw [g3_hf]; omega)
        · refine ⟨mem_idx.mpr (Or.inl ⟨rfl, by omega⟩), cell_none.mpr ⟨by omega, fun l => ?_, by omega⟩⟩
          rw [g3_dec, g3_hf]; split_ifs with e
          · subst e; omega
          · omega
        · refine ⟨mem_idx.mpr (Or.inl ⟨rfl, by omega⟩), cell_true.mpr ⟨by omega, fun l => ?_, ?_, by omega⟩⟩
          · rw [g3_dec, g3_hf]; split_ifs with e
            · subst e; omega
            · omega
          · rw [g3_dec, ite_eq_left rfl, g3_hf]; omega
        · have hk2 := (q2 _).mp hk2
          have hk := thd_spec i j (Ne.symm hj)
          have h5 := s3_dec (thd i j) (dec j (hf p)) (by rw [g3_dec, ite_eq_right hk.2.1, g3_hf]; omega)
          refine ⟨mem_idx.mpr (Or.inr ⟨rfl, by simp, by omega⟩), cell_false.mpr ⟨by omega, fun l => ?_, ?_, by omega⟩⟩
          · rw [g3_dec, g3_dec, g3_hf]
            have := hev l
            by_cases e1 : l = thd i j
            · rw [ite_eq_left e1, e1, ite_eq_right hk.2.1]; omega
            · rw [ite_eq_right e1]
              by_cases e2 : l = j
              · rw [ite_eq_left e2, e2]; omega
              · rw [ite_eq_right e2]; omega
          · rw [g3_dec, ite_eq_right hk.2.1.symm, g3_dec, ite_eq_left rfl, g3_hf]; omega
    have inj1 : ∀ (b : Bool) (f : Fin 3 → P3) (J : Finset (Fin 3)), Set.InjOn (fun j => ((some j, b, f j) : Ix)) J := by
      intro b f J x _ y _ h; simpa using (Prod.mk.inj h).1
    have inj0 : Set.InjOn (fun j => ((none, true, dec j (hf p)) : Ix)) (univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2) : Finset (Fin 3)) := by
      intro x hx y hy h
      simp only [coe_filter, mem_univ, true_and, Set.mem_ofPred_eq] at hx hy
      by_contra hne
      have hx2 := (q2 x).mp hx.2
      have h6 : g3 (dec x (hf p)) x = g3 (dec y (hf p)) x := by rw [(Prod.mk.inj (Prod.mk.inj h).2).2]
      rw [g3_dec, g3_dec, ite_eq_left rfl, ite_eq_right hne, g3_hf] at h6; omega
    have dj1 : Disjoint ((univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((none, true, dec j (hf p)) : Ix)))
        ((univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((some j, true, dec j (hf p)) : Ix))) := by
      rw [disjoint_left]; intro x h1 h2
      obtain ⟨j, -, rfl⟩ := mem_image.mp h1
      obtain ⟨j', -, h⟩ := mem_image.mp h2
      exact absurd (Prod.mk.inj h).1 (by simp)
    have dj2 : Disjoint (((univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((none, true, dec j (hf p)) : Ix))) ∪
        ((univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2)).image (fun j => ((some j, true, dec j (hf p)) : Ix))))
        ((univ.filter (fun j => (j ≠ i ∧ g3 (pat p) j = 2) ∧ g3 (pat p) (thd i j) = 2)).image
          (fun j => ((some j, false, dec (thd i j) (dec j (hf p))) : Ix))) := by
      rw [disjoint_left]; intro x h1 h2
      obtain ⟨j', -, rfl⟩ := mem_image.mp h2
      rcases mem_union.mp h1 with h | h <;> obtain ⟨j, -, h⟩ := mem_image.mp h <;>
        exact absurd (Prod.mk.inj (Prod.mk.inj h).2).1 (by simp)
    rw [F, sum_union dj2, sum_union dj1, sum_image inj0, sum_image (inj1 _ _ _), sum_image (inj1 _ _ _), angS, ite_eq_left hyes]
    simp only [huni]
    rw [sum_ite_eq' univ i, ite_eq_left (mem_univ i)]
    have V : ∀ j, j ≠ i → g3 (pat p) j = 2 → s3 (dec j (hf p)) = n ∧
        g3 (toR p) j = 2 * ((g3 (dec j (hf p)) j : ℕ) : ℝ) + 2 ∧ g3 (toR p) i = 2 * ((g3 (dec j (hf p)) i : ℕ) : ℝ) + 1 ∧
        g3 (toR p) (thd i j) = 2 * ((g3 (dec j (hf p)) (thd i j) : ℕ) : ℝ) := by
      intro j hj hj2
      have hj2 := (q2 j).mp hj2
      have hk := thd_spec i j (Ne.symm hj)
      have h3 := s3_dec j (hf p) (by rw [g3_hf]; omega)
      have h7 := hev _ hk.1
      refine ⟨by omega, ?_, ?_, ?_⟩
      · exact_mod_cast castR (c := 2) (by rw [g3_dec, ite_eq_left rfl, g3_hf]; omega)
      · exact_mod_cast castR (c := 1) (by rw [g3_dec, ite_eq_right (Ne.symm hj), g3_hf]; omega)
      · have := castR (p := p) (m := dec j (hf p)) (l := thd i j) (c := 0) (by rw [g3_dec, ite_eq_right hk.2.1, g3_hf]; omega)
        simpa using this
    have S1 : ∑ j ∈ univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2), angAt (cellS n T (none, true, dec j (hf p))) (L T (toR p)) =
        ∑ j, if j ≠ i ∧ g3 (pat p) j = 2 then hA T i j (thd i j) else 0 := by
      rw [← sum_filter]
      refine sum_congr rfl (fun j hj => ?_)
      obtain ⟨hj, hj2⟩ := (mem_filter.mp hj).2
      obtain ⟨v1, v2, v3, v4⟩ := V j hj hj2
      exact ang_H hT (Ne.symm hj) v1 v2 v3 v4
    have S2 : ∑ j ∈ univ.filter (fun j => j ≠ i ∧ g3 (pat p) j = 2), angAt (cellS n T (some j, true, dec j (hf p))) (L T (toR p)) =
        ∑ j, if j ≠ i ∧ g3 (pat p) j = 2 then bA T i (thd i j) else 0 := by
      rw [← sum_filter]
      refine sum_congr rfl (fun j hj => ?_)
      obtain ⟨hj, hj2⟩ := (mem_filter.mp hj).2
      obtain ⟨v1, v2, v3, v4⟩ := V j hj hj2
      exact ang_A' hT (Ne.symm hj) v1 v2 v3 v4
    have S3 : ∑ j ∈ univ.filter (fun j => (j ≠ i ∧ g3 (pat p) j = 2) ∧ g3 (pat p) (thd i j) = 2),
        angAt (cellS n T (some j, false, dec (thd i j) (dec j (hf p)))) (L T (toR p)) =
        ∑ j, if (j ≠ i ∧ g3 (pat p) j = 2) ∧ g3 (pat p) (thd i j) = 2 then bA T i (thd i j) else 0 := by
      rw [← sum_filter]
      refine sum_congr rfl (fun j hj => ?_)
      obtain ⟨⟨hj, hj2⟩, hk2⟩ := (mem_filter.mp hj).2
      have hk := thd_spec i j (Ne.symm hj)
      have hj2 := (q2 j).mp hj2
      have hk2 := (q2 _).mp hk2
      have h3 := s3_dec j (hf p) (by rw [g3_hf]; omega)
      have h5 := s3_dec (thd i j) (dec j (hf p)) (by rw [g3_dec, ite_eq_right hk.2.1, g3_hf]; omega)
      refine ang_C' hT (Ne.symm hj) (by omega) ?_ ?_ ?_
      · exact_mod_cast castR (c := 2) (by rw [g3_dec, ite_eq_right hk.2.1.symm, g3_dec, ite_eq_left rfl, g3_hf]; omega)
      · exact_mod_cast castR (c := 1) (by rw [g3_dec, ite_eq_right hk.1.symm, g3_dec, ite_eq_right (Ne.symm hj), g3_hf]; omega)
      · exact_mod_cast castR (c := 2) (by rw [g3_dec, ite_eq_left rfl, g3_dec, ite_eq_right hk.2.1, g3_hf]; omega)
    rw [S1, S2, S3, ← sum_add_distrib, ← sum_add_distrib]
    refine sum_congr rfl (fun j _ => ?_)
    by_cases h1 : j ≠ i ∧ g3 (pat p) j = 2
    · by_cases h2 : g3 (pat p) (thd i j) = 2 <;> simp [h1, h2]
    · simp only [ite_eq_right h1, ite_eq_right (fun h : (j ≠ i ∧ g3 (pat p) j = 2) ∧ g3 (pat p) (thd i j) = 2 => h1 h.1), add_zero]
  · -- level 2n + 4
    have h0 := he 0; have h1 := he 1; have h2' := he 2
    have k0 := h2 0; have k1 := h2 1; have k2 := h2 2
    have hno : ¬ ∃ i, g3 (pat p) i = 1 := by rintro ⟨i, hi⟩; have := he i; rw [q1] at hi; omega
    let m0 : P3 := (p.1 / 2 - 1, p.2.1 / 2 - 1, p.2.2 / 2 - 1)
    have g0 : ∀ l, g3 m0 l = g3 p l / 2 - 1 := fun l => by fin_cases l <;> rfl
    have s0 := s3_g m0
    rw [g0, g0, g0] at s0
    have F : (idx n).filter (fun x => cellIn n x.1 x.2.1 x.2.2 (toR p)) =
        univ.image (fun i => ((some i, false, m0) : Ix)) := by
      ext ⟨τ, b, m⟩
      simp only [mem_filter, mem_image, mem_univ, true_and, Prod.mk.injEq]
      have hm := s3_g m
      constructor
      · rintro ⟨-, hc⟩
        rcases τ with _ | i
        · have := cell_none.mp hc; omega
        · cases b
          · obtain ⟨c1, c2, c3, c4⟩ := cell_false.mp hc
            have d0 := c2 0; have d1 := c2 1; have d2 := c2 2
            refine ⟨i, rfl, rfl, g3_ext (fun l => ?_)⟩
            rw [g0]
            fin_cases l <;> simp at * <;> omega
          · have := cell_true.mp hc; omega
      · rintro ⟨i, rfl, rfl, rfl⟩
        refine ⟨mem_idx.mpr (Or.inr ⟨rfl, by simp, by omega⟩), cell_false.mpr ⟨by omega, fun l => ?_, ?_, by omega⟩⟩
        · have := he l; have := h2 l; rw [g0]; omega
        · have := he i; have := h2 i; rw [g0]; omega
    rw [F, sum_image (by intro i _ j _ h; simpa using (Prod.mk.inj h).1), angS, ite_eq_right hno]
    refine sum_congr rfl (fun i _ => ?_)
    rw [ite_eq_left ((q2 i).mpr ⟨he i, h2 i⟩)]
    refine ang_C hT (by omega) (fun l => ?_)
    have := he l; have := h2 l
    exact_mod_cast castR (c := 2) (by rw [g0]; omega)

/-! ### The deficit in space -/

/-- **The deficit at a corner point**: 2π less the number of cones at the point times the sum in one cone, for a build whose
cones all have the same angle sums `val`. -/
theorem deficit_cand (hB : IsBuild B k) (hnd : B.Nodup) {n : ℕ} (val : P3 → ℝ) (hS : ∀ T ∈ B, ∀ q ∈ patsL, angS T q = val q)
    (hinv : ∀ T ∈ B, ∀ q ∈ patsL, ∀ T' ∈ around B T q, ∀ σ : Equiv.Perm (Fin 3), (∀ i, g3 q i ≠ 0 → g3 T' (σ i) = g3 T i) →
      val (act σ q) = val q) {T : Tet} (hT : T ∈ B) {p : P3} (hp : isC n p) :
    deficit B n (L T (toR p)) = 2 * π - ((around B T (pat p)).length : ℝ) * val (pat p) := by
  classical
  have hq := List.mem_toFinset.mp (pat_mem hp)
  rw [deficit, sum_filter]
  congr 1
  have e1 : ∑ K ∈ sCells B n, (if L T (toR p) ∈ K then angAt K (L T (toR p)) else 0) =
      ∑ x ∈ B.toFinset ×ˢ idx n, (if L T (toR p) ∈ cellS n x.1 x.2 then angAt (cellS n x.1 x.2) (L T (toR p)) else 0) := by
    unfold sCells
    exact sum_image (fun x hx y hy h => cellS_inj hB n (mem_coe.mpr hx) (mem_coe.mpr hy) h)
  refine (sum_congr rfl (fun K _ => by congr)).trans (e1.trans ?_)
  rw [sum_product]
  have e2 : ∀ T' ∈ B.toFinset, ∑ x ∈ idx n, (if L T (toR p) ∈ cellS n T' x then angAt (cellS n T' x) (L T (toR p)) else 0) =
      if T' ∈ (around B T (pat p)).toFinset then val (pat p) else 0 := by
    intro T' hT'
    have hT' := List.mem_toFinset.mp hT'
    split_ifs with h
    · rw [List.mem_toFinset] at h
      obtain ⟨σ, e, hσ⟩ := move hB hT h
      have hd := build_det hB hT'
      have hp' := isC_act σ hp
      have hq' := List.mem_toFinset.mp (pat_mem hp')
      rw [← hinv T hT _ hq T' h σ (fun i hi => hσ i (pat_ne.mp hi)), ← pat_act, ← hS T' hT' _ hq', ← cells_sum hd hp', sum_filter, e]
      refine sum_congr rfl (fun x _ => ?_)
      have : L T (toR p) ∈ cellS n T' x ↔ cellIn n x.1 x.2.1 x.2.2 (toR (act σ p)) := by
        rw [← e]
        exact ⟨fun ⟨a, ha, h⟩ => L_inj hd h ▸ ha, fun h => ⟨_, h, rfl⟩⟩
      simp only [this]
    · refine sum_eq_zero (fun x _ => ite_eq_right ?_)
      rintro ⟨a, ha, e⟩
      exact h (List.mem_toFinset.mpr (around_of hB hT hT' (bx_nonneg (cell_bx ha)) e).1)
  rw [sum_congr rfl e2, ← sum_filter]
  have e3 : B.toFinset.filter (fun T' => T' ∈ (around B T (pat p)).toFinset) = (around B T (pat p)).toFinset := by
    ext T'
    simp only [mem_filter, List.mem_toFinset, and_iff_right_iff_imp]
    exact fun h => (mem_around.mp h).1
  rw [e3, sum_const, List.toFinset_card_of_nodup (by unfold around; exact hnd.filter _), nsmul_eq_mul]

end HeptaCells

#print axioms HeptaCells.sCells_cover
#print axioms HeptaCells.ocell_cell
#print axioms HeptaCells.cells_sum
#print axioms HeptaCells.deficit_cand
