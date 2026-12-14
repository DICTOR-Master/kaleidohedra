import DictoHeptahedra.Families

/-!
# A convex union of unit cubes is a box (DICTO, 14 Dec 2026)

For any set `T` of whole-number points whose cubes have a convex union: if `m, p ∈ T` and `n` lies coordinatewise between them,
then `n ∈ T` (`box`). So `T` is a box (an interval in each coordinate). With `Families.union_eq` this completes Theorem 3 of
paper 1: a convex union of two or more pieces of the cut cube grid is a box of whole cells.

With Claude (Anthropic).
-/

namespace DictoHeptahedra.Families

/-- The union of the cubes of `T`. -/
def U (T : Set (Fin 3 → ℤ)) : Set P3 := ⋃ n ∈ T, cube n

lemma mem_U {T : Set (Fin 3 → ℤ)} {x : P3} : x ∈ U T ↔ ∃ n ∈ T, x ∈ cube n := by simp [U]

/-- A short step from `q` towards `x` stays in a convex set. -/
lemma pushC {C : Set P3} (hC : Convex ℝ C) {q x : P3} (hq : q ∈ C) (hx : x ∈ C) :
    ∃ δ : ℝ, 0 < δ ∧ (∀ i, |δ * (x i - q i)| ≤ 1 / 8) ∧ q + δ • (x - q) ∈ C := by
  set M : ℝ := 1 + |x 0 - q 0| + |x 1 - q 1| + |x 2 - q 2| with hM
  have hM1 : 1 ≤ M := by have := abs_nonneg (x 0 - q 0); have := abs_nonneg (x 1 - q 1); have := abs_nonneg (x 2 - q 2); linarith
  refine ⟨1 / (8 * M), by positivity, ?_, ?_⟩
  · intro i
    have hi : |x i - q i| ≤ M := by
      have := abs_nonneg (x 0 - q 0); have := abs_nonneg (x 1 - q 1); have := abs_nonneg (x 2 - q 2)
      fin_cases i <;> simp <;> linarith
    rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 1 / (8 * M))]
    rw [div_mul_eq_mul_div, one_mul, div_le_div_iff₀ (by positivity) (by norm_num)]
    nlinarith
  · apply hC.add_smul_sub_mem hq hx
    constructor
    · positivity
    · rw [div_le_one (by positivity)]; linarith

/-- The centre of a cube. -/
noncomputable def ctr (n : Fin 3 → ℤ) : P3 := fun j => (n j : ℝ) + 1 / 2

lemma ctr_mem (n : Fin 3 → ℤ) : ctr n ∈ cube n := fun j => by simp [ctr]; first | (constructor <;> linarith) | norm_num

/-- One step up: if `m ∈ T` and some cube of `T` lies above `m` in coordinate `i`, the next cube up is in `T`. -/
lemma step_up {T : Set (Fin 3 → ℤ)} (hC : Convex ℝ (U T)) {m p : Fin 3 → ℤ} (hm : m ∈ T) (hp : p ∈ T) (i : Fin 3)
    (hlt : m i < p i) : Function.update m i (m i + 1) ∈ T := by
  set q : P3 := fun j => if j = i then (m j : ℝ) + 1 else m j + 1 / 2
  have hq : q ∈ U T := mem_U.2 ⟨m, hm, fun j => by by_cases h : j = i <;> simp [q, h] <;> norm_num⟩
  have hx : ctr p ∈ U T := mem_U.2 ⟨p, hp, ctr_mem p⟩
  obtain ⟨δ, hδ, hb, hz⟩ := pushC hC hq hx
  obtain ⟨n, hn, hzn⟩ := mem_U.1 hz
  have hpi : (m i : ℝ) + 1 ≤ p i := by exact_mod_cast hlt
  have hs : ∀ j, ((Function.update m i (m i + 1) j : ℤ) : ℝ) < (q + δ • (ctr p - q)) j ∧
      (q + δ • (ctr p - q)) j < (Function.update m i (m i + 1) j : ℤ) + 1 := by
    intro j
    have := (abs_le.1 (hb j))
    by_cases h : j = i
    · subst h
      simp [q, ctr] at this ⊢
      have : 0 < δ * (p j + 1 / 2 - (m j + 1)) := mul_pos hδ (by linarith)
      constructor <;> nlinarith
    · simp [q, ctr, h, Function.update_of_ne h] at this ⊢
      constructor <;> linarith
  have := eq_of_strict hs hzn
  exact this ▸ hn

/-- One step down, by the same argument. -/
lemma step_down {T : Set (Fin 3 → ℤ)} (hC : Convex ℝ (U T)) {m p : Fin 3 → ℤ} (hm : m ∈ T) (hp : p ∈ T) (i : Fin 3)
    (hlt : p i < m i) : Function.update m i (m i - 1) ∈ T := by
  set q : P3 := fun j => if j = i then (m j : ℝ) else m j + 1 / 2
  have hq : q ∈ U T := mem_U.2 ⟨m, hm, fun j => by by_cases h : j = i <;> simp [q, h] <;> norm_num⟩
  have hx : ctr p ∈ U T := mem_U.2 ⟨p, hp, ctr_mem p⟩
  obtain ⟨δ, hδ, hb, hz⟩ := pushC hC hq hx
  obtain ⟨n, hn, hzn⟩ := mem_U.1 hz
  have hpi : (p i : ℝ) + 1 ≤ m i := by exact_mod_cast hlt
  have hs : ∀ j, ((Function.update m i (m i - 1) j : ℤ) : ℝ) < (q + δ • (ctr p - q)) j ∧
      (q + δ • (ctr p - q)) j < (Function.update m i (m i - 1) j : ℤ) + 1 := by
    intro j
    have := (abs_le.1 (hb j))
    by_cases h : j = i
    · subst h
      simp [q, ctr] at this ⊢
      have : 0 < δ * (m j - (p j + 1 / 2)) := mul_pos hδ (by linarith)
      constructor <;> nlinarith
    · simp [q, ctr, h, Function.update_of_ne h] at this ⊢
      constructor <;> linarith
  have := eq_of_strict hs hzn
  exact this ▸ hn

/-- Walking along coordinate `i` from `m` towards `p`: every value in between is reached. -/
lemma walk {T : Set (Fin 3 → ℤ)} (hC : Convex ℝ (U T)) {p : Fin 3 → ℤ} (hp : p ∈ T) (i : Fin 3) :
    ∀ d : ℕ, ∀ m ∈ T, ∀ v : ℤ, (min (m i) (p i) ≤ v ∧ v ≤ max (m i) (p i)) → (v - m i).natAbs = d →
      Function.update m i v ∈ T := by
  intro d
  induction d with
  | zero =>
    intro m hm v _ hd
    have : v = m i := by omega
    subst this; simpa using hm
  | succ d ih =>
    intro m hm v hv hd
    rcases lt_or_gt_of_ne (show v ≠ m i by omega) with hlt | hgt
    · -- v < m i: so p i < m i; step down
      have hpm : p i < m i := by
        rcases le_total (m i) (p i) with h | h
        · simp [min_eq_left h] at hv; omega
        · rcases eq_or_lt_of_le h with h' | h'
          · omega
          · exact h'
      have hm' := step_down hC hm hp i hpm
      have := ih _ hm' v (by simp; constructor <;> omega) (by simp; omega)
      simpa using this
    · have hpm : m i < p i := by
        rcases le_total (p i) (m i) with h | h
        · simp [max_eq_left h] at hv; omega
        · rcases eq_or_lt_of_le h with h' | h'
          · omega
          · exact h'
      have hm' := step_up hC hm hp i hpm
      have := ih _ hm' v (by simp; constructor <;> omega) (by simp; omega)
      simpa using this

/-- **A convex union of unit cubes is a box**: every whole-number point coordinatewise between two cubes of `T` is in `T`. -/
theorem box {T : Set (Fin 3 → ℤ)} (hC : Convex ℝ (U T)) {m p : Fin 3 → ℤ} (hm : m ∈ T) (hp : p ∈ T) (n : Fin 3 → ℤ)
    (hn : ∀ i, min (m i) (p i) ≤ n i ∧ n i ≤ max (m i) (p i)) : n ∈ T := by
  have h0 := walk hC hp 0 _ m hm (n 0) (hn 0) rfl
  set m0 := Function.update m 0 (n 0)
  have h1 := walk hC hp 1 _ m0 h0 (n 1) (by simpa [m0] using hn 1) rfl
  set m1 := Function.update m0 1 (n 1)
  have h2 := walk hC hp 2 _ m1 h1 (n 2) (by simpa [m1, m0] using hn 2) rfl
  have : Function.update m1 2 (n 2) = n := by
    funext j; fin_cases j <;> simp [m1, m0]
  exact this ▸ h2

/-- Theorem 3 of paper 1 in full: the cubes of a convex union of two or more pieces form a box. -/
theorem pieces_box {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) (h2 : 2 ≤ S.card) {m p : Fin 3 → ℤ}
    (hm : (true, m) ∈ S) (hp : (true, p) ∈ S) (n : Fin 3 → ℤ)
    (hn : ∀ i, min (m i) (p i) ≤ n i ∧ n i ≤ max (m i) (p i)) : (true, n) ∈ S ∧ (false, n) ∈ S := by
  have hU : U {n | (true, n) ∈ S} = K S := by rw [union_eq hK h2]; rfl
  have := box (T := {n | (true, n) ∈ S}) (hU ▸ hK) hm hp n hn
  exact ⟨this, (pair hK h2 n).1 this⟩

end DictoHeptahedra.Families
