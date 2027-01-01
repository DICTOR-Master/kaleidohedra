/-
# Theorem 6, the columns "spikes" and "pits", for the five builds

Heptahedra counts paper, Theorem 6. 1 January 2027. With Claude (Anthropic).
Definitions and method: `SurfaceAngles`, `SurfaceSigns`. Here the exact dot products of the five solids, the bounds on their
angles, and the counts.
-/
import HeptaCounts.SurfaceSigns
open Finset HeptaAngles
open scoped Real

namespace HeptaCells

/-- the coefficients (π, α, β)/60 for three equal directions: tip β, other corners (π − β)/2, hexagon 2π/3 -/
def oR : Fin 3 → Z3 := fun _ => (0, 0, 60)
def bR : Fin 3 → Fin 3 → Z3 := fun _ _ => (30, 0, -30)
def hR : Fin 3 → Z3 := fun _ => (40, 0, 0)
/-- the same for a face centre and two corners, hexagon angle t π/60 at the edge through the face centre -/
def oI : Fin 3 → Z3 := ![(0, 0, 60), (0, 60, 0), (0, 60, 0)]
def bI : Fin 3 → Fin 3 → Z3 := ![![0, (30, 0, 0), (30, 0, 0)], ![(30, -60, 0), 0, (30, 0, -30)], ![(30, -60, 0), (30, 0, -30), 0]]
def hI (t : ℤ) : Fin 3 → Z3 := ![(2 * t, 0, 0), (60 - t, 0, 0), (60 - t, 0, 0)]

theorem reg_val {T : Tet} {d e : ZP} (hd : 0 < ev d) (hde : ev e < ev d)
    (h : ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then d else e) (α : ℝ) :
    (∀ i, oA T i = val3 α (Real.arccos (ev e / ev d)) (oR i)) ∧
    (∀ i k, i ≠ k → bA T i k = val3 α (Real.arccos (ev e / ev d)) (bR i k)) ∧
    ∀ i j k, i ≠ j → k ≠ i → k ≠ j → hA T i j k = val3 α (Real.arccos (ev e / ev d)) (hR i) := by
  obtain ⟨h1, h2, h3⟩ := ang_reg (T := T) hd hde (fun i j => by rw [ray_dot, h, apply_ite ev])
  refine ⟨fun i => ?_, fun i k hik => ?_, fun i j k a b c => ?_⟩
  · rw [h1]; simp [val3, oR]
  · rw [h2 i k hik]; simp [val3, bR]; ring
  · rw [h3 i j k a b c]; simp [val3, hR]; ring

theorem iso_val {T : Tet} {p r s : ZP} {t : ℤ} (hp : 0 < ev p) (hpr : ev p < ev r)
    (h : ∀ i j, zvDot (g3 T i) (g3 T j) = if i = 0 ∨ j = 0 then p else if i = j then r else s) (h0 : 0 ≤ t) (h1 : t ≤ 30)
    (hθ : (ev p - ev s) / (ev r - ev p) = Real.cos (2 * t * π / 60)) :
    (∀ i, oA T i = val3 (Real.arccos √(ev p / ev r)) (Real.arccos (ev s / ev r)) (oI i)) ∧
    (∀ i k, i ≠ k → bA T i k = val3 (Real.arccos √(ev p / ev r)) (Real.arccos (ev s / ev r)) (bI i k)) ∧
    ∀ i j k, i ≠ j → k ≠ i → k ≠ j → hA T i j k = val3 (Real.arccos √(ev p / ev r)) (Real.arccos (ev s / ev r)) (hI t i) := by
  have h0' : (0 : ℝ) ≤ t := by exact_mod_cast h0
  have h1' : (t : ℝ) ≤ 30 := by exact_mod_cast h1
  have hpi := Real.pi_pos
  obtain ⟨⟨a0, a1, a2⟩, ⟨b1, b2, b3, b4, b5, b6⟩, ⟨c1, c2⟩, c3, c4, c5, c6⟩ := ang_iso (T := T) hp hpr
    (fun i j => by rw [ray_dot, h, apply_ite ev, apply_ite ev]) (by positivity) (by nlinarith) hθ
  refine ⟨fun i => ?_, fun i k hik => ?_, fun i j k a b c => ?_⟩
  · fin_cases i
    · exact a0.trans (by simp [val3, oI])
    · exact a1.trans (by simp [val3, oI])
    · exact a2.trans (by simp [val3, oI])
  · fin_cases i <;> fin_cases k <;> simp at hik
    · exact b1.trans (by simp [val3, bI]; ring)
    · exact b2.trans (by simp [val3, bI]; ring)
    · exact b3.trans (by simp [val3, bI]; ring)
    · exact b5.trans (by simp [val3, bI]; ring)
    · exact b4.trans (by simp [val3, bI]; ring)
    · exact b6.trans (by simp [val3, bI]; ring)
  · fin_cases i <;> fin_cases j <;> simp at a <;> fin_cases k <;> simp at b c
    · exact c1.trans (by simp [val3, hI])
    · exact c2.trans (by simp [val3, hI])
    · exact c3.trans (by simp [val3, hI]; ring)
    · exact c4.trans (by simp [val3, hI]; ring)
    · exact c5.trans (by simp [val3, hI]; ring)
    · exact c6.trans (by simp [val3, hI]; ring)

/-! ### Exact dot products -/
theorem dot_tet : ∀ T ∈ tetBody, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then (3, 0) else (-1, 0) := by decide +kernel
theorem dot_oct : ∀ T ∈ octBody, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then (1, 0) else (0, 0) := by decide +kernel
theorem dot_ico : ∀ T ∈ icoBody, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then (2, 1) else (0, 1) := by decide +kernel
theorem dot_cube : ∀ T ∈ cubeBody, ∀ i j, zvDot (g3 T i) (g3 T j) =
    if i = 0 ∨ j = 0 then (16, 0) else if i = j then (48, 0) else (16, 0) := by decide +kernel
theorem dot_dod : ∀ T ∈ dodBody, ∀ i j, zvDot (g3 T i) (g3 T j) =
    if i = 0 ∨ j = 0 then (15, 20) else if i = j then (75, 0) else (-25, 50) := by decide +kernel

/-! ### Bounds on the angles -/
theorem acos_lt {x θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ ≤ π) (hx : x ≤ 1) (h : Real.cos θ < x) : Real.arccos x < θ := by
  rw [← Real.arccos_cos h0 h1]; exact Real.arccos_lt_arccos (Real.neg_one_le_cos _) h hx
theorem lt_acos {x θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ ≤ π) (hx : -1 ≤ x) (h : x < Real.cos θ) : θ < Real.arccos x := by
  rw [← Real.arccos_cos h0 h1]; exact Real.arccos_lt_arccos hx h (Real.cos_le_one _)
theorem cos72 : Real.cos (2 * π / 5) = (Real.goldenRatio - 1) / 2 := by
  have h2 := Real.goldenRatio_sq
  rw [show 2 * π / 5 = 2 * (π / 5) by ring, Real.cos_two_mul, Real.cos_pi_div_five, show (1 + √5) / 4 = Real.goldenRatio / 2 by
    rw [Real.goldenRatio]; ring]
  nlinarith
theorem phi_lo : (1.6 : ℝ) < Real.goldenRatio := by
  have h2 := Real.goldenRatio_sq; have := Real.goldenRatio_pos; nlinarith
theorem phi_hi : Real.goldenRatio < 1.7 := by
  have h2 := Real.goldenRatio_sq; have := Real.goldenRatio_pos; nlinarith

/-- tetrahedron: 90° < β < 120° -/
theorem bd_tet : π / 2 < Real.arccos (ev (-1, 0) / ev (3, 0)) ∧ Real.arccos (ev (-1, 0) / ev (3, 0)) < 2 * π / 3 := by
  have hpi := Real.pi_pos
  have e : ev (-1, 0) / ev (3, 0) = -1 / 3 := by simp [ev]
  rw [e]
  refine ⟨lt_acos (by positivity) (by linarith) (by norm_num) (by rw [Real.cos_pi_div_two]; norm_num), acos_lt (by positivity) (by linarith) (by norm_num) ?_⟩
  rw [show 2 * π / 3 = π - π / 3 by ring, Real.cos_pi_sub, Real.cos_pi_div_three]; norm_num
/-- octahedron: β = 90° -/
theorem bd_oct : Real.arccos (ev (0, 0) / ev (1, 0)) = π / 2 := by simp [ev]
/-- icosahedron: 60° < β < 72° -/
theorem bd_ico : π / 3 < Real.arccos (ev (0, 1) / ev (2, 1)) ∧ Real.arccos (ev (0, 1) / ev (2, 1)) < 2 * π / 5 := by
  have hpi := Real.pi_pos
  have h2 := Real.goldenRatio_sq; have l := phi_lo; have u := phi_hi
  have e : ev (0, 1) / ev (2, 1) = Real.goldenRatio / (2 + Real.goldenRatio) := by simp [ev]
  have hpos : 0 < 2 + Real.goldenRatio := by linarith
  rw [e]
  refine ⟨lt_acos (by positivity) (by linarith) ?_ ?_, acos_lt (by positivity) (by linarith) ?_ ?_⟩
  · rw [le_div_iff₀ hpos]; linarith
  · rw [Real.cos_pi_div_three, div_lt_iff₀ hpos]; linarith
  · rw [div_le_iff₀ hpos]; linarith
  · rw [cos72, lt_div_iff₀ hpos]; nlinarith
theorem half_sqrt2 : √2 / 2 = √(1 / 2) := by
  rw [Real.sqrt_div (by norm_num), Real.sqrt_one, div_eq_div_iff (by norm_num) (by positivity)]
  rw [Real.mul_self_sqrt (by norm_num)]; norm_num
/-- cube: 45° < α < 60° and β = 180° − 2α -/
theorem bd_cube : π / 4 < Real.arccos √(ev (16, 0) / ev (48, 0)) ∧ Real.arccos √(ev (16, 0) / ev (48, 0)) < π / 3 ∧
    Real.arccos (ev (16, 0) / ev (48, 0)) = π - 2 * Real.arccos √(ev (16, 0) / ev (48, 0)) := by
  have hpi := Real.pi_pos
  have e : ev (16, 0) / ev (48, 0) = 1 / 3 := by simp [ev]; norm_num
  rw [e]
  have h0 : (0 : ℝ) ≤ √(1 / 3) := Real.sqrt_nonneg _
  have h1 : √(1 / 3 : ℝ) ≤ 1 := Real.sqrt_le_one.mpr (by norm_num)
  have a1 : π / 4 < Real.arccos √(1 / 3) := lt_acos (by positivity) (by linarith) (by linarith) (by
    rw [Real.cos_pi_div_four, half_sqrt2]; exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num))
  refine ⟨a1, acos_lt (by positivity) (by linarith) h1 (by
    rw [Real.cos_pi_div_three]; exact Real.lt_sqrt_of_sq_lt (by norm_num)), ?_⟩
  refine Real.arccos_eq_of_eq_cos ?_ (by linarith) ?_
  · have := Real.arccos_le_pi_div_two.mpr h0; linarith
  · rw [Real.cos_pi_sub, Real.cos_two_mul, Real.cos_arccos (by linarith) h1, Real.sq_sqrt (by norm_num)]; norm_num
/-- dodecahedron: 36° < α < 45°, β < 45° -/
theorem bd_dod : π / 5 < Real.arccos √(ev (15, 20) / ev (75, 0)) ∧ Real.arccos √(ev (15, 20) / ev (75, 0)) < π / 4 ∧
    Real.arccos (ev (-25, 50) / ev (75, 0)) < π / 4 := by
  have hpi := Real.pi_pos
  have h2 := Real.goldenRatio_sq; have l := phi_lo; have u := phi_hi
  have e : ev (15, 20) / ev (75, 0) = (3 + 4 * Real.goldenRatio) / 15 := by simp [ev]; ring
  have e' : ev (-25, 50) / ev (75, 0) = (2 * Real.goldenRatio - 1) / 3 := by simp [ev]; ring
  rw [e, e']
  refine ⟨lt_acos (by positivity) (by linarith) (by linarith [Real.sqrt_nonneg ((3 + 4 * Real.goldenRatio) / 15)]) ?_,
    acos_lt (by positivity) (by linarith) (Real.sqrt_le_one.mpr (by linarith)) ?_, acos_lt (by positivity) (by linarith) (by linarith) ?_⟩
  · rw [Real.cos_pi_div_five, show (1 + √5) / 4 = Real.goldenRatio / 2 by rw [Real.goldenRatio]; ring, Real.sqrt_lt' (by linarith)]
    nlinarith
  · rw [Real.cos_pi_div_four, half_sqrt2]; exact Real.sqrt_lt_sqrt (by norm_num) (by linarith)
  · rw [Real.cos_pi_div_four, half_sqrt2, Real.sqrt_lt' (by linarith)]; nlinarith

/-! ### Cones at a point, signs, and the deficits times 60 -/
def sgT (q : P3) : ℤ := if clq q = 1 ∨ clq q = 3 then -1 else 1
def sgO (q : P3) : ℤ := if clq q = 1 ∨ clq q = 2 then 0 else if clq q = 3 then -1 else 1
def sgI (q : P3) : ℤ := if clq q = 3 then -1 else 1
def sgD (q : P3) : ℤ := if clq q = 3 then -1 else if clq q = 4 ∧ q.1 ≠ 0 then -1 else 1
def sgC (q : P3) : ℤ := if clq q = 3 then -1 else if clq q = 4 then (if q.1 = 0 then 1 else if q.1 = 1 then 0 else -1) else 1
def rays (x y : ℕ) (q : P3) : ℕ := if clq q = 2 then (if q.1 = 0 then y else x) else if clq q = 1 ∨ clq q = 4 then 2 else 1

def dL (l : P3 → ℕ) (sg : P3 → ℤ) (o : Fin 3 → Z3) (b : Fin 3 → Fin 3 → Z3) (h : Fin 3 → Z3) : List (Z3 × ℤ) :=
  (patsL.map (fun q => ((120, 0, 0) - (l q : ℤ) • co o b h q, sg q))).dedup
theorem mem_dL (l : P3 → ℕ) (sg : P3 → ℤ) (o : Fin 3 → Z3) (b : Fin 3 → Fin 3 → Z3) (h : Fin 3 → Z3) : ∀ q ∈ patsL,
    ((120, 0, 0) - (l q : ℤ) • co o b h q, sg q) ∈ dL l sg o b h := fun q hq => List.mem_dedup.mpr (List.mem_map.mpr ⟨q, hq, rfl⟩)


/-! ### Tetrahedron -/
theorem ln_tet : ∀ T ∈ tetBody, ∀ q ∈ patsL, (around tetBody T q).length = rays 3 3 q := by decide +kernel
theorem sgn_tet {n : ℕ} {T : Tet} (hT : T ∈ tetBody) {p : P3} (hp : isC n p) :
    (0 < deficit tetBody n (L T (toR p)) ↔ sgT (pat p) = 1) ∧ (deficit tetBody n (L T (toR p)) < 0 ↔ sgT (pat p) = -1) := by
  have hv := fun T hT => reg_val (T := T) (d := (3, 0)) (e := (-1, 0)) (by simp [ev]) (by simp [ev]; norm_num) (dot_tet T hT) 0
  refine sign_cand build_tetrahedron nd_tet (fun T hT => (hv T hT).1) (fun T hT => (hv T hT).2.1) (fun T hT => (hv T hT).2.2)
    (fun _ => (3, 0)) (fun T hT i => by rw [dot_tet T hT]; simp) (by decide +kernel) _ ln_tet sgT _ (mem_dL _ _ _ _ _) ?_ hT hp
  rw [show dL (rays 3 3) sgT oR bR hR = [((120, 0, -240), -1), ((120, 0, -180), 1), ((-80, 0, 120), -1), ((-20, 0, 60), 1)] by decide +kernel]
  have hb := bd_tet
  have hpi := Real.pi_pos
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl | rfl <;> simp [val3] <;> linarith [hb.1, hb.2]

/-! ### Octahedron -/
theorem ln_oct : ∀ T ∈ octBody, ∀ q ∈ patsL, (around octBody T q).length = rays 4 4 q := by decide +kernel
theorem sgn_oct {n : ℕ} {T : Tet} (hT : T ∈ octBody) {p : P3} (hp : isC n p) :
    (0 < deficit octBody n (L T (toR p)) ↔ sgO (pat p) = 1) ∧ (deficit octBody n (L T (toR p)) < 0 ↔ sgO (pat p) = -1) := by
  have hv := fun T hT => reg_val (T := T) (d := (1, 0)) (e := (0, 0)) (by simp [ev]) (by simp [ev]) (dot_oct T hT) 0
  refine sign_cand build_octahedron nd_oct (fun T hT => (hv T hT).1) (fun T hT => (hv T hT).2.1) (fun T hT => (hv T hT).2.2)
    (fun _ => (1, 0)) (fun T hT i => by rw [dot_oct T hT]; simp) (by decide +kernel) _ ln_oct sgO _ (mem_dL _ _ _ _ _) ?_ hT hp
  rw [show dL (rays 4 4) sgO oR bR hR = [((120, 0, -180), 1), ((120, 0, -240), 0), ((-80, 0, 120), -1), ((-20, 0, 60), 1)] by decide +kernel]
  have hb := bd_oct
  have hpi := Real.pi_pos
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rw [hb]
  rcases hx with rfl | rfl | rfl | rfl <;> simp [val3] <;> linarith

/-! ### Icosahedron -/
theorem ln_ico : ∀ T ∈ icoBody, ∀ q ∈ patsL, (around icoBody T q).length = rays 5 5 q := by decide +kernel
theorem sgn_ico {n : ℕ} {T : Tet} (hT : T ∈ icoBody) {p : P3} (hp : isC n p) :
    (0 < deficit icoBody n (L T (toR p)) ↔ sgI (pat p) = 1) ∧ (deficit icoBody n (L T (toR p)) < 0 ↔ sgI (pat p) = -1) := by
  have hv := fun T hT => reg_val (T := T) (d := (2, 1)) (e := (0, 1)) (by simp [ev]; linarith [phi_lo]) (by simp [ev]) (dot_ico T hT) 0
  refine sign_cand build_icosahedron nd_ico (fun T hT => (hv T hT).1) (fun T hT => (hv T hT).2.1) (fun T hT => (hv T hT).2.2)
    (fun _ => (2, 1)) (fun T hT i => by rw [dot_ico T hT]; simp) (by decide +kernel) _ ln_ico sgI _ (mem_dL _ _ _ _ _) ?_ hT hp
  rw [show dL (rays 5 5) sgI oR bR hR = [((120, 0, -180), 1), ((120, 0, -240), 1), ((120, 0, -300), 1), ((-80, 0, 120), -1), ((-20, 0, 60), 1)] by decide +kernel]
  have hb := bd_ico
  have hpi := Real.pi_pos
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl <;> simp [val3] <;> linarith [hb.1, hb.2]

/-! ### Cube -/
theorem ln_cube : ∀ T ∈ cubeBody, ∀ q ∈ patsL, (around cubeBody T q).length = rays 4 6 q := by decide +kernel
theorem sgn_cube {n : ℕ} {T : Tet} (hT : T ∈ cubeBody) {p : P3} (hp : isC n p) :
    (0 < deficit cubeBody n (L T (toR p)) ↔ sgC (pat p) = 1) ∧ (deficit cubeBody n (L T (toR p)) < 0 ↔ sgC (pat p) = -1) := by
  have hv := fun T hT => iso_val (T := T) (p := (16, 0)) (r := (48, 0)) (s := (16, 0)) (t := 15) (by simp [ev]) (by simp [ev]; norm_num)
    (dot_cube T hT) (by norm_num) (by norm_num) (by
      rw [show 2 * ((15 : ℤ) : ℝ) * π / 60 = π / 2 by push_cast; ring, Real.cos_pi_div_two]; simp)
  refine sign_cand build_cube nd_cube (fun T hT => (hv T hT).1) (fun T hT => (hv T hT).2.1) (fun T hT => (hv T hT).2.2)
    ![(16, 0), (48, 0), (48, 0)] (fun T hT i => by rw [dot_cube T hT]; fin_cases i <;> simp) (by decide +kernel) _ ln_cube sgC _ (mem_dL _ _ _ _ _) ?_ hT hp
  rw [show dL (rays 4 6) sgC oI bI (hI 15) = [((120, -120, -60), 1), ((120, -120, -120), 1), ((120, -240, 0), 1), ((120, 0, -240), 1), ((120, -360, 0), 1),
    ((-60, 0, 0), -1), ((-90, 120, 60), -1), ((0, 0, 0), 0), ((-30, 0, 60), -1), ((-30, 120, 0), 1)] by decide +kernel]
  obtain ⟨b1, b2, b3⟩ := bd_cube
  have hpi := Real.pi_pos
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rw [b3]
  rcases hx with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [val3] <;> linarith

/-! ### The counts -/
/-- **Theorem 6, spikes, icosahedron build**, every n ≥ 0 -/
theorem spikes_icosahedron (n : ℕ) : {X | IsCorner (filled icosahedron.body n) X ∧ 0 < deficit icosahedron.body n X}.ncard = 20 * n ^ 2 + 90 * n + 72 := by
  have h := sign_count build_icosahedron nd_ico ar_ico sgI 1 n (fun d => 0 < d) (fun T hT p hp => (sgn_ico hT hp).1)
    ![20, 30, 12, 0, 60] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled icosahedron.body n) X ∧ 0 < deficit icosahedron.body n X}.ncard = 2 * (20 * n ^ 2 + 90 * n + 72) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, pits, icosahedron build**, every n ≥ 0 -/
theorem pits_icosahedron (n : ℕ) : {X | IsCorner (filled icosahedron.body n) X ∧ deficit icosahedron.body n X < 0}.ncard = 30 * n * (n + 1) := by
  have h := sign_count build_icosahedron nd_ico ar_ico sgI (-1) n (fun d => d < 0) (fun T hT p hp => (sgn_ico hT hp).2)
    ![0, 0, 0, 60, 0] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled icosahedron.body n) X ∧ deficit icosahedron.body n X < 0}.ncard = 2 * (30 * n * (n + 1)) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, spikes, cube build**, every n ≥ 0 -/
theorem spikes_cube (n : ℕ) : {X | IsCorner (filled cube.body n) X ∧ 0 < deficit cube.body n X}.ncard = 24 * n ^ 2 + 60 * n + 38 := by
  have h := sign_count build_cube nd_cube ar_cube sgC 1 n (fun d => 0 < d) (fun T hT p hp => (sgn_cube hT hp).1)
    ![24, 36, 14, 0, 24] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled cube.body n) X ∧ 0 < deficit cube.body n X}.ncard = 2 * (24 * n ^ 2 + 60 * n + 38) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, pits, cube build**, every n ≥ 0 -/
theorem pits_cube (n : ℕ) : {X | IsCorner (filled cube.body n) X ∧ deficit cube.body n X < 0}.ncard = 12 * (n + 1) * (3 * n + 2) := by
  have h := sign_count build_cube nd_cube ar_cube sgC (-1) n (fun d => d < 0) (fun T hT p hp => (sgn_cube hT hp).2)
    ![0, 0, 0, 72, 24] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled cube.body n) X ∧ deficit cube.body n X < 0}.ncard = 2 * (12 * (n + 1) * (3 * n + 2)) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, spikes, tetrahedron build**, every n ≥ 0 -/
theorem spikes_tetrahedron (n : ℕ) : {X | IsCorner (filled tetrahedron.body n) X ∧ 0 < deficit tetrahedron.body n X}.ncard = 4 * n ^ 2 + 12 * n + 16 := by
  have h := sign_count build_tetrahedron nd_tet ar_tet sgT 1 n (fun d => 0 < d) (fun T hT p hp => (sgn_tet hT hp).1)
    ![4, 0, 4, 0, 12] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled tetrahedron.body n) X ∧ 0 < deficit tetrahedron.body n X}.ncard = 2 * (4 * n ^ 2 + 12 * n + 16) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, pits, tetrahedron build**, every n ≥ 0 -/
theorem pits_tetrahedron (n : ℕ) : {X | IsCorner (filled tetrahedron.body n) X ∧ deficit tetrahedron.body n X < 0}.ncard = 6 * n * (n + 2) := by
  have h := sign_count build_tetrahedron nd_tet ar_tet sgT (-1) n (fun d => d < 0) (fun T hT p hp => (sgn_tet hT hp).2)
    ![0, 6, 0, 12, 0] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled tetrahedron.body n) X ∧ deficit tetrahedron.body n X < 0}.ncard = 2 * (6 * n * (n + 2)) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, spikes, octahedron build**, every n ≥ 0 -/
theorem spikes_octahedron (n : ℕ) : {X | IsCorner (filled octahedron.body n) X ∧ 0 < deficit octahedron.body n X}.ncard = 8 * n ^ 2 + 24 * n + 24 := by
  have h := sign_count build_octahedron nd_oct ar_oct sgO 1 n (fun d => 0 < d) (fun T hT p hp => (sgn_oct hT hp).1)
    ![8, 0, 0, 0, 24] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled octahedron.body n) X ∧ 0 < deficit octahedron.body n X}.ncard = 2 * (8 * n ^ 2 + 24 * n + 24) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, pits, octahedron build**, every n ≥ 0 -/
theorem pits_octahedron (n : ℕ) : {X | IsCorner (filled octahedron.body n) X ∧ deficit octahedron.body n X < 0}.ncard = 12 * n * (n + 1) := by
  have h := sign_count build_octahedron nd_oct ar_oct sgO (-1) n (fun d => d < 0) (fun T hT p hp => (sgn_oct hT hp).2)
    ![0, 0, 0, 24, 0] (by decide +kernel)
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled octahedron.body n) X ∧ deficit octahedron.body n X < 0}.ncard = 2 * (12 * n * (n + 1)) := by refine h.trans ?_; ring
  omega

/-- no corner of the icosahedron build has deficit 0 -/
theorem no_flat_icosahedron (n : ℕ) {X : R3} (h : IsCorner (filled icosahedron.body n) X) : deficit icosahedron.body n X ≠ 0 :=
  no_flat build_icosahedron sgI (by decide +kernel) (by decide +kernel) (fun _ hT _ hp => sgn_ico hT hp) h
/-- no corner of the cube build has deficit 0 -/
theorem no_flat_cube (n : ℕ) {X : R3} (h : IsCorner (filled cube.body n) X) : deficit cube.body n X ≠ 0 :=
  no_flat build_cube sgC (by decide +kernel) (by decide +kernel) (fun _ hT _ hp => sgn_cube hT hp) h
/-- no corner of the tetrahedron build has deficit 0 -/
theorem no_flat_tetrahedron (n : ℕ) {X : R3} (h : IsCorner (filled tetrahedron.body n) X) : deficit tetrahedron.body n X ≠ 0 :=
  no_flat build_tetrahedron sgT (by decide +kernel) (by decide +kernel) (fun _ hT _ hp => sgn_tet hT hp) h
/-- no corner of the octahedron build has deficit 0 -/
theorem no_flat_octahedron (n : ℕ) {X : R3} (h : IsCorner (filled octahedron.body n) X) : deficit octahedron.body n X ≠ 0 :=
  no_flat build_octahedron sgO (by decide +kernel) (by decide +kernel) (fun _ hT _ hp => sgn_oct hT hp) h
/-- control: 72 spikes for the octahedron build of depth 1 (there are 56) is refuted -/
theorem control_spikes : {X | IsCorner (filled octahedron.body 1) X ∧ 0 < deficit octahedron.body 1 X}.ncard = 56 ∧
    ¬ {X | IsCorner (filled octahedron.body 1) X ∧ 0 < deficit octahedron.body 1 X}.ncard = 72 := by
  rw [spikes_octahedron]; norm_num

end HeptaCells
#print axioms HeptaCells.spikes_icosahedron
#print axioms HeptaCells.pits_icosahedron
#print axioms HeptaCells.spikes_cube
#print axioms HeptaCells.pits_cube
#print axioms HeptaCells.spikes_tetrahedron
#print axioms HeptaCells.pits_tetrahedron
#print axioms HeptaCells.spikes_octahedron
#print axioms HeptaCells.pits_octahedron
#print axioms HeptaCells.no_flat_icosahedron
#print axioms HeptaCells.no_flat_cube
#print axioms HeptaCells.no_flat_tetrahedron
#print axioms HeptaCells.no_flat_octahedron
