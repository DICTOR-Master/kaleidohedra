/-
# The number of corners of the surface of the filled build, every depth n, the five solids

Heptahedra counts paper, Theorem 6, column "corners". 1 January 2027. With Claude (Anthropic).

A corner is a point of the boundary of the filled build, as a set in ℝ³, at which at least three different planes are face
planes of that boundary (`IsCorner`, module `Surface`).

* `corner_lattice`: every corner has whole coordinates in the frame of its cone: it is a point of `cand n` (a corner of the
  triangles and hexagons of the surface).
* `corner_iff`: which points of `cand n` are corners is decided by the cone and the pattern of the coordinates (each 0, odd,
  or even and positive), by exact comparison of the normals over ℤ[φ] (`Cnr`).
* `count_points`: the count of such points in space, each counted once although it may lie in several cones.
* `corner_count`: the number of corners, a quadratic in n with five finite weights (evaluated in `SurfaceCount`).
-/
import HeptaCounts.Surface
open Finset HeptaAngles

namespace HeptaCells

variable {B : List Tet} {k : ℕ}

/-! ### The corners of the surface cells, in the frame -/

def rd (x : ℕ) : ℕ := if x = 0 then 0 else if x % 2 = 1 then 1 else 2
/-- the pattern of a triple: 0 for a zero, 1 for an odd entry, 2 for a positive even entry -/
def pat (p : P3) : P3 := (rd p.1, rd p.2.1, rd p.2.2)
theorem g3_pat (p : P3) (i : Fin 3) : g3 (pat p) i = rd (g3 p i) := by fin_cases i <;> rfl
theorem rd_cases (x : ℕ) : (rd x = 0 ∧ x = 0) ∨ (rd x = 1 ∧ x % 2 = 1) ∨ (rd x = 2 ∧ x % 2 = 0 ∧ 2 ≤ x) := by
  unfold rd; split_ifs <;> omega
theorem pat_act (π : Equiv.Perm (Fin 3)) (p : P3) : pat (act π p) = act π (pat p) :=
  g3_ext (fun i => by rw [g3_pat, g3_act, g3_act, g3_pat])

/-- the corners of the surface cells: all entries even, level 2n + 2; one odd entry and another positive one, level 2n + 3;
all entries even and positive, level 2n + 4 -/
def isC (n : ℕ) (p : P3) : Prop :=
  (p.1 % 2 = 0 ∧ p.2.1 % 2 = 0 ∧ p.2.2 % 2 = 0 ∧ s3 p = 2 * n + 2) ∨
  (p.1 % 2 + p.2.1 % 2 + p.2.2 % 2 = 1 ∧ s3 p = 2 * n + 3 ∧ ∀ i, g3 p i ≤ 2 * n + 2) ∨
  (p.1 % 2 = 0 ∧ p.2.1 % 2 = 0 ∧ p.2.2 % 2 = 0 ∧ s3 p = 2 * n + 4 ∧ ∀ i, 2 ≤ g3 p i)
instance (n : ℕ) (p : P3) : Decidable (isC n p) := by unfold isC; infer_instance
def cand (n : ℕ) : Finset P3 := (box (2 * n + 4)).filter (isC n)
theorem mem_cand {n : ℕ} {p : P3} : p ∈ cand n ↔ isC n p := by
  simp only [cand, box, mem_filter, mem_product, mem_range, and_iff_right_iff_imp]
  rintro (⟨-, -, -, h⟩ | ⟨-, h, -⟩ | ⟨-, -, -, h, -⟩) <;> simp only [s3] at h <;> omega

theorem par_act (π : Equiv.Perm (Fin 3)) (p : P3) : (∀ i, g3 (act π p) i % 2 = 0) ↔ ∀ i, g3 p i % 2 = 0 := by
  simp only [g3_act]; exact ⟨fun h i => by simpa using h (π i), fun h i => h _⟩
theorem oddsum_act (π : Equiv.Perm (Fin 3)) (p : P3) : ∑ i, g3 (act π p) i % 2 = ∑ i, g3 p i % 2 := by
  simp only [g3_act]; exact Equiv.sum_comp π.symm (fun i => g3 p i % 2)
theorem isC_g (n : ℕ) (p : P3) : isC n p ↔ ((∀ i, g3 p i % 2 = 0) ∧ s3 p = 2 * n + 2) ∨
    (∑ i, g3 p i % 2 = 1 ∧ s3 p = 2 * n + 3 ∧ ∀ i, g3 p i ≤ 2 * n + 2) ∨
    ((∀ i, g3 p i % 2 = 0) ∧ s3 p = 2 * n + 4 ∧ ∀ i, 2 ≤ g3 p i) := by
  simp only [isC, Fin.forall_fin_succ, Fin.sum_univ_three, g3]
  simp; tauto
theorem isC_act (π : Equiv.Perm (Fin 3)) {n : ℕ} {p : P3} (h : isC n p) : isC n (act π p) := by
  rw [isC_g] at h ⊢
  rw [par_act, oddsum_act, s3_act]
  rcases h with h | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩
  · exact Or.inl h
  · exact Or.inr (Or.inl ⟨h1, h2, fun i => by rw [g3_act]; exact h3 _⟩)
  · exact Or.inr (Or.inr ⟨h1, h2, fun i => by rw [g3_act]; exact h3 _⟩)

/-- which kinds of cells contain a point of `cand n` with the pattern q -/
def aP (q : P3) : Option (Fin 3) → Prop
  | none => (q.1 + q.2.1 + q.2.2) % 2 = 1
  | some i => g3 q i = 2
instance (q : P3) (τ : Option (Fin 3)) : Decidable (aP q τ) := by cases τ <;> unfold aP <;> infer_instance

theorem sm_toR (p : P3) : sm (toR p) = ((s3 p : ℕ) : ℝ) := by simp [sm, toR, s3]
theorem bx_toR (m p : P3) : bx m (toR p) ↔ ∀ i, 2 * g3 m i ≤ g3 p i ∧ g3 p i ≤ 2 * g3 m i + 2 := by
  refine forall_congr' (fun i => ?_)
  rw [g3_toR]; exact and_congr (by exact_mod_cast Iff.rfl) (by exact_mod_cast Iff.rfl)

theorem cell_none {n : ℕ} {b : Bool} {m p : P3} : cellIn n none b m (toR p) ↔
    s3 m = n ∧ (∀ i, 2 * g3 m i ≤ g3 p i ∧ g3 p i ≤ 2 * g3 m i + 2) ∧ s3 p = 2 * s3 m + 3 := by
  simp only [cellIn, bx_toR, sm_toR]; exact and_congr Iff.rfl (and_congr Iff.rfl (by exact_mod_cast Iff.rfl))
theorem cell_true {n : ℕ} {i : Fin 3} {m p : P3} : cellIn n (some i) true m (toR p) ↔
    s3 m = n ∧ (∀ i, 2 * g3 m i ≤ g3 p i ∧ g3 p i ≤ 2 * g3 m i + 2) ∧ g3 p i = 2 * g3 m i + 2 ∧ s3 p ≤ 2 * s3 m + 3 := by
  simp only [cellIn, bx_toR, sm_toR, g3_toR]
  exact and_congr Iff.rfl (and_congr Iff.rfl (and_congr (by exact_mod_cast Iff.rfl) (by exact_mod_cast Iff.rfl)))
theorem cell_false {n : ℕ} {i : Fin 3} {m p : P3} : cellIn n (some i) false m (toR p) ↔
    s3 m + 1 = n ∧ (∀ i, 2 * g3 m i ≤ g3 p i ∧ g3 p i ≤ 2 * g3 m i + 2) ∧ g3 p i = 2 * g3 m i + 2 ∧ 2 * s3 m + 5 ≤ s3 p := by
  simp only [cellIn, bx_toR, sm_toR, g3_toR]
  exact and_congr Iff.rfl (and_congr Iff.rfl (and_congr (by exact_mod_cast Iff.rfl) (by exact_mod_cast Iff.rfl)))

/-- **Which kinds of surface cells contain a corner point** is read off its pattern. -/
theorem act_cand {n : ℕ} {p : P3} (h : isC n p) (τ : Option (Fin 3)) : Act n τ (toR p) ↔ aP (pat p) τ := by
  constructor
  · rintro ⟨b, m, hc⟩
    rcases τ with _ | i
    · obtain ⟨-, -, h3⟩ := cell_none.mp hc
      obtain ⟨x, y, z⟩ := p
      simp only [aP, pat]
      rcases rd_cases x with hx | hx | hx <;> rcases rd_cases y with hy | hy | hy <;> rcases rd_cases z with hz | hz | hz <;>
        rw [hx.1, hy.1, hz.1] <;> simp only [s3] at h3 <;> first | rfl | (exfalso; simp only [isC, s3] at h; omega)
    · have : g3 p i % 2 = 0 ∧ 2 ≤ g3 p i := by
        cases b
        · have := (cell_false.mp hc).2.2.1; omega
        · have := (cell_true.mp hc).2.2.1; omega
      change g3 (pat p) i = 2
      rw [g3_pat]; rcases rd_cases (g3 p i) with h | h | h <;> omega
  · intro hq
    obtain ⟨x, y, z⟩ := p
    rcases τ with _ | i
    · simp only [aP, pat] at hq
      have hl : x % 2 + y % 2 + z % 2 = 1 ∧ x + y + z = 2 * n + 3 ∧ x ≤ 2 * n + 2 ∧ y ≤ 2 * n + 2 ∧ z ≤ 2 * n + 2 := by
        rcases h with h | h | h
        · exfalso; simp only at h
          rcases rd_cases x with hx | hx | hx <;> rcases rd_cases y with hy | hy | hy <;> rcases rd_cases z with hz | hz | hz <;>
            rw [hx.1, hy.1, hz.1] at hq <;> omega
        · exact ⟨h.1, h.2.1, h.2.2 0, h.2.2 1, h.2.2 2⟩
        · exfalso; simp only at h
          rcases rd_cases x with hx | hx | hx <;> rcases rd_cases y with hy | hy | hy <;> rcases rd_cases z with hz | hz | hz <;>
            rw [hx.1, hy.1, hz.1] at hq <;> omega
      have key : ∀ m : P3, (s3 m = n ∧ (2 * m.1 ≤ x ∧ x ≤ 2 * m.1 + 2) ∧ (2 * m.2.1 ≤ y ∧ y ≤ 2 * m.2.1 + 2) ∧
          (2 * m.2.2 ≤ z ∧ z ≤ 2 * m.2.2 + 2)) → Act n none (toR (x, y, z)) := fun m hm =>
        ⟨true, m, cell_none.mpr ⟨hm.1, by intro i; fin_cases i; exacts [hm.2.1, hm.2.2.1, hm.2.2.2], by
          simp only [s3] at hm ⊢; omega⟩⟩
      by_cases hx : x % 2 = 0 ∧ 2 ≤ x
      · exact key (x / 2 - 1, y / 2, z / 2) (by simp only [s3]; omega)
      · by_cases hy : y % 2 = 0 ∧ 2 ≤ y
        · exact key (x / 2, y / 2 - 1, z / 2) (by simp only [s3]; omega)
        · exact key (x / 2, y / 2, z / 2 - 1) (by simp only [s3]; omega)
    · change g3 (pat (x, y, z)) i = 2 at hq
      rw [g3_pat] at hq
      have hi : g3 ((x, y, z) : P3) i % 2 = 0 ∧ 2 ≤ g3 ((x, y, z) : P3) i := by
        rcases rd_cases (g3 ((x, y, z) : P3) i) with h | h | h <;> omega
      by_cases hl : s3 (x, y, z) = 2 * n + 4
      · have h3 : x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ 2 ≤ x ∧ 2 ≤ y ∧ 2 ≤ z := by
          rcases h with h | h | h
          · omega
          · omega
          · exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.2 0, h.2.2.2.2 1, h.2.2.2.2 2⟩
        refine ⟨false, (x / 2 - 1, y / 2 - 1, z / 2 - 1), cell_false.mpr ⟨?_, ?_, ?_, ?_⟩⟩
        · simp only [s3] at hl ⊢; omega
        · intro j; fin_cases j <;> simp <;> omega
        · fin_cases i <;> simp <;> omega
        · simp only [s3] at hl ⊢; omega
      · have h3 : x / 2 + y / 2 + z / 2 = n + 1 ∧ (x + y + z = 2 * n + 2 ∨ x + y + z = 2 * n + 3) := by
          simp only [isC, s3] at h hl; omega
        refine ⟨true, dec i (x / 2, y / 2, z / 2), cell_true.mpr ⟨?_, ?_, ?_, ?_⟩⟩
        · have := s3_dec i (x / 2, y / 2, z / 2) (by fin_cases i <;> simp at hi ⊢ <;> omega)
          simp only [s3] at this ⊢; omega
        · intro j; rw [g3_dec]; fin_cases i <;> fin_cases j <;> simp at hi ⊢ <;> omega
        · rw [g3_dec]; fin_cases i <;> simp at hi ⊢ <;> omega
        · have := s3_dec i (x / 2, y / 2, z / 2) (by fin_cases i <;> simp at hi ⊢ <;> omega)
          simp only [s3] at this h3 ⊢; omega

/-! ### Three planes force whole coordinates -/

theorem act_some {n : ℕ} {i : Fin 3} {a : R3} (h : Act n (some i) a) : ∃ u : ℕ, 1 ≤ u ∧ g3 a i = 2 * (u : ℝ) ∧
    2 * (n : ℝ) + 2 ≤ sm a ∧ sm a ≤ 2 * n + 4 ∧ (sm a = 2 * n + 4 → ∀ j, 2 ≤ g3 a j) := by
  obtain ⟨b, m, h⟩ := h
  have hb := cell_bx h
  have h0 := hb 0; have h1 := hb 1; have h2 := hb 2
  have hs := s3_gR m
  cases b
  · obtain ⟨e1, -, e2, e3⟩ := h
    have e1' : (s3 m : ℝ) + 1 = n := by exact_mod_cast e1
    refine ⟨g3 m i + 1, by omega, by rw [e2]; push_cast; ring, by linarith, by simp only [sm]; linarith, fun e j => ?_⟩
    have p0 : (0 : ℝ) ≤ (g3 m 0 : ℕ) := by positivity
    have p1 : (0 : ℝ) ≤ (g3 m 1 : ℕ) := by positivity
    have p2 : (0 : ℝ) ≤ (g3 m 2 : ℕ) := by positivity
    simp only [sm] at e
    fin_cases j <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;> linarith
  · obtain ⟨e1, -, e2, e3⟩ := h
    have e1' : (s3 m : ℝ) = n := by exact_mod_cast e1
    have low : 2 * (n : ℝ) + 2 ≤ sm a := by
      simp only [sm]
      fin_cases i <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] at e2 <;> linarith
    exact ⟨g3 m i + 1, by omega, by rw [e2]; push_cast; ring, low, by linarith, fun e => by linarith⟩

theorem act_none {n : ℕ} {a : R3} (h : Act n none a) : sm a = 2 * n + 3 ∧ ∀ i, g3 a i ≤ 2 * n + 2 := by
  obtain ⟨b, m, e1, hb, e2⟩ := h
  have e1' : (s3 m : ℝ) = n := by exact_mod_cast e1
  refine ⟨by rw [e2, e1'], fun i => ?_⟩
  have := (hb i).2
  have h3 : g3 m i ≤ s3 m := by rw [s3_g]; fin_cases i <;> simp <;> omega
  have : ((g3 m i : ℕ) : ℝ) ≤ s3 m := by exact_mod_cast h3
  linarith

theorem act_pos {n : ℕ} {i : Fin 3} {a : R3} (h : Act n (some i) a) : 0 < g3 a i := by
  obtain ⟨u, h1, h2, -⟩ := act_some h
  have : (1 : ℝ) ≤ u := by exact_mod_cast h1
  rw [h2]; linarith

/-- a point whose three coordinates are whole, with the right level, is a corner point -/
theorem mk_cand {n : ℕ} {a : R3} (x y z : ℕ) (h0 : a.1 = x) (h1 : a.2.1 = y) (h2 : a.2.2 = z) (h : isC n (x, y, z)) :
    ∃ p, isC n p ∧ a = toR p := ⟨_, h, by ext <;> simp [toR, h0, h1, h2]⟩

theorem lat_all {n : ℕ} {a : R3} (h0 : Act n (some 0) a) (h1 : Act n (some 1) a) (h2 : Act n (some 2) a) :
    ∃ p, isC n p ∧ a = toR p := by
  obtain ⟨u, u1, u2, l, r, f⟩ := act_some h0
  obtain ⟨v, v1, v2, -⟩ := act_some h1
  obtain ⟨w, w1, w2, -⟩ := act_some h2
  simp only [sm, u2, v2, w2] at l r
  have l' : 2 * n + 2 ≤ 2 * u + 2 * v + 2 * w := by exact_mod_cast l
  have r' : 2 * u + 2 * v + 2 * w ≤ 2 * n + 4 := by exact_mod_cast r
  refine mk_cand (2 * u) (2 * v) (2 * w) (by push_cast; exact u2) (by push_cast; exact v2) (by push_cast; exact w2) ?_
  simp only [isC, s3, Fin.forall_fin_succ, g3]; simp; omega

theorem lat_hex {n : ℕ} {a : R3} {i j : Fin 3} (hij : i ≠ j) (h0 : Act n none a) (h1 : Act n (some i) a)
    (h2 : g3 a j = 0 ∨ Act n (some j) a) : ∃ p, isC n p ∧ a = toR p := by
  have hv : ∃ v : ℕ, g3 a j = 2 * (v : ℝ) := by
    rcases h2 with h | h
    · exact ⟨0, by rw [h]; simp⟩
    · obtain ⟨v, -, v2, -⟩ := act_some h; exact ⟨v, v2⟩
  obtain ⟨u, u1, u2, -⟩ := act_some h1
  obtain ⟨v, v2⟩ := hv
  have nn := Act_nonneg h0
  obtain ⟨e, f⟩ := act_none h0

  have n0 := nn 0; have n1 := nn 1; have n2 := nn 2
  have f0 := f 0; have f1 := f 1; have f2 := f 2
  have hle : 2 * u + 2 * v ≤ 2 * n + 3 := by
    have : 2 * (u : ℝ) + 2 * v ≤ 2 * n + 3 := by
      rw [← u2, ← v2, ← e, sm]; fin_cases i <;> fin_cases j <;> simp at hij n0 n1 n2 ⊢ <;> linarith
    exact_mod_cast this
  obtain ⟨w, hw⟩ : ∃ w, w + 2 * u + 2 * v = 2 * n + 3 := ⟨2 * n + 3 - 2 * u - 2 * v, by omega⟩
  have hw' : (w : ℝ) + 2 * u + 2 * v = 2 * n + 3 := by exact_mod_cast hw
  have fu : 2 * u ≤ 2 * n + 2 := by omega
  have fin : ∀ x y z : ℕ, x % 2 + y % 2 + z % 2 = 1 → x + y + z = 2 * n + 3 → (x : ℝ) ≤ 2 * n + 2 → (y : ℝ) ≤ 2 * n + 2 →
      (z : ℝ) ≤ 2 * n + 2 → isC n (x, y, z) := by
    intro x y z h1 h2 h3 h4 h5
    refine Or.inr (Or.inl ⟨h1, h2, fun i => ?_⟩)
    fin_cases i
    · exact_mod_cast h3
    · exact_mod_cast h4
    · exact_mod_cast h5
  simp only [sm] at e
  fin_cases i <;> fin_cases j <;> simp at hij <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g3_0, g3_1, g3_2] at *
  · have c : a.2.2 = w := by linarith
    exact mk_cand (2 * u) (2 * v) w (by push_cast; exact u2) (by push_cast; exact v2) c
      (fin _ _ _ (by omega) (by omega) (by push_cast; linarith) (by push_cast; linarith) (by linarith))
  · have c : a.2.1 = w := by linarith
    exact mk_cand (2 * u) w (2 * v) (by push_cast; exact u2) c (by push_cast; exact v2)
      (fin _ _ _ (by omega) (by omega) (by push_cast; linarith) (by linarith) (by push_cast; linarith))
  · have c : a.2.2 = w := by linarith
    exact mk_cand (2 * v) (2 * u) w (by push_cast; exact v2) (by push_cast; exact u2) c
      (fin _ _ _ (by omega) (by omega) (by push_cast; linarith) (by push_cast; linarith) (by linarith))
  · have c : a.1 = w := by linarith
    exact mk_cand w (2 * u) (2 * v) c (by push_cast; exact u2) (by push_cast; exact v2)
      (fin _ _ _ (by omega) (by omega) (by linarith) (by push_cast; linarith) (by push_cast; linarith))
  · have c : a.2.1 = w := by linarith
    exact mk_cand (2 * v) w (2 * u) (by push_cast; exact v2) c (by push_cast; exact u2)
      (fin _ _ _ (by omega) (by omega) (by push_cast; linarith) (by linarith) (by push_cast; linarith))
  · have c : a.1 = w := by linarith
    exact mk_cand w (2 * v) (2 * u) c (by push_cast; exact v2) (by push_cast; exact u2)
      (fin _ _ _ (by omega) (by omega) (by linarith) (by push_cast; linarith) (by push_cast; linarith))

/-- on a wall or a ray: a coordinate 0, the other two even -/
theorem lat_wall {n : ℕ} {a : R3} {i j l : Fin 3} (hij : i ≠ j) (hil : i ≠ l) (hjl : j ≠ l) (h0 : g3 a l = 0)
    (h1 : Act n (some i) a) (h2 : g3 a j = 0 ∨ Act n (some j) a) : ∃ p, isC n p ∧ a = toR p := by
  have hv : ∃ v : ℕ, g3 a j = 2 * (v : ℝ) := by
    rcases h2 with h | h
    · exact ⟨0, by rw [h]; simp⟩
    · obtain ⟨v, -, v2, -⟩ := act_some h; exact ⟨v, v2⟩
  obtain ⟨u, u1, u2, l1, r1, f⟩ := act_some h1
  obtain ⟨v, v2⟩ := hv
  have hs : sm a = 2 * (u : ℝ) + 2 * v := by
    rw [← u2, ← v2, sm]; fin_cases i <;> fin_cases j <;> fin_cases l <;> simp at hij hil hjl h0 ⊢ <;> linarith
  have e : u + v = n + 1 := by
    have h3 : sm a ≠ 2 * n + 4 := fun h => by have := f h l; rw [h0] at this; norm_num at this
    rw [hs] at l1 r1 h3
    have a1 : 2 * n + 2 ≤ 2 * u + 2 * v := by exact_mod_cast l1
    have a2 : 2 * u + 2 * v ≤ 2 * n + 4 := by exact_mod_cast r1
    have a3 : 2 * u + 2 * v ≠ 2 * n + 4 := by exact_mod_cast h3
    omega
  have fin : ∀ x y z : ℕ, x % 2 = 0 → y % 2 = 0 → z % 2 = 0 → x + y + z = 2 * n + 2 → isC n (x, y, z) :=
    fun x y z h1 h2 h3 h4 => Or.inl ⟨h1, h2, h3, h4⟩
  fin_cases i <;> fin_cases j <;> fin_cases l <;> simp at hij hil hjl <;>
    simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, g3_0, g3_1, g3_2] at *
  · exact mk_cand (2 * u) (2 * v) 0 (by push_cast; exact u2) (by push_cast; exact v2) (by simpa using h0) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))
  · exact mk_cand (2 * u) 0 (2 * v) (by push_cast; exact u2) (by simpa using h0) (by push_cast; exact v2) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))
  · exact mk_cand (2 * v) (2 * u) 0 (by push_cast; exact v2) (by push_cast; exact u2) (by simpa using h0) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))
  · exact mk_cand 0 (2 * u) (2 * v) (by simpa using h0) (by push_cast; exact u2) (by push_cast; exact v2) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))
  · exact mk_cand (2 * v) 0 (2 * u) (by push_cast; exact v2) (by simpa using h0) (by push_cast; exact u2) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))
  · exact mk_cand 0 (2 * v) (2 * u) (by simpa using h0) (by push_cast; exact v2) (by push_cast; exact u2) (fin _ _ _ (by omega) (by omega) (by omega) (by omega))

/-! ### When two planes through a point are equal: exact normals -/

def zv0 : ZV := ((0, 0), (0, 0), (0, 0))
/-- two cell kinds have parallel planes: the normals over ℤ[φ] have cross product 0 -/
def parP (x y : Tet × Option (Fin 3)) : Prop := zvCross (cov (hv x.2) x.1) (cov (hv y.2) y.1) = zv0
instance (x y : Tet × Option (Fin 3)) : Decidable (parP x y) := by unfold parP; exact decZV _ _

theorem cross_iff (u v : ZV) (hv0 : evV v ≠ 0) : zvCross u v = zv0 ↔ ∃ l : ℝ, evV u = l • evV v := by
  have e : zvCross u v = zv0 ↔ (ev u.2.1 * ev v.2.2 - ev u.2.2 * ev v.2.1 = 0 ∧ ev u.2.2 * ev v.1 - ev u.1 * ev v.2.2 = 0 ∧
      ev u.1 * ev v.2.1 - ev u.2.1 * ev v.1 = 0) := by
    simp only [zvCross, zv0, Prod.mk.injEq]
    simp only [← ev_mul, ← ev_sub, ev_eq_zero_iff, Prod.ext_iff]
  rw [e]
  simp only [evV] at hv0 ⊢
  generalize ev u.1 = u1; generalize ev u.2.1 = u2; generalize ev u.2.2 = u3
  generalize ev v.1 = v1 at *; generalize ev v.2.1 = v2 at *; generalize ev v.2.2 = v3 at *
  constructor
  · rintro ⟨h1, h2, h3⟩
    by_cases a1 : v1 = 0
    · by_cases a2 : v2 = 0
      · have a3 : v3 ≠ 0 := by rintro rfl; exact hv0 (by rw [a1, a2]; rfl)
        subst a1 a2
        have b1 : u1 = 0 := by simpa [a3] using h2
        have b2 : u2 = 0 := by simpa [a3] using h1
        exact ⟨u3 / v3, by ext <;> simp [b1, b2, a3]⟩
      · subst a1
        have b1 : u1 = 0 := by simpa [a2] using h3
        exact ⟨u2 / v2, by ext <;> simp [b1, a2]; field_simp; linarith⟩
    · refine ⟨u1 / v1, ?_⟩
      ext
      · simp [a1]
      · simp; field_simp; linarith
      · simp; field_simp; linarith
  · rintro ⟨l, h⟩
    simp only [Prod.smul_mk, smul_eq_mul, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl, rfl⟩ := h
    refine ⟨by ring, by ring, by ring⟩

theorem pl_eq_iff {x y : Tet × Option (Fin 3)} (hx : det x.1 ≠ (0, 0)) (hy : det y.1 ≠ (0, 0)) (X : R3) :
    pl x.1 x.2 X = pl y.1 y.2 X ↔ parP x y := by
  rw [parP, cross_iff _ _ (nrm_ne hy y.2)]
  constructor
  · intro h
    obtain ⟨p, q, hp, hq, hpq⟩ := dirs (nrm_ne hy y.2)
    have k : ∀ p, pdot (nrmv y.1 y.2) p = 0 → pdot (nrmv x.1 x.2) p = 0 := by
      intro p hp
      have h1 : X + p ∈ pl y.1 y.2 X := by change pdot _ _ = pdot _ _; rw [pdot_add, hp, add_zero]
      rw [← h] at h1
      change pdot _ _ = pdot _ _ at h1
      rw [pdot_add] at h1; linarith
    exact hpq _ (k p hp) (k q hq)
  · rintro ⟨l, h⟩
    exact plane_eq (nrm_ne hx x.2) h rfl rfl

/-! ### The corners, decided by cone and pattern -/

/-- the cones that contain a point of the cone of T with the pattern q -/
def around (B : List Tet) (T : Tet) (q : P3) : List Tet := B.filter (fun T' => ∀ i, g3 q i ≠ 0 → ∃ j, g3 T' j = g3 T i)
/-- the kind τ of the cone of T' has a cell at the point with the pattern q in the cone of T -/
def dCond (T T' : Tet) (q : P3) : Option (Fin 3) → Prop
  | none => aP q none
  | some j => ∃ i, g3 q i = 2 ∧ g3 T' j = g3 T i
instance (T T' : Tet) (q : P3) (τ : Option (Fin 3)) : Decidable (dCond T T' q τ) := by cases τ <;> unfold dCond <;> infer_instance
/-- the kinds of cells at that point, cone by cone -/
def DL (B : List Tet) (T : Tet) (q : P3) : List (Tet × Option (Fin 3)) :=
  (around B T q).flatMap (fun T' => ([none, some 0, some 1, some 2] : List (Option (Fin 3))).filterMap (fun τ =>
    if dCond T T' q τ then some (T', τ) else none))
/-- three of them have pairwise different planes -/
def Cnr (B : List Tet) (T : Tet) (q : P3) : Prop :=
  ∃ x ∈ DL B T q, ∃ y ∈ DL B T q, ¬ parP x y ∧ ∃ z ∈ DL B T q, ¬ parP x z ∧ ¬ parP y z
instance (B : List Tet) (T : Tet) (q : P3) : Decidable (Cnr B T q) := by unfold Cnr; infer_instance

theorem mem_around {T T' : Tet} {q : P3} : T' ∈ around B T q ↔ T' ∈ B ∧ ∀ i, g3 q i ≠ 0 → ∃ j, g3 T' j = g3 T i := by
  simp only [around, List.mem_filter, decide_eq_true_eq]

theorem mem_DL {T T' : Tet} {q : P3} {τ : Option (Fin 3)} : (T', τ) ∈ DL B T q ↔ T' ∈ around B T q ∧
    dCond T T' q τ := by
  simp only [DL, List.mem_flatMap, List.mem_filterMap]
  constructor
  · rintro ⟨S, hS, σ, -, h⟩
    split_ifs at h with h'
    simp only [Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    exact ⟨hS, h'⟩
  · rintro ⟨h1, h2⟩
    refine ⟨T', h1, τ, ?_, by rw [ite_eq_left h2]⟩
    rcases τ with _ | i
    · simp
    · fin_cases i <;> simp

theorem build_inj (hB : IsBuild B k) {T : Tet} (hT : T ∈ B) : ∀ i j, g3 T i = g3 T j → i = j := by
  obtain ⟨⟨w, Ry, h⟩, -⟩ := hB; exact (h.2 T hT).2.1

theorem pat_ne {p : P3} {i : Fin 3} : g3 (pat p) i ≠ 0 ↔ g3 p i ≠ 0 := by
  rw [g3_pat]; rcases rd_cases (g3 p i) with h | h | h <;> omega

/-- the point of T' at the same place -/
theorem move (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) {p : P3} (h : T' ∈ around B T (pat p)) :
    ∃ σ : Equiv.Perm (Fin 3), L T' (toR (act σ p)) = L T (toR p) ∧ ∀ j, g3 p j ≠ 0 → g3 T' (σ j) = g3 T j := by
  obtain ⟨σ, hσ⟩ := match_perm (T := T') (T' := T) (build_inj hB hT)
  have h1 : ∀ j, g3 p j ≠ 0 → g3 T' (σ j) = g3 T j := fun j hj => hσ j (by
    obtain ⟨i, hi⟩ := (mem_around.mp h).2 j (pat_ne.mpr hj); exact ⟨i, hi.symm⟩)
  refine ⟨σ, ?_, h1⟩
  rw [toR_act]; exact L_act (fun j hj => h1 j (by rw [g3_toR] at hj; exact_mod_cast hj))

theorem around_of (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) {p : P3} {a : R3} (ha : ∀ i, 0 ≤ g3 a i)
    (e : L T' a = L T (toR p)) : T' ∈ around B T (pat p) ∧ ∃ π : Equiv.Perm (Fin 3), a = toR (act π p) ∧
      ∀ j, g3 p j ≠ 0 → g3 T' (π j) = g3 T j := by
  obtain ⟨π, h1, h2⟩ := trans_cone hB hT' hT ha (toR_nonneg p) e
  have h3 : ∀ j, g3 p j ≠ 0 → g3 T' (π j) = g3 T j := fun j hj => h2 j (by rw [g3_toR]; exact_mod_cast hj)
  exact ⟨mem_around.mpr ⟨hT', fun i hi => ⟨π i, h3 i (pat_ne.mp hi)⟩⟩, π, by rw [h1, toR_act], h3⟩

theorem facePlane_cand (hB : IsBuild B k) {n : ℕ} {T : Tet} (hT : T ∈ B) {p : P3} (hp : isC n p) (P : Set R3) :
    FacePlane (filled B n) P (L T (toR p)) ↔ ∃ x ∈ DL B T (pat p), P = pl x.1 x.2 (L T (toR p)) := by
  rw [facePlane_iff hB]
  constructor
  · rintro ⟨T', hT', a, e, τ, hA, hP⟩
    obtain ⟨h1, π, rfl, h3⟩ := around_of hB hT hT' (Act_nonneg hA) e.symm
    refine ⟨(T', τ), mem_DL.mpr ⟨h1, ?_⟩, hP⟩
    rcases τ with _ | j
    · have := Act_act π.symm hA
      rw [← toR_act, act_symm] at this
      exact (act_cand hp none).mp this
    · have := Act_act π.symm hA
      rw [← toR_act, act_symm] at this
      have h4 : g3 (pat p) (π.symm j) = 2 := (act_cand hp (some (π.symm j))).mp this
      refine ⟨π.symm j, h4, ?_⟩
      rw [← h3 _ (pat_ne.mp (by rw [h4]; norm_num)), Equiv.apply_symm_apply]
  · rintro ⟨⟨T', τ⟩, hx, hP⟩
    obtain ⟨h1, h2⟩ := mem_DL.mp hx
    obtain ⟨σ, e, hσ⟩ := move hB hT h1
    have hT' := (mem_around.mp h1).1
    refine ⟨T', hT', _, e.symm, τ, ?_, hP⟩
    rw [toR_act]
    rcases τ with _ | j
    · exact Act_act σ ((act_cand hp none).mpr h2)
    · obtain ⟨i, hi, hj⟩ := h2
      have : j = σ i := build_inj hB hT' _ _ (by rw [hj, hσ i (pat_ne.mp (by rw [hi]; norm_num))])
      subst this
      exact Act_act σ ((act_cand hp (some i)).mpr hi)

/-- **Which corner points of the cells are corners of the surface**: a finite exact test on the cone and the pattern. -/
theorem corner_iff (hB : IsBuild B k) {n : ℕ} {T : Tet} (hT : T ∈ B) {p : P3} (hp : isC n p) :
    IsCorner (filled B n) (L T (toR p)) ↔ Cnr B T (pat p) := by
  have hd : ∀ x ∈ DL B T (pat p), det x.1 ≠ (0, 0) := fun x hx =>
    build_det hB (mem_around.mp (mem_DL (τ := x.2).mp hx).1).1
  simp only [IsCorner, facePlane_cand hB hT hp]
  constructor
  · rintro ⟨_, _, _, ⟨x, hx, rfl⟩, ⟨y, hy, rfl⟩, ⟨z, hz, rfl⟩, h1, h2, h3⟩
    exact ⟨x, hx, y, hy, fun h => h1 ((pl_eq_iff (hd x hx) (hd y hy) _).mpr h), z, hz,
      fun h => h2 ((pl_eq_iff (hd x hx) (hd z hz) _).mpr h), fun h => h3 ((pl_eq_iff (hd y hy) (hd z hz) _).mpr h)⟩
  · rintro ⟨x, hx, y, hy, h1, z, hz, h2, h3⟩
    exact ⟨_, _, _, ⟨x, hx, rfl⟩, ⟨y, hy, rfl⟩, ⟨z, hz, rfl⟩, fun h => h1 ((pl_eq_iff (hd x hx) (hd y hy) _).mp h),
      fun h => h2 ((pl_eq_iff (hd x hx) (hd z hz) _).mp h), fun h => h3 ((pl_eq_iff (hd y hy) (hd z hz) _).mp h)⟩

theorem three_kinds : ∀ s t u : Option (Fin 3), s ≠ t → s ≠ u → t ≠ u →
    ((none ∈ [s, t, u]) ∧ ∃ i j, i ≠ j ∧ some i ∈ [s, t, u] ∧ some j ∈ [s, t, u]) ∨
    (some 0 ∈ [s, t, u] ∧ some 1 ∈ [s, t, u] ∧ some 2 ∈ [s, t, u]) := by
  intro s t u h1 h2 h3
  rcases s with _ | s
  · rcases t with _ | t
    · exact absurd rfl h1
    · rcases u with _ | u
      · exact absurd rfl h2
      · exact Or.inl ⟨by simp, t, u, fun e => h3 (by rw [e]), by simp, by simp⟩
  · rcases t with _ | t
    · rcases u with _ | u
      · exact absurd rfl h3
      · exact Or.inl ⟨by simp, s, u, fun e => h2 (by rw [e]), by simp, by simp⟩
    · rcases u with _ | u
      · exact Or.inl ⟨by simp, s, t, fun e => h1 (by rw [e]), by simp, by simp⟩
      · right; fin_cases s <;> fin_cases t <;> fin_cases u <;> simp at h1 h2 h3 ⊢

/-- **Every corner of the surface is a corner point of the cells.** -/
theorem corner_lattice (hB : IsBuild B k) {n : ℕ} {X : R3} (h : IsCorner (filled B n) X) :
    ∃ T ∈ B, ∃ p, isC n p ∧ X = L T (toR p) := by
  obtain ⟨P, Q, R, hP, hQ, hR, h12, h13, h23⟩ := h
  rw [facePlane_iff hB] at hP hQ hR
  obtain ⟨T, hT, a, e1, τ1, A1, rfl⟩ := hP
  obtain ⟨T2, hT2, a2, e2, τ2, A2, rfl⟩ := hQ
  obtain ⟨T3, hT3, a3, e3, τ3, A3, rfl⟩ := hR
  subst e1
  suffices h : ∃ p, isC n p ∧ a = toR p by
    obtain ⟨p, hp, rfl⟩ := h; exact ⟨T, hT, p, hp, rfl⟩
  have ha := Act_nonneg A1
  -- carry the kinds of the other cones into the frame of T
  have carry : ∀ T' : Tet, ∃ φ : Option (Fin 3) → Option (Fin 3), Function.Injective φ ∧
      ∀ a' τ, T' ∈ B → L T a = L T' a' → Act n τ a' → Act n (φ τ) a := by
    intro T'
    by_cases h : T' ∈ B ∧ ∃ a', (∀ i, 0 ≤ g3 a' i) ∧ L T a = L T' a'
    · obtain ⟨h1, b, hb, e⟩ := h
      obtain ⟨π, h3, -⟩ := trans_cone hB hT h1 ha hb e
      refine ⟨Option.map π, Option.map_injective π.injective, fun a' τ _ e' hA => ?_⟩
      have : a' = b := L_inj (build_det hB h1) (e'.symm.trans e)
      subst this; rw [h3]; exact Act_act π hA
    · exact ⟨id, Function.injective_id, fun a' τ h1 e' hA => absurd ⟨h1, a', Act_nonneg hA, e'⟩ h⟩
  choose φ hφ hφA using carry
  have S1 := hφA T a τ1 hT rfl A1
  have S2 := hφA T2 a2 τ2 hT2 e2 A2
  have S3 := hφA T3 a3 τ3 hT3 e3 A3
  have n12 : φ T τ1 = φ T2 τ2 → T ≠ T2 := by rintro h rfl; exact h12 (by rw [hφ T h])
  have n13 : φ T τ1 = φ T3 τ3 → T ≠ T3 := by rintro h rfl; exact h13 (by rw [hφ T h])
  have n23 : φ T2 τ2 = φ T3 τ3 → T2 ≠ T3 := by rintro h rfl; exact h23 (by rw [hφ T2 h])
  generalize φ T τ1 = s at *; generalize φ T2 τ2 = t at *; generalize φ T3 τ3 = u at *
  by_cases hz : ∃ l, g3 a l = 0
  · obtain ⟨l, hl⟩ := hz
    have hne : ∀ {i}, Act n (some i) a → i ≠ l := fun h e => by subst e; exact (act_pos h).ne' hl
    have two : ∀ s t, s ≠ t → Act n s a → Act n t a → ∃ p, isC n p ∧ a = toR p := by
      rintro (_ | i) (_ | j) h hs ht
      · exact absurd rfl h
      · exact lat_hex (hne ht) hs ht (Or.inl hl)
      · exact lat_hex (hne hs) ht hs (Or.inl hl)
      · exact lat_wall (fun e => h (by rw [e])) (hne hs) (hne ht) hl hs (Or.inr ht)
    by_cases h1 : s = t
    · by_cases h2 : s = u
      · subst h1 h2
        have hz2 : ∃ l', l' ≠ l ∧ g3 a l' = 0 := by
          by_contra hno; push Not at hno
          have sh : ∀ T' ∈ B, ∀ a', (∀ i, 0 ≤ g3 a' i) → L T a = L T' a' → ∀ j, j ≠ l → ∃ j', g3 T j = g3 T' j' := by
            intro T' hT' a' ha' e j hj
            obtain ⟨π, e1, e2⟩ := trans_cone hB hT' hT ha' ha e.symm
            exact ⟨π j, (e2 j (hno j hj)).symm⟩
          obtain ⟨T', -, -, -, huni⟩ := nbr_mem hB hT l
          have q2 := huni T2 hT2 (n12 rfl).symm (sh T2 hT2 a2 (Act_nonneg A2) e2)
          have q3 := huni T3 hT3 (n13 rfl).symm (sh T3 hT3 a3 (Act_nonneg A3) e3)
          exact n23 rfl (q2.trans q3.symm)
        obtain ⟨l', hl1, hl2⟩ := hz2
        rcases s with _ | i
        · exfalso
          obtain ⟨e, f⟩ := act_none S1
          have f0 := f 0; have f1 := f 1; have f2 := f 2
          simp only [sm] at e
          fin_cases l <;> fin_cases l' <;> simp at hl1 <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] at hl hl2 <;> linarith
        · have : i ≠ l' := fun e => by subst e; exact (act_pos S1).ne' hl2
          exact lat_wall this (hne S1) hl1 hl S1 (Or.inl hl2)
      · exact two s u h2 S1 S3
    · exact two s t h1 S1 S2
  · push Not at hz
    have same : ∀ T' ∈ B, ∀ a', (∀ i, 0 ≤ g3 a' i) → L T a = L T' a' → T = T' := by
      intro T' hT' a' ha' e
      by_contra hne
      obtain ⟨i, hi⟩ := missing_ray hB hT hT' hne
      exact hz i (cross_zero hB hT hT' ha ha' e hi)
    have q2 := same T2 hT2 a2 (Act_nonneg A2) e2
    have q3 := same T3 hT3 a3 (Act_nonneg A3) e3
    have al : ∀ r, r ∈ [s, t, u] → Act n r a := by
      intro r hr; simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
      rcases hr with rfl | rfl | rfl <;> assumption
    rcases three_kinds s t u (fun h => n12 h q2) (fun h => n13 h q3) (fun h => n23 h (q2.symm.trans q3)) with
      ⟨h0, i, j, hij, h1, h2⟩ | ⟨h0, h1, h2⟩
    · exact lat_hex hij (al _ h0) (al _ h1) (Or.inr (al _ h2))
    · exact lat_all (al _ h0) (al _ h1) (al _ h2)

/-! ### Counting points in space -/

def patsL : List P3 := [(2, 2, 2), (2, 2, 0), (2, 0, 2), (0, 2, 2), (2, 0, 0), (0, 2, 0), (0, 0, 2), (1, 2, 2), (2, 1, 2),
  (2, 2, 1), (1, 2, 0), (1, 0, 2), (2, 1, 0), (0, 1, 2), (2, 0, 1), (0, 2, 1)]

theorem pat_mem {n : ℕ} {p : P3} (h : isC n p) : pat p ∈ patsL.toFinset := by
  obtain ⟨x, y, z⟩ := p
  rw [isC] at h
  have h' := h
  simp only [s3, Fin.forall_fin_succ, g3] at h
  simp at h
  simp only [pat]
  rcases rd_cases x with hx | hx | hx <;> rcases rd_cases y with hy | hy | hy <;> rcases rd_cases z with hz | hz | hz <;>
    rw [hx.1, hy.1, hz.1] <;> first | (exfalso; omega) | decide

/-- the number of corner points of one cone with the pattern q -/
def Nq (n : ℕ) (q : P3) : ℕ := ((cand n).filter (fun p => pat p = q)).card
/-- the weight of a pattern: each cone counts 120 divided by the number of cones at the point -/
def Wq (B : List Tet) (f : Tet → P3 → Prop) [∀ T q, Decidable (f T q)] (q : P3) : ℕ :=
  (B.map (fun T => if f T q then 120 / (around B T q).length else 0)).sum

/-- **Counting points in space.** f: a condition on cone and pattern that depends only on the point. Each point that
satisfies it is counted once, by sharing it equally among the cones that contain it. -/
theorem count_points (hB : IsBuild B k) (hnd : B.Nodup) (n : ℕ) (f : Tet → P3 → Prop) [∀ T q, Decidable (f T q)]
    (hc : ∀ T ∈ B, ∀ T' ∈ B, ∀ p p', isC n p → isC n p' → L T (toR p) = L T' (toR p') → f T (pat p) → f T' (pat p'))
    (hm : ∀ T ∈ B, ∀ q ∈ patsL, (around B T q).length ∣ 120) :
    120 * {X | ∃ T ∈ B, ∃ p, isC n p ∧ X = L T (toR p) ∧ f T (pat p)}.ncard = ∑ q ∈ patsL.toFinset, Wq B f q * Nq n q := by
  classical
  set F : Finset (Tet × P3) := (B.toFinset ×ˢ cand n).filter (fun x => f x.1 (pat x.2)) with hF
  let g : Tet × P3 → R3 := fun x => L x.1 (toR x.2)
  let μ : Tet × P3 → ℕ := fun x => (around B x.1 (pat x.2)).length
  have mF : ∀ x, x ∈ F ↔ x.1 ∈ B ∧ isC n x.2 ∧ f x.1 (pat x.2) := fun x => by
    simp only [hF, mem_filter, mem_product, List.mem_toFinset, mem_cand, and_assoc]
  have hS : {X | ∃ T ∈ B, ∃ p, isC n p ∧ X = L T (toR p) ∧ f T (pat p)} = ((F.image g : Finset R3) : Set R3) := by
    ext X
    simp only [Set.mem_ofPred_eq, coe_image, Set.mem_image, mem_coe, mF]
    constructor
    · rintro ⟨T, hT, p, hp, rfl, h⟩; exact ⟨(T, p), ⟨hT, hp, h⟩, rfl⟩
    · rintro ⟨⟨T, p⟩, ⟨hT, hp, h⟩, rfl⟩; exact ⟨T, hT, p, hp, rfl, h⟩
  have fib : ∀ x ∈ F, (F.filter (fun y => g y = g x)).card = μ x := by
    rintro ⟨T, p⟩ hx
    obtain ⟨hT, hp, hf⟩ := (mF _).mp hx
    have h1 : ((F.filter (fun y => g y = g (T, p))).image Prod.fst) = (around B T (pat p)).toFinset := by
      ext T'
      simp only [mem_image, mem_filter, mF, List.mem_toFinset]
      constructor
      · rintro ⟨⟨T', p'⟩, ⟨⟨hT', hp', -⟩, e⟩, rfl⟩
        exact (around_of hB hT hT' (toR_nonneg p') e).1
      · intro h
        obtain ⟨σ, e, -⟩ := move hB hT h
        have hT' := (mem_around.mp h).1
        exact ⟨(T', act σ p), ⟨⟨hT', isC_act σ hp, hc T hT T' hT' _ _ hp (isC_act σ hp) e.symm hf⟩, e⟩, rfl⟩
    have h2 := congrArg Finset.card h1
    rw [card_image_of_injOn, List.toFinset_card_of_nodup (by unfold around; exact hnd.filter _)] at h2
    · exact h2
    · rintro ⟨T1, p1⟩ h1 ⟨T2, p2⟩ h2 e
      simp only [coe_filter, mF, Set.mem_ofPred_eq] at h1 h2
      simp only at e; subst e
      have := toR_inj (L_inj (build_det hB h1.1.1) (h1.2.trans h2.2.symm)); simp only at this; rw [this]
  have s1 : ∑ x ∈ F, 120 / μ x = 120 * (F.image g).card := by
    rw [← Finset.sum_fiberwise_of_maps_to (g := g) (t := F.image g) (fun x hx => mem_image_of_mem g hx)]
    rw [mul_comm, ← smul_eq_mul, ← Finset.sum_const]
    refine Finset.sum_congr rfl (fun y hy => ?_)
    obtain ⟨x0, hx0, rfl⟩ := mem_image.mp hy
    have : ∀ x ∈ F.filter (fun y => g y = g x0), 120 / μ x = 120 / μ x0 := by
      intro x hx
      obtain ⟨h1, h2⟩ := mem_filter.mp hx
      rw [← fib x h1, ← fib x0 hx0, h2]
    rw [Finset.sum_congr rfl this, Finset.sum_const, fib x0 hx0, smul_eq_mul]
    obtain ⟨hT, hp, -⟩ := (mF _).mp hx0
    exact Nat.mul_div_cancel' (hm _ hT _ (List.mem_toFinset.mp (pat_mem hp)))
  rw [hS, Set.ncard_coe_finset, ← s1, hF, Finset.sum_filter, Finset.sum_product]
  have s2 : ∀ T ∈ B.toFinset, ∑ p ∈ cand n, (if f T (pat p) then 120 / μ (T, p) else 0) =
      ∑ q ∈ patsL.toFinset, (if f T q then 120 / (around B T q).length else 0) * Nq n q := by
    intro T _
    rw [← Finset.sum_fiberwise_of_maps_to (g := pat) (t := patsL.toFinset) (fun p hp => pat_mem (mem_cand.mp hp))]
    refine Finset.sum_congr rfl (fun q _ => ?_)
    rw [Finset.sum_congr rfl (g := fun _ => if f T q then 120 / (around B T q).length else 0)
      (fun p hp => by rw [← (mem_filter.mp hp).2]), Finset.sum_const, smul_eq_mul, mul_comm]
    rfl
  rw [Finset.sum_congr rfl s2, Finset.sum_comm]
  refine Finset.sum_congr rfl (fun q _ => ?_)
  rw [← Finset.sum_mul, Wq, List.sum_toFinset _ hnd]

/-! ### The number of corner points of each pattern -/

theorem rd2 {x : ℕ} : rd x = 2 ↔ x % 2 = 0 ∧ 2 ≤ x := by rcases rd_cases x with h | h | h <;> omega
theorem rd1 {x : ℕ} : rd x = 1 ↔ x % 2 = 1 := by rcases rd_cases x with h | h | h <;> omega
theorem rd0 {x : ℕ} : rd x = 0 ↔ x = 0 := by rcases rd_cases x with h | h | h <;> omega

theorem Nq_act (π : Equiv.Perm (Fin 3)) (n : ℕ) (q : P3) : Nq n (act π q) = Nq n q := by
  have h : ∀ (π : Equiv.Perm (Fin 3)) q, Nq n q ≤ Nq n (act π q) := by
    intro π q
    refine Finset.card_le_card_of_injOn (act π) ?_ (act_inj π).injOn
    intro p hp
    simp only [coe_filter, Set.mem_ofPred_eq, mem_cand] at hp ⊢
    exact ⟨isC_act π hp.1, by rw [pat_act, hp.2]⟩
  refine le_antisymm ?_ (h π q)
  have := h π.symm (act π q); rwa [act_symm] at this

theorem Nq_222 (n : ℕ) : Nq n (2, 2, 2) = n ^ 2 := by
  have e : (cand n).filter (fun p => pat p = (2, 2, 2)) =
      (layerD n).image (fun m => (2 * m.1 + 2, 2 * m.2.1 + 2, 2 * m.2.2 + 2)) ∪
      ((layerD (n - 1)).filter (fun _ => 1 ≤ n)).image (fun m => (2 * m.1 + 2, 2 * m.2.1 + 2, 2 * m.2.2 + 2)) := by
    ext ⟨x, y, z⟩
    simp only [mem_filter, mem_cand, pat, Prod.mk.injEq, rd2, mem_union, mem_image, mem_layerD', isC, s3, Prod.exists,
      Fin.forall_fin_succ, g3]
    simp
    constructor
    · rintro ⟨h, h1, h2, h3⟩
      rcases h with h | h | h
      · right; exact ⟨x / 2 - 1, y / 2 - 1, z / 2 - 1, by omega, by omega, by omega, by omega⟩
      · omega
      · left; exact ⟨x / 2 - 1, y / 2 - 1, z / 2 - 1, by omega, by omega, by omega, by omega⟩
    · rintro (⟨a, b, c, h, rfl, rfl, rfl⟩ | ⟨a, b, c, h, rfl, rfl, rfl⟩) <;> omega
  have hi : Function.Injective (fun m : P3 => ((2 * m.1 + 2, 2 * m.2.1 + 2, 2 * m.2.2 + 2) : P3)) := by
    rintro ⟨a, b, c⟩ ⟨a', b', c'⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
  rw [Nq, e, card_union_of_disjoint, card_image_of_injective _ hi, card_image_of_injective _ hi]
  · have h1 := card_layerD n
    rcases n with _ | n
    · simp at h1 ⊢; simpa using h1
    · have h2 := card_layerD n
      simp only [Nat.add_sub_cancel, Nat.le_add_left, filter_true]
      have : 2 * ((layerD (n + 1)).card + (layerD n).card) = 2 * (n + 1) ^ 2 := by rw [mul_add, h1, h2]; ring
      omega
  · rw [disjoint_left]
    rintro _ h1 h2
    obtain ⟨⟨a, b, c⟩, h3, rfl⟩ := mem_image.mp h1
    obtain ⟨⟨a', b', c'⟩, h4, e⟩ := mem_image.mp h2
    rw [mem_layerD'] at h3
    rw [mem_filter, mem_layerD'] at h4
    simp only [s3, Prod.mk.injEq] at *; omega

theorem Nq_220 (n : ℕ) : Nq n (2, 2, 0) = n := by
  have e : (cand n).filter (fun p => pat p = (2, 2, 0)) = (range n).image (fun i => (2 * i + 2, 2 * (n - i), 0)) := by
    ext ⟨x, y, z⟩
    simp only [mem_filter, mem_cand, pat, Prod.mk.injEq, rd2, rd0, mem_image, mem_range, isC, s3, Fin.forall_fin_succ, g3]
    simp
    constructor
    · rintro ⟨h, h1, h2, h3⟩; exact ⟨x / 2 - 1, by omega, by omega, by omega, by omega⟩
    · rintro ⟨i, h, rfl, rfl, rfl⟩; omega
  rw [Nq, e, card_image_of_injective, card_range]
  intro i j h; simp only [Prod.mk.injEq] at h; omega

theorem Nq_200 (n : ℕ) : Nq n (2, 0, 0) = 1 := by
  rw [Nq, card_eq_one]
  refine ⟨(2 * n + 2, 0, 0), ?_⟩
  ext ⟨x, y, z⟩
  simp only [mem_filter, mem_cand, pat, Prod.mk.injEq, rd2, rd0, mem_singleton, isC, s3, Fin.forall_fin_succ, g3]
  simp; omega

theorem Nq_122 (n : ℕ) : 2 * Nq n (1, 2, 2) = n * (n + 1) := by
  have e : (cand n).filter (fun p => pat p = (1, 2, 2)) =
      (layerD n).image (fun m => (2 * m.1 + 1, 2 * m.2.1 + 2, 2 * m.2.2 + 2)) := by
    ext ⟨x, y, z⟩
    simp only [mem_filter, mem_cand, pat, Prod.mk.injEq, rd2, rd1, mem_image, mem_layerD', isC, s3, Prod.exists,
      Fin.forall_fin_succ, g3]
    simp
    constructor
    · rintro ⟨h, h1, h2, h3⟩; exact ⟨x / 2, y / 2 - 1, z / 2 - 1, by omega, by omega, by omega, by omega⟩
    · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  rw [Nq, e, card_image_of_injective, card_layerD]
  rintro ⟨a, b, c⟩ ⟨a', b', c'⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega

theorem Nq_120 (n : ℕ) : Nq n (1, 2, 0) = n + 1 := by
  have e : (cand n).filter (fun p => pat p = (1, 2, 0)) = (range (n + 1)).image (fun i => (2 * i + 1, 2 * (n + 1 - i), 0)) := by
    ext ⟨x, y, z⟩
    simp only [mem_filter, mem_cand, pat, Prod.mk.injEq, rd2, rd1, rd0, mem_image, mem_range, isC, s3, Fin.forall_fin_succ, g3]
    simp
    constructor
    · rintro ⟨h, h1, h2, h3⟩; exact ⟨x / 2, by omega, by omega, by omega, by omega⟩
    · rintro ⟨i, h, rfl, rfl, rfl⟩; omega
  rw [Nq, e, card_image_of_injective, card_range]
  intro i j h; simp only [Prod.mk.injEq] at h; omega

/-- the five classes of corner points: inside a cone with three even entries (0) or one odd (3), inside a wall with two even
entries (1) or one odd (4), on a ray (2) -/
def clq (q : P3) : Fin 5 :=
  let z := (if q.1 = 0 then 1 else 0) + (if q.2.1 = 0 then 1 else 0) + (if q.2.2 = 0 then 1 else 0)
  let o := (if q.1 = 1 then 1 else 0) + (if q.2.1 = 1 then 1 else 0) + (if q.2.2 = 1 then 1 else 0)
  if z = 2 then 2 else if z = 1 then (if o = 0 then 1 else 4) else (if o = 0 then 0 else 3)
def rep : Fin 5 → P3 := ![(2, 2, 2), (2, 2, 0), (2, 0, 0), (1, 2, 2), (1, 2, 0)]
def NV (n : ℕ) : Fin 5 → ℕ := ![2 * n ^ 2, 2 * n, 2, n * (n + 1), 2 * (n + 1)]
theorem rep_perm : ∀ q ∈ patsL, ∃ π : Equiv.Perm (Fin 3), q = act π (rep (clq q)) := by decide +kernel
theorem Nq_eq (n : ℕ) {q : P3} (hq : q ∈ patsL) : 2 * Nq n q = NV n (clq q) := by
  obtain ⟨π, h⟩ := rep_perm q hq
  have h1 : Nq n q = Nq n (rep (clq q)) := by conv_lhs => rw [h]
                                              exact Nq_act π n _
  rw [h1]
  generalize clq q = c
  fin_cases c
  · change 2 * Nq n (2, 2, 2) = 2 * n ^ 2; rw [Nq_222]
  · change 2 * Nq n (2, 2, 0) = 2 * n; rw [Nq_220]
  · change 2 * Nq n (2, 0, 0) = 2; rw [Nq_200]
  · change 2 * Nq n (1, 2, 2) = n * (n + 1); rw [Nq_122]
  · change 2 * Nq n (1, 2, 0) = 2 * (n + 1); rw [Nq_120]

/-- the weight of a class -/
def Wc (B : List Tet) (f : Tet → P3 → Prop) [∀ T q, Decidable (f T q)] (c : Fin 5) : ℕ :=
  ((patsL.filter (fun q => clq q = c)).map (Wq B f)).sum

/-- the patterns of a class -/
def cls : Fin 5 → List P3 := ![[(2, 2, 2)], [(2, 2, 0), (2, 0, 2), (0, 2, 2)], [(2, 0, 0), (0, 2, 0), (0, 0, 2)],
  [(1, 2, 2), (2, 1, 2), (2, 2, 1)], [(1, 2, 0), (1, 0, 2), (2, 1, 0), (0, 1, 2), (2, 0, 1), (0, 2, 1)]]
theorem cls_eq : ∀ c : Fin 5, patsL.filter (fun q => clq q = c) = cls c := by decide +kernel
theorem Wc_eq (B : List Tet) (f : Tet → P3 → Prop) [∀ T q, Decidable (f T q)] (c : Fin 5) :
    Wc B f c = ((cls c).map (Wq B f)).sum := by rw [Wc, cls_eq]

theorem count_classes (hB : IsBuild B k) (hnd : B.Nodup) (n : ℕ) (f : Tet → P3 → Prop) [∀ T q, Decidable (f T q)]
    (hc : ∀ T ∈ B, ∀ T' ∈ B, ∀ p p', isC n p → isC n p' → L T (toR p) = L T' (toR p') → f T (pat p) → f T' (pat p'))
    (hm : ∀ T ∈ B, ∀ q ∈ patsL, (around B T q).length ∣ 120) (v : Fin 5 → ℕ) (hv : ∀ c, Wc B f c = 120 * v c) :
    2 * {X | ∃ T ∈ B, ∃ p, isC n p ∧ X = L T (toR p) ∧ f T (pat p)}.ncard =
      v 0 * (2 * n ^ 2) + v 1 * (2 * n) + v 2 * 2 + v 3 * (n * (n + 1)) + v 4 * (2 * (n + 1)) := by
  have h := count_points hB hnd n f hc hm
  have h1 : 2 * ∑ q ∈ patsL.toFinset, Wq B f q * Nq n q = ∑ q ∈ patsL.toFinset, Wq B f q * NV n (clq q) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl (fun q hq => by rw [← Nq_eq n (List.mem_toFinset.mp hq)]; ring)
  have h2 : ∑ q ∈ patsL.toFinset, Wq B f q * NV n (clq q) = ∑ c, Wc B f c * NV n c := by
    rw [List.sum_toFinset _ (by decide)]
    simp only [Wc, Fin.sum_univ_five]
    have e : ∀ c : Fin 5, patsL.filter (fun q => clq q = c) = (![[(2, 2, 2)], [(2, 2, 0), (2, 0, 2), (0, 2, 2)],
        [(2, 0, 0), (0, 2, 0), (0, 0, 2)], [(1, 2, 2), (2, 1, 2), (2, 2, 1)],
        [(1, 2, 0), (1, 0, 2), (2, 1, 0), (0, 1, 2), (2, 0, 1), (0, 2, 1)]] : Fin 5 → List P3) c := by decide +kernel
    have d : patsL.map clq = [0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4] := by decide +kernel
    simp only [patsL, List.map_cons, List.map_nil, List.cons.injEq] at d
    obtain ⟨d0, d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13, d14, d15, -⟩ := d
    rw [e 0, e 1, e 2, e 3, e 4]
    simp only [patsL, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, d0, d1, d2, d3, d4, d5, d6, d7, d8, d9, d10,
      d11, d12, d13, d14, d15, Matrix.cons_val]
    ring
  rw [← mul_right_inj' (by norm_num : (120 : ℕ) ≠ 0)]
  calc 120 * (2 * _) = 2 * (120 * _) := by ring
    _ = ∑ c, Wc B f c * NV n c := by rw [h, h1, h2]
    _ = _ := by simp only [hv, Fin.sum_univ_five, NV, Matrix.cons_val]; ring

/-! ### Theorem 6, the corners -/

theorem corner_set (hB : IsBuild B k) (n : ℕ) : {X | IsCorner (filled B n) X} =
    {X | ∃ T ∈ B, ∃ p, isC n p ∧ X = L T (toR p) ∧ Cnr B T (pat p)} := by
  ext X
  constructor
  · intro h
    obtain ⟨T, hT, p, hp, rfl⟩ := corner_lattice hB h
    exact ⟨T, hT, p, hp, rfl, (corner_iff hB hT hp).mp h⟩
  · rintro ⟨T, hT, p, hp, rfl, h⟩; exact (corner_iff hB hT hp).mpr h

theorem corner_count (hB : IsBuild B k) (hnd : B.Nodup) (hm : ∀ T ∈ B, ∀ q ∈ patsL, (around B T q).length ∣ 120)
    (v : Fin 5 → ℕ) (hv : ∀ c, Wc B (Cnr B) c = 120 * v c) (n : ℕ) : 2 * {X | IsCorner (filled B n) X}.ncard =
      v 0 * (2 * n ^ 2) + v 1 * (2 * n) + v 2 * 2 + v 3 * (n * (n + 1)) + v 4 * (2 * (n + 1)) := by
  rw [corner_set hB]
  exact count_classes hB hnd n (Cnr B) (fun T hT T' hT' p p' hp hp' e h =>
    (corner_iff hB hT' hp').mp (e ▸ (corner_iff hB hT hp).mpr h)) hm v hv

end HeptaCells

#print axioms HeptaCells.corner_iff
#print axioms HeptaCells.corner_lattice
#print axioms HeptaCells.corner_count
