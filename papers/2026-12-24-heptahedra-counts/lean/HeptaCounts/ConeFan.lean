/-
# The cones of the five solids fit together round O

Heptahedra counts paper, Sections 2 and 7. 1 January 2027. With Claude (Anthropic).

The cone of a centre tetrahedron (O; T₁, T₂, T₃) is the set of the points a₁T₁ + a₂T₂ + a₃T₃, aᵢ ≥ 0. `fanOK` is a finite
exact certificate over ℤ[φ]: for each cone a linear form takes the weight wᵢ on Tᵢ and less than the weight of V on every
other ray V. From it (`fan_supp`, `fan_match`): a point that lies in two cones has the same coordinates on their common
rays and zero on all others, so two cones meet exactly in their common face. The weights are 1 for the tetrahedron,
octahedron and icosahedron, and a little less at the face centres of the cube (3 : 4) and the dodecahedron (9 : 10).
`sphereOK`: N = 2k cones, 3k walls, k + 2 rays; `closedOK`: across each wall lies exactly one other cone. All checked
by the kernel for the five lists of body pieces of the angle entry. `face_lemma`: a hull meets a supporting plane in the
hull of the corners on it.
-/
import HeptaAngles.Checks
import HeptaCounts.Cells
open Finset HeptaAngles

namespace HeptaCells

/-! ### Triples, permutations of the three coordinates -/

abbrev R3 := ℝ × ℝ × ℝ

/-- the i-th entry of a triple -/
def g3 {α : Type*} (p : α × α × α) (i : Fin 3) : α := ![p.1, p.2.1, p.2.2] i
def mk3 {α : Type*} (f : Fin 3 → α) : α × α × α := (f 0, f 1, f 2)
/-- a permutation of the three coordinates -/
def act {α : Type*} (π : Equiv.Perm (Fin 3)) (p : α × α × α) : α × α × α := mk3 (fun i => g3 p (π.symm i))

@[simp] theorem g3_0 {α : Type*} (p : α × α × α) : g3 p 0 = p.1 := rfl
@[simp] theorem g3_1 {α : Type*} (p : α × α × α) : g3 p 1 = p.2.1 := rfl
@[simp] theorem g3_2 {α : Type*} (p : α × α × α) : g3 p 2 = p.2.2 := rfl
@[simp] theorem g3_mk3 {α : Type*} (f : Fin 3 → α) (i : Fin 3) : g3 (mk3 f) i = f i := by fin_cases i <;> rfl
theorem g3_ext {α : Type*} {p q : α × α × α} (h : ∀ i, g3 p i = g3 q i) : p = q :=
  Prod.ext (h 0) (Prod.ext (h 1) (h 2))
theorem g3_act {α : Type*} (π : Equiv.Perm (Fin 3)) (p : α × α × α) (i : Fin 3) :
    g3 (act π p) i = g3 p (π.symm i) := by simp [act]
theorem act_symm {α : Type*} (π : Equiv.Perm (Fin 3)) (p : α × α × α) : act π.symm (act π p) = p :=
  g3_ext (fun i => by simp [g3_act])
theorem act_inj {α : Type*} (π : Equiv.Perm (Fin 3)) : Function.Injective (act (α := α) π) :=
  fun p q h => by rw [← act_symm π p, h, act_symm]

/-! ### The cone of a centre tetrahedron, in space -/

/-- the real point of a vector over ℤ[φ] -/
noncomputable def evV (V : ZV) : R3 := (ev V.1, ev V.2.1, ev V.2.2)
def toR (p : P3) : R3 := ((p.1 : ℝ), (p.2.1 : ℝ), (p.2.2 : ℝ))
/-- the frame of the cone of T: (a₁, a₂, a₃) ↦ a₁T₁ + a₂T₂ + a₃T₃ -/
noncomputable def L (T : Tet) : R3 →ₗ[ℝ] R3 where
  toFun a := a.1 • evV T.1 + a.2.1 • evV T.2.1 + a.2.2 • evV T.2.2
  map_add' a b := by ext <;> simp <;> ring
  map_smul' c a := by ext <;> simp <;> ring

theorem L_apply (T : Tet) (a : R3) : L T a = ∑ i, g3 a i • evV (g3 T i) := by
  simp [L, Fin.sum_univ_three]

theorem evV_lin (T : Tet) (p : P3) : evV (lin T p.1 p.2.1 p.2.2) = L T (toR p) := by
  ext <;> simp [evV, lin, L, toR, zvAdd, zvZsmul]

theorem evV_inj : Function.Injective evV := by
  intro u v h
  simp only [evV, Prod.mk.injEq] at h
  exact Prod.ext (ev_injective h.1) (Prod.ext (ev_injective h.2.1) (ev_injective h.2.2))

def det (T : Tet) : ZP := zvDot T.1 (zvCross T.2.1 T.2.2)
/-- the covector with the values w₁, w₂, w₃ (times the determinant) on T₁, T₂, T₃ -/
def cov (w : ℤ × ℤ × ℤ) (T : Tet) : ZV :=
  zvAdd (zvAdd (zvZsmul w.1 (zvCross T.2.1 T.2.2)) (zvZsmul w.2.1 (zvCross T.2.2 T.1))) (zvZsmul w.2.2 (zvCross T.1 T.2.1))

def rayOK (w : ℤ × ℤ × ℤ) (T : Tet) (v : ZV × ℤ) : Prop := (∃ i, v.1 = g3 T i ∧ v.2 = g3 w i) ∨
  zpLt (zpMul (det T) (zvDot (cov w T) v.1)) (zpZsmul v.2 (zpMul (det T) (det T))) = true
instance (w : ℤ × ℤ × ℤ) (T : Tet) (v : ZV × ℤ) : Decidable (rayOK w T v) := by unfold rayOK; infer_instance
def coneOK (w : ℤ × ℤ × ℤ) (Ry : List (ZV × ℤ)) (T : Tet) : Prop :=
  det T ≠ (0, 0) ∧ (∀ i j, g3 T i = g3 T j → i = j) ∧ ∀ v ∈ Ry, rayOK w T v
instance (w : ℤ × ℤ × ℤ) (Ry : List (ZV × ℤ)) (T : Tet) : Decidable (coneOK w Ry T) := by unfold coneOK; infer_instance

/-- The exact certificate that the cones of the list B fit together round O: each T has three distinct independent
rays; for each T a linear form takes the value wᵢ on Tᵢ and a value below the weight of V on every other ray V
(a convex surface through the weighted rays, one plane for each cone). -/
def fanOK (B : List Tet) (w : ℤ × ℤ × ℤ) (Ry : List (ZV × ℤ)) : Prop :=
  (∀ T ∈ B, ∀ i, (g3 T i, g3 w i) ∈ Ry) ∧ (∀ T ∈ B, coneOK w Ry T)
instance (B : List Tet) (w : ℤ × ℤ × ℤ) (Ry : List (ZV × ℤ)) : Decidable (fanOK B w Ry) := by
  unfold fanOK; infer_instance

theorem ev_det (T : Tet) : ev (det T) = ev T.1.1 * (ev T.2.1.2.1 * ev T.2.2.2.2 - ev T.2.1.2.2 * ev T.2.2.2.1)
    + ev T.1.2.1 * (ev T.2.1.2.2 * ev T.2.2.1 - ev T.2.1.1 * ev T.2.2.2.2)
    + ev T.1.2.2 * (ev T.2.1.1 * ev T.2.2.2.1 - ev T.2.1.2.1 * ev T.2.2.1) := by
  simp only [det, zvDot, zvCross, ev_add, ev_mul, ev_sub]

theorem L_inj {T : Tet} (h : det T ≠ (0, 0)) : Function.Injective (L T) := by
  rw [injective_iff_map_eq_zero]
  rintro ⟨a, b, c⟩ h0
  have hd : ev (det T) ≠ 0 := fun h' => h ((ev_eq_zero_iff _).mp h')
  have hD := ev_det T
  simp only [L, LinearMap.coe_mk, AddHom.coe_mk, evV, Prod.smul_mk, Prod.mk_add_mk, smul_eq_mul, Prod.mk_eq_zero] at h0
  obtain ⟨h1, h2, h3⟩ := h0
  generalize ev T.1.1 = x1 at *; generalize ev T.1.2.1 = x2 at *; generalize ev T.1.2.2 = x3 at *
  generalize ev T.2.1.1 = y1 at *; generalize ev T.2.1.2.1 = y2 at *; generalize ev T.2.1.2.2 = y3 at *
  generalize ev T.2.2.1 = z1 at *; generalize ev T.2.2.2.1 = z2 at *; generalize ev T.2.2.2.2 = z3 at *
  have ha : a * ev (det T) = 0 := by
    rw [hD]; linear_combination (y2 * z3 - y3 * z2) * h1 + (y3 * z1 - y1 * z3) * h2 + (y1 * z2 - y2 * z1) * h3
  have hb : b * ev (det T) = 0 := by
    rw [hD]; linear_combination (z2 * x3 - z3 * x2) * h1 + (z3 * x1 - z1 * x3) * h2 + (z1 * x2 - z2 * x1) * h3
  have hc : c * ev (det T) = 0 := by
    rw [hD]; linear_combination (x2 * y3 - x3 * y2) * h1 + (x3 * y1 - x1 * y3) * h2 + (x1 * y2 - x2 * y1) * h3
  simp only [mul_eq_zero, hd, or_false] at ha hb hc
  simp [ha, hb, hc]

/-- the linear form of the certificate, times the determinant -/
noncomputable def lf (w : ℤ × ℤ × ℤ) (T : Tet) (x : R3) : ℝ :=
  ev (det T) * (ev (cov w T).1 * x.1 + ev (cov w T).2.1 * x.2.1 + ev (cov w T).2.2 * x.2.2)

theorem lf_self (w : ℤ × ℤ × ℤ) (T : Tet) (i : Fin 3) : lf w T (evV (g3 T i)) = ((g3 w i : ℤ) : ℝ) * ev (det T) ^ 2 := by
  have h : ev (cov w T).1 * (evV (g3 T i)).1 + ev (cov w T).2.1 * (evV (g3 T i)).2.1
      + ev (cov w T).2.2 * (evV (g3 T i)).2.2 = ((g3 w i : ℤ) : ℝ) * ev (det T) := by
    fin_cases i <;>
      simp [cov, det, evV, zvDot, zvCross, zvAdd, zvZsmul, ev_add, ev_mul, ev_sub, ev_zsmul, g3] <;> ring
  rw [lf, h]; ring

theorem lf_L (w : ℤ × ℤ × ℤ) (T T' : Tet) (b : R3) : lf w T (L T' b) = ∑ j, g3 b j * lf w T (evV (g3 T' j)) := by
  simp [lf, L, Fin.sum_univ_three]; ring

theorem fan_supp_aux {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) (j : Fin 3) : lf w T (evV (g3 T' j)) ≤ ((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2 ∧
      (lf w T (evV (g3 T' j)) = ((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2 → ∃ i, g3 T' j = g3 T i) := by
  rcases (hB.2 T hT).2.2 _ (hB.1 T' hT' j) with ⟨i, h1, h2⟩ | h
  · simp only at h1 h2
    exact ⟨by rw [h1, lf_self, h2], fun _ => ⟨i, h1⟩⟩
  · rw [zpLt_iff] at h
    have h' : lf w T (evV (g3 T' j)) < ((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2 := by
      simp only [ev_mul, ev_zsmul, zvDot, ev_add] at h
      simp only [lf, evV]; rw [pow_two]; exact h
    exact ⟨h'.le, fun he => absurd he h'.ne⟩

theorem det_sq_pos {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T : Tet} (hT : T ∈ B) :
    0 < ev (det T) ^ 2 := by
  have : ev (det T) ≠ 0 := fun h' => (hB.2 T hT).1 ((ev_eq_zero_iff _).mp h')
  positivity

theorem fan_le {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) {a b : R3} (hb : ∀ i, 0 ≤ g3 b i) (h : L T a = L T' b) :
    ∑ i, g3 a i * ((g3 w i : ℤ) : ℝ) ≤ ∑ i, g3 b i * ((g3 w i : ℤ) : ℝ) := by
  have h1 := congrArg (lf w T) h
  rw [lf_L, lf_L] at h1
  simp only [lf_self] at h1
  have h2 : ∑ j, g3 b j * lf w T (evV (g3 T' j)) ≤ ∑ j, g3 b j * (((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2) :=
    Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_left (fan_supp_aux hB hT hT' j).1 (hb j))
  rw [← h1] at h2
  simp only [← mul_assoc, ← Finset.sum_mul] at h2
  exact le_of_mul_le_mul_right h2 (det_sq_pos hB hT)

/-- a point of two cones has nonzero coordinates only on common rays -/
theorem fan_supp {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) {a b : R3} (ha : ∀ i, 0 ≤ g3 a i) (hb : ∀ i, 0 ≤ g3 b i) (h : L T a = L T' b) :
    ∀ j, g3 b j ≠ 0 → ∃ i, g3 T' j = g3 T i := by
  have e := le_antisymm (fan_le hB hT hT' hb h) (fan_le hB hT' hT ha h.symm)
  have h1 := congrArg (lf w T) h
  rw [lf_L, lf_L] at h1
  simp only [lf_self] at h1
  have h3 : ∑ j, g3 b j * (((g3 w j : ℤ) : ℝ) * ev (det T) ^ 2 - lf w T (evV (g3 T' j))) = 0 := by
    simp only [mul_sub, Finset.sum_sub_distrib]
    rw [← h1]
    simp only [← mul_assoc, ← Finset.sum_mul]
    rw [e]; ring
  rw [Finset.sum_eq_zero_iff_of_nonneg
    (fun j _ => mul_nonneg (hb j) (sub_nonneg.mpr (fan_supp_aux hB hT hT' j).1))] at h3
  intro j hj
  have := h3 j (mem_univ j)
  rcases mul_eq_zero.mp this with h4 | h4
  · exact absurd h4 hj
  · exact (fan_supp_aux hB hT hT' j).2 (by linarith)

/-! ### Two cones with common rays: the matching permutation -/

theorem match_opt : ∀ r : Fin 3 → Option (Fin 3), (∀ j j' i, r j = some i → r j' = some i → j = j') →
    ∃ π : Equiv.Perm (Fin 3), ∀ j i, r j = some i → π j = i := by decide +kernel

theorem match_perm {T T' : Tet} (hT' : ∀ i j, g3 T' i = g3 T' j → i = j) :
    ∃ π : Equiv.Perm (Fin 3), ∀ j, (∃ i, g3 T' j = g3 T i) → g3 T (π j) = g3 T' j := by
  classical
  obtain ⟨π, h⟩ := match_opt (fun j => if h : ∃ i, g3 T' j = g3 T i then some h.choose else none) (by
    intro j j' i h1 h2
    split_ifs at h1 h2 with a b
    simp only [Option.some.injEq] at h1 h2
    exact hT' _ _ (by rw [a.choose_spec, b.choose_spec, h1, h2]))
  refine ⟨π, fun j hj => ?_⟩
  rw [h j hj.choose (by simp [hj])]
  exact hj.choose_spec.symm

theorem L_act {T T' : Tet} {π : Equiv.Perm (Fin 3)} {b : R3} (h : ∀ j, g3 b j ≠ 0 → g3 T (π j) = g3 T' j) :
    L T (act π b) = L T' b := by
  rw [L_apply, L_apply, ← Equiv.sum_comp π]
  refine Finset.sum_congr rfl (fun j _ => ?_)
  rw [g3_act, Equiv.symm_apply_apply]
  by_cases hj : g3 b j = 0
  · simp [hj]
  · rw [h j hj]

/-- **Two cones meet only in their common face**: if a point lies in the cones of T and T', its coordinates are the same
ones, matched by the common rays. -/
theorem fan_match {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) {π : Equiv.Perm (Fin 3)} (hπ : ∀ j, (∃ i, g3 T' j = g3 T i) → g3 T (π j) = g3 T' j)
    {a b : R3} (ha : ∀ i, 0 ≤ g3 a i) (hb : ∀ i, 0 ≤ g3 b i) (h : L T a = L T' b) : a = act π b :=
  L_inj (hB.2 T hT).1 (by rw [h, L_act (fun j hj => hπ j (fan_supp hB hT hT' ha hb h j hj))])

/-! ### Convex hulls of corner sets -/

/-- the convex polygon (segment, point, solid) with the given corners, in the frame of a cone -/
def hull (s : Finset P3) : Set R3 := convexHull ℝ (toR '' (s : Set P3))
/-- the same in space: the convex hull of the corners (1/3)(t₁T₁ + t₂T₂ + t₃T₃), here three times as large -/
def poly (T : Tet) (s : Finset P3) : Set R3 := convexHull ℝ ((fun p : P3 => evV (lin T p.1 p.2.1 p.2.2)) '' (s : Set P3))

theorem poly_eq (T : Tet) (s : Finset P3) : poly T s = L T '' hull s := by
  rw [poly, hull, LinearMap.image_convexHull, Set.image_image]
  simp only [evV_lin]

theorem toR_inj : Function.Injective toR := by
  rintro ⟨a, b, c⟩ ⟨a', b', c'⟩ h
  simpa [toR] using h

theorem hull_nonneg {s : Finset P3} {x : R3} (hx : x ∈ hull s) : ∀ i, 0 ≤ g3 x i := by
  have hc : Convex ℝ {x : R3 | ∀ i, 0 ≤ g3 x i} := by
    intro x hx y hy a b ha hb _ i
    have h1 := hx i; have h2 := hy i
    have : g3 (a • x + b • y) i = a * g3 x i + b * g3 y i := by fin_cases i <;> simp [g3]
    rw [this]; positivity
  refine convexHull_min ?_ hc hx
  rintro _ ⟨p, -, rfl⟩ i
  fin_cases i <;> simp [toR, g3]

theorem hull_act (π : Equiv.Perm (Fin 3)) (s : Finset P3) : hull (s.image (act π)) = act π '' hull s := by
  let A : R3 →ₗ[ℝ] R3 :=
    { toFun := act π
      map_add' := fun x y => g3_ext (fun i => by
        rw [g3_act]; have : ∀ (u v : R3) j, g3 (u + v) j = g3 u j + g3 v j := by
          intro u v j; fin_cases j <;> simp [g3]
        rw [this, this, g3_act, g3_act])
      map_smul' := fun c x => g3_ext (fun i => by
        rw [g3_act]; have : ∀ (u : R3) j, g3 (c • u) j = c * g3 u j := by
          intro u j; fin_cases j <;> simp [g3]
        simp only [RingHom.id_apply]
        rw [this, this, g3_act]) }
  have h := A.image_convexHull (toR '' (s : Set P3))
  change act π '' _ = _ at h
  rw [hull, hull, h]
  congr 1
  ext x; simp only [coe_image, Set.mem_image, exists_exists_and_eq_and]
  constructor
  · rintro ⟨p, hp, rfl⟩; exact ⟨p, hp, g3_ext (fun i => by change g3 (act π _) i = _; rw [g3_act]; fin_cases i <;> simp [toR, act, mk3] <;> (generalize π.symm _ = j; fin_cases j <;> rfl))⟩
  · rintro ⟨p, hp, rfl⟩; exact ⟨p, hp, g3_ext (fun i => by change _ = g3 (act π _) i; rw [g3_act]; fin_cases i <;> simp [toR, act, mk3] <;> (generalize π.symm _ = j; fin_cases j <;> rfl))⟩

/-- a linear form with whole coefficients -/
def dz (h : ℤ × ℤ × ℤ) (p : P3) : ℤ := h.1 * p.1 + h.2.1 * p.2.1 + h.2.2 * p.2.2
def dr (h : ℤ × ℤ × ℤ) : R3 →ₗ[ℝ] ℝ where
  toFun x := h.1 * x.1 + h.2.1 * x.2.1 + h.2.2 * x.2.2
  map_add' x y := by simp; ring
  map_smul' c x := by simp; ring
theorem dr_toR (h : ℤ × ℤ × ℤ) (p : P3) : dr h (toR p) = (dz h p : ℝ) := by simp [dr, dz, toR]

/-- the part of a hull on a supporting plane is the hull of the corners on that plane -/
theorem face_lemma {s : Set R3} (h : R3 →ₗ[ℝ] ℝ) {v : ℝ} (hs : ∀ p ∈ s, h p ≤ v) {x : R3}
    (hx : x ∈ convexHull ℝ s) (hv : h x = v) : x ∈ convexHull ℝ {p ∈ s | h p = v} := by
  rw [_root_.convexHull_eq] at hx
  obtain ⟨ι, t, w, z, hw, h1, hz, rfl⟩ := hx
  rw [Finset.centerMass_eq_of_sum_1 _ _ h1] at hv ⊢
  have h0 : ∑ i ∈ t, w i * (v - h (z i)) = 0 := by
    simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, h1]
    rw [map_sum] at hv; simp only [map_smul, smul_eq_mul] at hv; rw [hv]; ring
  rw [Finset.sum_eq_zero_iff_of_nonneg (fun i hi => mul_nonneg (hw i hi) (sub_nonneg.mpr (hs _ (hz i hi))))] at h0
  have e : ∑ i ∈ t, w i • z i = ∑ i ∈ t with w i ≠ 0, w i • z i := by
    rw [Finset.sum_filter_of_ne]; intro i _ hi h'; exact hi (by rw [h', zero_smul])
  have e1 : ∑ i ∈ t with w i ≠ 0, w i = 1 := by rw [Finset.sum_filter_ne_zero, h1]
  rw [e]
  refine (convex_convexHull ℝ _).sum_mem (fun i hi => hw i (mem_filter.mp hi).1) e1 (fun i hi => ?_)
  obtain ⟨hi, hi'⟩ := mem_filter.mp hi
  refine subset_convexHull ℝ _ ⟨hz i hi, ?_⟩
  rcases mul_eq_zero.mp (h0 i hi) with h2 | h2
  · exact absurd h2 hi'
  · linarith


/-! ### The five solids: the exact certificates -/

/-- the weighted rays of a solid -/
def raysOf (B : List Tet) (w : ℤ × ℤ × ℤ) : List (ZV × ℤ) :=
  (B.flatMap (fun T => [(T.1, w.1), (T.2.1, w.2.1), (T.2.2, w.2.2)])).dedup

set_option synthInstance.maxHeartbeats 400000
theorem fan_tet : fanOK tetBody (1, 1, 1) (raysOf tetBody (1, 1, 1)) := by decide +kernel
theorem fan_oct : fanOK octBody (1, 1, 1) (raysOf octBody (1, 1, 1)) := by decide +kernel
theorem fan_cube : fanOK cubeBody (3, 4, 4) (raysOf cubeBody (3, 4, 4)) := by decide +kernel
theorem fan_ico : fanOK icoBody (1, 1, 1) (raysOf icoBody (1, 1, 1)) := by decide +kernel

theorem fan_dod : fanOK dodBody (9, 10, 10) (raysOf dodBody (9, 10, 10)) := by decide +kernel

/-! ### The cones as a triangulated sphere: rays, walls and cones counted -/

def decZV : DecidableEq ZV := inferInstance
instance : DecidableEq Tet := @instDecidableEqProd _ _ decZV (@instDecidableEqProd _ _ decZV decZV)

/-- the three rays of a cone -/
def vset (T : Tet) : Finset ZV := univ.image (g3 T)
/-- all faces of the cones, each given by its rays: O (no ray), the rays, the walls (two rays), the cones -/
def cplx (B : List Tet) : Finset (Finset ZV) := B.toFinset.biUnion (fun T => (vset T).powerset)

/-- N = 2k cones, 3k walls, k + 2 rays; two different cones have different rays -/
def sphereOK (B : List Tet) (k : ℕ) : Prop :=
  B.toFinset.card = 2 * k ∧
  (∀ j : Fin 4, ((cplx B).filter (fun σ => σ.card = (j : ℕ))).card = (![1, k + 2, 3 * k, 2 * k] : Fin 4 → ℕ) j)
instance (B : List Tet) (k : ℕ) : Decidable (sphereOK B k) := by unfold sphereOK; infer_instance

theorem sphere_tet : sphereOK tetBody 2 := by decide +kernel
theorem sphere_oct : sphereOK octBody 4 := by decide +kernel
theorem sphere_cube : sphereOK cubeBody 12 := by decide +kernel
theorem sphere_ico : sphereOK icoBody 10 := by decide +kernel
theorem sphere_dod : sphereOK dodBody 30 := by decide +kernel

/-- the cones across the wall of T opposite its i-th ray -/
def nbrs (B : List Tet) (T : Tet) (i : Fin 3) : List Tet :=
  B.filter (fun T' => T' ≠ T ∧ ∀ j, j ≠ i → ∃ j', g3 T j = g3 T' j')
def closedOK (B : List Tet) : Prop :=
  (∀ T ∈ B, ∀ i, (nbrs B T i).length = 1) ∧ ∀ T ∈ B, ∀ T' ∈ B, (∀ i, ∃ j, g3 T i = g3 T' j) → T = T'
instance (B : List Tet) : Decidable (closedOK B) := by unfold closedOK; infer_instance

theorem closed_tet : closedOK tetBody := by decide +kernel
theorem closed_oct : closedOK octBody := by decide +kernel
theorem closed_cube : closedOK cubeBody := by decide +kernel
theorem closed_ico : closedOK icoBody := by decide +kernel
theorem closed_dod : closedOK dodBody := by decide +kernel

end HeptaCells
