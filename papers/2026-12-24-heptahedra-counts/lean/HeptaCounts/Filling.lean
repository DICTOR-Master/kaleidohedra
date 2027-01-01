/-
# The filled build contains the scaled solid, without overlap

#126, Theorem 7(a)–(c), as used in the heptahedra counts paper (Sections 8 and 9), for the tetrahedron, cube, octahedron,
icosahedron and dodecahedron builds and every depth n ≥ 0. 1 January 2027. With Claude (Anthropic).

Points are three times the paper's (3X = t₁T₁ + t₂T₂ + t₃T₃), so the solid scaled by c/3 is here `scaled B c`, the union of
the centre tetrahedra (O, T₁, T₂, T₃) times c. `fpcs B n`: the pieces of the filled build of depth n, moved at
a + b + c ≤ n, turned at a + b + c ≤ n − 1.

* `filled_contains`: the filled build contains the solid scaled by 2(n+1)/3.
* `filled_no_overlap`: no two pieces of it have a common interior point.
* `moved_inside`, `turned_inside`: the moved pieces lie in the solid scaled by (2n+3)/3, the turned ones in that scaled by
  (2n+4)/3; `turned_reach`: for n ≥ 1 they reach it.
* `scaled_tetrahedron`: for the tetrahedron `scaled` is the convex hull of the four corners times c.
-/
import HeptaCounts.CellsShare
open Finset HeptaAngles

namespace HeptaCells

/-- the pieces of the filled build of depth n -/
def fpcs (B : List Tet) (n : ℕ) : Finset Pc := B.toFinset ×ˢ (({true} ×ˢ simplex n) ∪ ({false} ×ˢ lower n))
/-- the solid times c: the union of its centre tetrahedra times c -/
def scaled (B : List Tet) (c : ℝ) : Set R3 :=
  {X | ∃ T ∈ B, ∃ a : R3, (∀ i, 0 ≤ g3 a i) ∧ a.1 + a.2.1 + a.2.2 ≤ c ∧ X = L T a}

theorem mem_fpcs {B : List Tet} {n : ℕ} {T : Tet} {b : Bool} {m : P3} :
    (T, b, m) ∈ fpcs B n ↔ T ∈ B ∧ s3 m + (if b then 0 else 1) ≤ n := by
  simp only [fpcs, mem_product, List.mem_toFinset, mem_union, mem_singleton, mem_simplex', mem_lower']
  cases b <;> simp

/-! ### The piece by its inequalities -/

theorem btw {C : Set R3} (hC : Convex ℝ C) (P V : R3) {a b u : ℝ} (ha : P + a • V ∈ C) (hb : P + b • V ∈ C) (h1 : a ≤ u)
    (h2 : u ≤ b) : P + u • V ∈ C := by
  rcases eq_or_lt_of_le (h1.trans h2) with h | h
  · have : u = a := le_antisymm (h ▸ h2) h1
    rw [this]; exact ha
  · have hba : 0 < b - a := sub_pos.mpr h
    have := hC ha hb (a := (b - u) / (b - a)) (b := (u - a) / (b - a)) (div_nonneg (by linarith) hba.le)
      (div_nonneg (by linarith) hba.le) (by field_simp; ring)
    convert this using 1
    have e1 : (b - u) / (b - a) + (u - a) / (b - a) = 1 := by field_simp; ring
    have e2 : (b - u) / (b - a) * a + (u - a) / (b - a) * b = u := by field_simp; ring
    calc P + u • V = ((b - u) / (b - a) + (u - a) / (b - a)) • P + ((b - u) / (b - a) * a + (u - a) / (b - a) * b) • V := by
          rw [e1, e2, one_smul]
      _ = _ := by module

/-- the cut tetrahedron {0 ≤ x, y, z ≤ 2, x + y + z ≤ 3} lies in every convex set that holds its ten corners -/
theorem piece_sub {C : Set R3} (hC : Convex ℝ C) (h : ∀ c ∈ corn true, toR c ∈ C) {x y z : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hz : 0 ≤ z) (hx2 : x ≤ 2) (hy2 : y ≤ 2) (hz2 : z ≤ 2) (hs : x + y + z ≤ 3) : ((x, y, z) : R3) ∈ C := by
  have H : ∀ c : P3, c ∈ corn true → ((c.1, c.2.1, c.2.2) : R3) ∈ C := h
  have q0 := H (0, 0, 0) (by decide); have q1 := H (2, 0, 0) (by decide); have q2 := H (0, 2, 0) (by decide)
  have q3 := H (0, 0, 2) (by decide); have q4 := H (2, 1, 0) (by decide); have q5 := H (2, 0, 1) (by decide)
  have q6 := H (1, 2, 0) (by decide); have q7 := H (0, 2, 1) (by decide); have q8 := H (1, 0, 2) (by decide)
  have q9 := H (0, 1, 2) (by decide)
  push_cast at q0 q1 q2 q3 q4 q5 q6 q7 q8 q9
  have B := fun (P V : R3) (a b u : ℝ) (p q r : R3) (hp : p ∈ C) (hq : q ∈ C) (ep : P + a • V = p) (eq : P + b • V = q)
    (er : P + u • V = r) (h1 : a ≤ u) (h2 : u ≤ b) => er ▸ btw hC P V (ep ▸ hp) (eq ▸ hq) h1 h2
  have a1 : ((0, 0, z) : R3) ∈ C := B (0, 0, 0) (0, 0, 1) 0 2 z _ _ _ q0 q3 (by simp) (by simp) (by simp) hz hz2
  rcases le_total 1 z with h1 | h1
  · have a2 : ((3 - z, 0, z) : R3) ∈ C := B (3, 0, 0) (-1, 0, 1) 1 2 z _ _ _ q5 q8 (by ext <;> simp <;> norm_num)
      (by ext <;> simp <;> norm_num) (by ext <;> simp <;> ring) h1 hz2
    have a3 : ((0, 3 - z, z) : R3) ∈ C := B (0, 3, 0) (0, -1, 1) 1 2 z _ _ _ q7 q9 (by ext <;> simp <;> norm_num)
      (by ext <;> simp <;> norm_num) (by ext <;> simp <;> ring) h1 hz2
    have b1 : ((0, y, z) : R3) ∈ C := B (0, 0, z) (0, 1, 0) 0 (3 - z) y _ _ _ a1 a3 (by simp) (by simp) (by simp) hy (by linarith)
    have b2 : ((3 - z - y, y, z) : R3) ∈ C := B (3 - z, 0, z) (-1, 1, 0) 0 (3 - z) y _ _ _ a2 a3 (by simp) (by simp)
      (by ext <;> simp <;> ring) hy (by linarith)
    exact B (0, y, z) (1, 0, 0) 0 (3 - z - y) x _ _ _ b1 b2 (by simp) (by simp) (by simp) hx (by linarith)
  · have a2 : ((2, 0, z) : R3) ∈ C := B (2, 0, 0) (0, 0, 1) 0 1 z _ _ _ q1 q5 (by simp) (by simp) (by simp) hz h1
    have a3 : ((0, 2, z) : R3) ∈ C := B (0, 2, 0) (0, 0, 1) 0 1 z _ _ _ q2 q7 (by simp) (by simp) (by simp) hz h1
    have a4 : ((2, 1 - z, z) : R3) ∈ C := B (2, 1, 0) (0, -1, 1) 0 1 z _ _ _ q4 q5 (by simp) (by simp)
      (by ext <;> simp <;> ring) hz h1
    have a5 : ((1 - z, 2, z) : R3) ∈ C := B (1, 2, 0) (-1, 0, 1) 0 1 z _ _ _ q6 q7 (by simp) (by simp)
      (by ext <;> simp <;> ring) hz h1
    have b1 : ((0, y, z) : R3) ∈ C := B (0, 0, z) (0, 1, 0) 0 2 y _ _ _ a1 a3 (by simp) (by simp) (by simp) hy hy2
    rcases le_total y (1 - z) with h2 | h2
    · have b2 : ((2, y, z) : R3) ∈ C := B (2, 0, z) (0, 1, 0) 0 (1 - z) y _ _ _ a2 a4 (by simp) (by simp) (by simp) hy h2
      exact B (0, y, z) (1, 0, 0) 0 2 x _ _ _ b1 b2 (by simp) (by simp) (by simp) hx hx2
    · have b2 : ((3 - z - y, y, z) : R3) ∈ C := B (3 - z, 0, z) (-1, 1, 0) (1 - z) 2 y _ _ _ a4 a5
        (by ext <;> simp <;> ring) (by ext <;> simp <;> ring) (by ext <;> simp <;> ring) h2 hy2
      exact B (0, y, z) (1, 0, 0) 0 (3 - z - y) x _ _ _ b1 b2 (by simp) (by simp) (by simp) hx (by linarith)

theorem mem_moved {m : P3} {a : R3} (h0 : 2 * (m.1 : ℝ) ≤ a.1 ∧ 2 * (m.2.1 : ℝ) ≤ a.2.1 ∧ 2 * (m.2.2 : ℝ) ≤ a.2.2)
    (h1 : a.1 ≤ 2 * m.1 + 2 ∧ a.2.1 ≤ 2 * m.2.1 + 2 ∧ a.2.2 ≤ 2 * m.2.2 + 2)
    (hs : a.1 + a.2.1 + a.2.2 ≤ 2 * (m.1 + m.2.1 + m.2.2) + 3) : a ∈ hull (tr (dbl m) (corn true)) := by
  have hc : Convex ℝ {r : R3 | toR (dbl m) + r ∈ hull (tr (dbl m) (corn true))} := by
    have := (convex_convexHull ℝ (toR '' (tr (dbl m) (corn true) : Set P3))).translate_preimage_right (toR (dbl m))
    exact this
  have := piece_sub hc (fun c hc => by
      rw [Set.mem_ofPred_eq]
      refine subset_convexHull ℝ _ ⟨add3 (dbl m) c, mem_coe.mpr (mem_tr.mpr ⟨c, hc, rfl⟩), ?_⟩
      ext <;> simp [toR, add3])
    (x := a.1 - 2 * m.1) (y := a.2.1 - 2 * m.2.1) (z := a.2.2 - 2 * m.2.2) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith)
  rw [Set.mem_ofPred_eq] at this
  convert this using 1
  ext <;> simp [toR, dbl]

theorem mem_turned {m : P3} {a : R3} (h0 : 2 * (m.1 : ℝ) ≤ a.1 ∧ 2 * (m.2.1 : ℝ) ≤ a.2.1 ∧ 2 * (m.2.2 : ℝ) ≤ a.2.2)
    (h1 : a.1 ≤ 2 * m.1 + 2 ∧ a.2.1 ≤ 2 * m.2.1 + 2 ∧ a.2.2 ≤ 2 * m.2.2 + 2)
    (hs : 2 * (m.1 + m.2.1 + m.2.2) + 3 ≤ a.1 + a.2.1 + a.2.2) : a ∈ hull (tr (dbl m) (corn false)) := by
  have hc : Convex ℝ {r : R3 | (toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • r ∈ hull (tr (dbl m) (corn false))} := by
    intro x hx y hy s t hs ht hst
    have := convex_convexHull ℝ (toR '' (tr (dbl m) (corn false) : Set P3)) hx hy hs ht hst
    have e : (toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • (s • x + t • y) = s • ((toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • x)
        + t • ((toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • y) := by
      calc (toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • (s • x + t • y)
        = (s + t) • (toR (dbl m) + (2, 2, 2)) + (-1 : ℝ) • (s • x + t • y) := by rw [hst, one_smul]
        _ = _ := by module
    rw [Set.mem_ofPred_eq, e]; exact this
  have hb : ∀ c ∈ corn true, c.1 ≤ 2 ∧ c.2.1 ≤ 2 ∧ c.2.2 ≤ 2 ∧ refl2 c ∈ corn false := by decide +kernel
  have := piece_sub hc (fun c hc => by
      rw [Set.mem_ofPred_eq]
      obtain ⟨b1, b2, b3, b4⟩ := hb c hc
      refine subset_convexHull ℝ _ ⟨add3 (dbl m) (refl2 c), mem_coe.mpr (mem_tr.mpr ⟨_, b4, rfl⟩), ?_⟩
      ext <;> simp [toR, add3, refl2, Nat.cast_sub, b1, b2, b3] <;> ring)
    (x := 2 * m.1 + 2 - a.1) (y := 2 * m.2.1 + 2 - a.2.1) (z := 2 * m.2.2 + 2 - a.2.2) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
  rw [Set.mem_ofPred_eq] at this
  convert this using 1
  ext <;> simp [toR, dbl] <;> ring

/-! ### The filled build contains the scaled solid -/

variable {B : List Tet} {k : ℕ}

/-- **Theorem 7(c)** of #126: the filled build of depth n contains the solid scaled by 2(n + 1)/3. -/
theorem filled_contains (B : List Tet) (n : ℕ) : scaled B (2 * (n + 1)) ⊆ ⋃ q ∈ fpcs B n, solid q := by
  rintro _ ⟨T, hT, ⟨x, y, z⟩, ha, hs, rfl⟩
  have hx := ha 0; have hy := ha 1; have hz := ha 2
  simp only [g3_0, g3_1, g3_2] at hx hy hz hs
  have mk : ∀ (b : Bool) (m : P3), s3 m + (if b then 0 else 1) ≤ n → ((x, y, z) : R3) ∈ hull (tr (dbl m) (corn b)) →
      L T (x, y, z) ∈ ⋃ q ∈ fpcs B n, solid q := by
    intro b m hm h
    refine Set.mem_iUnion₂.mpr ⟨(T, b, m), mem_fpcs.mpr ⟨hT, hm⟩, ?_⟩
    change L T _ ∈ poly T _; rw [poly_eq]; exact ⟨_, h, rfl⟩
  -- the box of the point
  have fl : ∀ u : ℝ, 0 ≤ u → ∃ m : ℕ, 2 * (m : ℝ) ≤ u ∧ u < 2 * m + 2 := fun u hu =>
    ⟨⌊u / 2⌋₊, by have := Nat.floor_le (div_nonneg hu (by norm_num : (0 : ℝ) ≤ 2)); linarith,
      by have := Nat.lt_floor_add_one (u / 2); linarith⟩
  obtain ⟨a, a1, a2⟩ := fl x hx; obtain ⟨b, b1, b2⟩ := fl y hy; obtain ⟨c, c1, c2⟩ := fl z hz
  have hle : a + b + c ≤ n + 1 := by
    have : ((a + b + c : ℕ) : ℝ) ≤ ((n + 1 : ℕ) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  rcases le_total (x + y + z) (2 * (a + b + c) + 3) with h | h
  · rcases Nat.lt_or_ge (a + b + c) (n + 1) with h' | h'
    · exact mk true (a, b, c) (by simp [s3]; omega) (mem_moved ⟨a1, b1, c1⟩ ⟨a2.le, b2.le, c2.le⟩ h)
    · -- the point is the lattice point 2(a, b, c) on the outer face
      have e : ((a + b + c : ℕ) : ℝ) = n + 1 := by exact_mod_cast le_antisymm hle h'
      push_cast at e
      have ex : x = 2 * a := by linarith
      have ey : y = 2 * b := by linarith
      have ez : z = 2 * c := by linarith
      rcases Nat.eq_zero_or_pos a with ha0 | ha0
      · rcases Nat.eq_zero_or_pos b with hb0 | hb0
        · obtain ⟨c, rfl⟩ : ∃ d, c = d + 1 := ⟨c - 1, by omega⟩
          push_cast at ez e
          refine mk true (a, b, c) (by simp [s3]; omega) (mem_moved ⟨?_, ?_, ?_⟩ ⟨?_, ?_, ?_⟩ ?_) <;> simp only <;> linarith
        · obtain ⟨b, rfl⟩ : ∃ d, b = d + 1 := ⟨b - 1, by omega⟩
          push_cast at ey e
          refine mk true (a, b, c) (by simp [s3]; omega) (mem_moved ⟨?_, ?_, ?_⟩ ⟨?_, ?_, ?_⟩ ?_) <;> simp only <;> linarith
      · obtain ⟨a, rfl⟩ : ∃ d, a = d + 1 := ⟨a - 1, by omega⟩
        push_cast at ex e
        refine mk true (a, b, c) (by simp [s3]; omega) (mem_moved ⟨?_, ?_, ?_⟩ ⟨?_, ?_, ?_⟩ ?_) <;> simp only <;> linarith
  · refine mk false (a, b, c) ?_ (mem_turned ⟨a1, b1, c1⟩ ⟨a2.le, b2.le, c2.le⟩ h)
    have : ((2 * (a + b + c) + 3 : ℕ) : ℝ) ≤ ((2 * (n + 1) : ℕ) : ℝ) := by push_cast; linarith
    have : 2 * (a + b + c) + 3 ≤ 2 * (n + 1) := by exact_mod_cast this
    simp [s3]; omega

/-! ### No overlap -/

/-- two different pieces in one cone are on two sides of a plane -/
theorem check_sides : ∀ b b' : Bool, ∀ d ∈ H3, ¬ (b = b' ∧ d = (0, 0, 0)) →
    ∃ h ∈ H3, h ≠ (0, 0, 0) ∧ ∃ v ∈ ([0, 1, 2, 3, 4, 5, -1, -2, -3, -4, -5] : List ℤ),
      (∀ p ∈ corn b, dz h p ≤ v) ∧ ∀ q ∈ corn b', v ≤ 2 * dd h d + dz h q := by decide +kernel

theorem nei_ne : ∀ i, nei i ≠ (0, 0, 0) := by decide
theorem ei_ne : ∀ i, ei i ≠ (0, 0, 0) := by decide

theorem cone_sides {b b' : Bool} {m m' : P3} (hne : ¬ (b = b' ∧ m = m')) : ∃ h : ℤ × ℤ × ℤ, h ≠ (0, 0, 0) ∧ ∃ v : ℤ,
    (∀ p ∈ tr (dbl m) (corn b), dz h p ≤ v) ∧ ∀ q ∈ tr (dbl m') (corn b'), v ≤ dz h q := by
  by_cases hd : ∀ i, -1 ≤ g3 (dif3 m m') i ∧ g3 (dif3 m m') i ≤ 1
  · have h0 : ¬ (b = b' ∧ dif3 m m' = (0, 0, 0)) := fun ⟨e, e'⟩ => hne ⟨e, by
      simp only [dif3, Prod.mk.injEq] at e'
      exact Prod.ext (by omega) (Prod.ext (by omega) (by omega))⟩
    obtain ⟨h, -, hh, v, -, hf, hg⟩ := check_sides b b' _ (mem_H3 hd) h0
    refine ⟨h, hh, dz h (dbl m) + v, ?_, ?_⟩
    · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
      rw [dz_add]; have := hf q hq; omega
    · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
      rw [dz_add, dz_dbl h m m']; have := hg q hq; omega
  · push Not at hd
    obtain ⟨i, hi⟩ := hd
    have hF := (check_box b i).2.1
    have hQ := (check_box b' i).2.1
    by_cases hi' : g3 (dif3 m m') i ≤ 1
    · have hi2 : g3 (dif3 m m') i ≤ -2 := by by_contra hc; have := hi (by omega); omega
      refine ⟨nei i, nei_ne i, dz (nei i) (dbl m), ?_, ?_⟩
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_nei i q]; omega
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_dbl (nei i) m m', dz_nei i q, dd_nei]; have := hQ q hq; omega
    · refine ⟨ei i, ei_ne i, dz (ei i) (dbl m) + 2, ?_, ?_⟩
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_ei i q]; have := hF q hq; omega
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_dbl (ei i) m m', dz_ei i q, dd_ei]; omega

/-- a set on which a nonzero linear form of the frame coordinates is constant has no interior point -/
theorem no_interior {T : Tet} (hT : det T ≠ (0, 0)) {h : ℤ × ℤ × ℤ} (hh : h ≠ (0, 0, 0)) {v : ℝ} {A : Set R3}
    (hA : ∀ X ∈ A, ∃ a, X = L T a ∧ dr h a = v) : interior A = ∅ := by
  rw [Set.eq_empty_iff_forall_notMem]
  intro X hX
  let u : R3 := ((h.1 : ℝ), (h.2.1 : ℝ), (h.2.2 : ℝ))
  have hu : 0 < dr h u := by
    have h0 : (0 : ℤ) < h.1 * h.1 + h.2.1 * h.2.1 + h.2.2 * h.2.2 := by
      by_contra hc
      have e1 : h.1 = 0 := by nlinarith [mul_self_nonneg h.1, mul_self_nonneg h.2.1, mul_self_nonneg h.2.2]
      have e2 : h.2.1 = 0 := by nlinarith [mul_self_nonneg h.1, mul_self_nonneg h.2.1, mul_self_nonneg h.2.2]
      have e3 : h.2.2 = 0 := by nlinarith [mul_self_nonneg h.1, mul_self_nonneg h.2.1, mul_self_nonneg h.2.2]
      exact hh (Prod.ext e1 (Prod.ext e2 e3))
    change (0 : ℝ) < h.1 * h.1 + h.2.1 * h.2.1 + h.2.2 * h.2.2
    exact_mod_cast h0
  have hcont : Filter.Tendsto (fun t : ℝ => X + t • L T u) (nhds 0) (nhds X) := by
    have : Continuous (fun t : ℝ => X + t • L T u) := by fun_prop
    simpa using this.tendsto 0
  have hev := hcont.eventually (isOpen_interior.mem_nhds hX)
  obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp hev
  have hin : X + (ε / 2) • L T u ∈ A := interior_subset (hball (by rw [Real.dist_eq, sub_zero, abs_of_pos (by linarith)]; linarith))
  obtain ⟨a, rfl, ha⟩ := hA X (interior_subset hX)
  obtain ⟨a', e, ha'⟩ := hA _ hin
  rw [← map_smul, ← map_add] at e
  rw [← L_inj hT e, map_add, map_smul, ha, smul_eq_mul] at ha'
  have : 0 < ε / 2 * dr h u := by positivity
  linarith

/-- **Theorem 7(a), (b)** of #126: no two pieces of the filled build have a common interior point, at any depth. -/
theorem filled_no_overlap (hB : IsBuild B k) (n : ℕ) : ∀ q ∈ fpcs B n, ∀ q' ∈ fpcs B n, q ≠ q' →
    Disjoint (interior (solid q)) (interior (solid q')) := by
  rintro ⟨T, b, m⟩ hq ⟨T', b', m'⟩ hq' hne
  have hT := (mem_fpcs.mp hq).1; have hT' := (mem_fpcs.mp hq').1
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  have hdet := build_det hB hT
  by_cases e : T = T'
  · subst e
    obtain ⟨h, hh, v, h1, h2⟩ := cone_sides (b := b) (b' := b') (m := m) (m' := m') (fun ⟨e, e'⟩ => hne (by rw [e, e']))
    refine no_interior hdet hh (v := v) ?_
    rintro X ⟨hX, hX'⟩
    change X ∈ poly T _ at hX; change X ∈ poly T _ at hX'
    rw [poly_eq] at hX hX'
    obtain ⟨x, hx, rfl⟩ := hX
    obtain ⟨y, hy, e⟩ := hX'
    have := L_inj hdet e; subst this
    exact ⟨y, rfl, le_antisymm (hull_le h h1 hx) (hull_ge h h2 hy)⟩
  · obtain ⟨i, hi⟩ := missing_ray hB hT hT' e
    refine no_interior hdet (h := nei i) (nei_ne i) (v := 0) ?_
    rintro X ⟨hX, hX'⟩
    change X ∈ poly T _ at hX; change X ∈ poly T' _ at hX'
    rw [poly_eq] at hX hX'
    obtain ⟨x, hx, rfl⟩ := hX
    obtain ⟨y, hy, e⟩ := hX'
    exact ⟨x, rfl, by rw [dr_ei, cross_zero hB hT hT' (hull_nonneg hx) (hull_nonneg hy) e.symm hi, neg_zero]⟩

/-! ### How far the pieces reach -/

theorem corn_level : (∀ c ∈ corn true, c.1 + c.2.1 + c.2.2 ≤ 3) ∧ ∀ c ∈ corn false, c.1 + c.2.1 + c.2.2 ≤ 6 := by decide +kernel

theorem inside_of {T : Tet} (hT : T ∈ B) {b : Bool} {m : P3} {v : ℕ} (h : ∀ c ∈ corn b, 2 * s3 m + s3 c ≤ v) :
    solid (T, b, m) ⊆ scaled B v := by
  intro X hX
  change X ∈ poly T _ at hX
  rw [poly_eq] at hX
  obtain ⟨x, hx, rfl⟩ := hX
  refine ⟨T, hT, x, hull_nonneg hx, ?_, rfl⟩
  have := hull_le (1, 1, 1) (v := (v : ℤ)) (fun p hp => by
    obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
    have := h q hq
    simp only [dz, add3, dbl, s3] at this ⊢; push_cast; omega) hx
  simpa [dr] using this

/-- the moved pieces (the unfilled build) lie in the solid scaled by (2n + 3)/3 -/
theorem moved_inside (n : ℕ) {T : Tet} {m : P3} (h : (T, true, m) ∈ fpcs B n) : solid (T, true, m) ⊆ scaled B (2 * n + 3) := by
  have h' := mem_fpcs.mp h
  have := inside_of (v := 2 * n + 3) h'.1 (b := true) (m := m) (fun c hc => by
    have h1 := corn_level.1 c hc; have h2 := h'.2; simp only [s3, ite_true] at h1 h2 ⊢; omega)
  exact_mod_cast this
/-- the turned pieces lie in the solid scaled by (2n + 4)/3 -/
theorem turned_inside (n : ℕ) {T : Tet} {m : P3} (h : (T, false, m) ∈ fpcs B n) : solid (T, false, m) ⊆ scaled B (2 * n + 4) := by
  have h' := mem_fpcs.mp h
  have := inside_of (v := 2 * n + 4) h'.1 (b := false) (m := m) (fun c hc => by
    have h1 := corn_level.2 c hc; have h2 := h'.2; simp [s3] at h1 h2 ⊢; omega)
  exact_mod_cast this

/-- for n ≥ 1 the turned pieces reach the solid scaled by (2n + 4)/3: some point of them lies in no smaller one -/
theorem turned_reach (hB : IsBuild B k) {n : ℕ} (hn : 1 ≤ n) {T : Tet} (hT : T ∈ B) :
    ∃ q ∈ fpcs B n, q.1 = T ∧ ∃ X ∈ solid q, ∀ c : ℝ, c < 2 * n + 4 → X ∉ scaled B c := by
  obtain ⟨n, rfl⟩ : ∃ j, n = j + 1 := ⟨n - 1, by omega⟩
  refine ⟨(T, false, (n, 0, 0)), mem_fpcs.mpr ⟨hT, by simp [s3]⟩, rfl, L T (toR (add3 (dbl (n, 0, 0)) (2, 2, 2))), ?_, ?_⟩
  · change _ ∈ poly T _
    rw [poly_L]
    exact subset_convexHull ℝ _ ⟨_, mem_coe.mpr (mem_tr.mpr ⟨(2, 2, 2), (by decide : ((2, 2, 2) : P3) ∈ corn false), rfl⟩), rfl⟩
  · rintro c hc ⟨T', hT', a, ha, hs, e⟩
    obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB
    obtain ⟨π, hπ⟩ := match_perm (T := T) (T' := T') (hf.2 T' hT').2.1
    have h1 := fan_match hf hT hT' hπ (toR_nonneg _) ha e
    have h2 : ∑ i, g3 (act π a) i = ∑ i, g3 a i := by simp only [g3_act]; exact Equiv.sum_comp π.symm (fun i => g3 a i)
    rw [← h1] at h2
    simp [Fin.sum_univ_three, toR, add3, dbl] at h2
    push_cast at hc
    linarith

/-! ### The tetrahedron as a convex hull -/

/-- for the tetrahedron the union of the centre tetrahedra times c is the convex hull of the four corners times c -/
theorem scaled_tetrahedron {c : ℝ} (hc : 0 ≤ c) :
    scaled tetrahedron.body c = convexHull ℝ ({(c, c, c), (c, -c, -c), (-c, c, -c), (-c, -c, c)} : Set R3) := by
  have hb : tetrahedron.body = [((zI 1, zI 1, zI 1), (zI 1, zI (-1), zI (-1)), (zI (-1), zI 1, zI (-1))),
    ((zI 1, zI 1, zI 1), (zI 1, zI (-1), zI (-1)), (zI (-1), zI (-1), zI 1)),
    ((zI 1, zI 1, zI 1), (zI (-1), zI 1, zI (-1)), (zI (-1), zI (-1), zI 1)),
    ((zI 1, zI (-1), zI (-1)), (zI (-1), zI 1, zI (-1)), (zI (-1), zI (-1), zI 1))] := by decide +kernel
  have hz : ∀ s : ℤ, ev (zI s) = s := fun s => by simp [ev, zI]
  set S : Set R3 := {(c, c, c), (c, -c, -c), (-c, c, -c), (-c, -c, c)} with hS
  have v1 : ((c, c, c) : R3) ∈ convexHull ℝ S := subset_convexHull ℝ _ (by simp [hS])
  have v2 : ((c, -c, -c) : R3) ∈ convexHull ℝ S := subset_convexHull ℝ _ (by simp [hS])
  have v3 : ((-c, c, -c) : R3) ∈ convexHull ℝ S := subset_convexHull ℝ _ (by simp [hS])
  have v4 : ((-c, -c, c) : R3) ∈ convexHull ℝ S := subset_convexHull ℝ _ (by simp [hS])
  -- the four inequalities
  let F : Set R3 := {X | 0 ≤ c + (X.1 + X.2.1 + X.2.2) ∧ 0 ≤ c + (X.1 - X.2.1 - X.2.2) ∧ 0 ≤ c + (-X.1 + X.2.1 - X.2.2) ∧
    0 ≤ c + (-X.1 - X.2.1 + X.2.2)}
  have h1 : scaled tetrahedron.body c ⊆ F := by
    rintro _ ⟨T, hT, a, ha, hs, rfl⟩
    have a0 := ha 0; have a1 := ha 1; have a2 := ha 2
    simp only [g3_0, g3_1, g3_2] at a0 a1 a2
    rw [hb] at hT
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hT
    rcases hT with rfl | rfl | rfl | rfl <;> simp [F, L, evV, hz] <;> refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith
  have h2 : F ⊆ convexHull ℝ S := by
    rintro ⟨x, y, z⟩ ⟨f1, f2, f3, f4⟩
    simp only at f1 f2 f3 f4
    rcases eq_or_lt_of_le hc with h0 | h0
    · subst h0
      have : ((x, y, z) : R3) = (0, 0, 0) := by ext <;> simp <;> linarith
      rw [this]; exact v1
    · have := (convex_convexHull ℝ S).sum_mem (t := (univ : Finset (Fin 4)))
        (w := ![(c + (x + y + z)) / (4 * c), (c + (x - y - z)) / (4 * c), (c + (-x + y - z)) / (4 * c), (c + (-x - y + z)) / (4 * c)])
        (z := ![(c, c, c), (c, -c, -c), (-c, c, -c), (-c, -c, c)])
        (by intro i _; fin_cases i <;> simp <;> positivity)
        (by simp [Fin.sum_univ_four]; field_simp; ring)
        (by intro i _; fin_cases i <;> [exact v1; exact v2; exact v3; exact v4])
      convert this using 1
      simp [Fin.sum_univ_four]
      refine ⟨?_, ?_, ?_⟩ <;> field_simp <;> ring
  have h3 : convexHull ℝ S ⊆ F := by
    refine convexHull_min ?_ ?_
    · intro X hX
      simp only [hS, Set.mem_insert_iff, Set.mem_singleton_iff] at hX
      rcases hX with rfl | rfl | rfl | rfl <;> refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only <;> linarith
    · rintro X ⟨a1, a2, a3, a4⟩ Y ⟨b1, b2, b3, b4⟩ s t hs ht hst
      have e : t = 1 - s := by linarith
      subst e
      refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
      · linear_combination mul_nonneg hs a1 + mul_nonneg ht b1
      · linear_combination mul_nonneg hs a2 + mul_nonneg ht b2
      · linear_combination mul_nonneg hs a3 + mul_nonneg ht b3
      · linear_combination mul_nonneg hs a4 + mul_nonneg ht b4
  have h4 : F ⊆ scaled tetrahedron.body c := by
    rintro ⟨x, y, z⟩ ⟨f1, f2, f3, f4⟩
    simp only at f1 f2 f3 f4
    have mk : ∀ T ∈ tetrahedron.body, ∀ a b d : ℝ, 0 ≤ a → 0 ≤ b → 0 ≤ d → a + b + d ≤ c → (x, y, z) = L T (a, b, d) →
        ((x, y, z) : R3) ∈ scaled tetrahedron.body c := fun T hT a b d ha hb' hd hs e =>
      ⟨T, hT, (a, b, d), by intro i; fin_cases i <;> assumption, hs, e⟩
    rw [hb] at mk ⊢
    have m0 := mk _ (List.mem_cons_self ..)
    have m1 := mk _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))
    have m2 := mk _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)))
    have m3 := mk _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))))
    -- leave out the corner with the smallest weight
    rcases le_total (x + y + z) (x - y - z) with c1 | c1 <;> rcases le_total (-x + y - z) (-x - y + z) with c2 | c2
    · rcases le_total (x + y + z) (-x + y - z) with c3 | c3
      · exact m3 ((-y - z) / 2) ((-x - z) / 2) ((-x - y) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
      · exact m1 ((x + z) / 2) ((x - y) / 2) ((z - y) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
    · rcases le_total (x + y + z) (-x - y + z) with c3 | c3
      · exact m3 ((-y - z) / 2) ((-x - z) / 2) ((-x - y) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
      · exact m0 ((x + y) / 2) ((x - z) / 2) ((y - z) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
    · rcases le_total (x - y - z) (-x + y - z) with c3 | c3
      · exact m2 ((y + z) / 2) ((y - x) / 2) ((z - x) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
      · exact m1 ((x + z) / 2) ((x - y) / 2) ((z - y) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
    · rcases le_total (x - y - z) (-x - y + z) with c3 | c3
      · exact m2 ((y + z) / 2) ((y - x) / 2) ((z - x) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
      · exact m0 ((x + y) / 2) ((x - z) / 2) ((y - z) / 2) (by linarith) (by linarith) (by linarith) (by linarith)
          (by ext <;> simp [L, evV, hz] <;> ring)
  exact Set.Subset.antisymm (h1.trans h2) (h3.trans h4)

/-- **Theorem 7(c) for the tetrahedron build**, with no overlap: the filled build of depth n contains the regular tetrahedron
with the corners (c, c, c), (c, −c, −c), (−c, c, −c), (−c, −c, c), c = 2(n + 1) (three times the paper's, whose scale is
2(n + 1)/3), and no two of its pieces have a common interior point. -/
theorem theorem7c_tetrahedron (n : ℕ) (c : ℝ) (hc : c = 2 * (n + 1)) :
    convexHull ℝ ({(c, c, c), (c, -c, -c), (-c, c, -c), (-c, -c, c)} : Set R3) ⊆ ⋃ q ∈ fpcs tetrahedron.body n, solid q ∧
    ∀ q ∈ fpcs tetrahedron.body n, ∀ q' ∈ fpcs tetrahedron.body n, q ≠ q' →
      Disjoint (interior (solid q)) (interior (solid q')) := by
  refine ⟨?_, filled_no_overlap build_tetrahedron n⟩
  rw [← scaled_tetrahedron (by rw [hc]; positivity), hc]
  exact filled_contains _ n

/-- control: a wrong factor fails: the filled build of depth 0 (the body) does not contain the solid scaled by 4/3 instead of
2/3; the point 4T₁ of it is in no piece -/
theorem control_scale (hB : IsBuild B k) {T : Tet} (hT : T ∈ B) : L T (4, 0, 0) ∈ scaled B 4 ∧
    L T (4, 0, 0) ∉ ⋃ q ∈ fpcs B 0, solid q := by
  refine ⟨⟨T, hT, _, by intro i; fin_cases i <;> simp, by norm_num, rfl⟩, ?_⟩
  intro h
  obtain ⟨⟨T', b, m⟩, hq, hX⟩ := Set.mem_iUnion₂.mp h
  have h0 := mem_fpcs.mp hq
  cases b
  · simp at h0
  · obtain ⟨T'', hT'', a, ha, hs, e⟩ := moved_inside 0 hq hX
    obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB
    obtain ⟨π, hπ⟩ := match_perm (T := T) (T' := T'') (hf.2 T'' hT'').2.1
    have h1 := fan_match hf hT hT'' hπ (by intro i; fin_cases i <;> simp) ha e
    have h2 : ∑ i, g3 (act π a) i = ∑ i, g3 a i := by simp only [g3_act]; exact Equiv.sum_comp π.symm (fun i => g3 a i)
    rw [← h1] at h2
    simp [Fin.sum_univ_three] at h2
    push_cast at hs; linarith

end HeptaCells

#print axioms HeptaCells.filled_contains
#print axioms HeptaCells.filled_no_overlap
#print axioms HeptaCells.moved_inside
#print axioms HeptaCells.turned_inside
#print axioms HeptaCells.turned_reach
#print axioms HeptaCells.scaled_tetrahedron
#print axioms HeptaCells.theorem7c_tetrahedron
#print axioms HeptaCells.control_scale
