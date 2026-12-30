import CornerVariants.SetData

/-!
# Kinds: congruence classes of cones, apex to apex (Propositions 3 and 5, Section 4 table)

Two cones `(A, X)` and `(A', X')` are congruent apex to apex (`ACong`) when an orthogonal matrix `Q` and an order `s` of the
base (one of the six `perm3 s`) give `Q (X i - A) = X' (perm3 s i) - A'`: the map `x ↦ A' + Q (x - A)` keeps all
(Euclidean) distances, takes `A` to `A'` and the base onto the base. With `det Q = 1` (`PCong`) mirror images are kept apart.
Both are equivalence relations (`ACong.refl`, `.symm`, `.trans`, and the same for `PCong`). By `cutTet_map` (Shared.lean)
congruent cones give congruent pieces; by Proposition 3's proof (by hand, #126) only congruent cones do.

`Classes X R k`: the cones fall into exactly `k` classes of `R`: `k` representatives, every cone related to one, no two
related. Certificates: for each cone an explicit `Q` and order to its representative; for each pair of representatives an
invariant that differs: a symmetric function of the pairs (apex edge², opposite base edge²) (`sinv`, kept by `ACong`), or,
for mirror images, `chi`, the determinant times an alternating function of these pairs (kept by `PCong`).

With Claude (Anthropic).
-/

namespace CornerVariants

open Matrix Finset

/-- The six orders of the base. -/
def perm3 : Fin 6 → Fin 3 → Fin 3 := ![![0, 1, 2], ![0, 2, 1], ![1, 0, 2], ![1, 2, 0], ![2, 0, 1], ![2, 1, 0]]

/-- Their signs. -/
def psign : Fin 6 → ℝ := ![1, -1, -1, 1, 1, -1]

def pinv : Fin 6 → Fin 6 := ![0, 1, 2, 4, 3, 5]

lemma perm3_pinv : ∀ s i, perm3 s (perm3 (pinv s) i) = i := by decide

lemma perm3_comp_ex : ∀ s t : Fin 6, ∃ u : Fin 6, ∀ i, perm3 u i = perm3 t (perm3 s i) := by decide

lemma perm3_bij : ∀ s, Function.Bijective (perm3 s) := by decide

/-- The opposite edge of `perm3 s i` is the image of the opposite edge of `i`. -/
lemma perm3_opp : ∀ s i, (perm3 s (i + 1) = perm3 s i + 1 ∧ perm3 s (i + 2) = perm3 s i + 2) ∨
    (perm3 s (i + 2) = perm3 s i + 1 ∧ perm3 s (i + 1) = perm3 s i + 2) := by decide

/-- Congruence apex to apex, mirror images together. -/
def ACong (A : R3) (X : Fin 3 → R3) (A' : R3) (X' : Fin 3 → R3) : Prop :=
  ∃ Q : Matrix (Fin 3) (Fin 3) ℝ, Qᵀ * Q = 1 ∧ ∃ s : Fin 6, ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A'

/-- Congruence apex to apex by a rotation, mirror images apart. -/
def PCong (A : R3) (X : Fin 3 → R3) (A' : R3) (X' : Fin 3 → R3) : Prop :=
  ∃ Q : Matrix (Fin 3) (Fin 3) ℝ, Qᵀ * Q = 1 ∧ Q.det = 1 ∧ ∃ s : Fin 6, ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A'

lemma PCong.acong {A A' : R3} {X X' : Fin 3 → R3} (h : PCong A X A' X') : ACong A X A' X' := by
  obtain ⟨Q, hQ, -, s, hs⟩ := h; exact ⟨Q, hQ, s, hs⟩

/-! ### Equivalence relations -/

private lemma orth_comm {Q : Matrix (Fin 3) (Fin 3) ℝ} (hQ : Qᵀ * Q = 1) : Q * Qᵀ = 1 := mul_eq_one_comm.mp hQ

private lemma symm_core {A A' : R3} {X X' : Fin 3 → R3} {Q : Matrix (Fin 3) (Fin 3) ℝ} (hQ : Qᵀ * Q = 1) {s : Fin 6}
    (hs : ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A') (i : Fin 3) :
    Qᵀ *ᵥ (X' i - A') = X (perm3 (pinv s) i) - A := by
  have := hs (perm3 (pinv s) i)
  rw [perm3_pinv] at this
  rw [← this, mulVec_mulVec, hQ, one_mulVec]

private lemma trans_core {A A' A'' : R3} {X X' X'' : Fin 3 → R3} {Q Q' : Matrix (Fin 3) (Fin 3) ℝ} {s t : Fin 6}
    (hs : ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A') (ht : ∀ i, Q' *ᵥ (X' i - A') = X'' (perm3 t i) - A'') :
    ∃ u, ∀ i, (Q' * Q) *ᵥ (X i - A) = X'' (perm3 u i) - A'' := by
  obtain ⟨u, hu⟩ := perm3_comp_ex s t
  exact ⟨u, fun i => by rw [← mulVec_mulVec, hs, ht, hu]⟩

lemma ACong.refl (A : R3) (X : Fin 3 → R3) : ACong A X A X := ⟨1, by simp, 0, fun i => by simp [perm3]; fin_cases i <;> rfl⟩

lemma ACong.symm {A A' : R3} {X X' : Fin 3 → R3} (h : ACong A X A' X') : ACong A' X' A X := by
  obtain ⟨Q, hQ, s, hs⟩ := h
  exact ⟨Qᵀ, by rw [transpose_transpose]; exact orth_comm hQ, pinv s, symm_core hQ hs⟩

lemma ACong.trans {A A' A'' : R3} {X X' X'' : Fin 3 → R3} (h : ACong A X A' X') (h' : ACong A' X' A'' X'') :
    ACong A X A'' X'' := by
  obtain ⟨Q, hQ, s, hs⟩ := h
  obtain ⟨Q', hQ', t, ht⟩ := h'
  refine ⟨Q' * Q, ?_, trans_core hs ht⟩
  rw [transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Q'ᵀ, hQ', Matrix.one_mul, hQ]

lemma PCong.refl (A : R3) (X : Fin 3 → R3) : PCong A X A X :=
  ⟨1, by simp, by simp, 0, fun i => by simp [perm3]; fin_cases i <;> rfl⟩

lemma PCong.symm {A A' : R3} {X X' : Fin 3 → R3} (h : PCong A X A' X') : PCong A' X' A X := by
  obtain ⟨Q, hQ, hd, s, hs⟩ := h
  exact ⟨Qᵀ, by rw [transpose_transpose]; exact orth_comm hQ, by rw [det_transpose, hd], pinv s, symm_core hQ hs⟩

lemma PCong.trans {A A' A'' : R3} {X X' X'' : Fin 3 → R3} (h : PCong A X A' X') (h' : PCong A' X' A'' X'') :
    PCong A X A'' X'' := by
  obtain ⟨Q, hQ, hd, s, hs⟩ := h
  obtain ⟨Q', hQ', hd', t, ht⟩ := h'
  refine ⟨Q' * Q, ?_, by rw [det_mul, hd, hd', one_mul], trans_core hs ht⟩
  rw [transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Q'ᵀ, hQ', Matrix.one_mul, hQ]

/-! ### Invariants -/

/-- Squared length. -/
def sqn (u : R3) : ℝ := u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2

/-- Squared apex edge `i`. -/
def av (A : R3) (X : Fin 3 → R3) (i : Fin 3) : ℝ := sqn (X i - A)

/-- Squared base edge opposite corner `i`. -/
def bv (X : Fin 3 → R3) (i : Fin 3) : ℝ := sqn (X (i + 1) - X (i + 2))

lemma sqn_neg_sub (u v : R3) : sqn (u - v) = sqn (v - u) := by
  simp only [sqn, Pi.sub_apply]; ring

lemma sqn_orth {Q : Matrix (Fin 3) (Fin 3) ℝ} (hQ : Qᵀ * Q = 1) (u : R3) : sqn (Q *ᵥ u) = sqn u := by
  have e : ∀ j k, Q 0 j * Q 0 k + Q 1 j * Q 1 k + Q 2 j * Q 2 k = (1 : Matrix (Fin 3) (Fin 3) ℝ) j k := by
    intro j k
    rw [← hQ, mul_apply, Fin.sum_univ_three]; simp [transpose_apply]
  have e00 := e 0 0; have e01 := e 0 1; have e02 := e 0 2; have e11 := e 1 1; have e12 := e 1 2
  have e22 := e 2 2
  simp only [one_apply_eq, ne_eq, Fin.reduceEq, not_false_eq_true, one_apply_ne] at e00 e01 e02 e11 e12 e22
  simp only [sqn, mulVec, dotProduct, Fin.sum_univ_three]
  linear_combination u 0 ^ 2 * e00 + u 1 ^ 2 * e11 + u 2 ^ 2 * e22 + 2 * u 0 * u 1 * e01 + 2 * u 0 * u 2 * e02 +
    2 * u 1 * u 2 * e12

lemma acong_pairs {A A' : R3} {X X' : Fin 3 → R3} {Q : Matrix (Fin 3) (Fin 3) ℝ} (hQ : Qᵀ * Q = 1) {s : Fin 6}
    (hs : ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A') (i : Fin 3) :
    av A' X' (perm3 s i) = av A X i ∧ bv X' (perm3 s i) = bv X i := by
  have key : ∀ j k, sqn (X' (perm3 s j) - X' (perm3 s k)) = sqn (X j - X k) := by
    intro j k
    have : X' (perm3 s j) - X' (perm3 s k) = Q *ᵥ (X j - X k) := by
      rw [show X j - X k = (X j - A) - (X k - A) by abel, mulVec_sub, hs, hs]; abel
    rw [this, sqn_orth hQ]
  refine ⟨by rw [av, ← hs, sqn_orth hQ, av], ?_⟩
  rcases perm3_opp s i with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rw [bv, ← h1, ← h2, key, bv]
  · rw [bv, ← h1, ← h2, key, sqn_neg_sub, bv]

/-- A symmetric invariant: `∑ᵢ (aᵢ + t bᵢ)^k`. -/
def sinv (A : R3) (X : Fin 3 → R3) (t : ℝ) (k : ℕ) : ℝ := ∑ i, (av A X i + t * bv X i) ^ k

theorem sinv_eq {A A' : R3} {X X' : Fin 3 → R3} (h : ACong A X A' X') (t : ℝ) (k : ℕ) :
    sinv A X t k = sinv A' X' t k := by
  obtain ⟨Q, hQ, s, hs⟩ := h
  unfold sinv
  conv_rhs => rw [← Equiv.sum_comp (Equiv.ofBijective _ (perm3_bij s))]
  refine Finset.sum_congr rfl fun i _ => ?_
  obtain ⟨h1, h2⟩ := acong_pairs hQ hs i
  simp only [Equiv.ofBijective_apply, h1, h2]

/-- The chirality invariant: the determinant times the alternating product of `aᵢ + t bᵢ`. -/
def chi (A : R3) (X : Fin 3 → R3) (t : ℝ) : ℝ :=
  det3 (X 0 - A) (X 1 - A) (X 2 - A) *
    (((av A X 0 + t * bv X 0) - (av A X 1 + t * bv X 1)) * ((av A X 1 + t * bv X 1) - (av A X 2 + t * bv X 2)) *
      ((av A X 2 + t * bv X 2) - (av A X 0 + t * bv X 0)))

lemma det3_mulVec (Q : Matrix (Fin 3) (Fin 3) ℝ) (u v w : R3) :
    det3 (Q *ᵥ u) (Q *ᵥ v) (Q *ᵥ w) = Q.det * det3 u v w := by
  simp only [det3, mulVec, dotProduct, Fin.sum_univ_three, det_fin_three]; ring

theorem chi_eq {A A' : R3} {X X' : Fin 3 → R3} (h : PCong A X A' X') (t : ℝ) : chi A X t = chi A' X' t := by
  obtain ⟨Q, hQ, hd, s, hs⟩ := h
  have hp := fun i => acong_pairs hQ hs i
  have hv := hs
  unfold chi
  fin_cases s <;>
  · have a0 := (hp 0).1; have a1 := (hp 1).1; have a2 := (hp 2).1
    have b0 := (hp 0).2; have b1 := (hp 1).2; have b2 := (hp 2).2
    have v0 := hv 0; have v1 := hv 1; have v2 := hv 2
    simp only [perm3, Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] at a0 a1 a2 b0 b1 b2 v0 v1 v2
    rw [← v0, ← v1, ← v2, det3_mulVec, hd, a0, a1, a2, b0, b1, b2]
    unfold det3; ring

/-! ### Classes -/

/-- The cones `X` fall into exactly `k` classes of the relation `R`. -/
def Classes {ι : Type*} (X : ι → Fin 3 → R3) (R : (Fin 3 → R3) → (Fin 3 → R3) → Prop) (k : ℕ) : Prop :=
  ∃ r : Fin k → ι, (∀ c, ∃ j, R (X c) (X (r j))) ∧ ∀ j j', R (X (r j)) (X (r j')) → j = j'

/-- Mirror images together, about the apex `A`. -/
def AC (A : R3) : (Fin 3 → R3) → (Fin 3 → R3) → Prop := fun X X' => ACong A X A X'

/-- Mirror images apart, about the apex `A`. -/
def PC (A : R3) : (Fin 3 → R3) → (Fin 3 → R3) → Prop := fun X X' => PCong A X A X'

end CornerVariants
