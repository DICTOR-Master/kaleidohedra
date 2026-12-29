import Gaps36Cell13
import GoldbergRevisited.P4FamCert
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the hull of the corners from the slack table alone

`faceData_of_slack` gives the face data of the hull of the corners `V` from the slacks `S i j = d_j - n_j · V i`. Here the
same table gives the other half of a polytope: the set cut out by the face planes IS the hull of the corners.

* `cone_local`: if `M₀, M₁, M₂` are dual to the directions `e₀, e₁, e₂` (each `M_k` vanishes on the two other directions
  and is negative on its own), a vector `y` with `M_k · y ≤ 0` is a non-negative combination of the directions; so a
  functional that does not increase along the three directions does not increase along `y`.
* `mem_hull_of_local`: a point `x` such that at every corner `V i` there are three corners `w₀, w₁, w₂` and three
  functionals dual to the directions `V w_k - V i` that are non-positive on `x - V i`, lies in the hull of the corners.
  (Proof: otherwise a functional separates `x` from the hull; at a corner where it is greatest it does not increase
  towards any corner, so by `cone_local` it is not greater at `x`.)
* `hull_of_slack`: with the slack table of `faceData_of_slack` and, for every corner, either three faces through it with
  the three neighbours along their edges, or four faces in cyclic order with four neighbours (read off the incidence
  table, decidable), `{x | ∀ j, n_j · x ≤ d_j} = convexHull (range V)`.

With Claude (Anthropic).
-/
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false

namespace GoldbergRevisited
open Set

theorem cone_local (e M : Fin 3 → Space) (c y : Space)
    (h0 : ∀ a k, a ≠ k → inner ℝ (M a) (e k) = 0) (hneg : ∀ k, inner ℝ (M k) (e k) < 0)
    (hc : ∀ k, inner ℝ c (e k) ≤ 0) (hy : ∀ k, inner ℝ (M k) y ≤ 0) : inner ℝ c y ≤ 0 := by
  let Am : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun a i => M a i
  let Em : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun i k => e k i
  have hprod : Am * Em = Matrix.diagonal fun k => inner ℝ (M k) (e k) := by
    ext a k
    rw [Matrix.mul_apply, Fin.sum_univ_three, Matrix.diagonal_apply]
    by_cases hak : a = k
    · subst hak; rw [if_pos rfl, inner3]; rfl
    · rw [if_neg hak, ← h0 a k hak, inner3]; rfl
  have hdet : Am.det ≠ 0 := by
    intro hz
    have h1 : (Am * Em).det = 0 := by rw [Matrix.det_mul, hz, zero_mul]
    rw [hprod, Matrix.det_diagonal, Fin.prod_univ_three] at h1
    exact (mul_ne_zero (mul_ne_zero (hneg 0).ne (hneg 1).ne) (hneg 2).ne) h1
  have hμ0 : ∀ k, 0 ≤ inner ℝ (M k) y / inner ℝ (M k) (e k) := fun k => div_nonneg_of_nonpos (hy k) (hneg k).le
  have key : ∀ a k, inner ℝ (M k) y / inner ℝ (M k) (e k) * inner ℝ (M a) (e k) = if a = k then inner ℝ (M a) y else 0 := by
    intro a k
    by_cases hak : a = k
    · subst hak; rw [if_pos rfl]; exact div_mul_cancel₀ _ (hneg a).ne
    · rw [if_neg hak, h0 a k hak, mul_zero]
  have hMz : ∀ a, inner ℝ (M a) (y - ((inner ℝ (M 0) y / inner ℝ (M 0) (e 0)) • e 0 +
      (inner ℝ (M 1) y / inner ℝ (M 1) (e 1)) • e 1 + (inner ℝ (M 2) y / inner ℝ (M 2) (e 2)) • e 2)) = 0 := by
    intro a
    rw [inner_sub_right, inner_add_right, inner_add_right, inner_smul_right, inner_smul_right, inner_smul_right,
      key a 0, key a 1, key a 2]
    fin_cases a <;> simp
  have hzv : Am.mulVec (fun i => (y - ((inner ℝ (M 0) y / inner ℝ (M 0) (e 0)) • e 0 +
      (inner ℝ (M 1) y / inner ℝ (M 1) (e 1)) • e 1 + (inner ℝ (M 2) y / inner ℝ (M 2) (e 2)) • e 2)) i) = 0 := by
    ext a
    have h1 := hMz a
    rw [inner3] at h1
    simp only [Matrix.mulVec, dotProduct, Fin.sum_univ_three, Pi.zero_apply]
    exact h1
  have hz0 := Matrix.eq_zero_of_mulVec_eq_zero hdet hzv
  have hy' : y = (inner ℝ (M 0) y / inner ℝ (M 0) (e 0)) • e 0 +
      (inner ℝ (M 1) y / inner ℝ (M 1) (e 1)) • e 1 + (inner ℝ (M 2) y / inner ℝ (M 2) (e 2)) • e 2 := by
    apply sub_eq_zero.1
    ext i
    exact congrFun hz0 i
  rw [hy', inner_add_right, inner_add_right, inner_smul_right, inner_smul_right, inner_smul_right]
  nlinarith [mul_nonneg (hμ0 0) (neg_nonneg.2 (hc 0)), mul_nonneg (hμ0 1) (neg_nonneg.2 (hc 1)),
    mul_nonneg (hμ0 2) (neg_nonneg.2 (hc 2))]

/-- `cone_local` with the six vectors named -/
theorem cone_local3 (e0 e1 e2 M0 M1 M2 c y : Space)
    (h01 : inner ℝ M0 e1 = 0) (h02 : inner ℝ M0 e2 = 0) (h10 : inner ℝ M1 e0 = 0) (h12 : inner ℝ M1 e2 = 0)
    (h20 : inner ℝ M2 e0 = 0) (h21 : inner ℝ M2 e1 = 0)
    (n0 : inner ℝ M0 e0 < 0) (n1 : inner ℝ M1 e1 < 0) (n2 : inner ℝ M2 e2 < 0)
    (c0 : inner ℝ c e0 ≤ 0) (c1 : inner ℝ c e1 ≤ 0) (c2 : inner ℝ c e2 ≤ 0)
    (y0 : inner ℝ M0 y ≤ 0) (y1 : inner ℝ M1 y ≤ 0) (y2 : inner ℝ M2 y ≤ 0) : inner ℝ c y ≤ 0 := by
  refine cone_local ![e0, e1, e2] ![M0, M1, M2] c y ?_ ?_ ?_ ?_
  · intro a k hak
    fin_cases a <;> fin_cases k <;> first | exact absurd rfl hak | assumption
  · intro k; fin_cases k <;> assumption
  · intro k; fin_cases k <;> assumption
  · intro k; fin_cases k <;> assumption

/-- a point that at every corner lies in a simplicial cone of directions to three corners is in the hull -/
theorem mem_hull_of_local {nv : ℕ} (V : Fin nv → Space) (hnv : 0 < nv) (x : Space)
    (h : ∀ i, ∃ (w0 w1 w2 : Fin nv) (M0 M1 M2 : Space),
      inner ℝ M0 (V w1 - V i) = 0 ∧ inner ℝ M0 (V w2 - V i) = 0 ∧ inner ℝ M1 (V w0 - V i) = 0 ∧
      inner ℝ M1 (V w2 - V i) = 0 ∧ inner ℝ M2 (V w0 - V i) = 0 ∧ inner ℝ M2 (V w1 - V i) = 0 ∧
      inner ℝ M0 (V w0 - V i) < 0 ∧ inner ℝ M1 (V w1 - V i) < 0 ∧ inner ℝ M2 (V w2 - V i) < 0 ∧
      inner ℝ M0 (x - V i) ≤ 0 ∧ inner ℝ M1 (x - V i) ≤ 0 ∧ inner ℝ M2 (x - V i) ≤ 0) :
    x ∈ convexHull ℝ (Set.range V) := by
  by_contra hx
  have hcl : IsClosed (convexHull ℝ (Set.range V)) :=
    ((Set.finite_range V).isCompact_convexHull ℝ).isClosed
  obtain ⟨f, u, hf, hu⟩ := geometric_hahn_banach_closed_point (convex_convexHull ℝ _) hcl hx
  haveI : Nonempty (Fin nv) := ⟨⟨0, hnv⟩⟩
  obtain ⟨i, hi⟩ := Finite.exists_max (fun i => f (V i))
  set c : Space := (InnerProductSpace.toDual ℝ Space).symm f with hc
  have hcf : ∀ z, inner ℝ c z = f z := fun z => InnerProductSpace.toDual_symm_apply
  obtain ⟨w0, w1, w2, M0, M1, M2, h01, h02, h10, h12, h20, h21, n0, n1, n2, y0, y1, y2⟩ := h i
  have hw : ∀ w, inner ℝ c (V w - V i) ≤ 0 := by
    intro w; rw [hcf, map_sub]; linarith [hi w]
  have hfin := cone_local3 _ _ _ M0 M1 M2 c (x - V i) h01 h02 h10 h12 h20 h21 n0 n1 n2 (hw w0) (hw w1) (hw w2) y0 y1 y2
  rw [hcf, map_sub] at hfin
  have := hf (V i) (subset_convexHull ℝ _ ⟨i, rfl⟩)
  linarith

/-- **the set cut out by the face planes is the hull of the corners**, from the slack table and the incidence table -/
theorem hull_of_slack {nv nf : ℕ} (V : Fin nv → Space) (N : Fin nf → Space × ℝ) (I : Fin nv → Fin nf → Bool)
    (S : Fin nv → Fin nf → ℝ) (hnv : 0 < nv)
    (hS : ∀ i j, inner ℝ (N j).1 (V i) + S i j = (N j).2 ∧ (if I i j = true then S i j = 0 else 0 < S i j))
    (quad : Fin nv → Bool) (J : Fin nv → Fin 4 → Fin nf) (W : Fin nv → Fin 4 → Fin nv)
    (hL : ∀ i, (∀ a, I i (J i a) = true) ∧
      (if quad i = true then
        I (W i 0) (J i 3) = true ∧ I (W i 0) (J i 0) = true ∧ I (W i 0) (J i 1) = false ∧ I (W i 0) (J i 2) = false ∧
        I (W i 1) (J i 0) = true ∧ I (W i 1) (J i 1) = true ∧ I (W i 1) (J i 2) = false ∧ I (W i 1) (J i 3) = false ∧
        I (W i 2) (J i 1) = true ∧ I (W i 2) (J i 2) = true ∧ I (W i 2) (J i 3) = false ∧ I (W i 2) (J i 0) = false ∧
        I (W i 3) (J i 2) = true ∧ I (W i 3) (J i 3) = true ∧ I (W i 3) (J i 0) = false ∧ I (W i 3) (J i 1) = false
      else
        I (W i 0) (J i 0) = false ∧ I (W i 0) (J i 1) = true ∧ I (W i 0) (J i 2) = true ∧
        I (W i 1) (J i 0) = true ∧ I (W i 1) (J i 1) = false ∧ I (W i 1) (J i 2) = true ∧
        I (W i 2) (J i 0) = true ∧ I (W i 2) (J i 1) = true ∧ I (W i 2) (J i 2) = false)) :
    {x | ∀ j, inner ℝ (N j).1 x ≤ (N j).2} = convexHull ℝ (Set.range V) := by
  have hz : ∀ i j, I i j = true → S i j = 0 := by
    intro i j hI; have h1 := (hS i j).2; rw [if_pos hI] at h1; exact h1
  have hp : ∀ i j, I i j = false → 0 < S i j := by
    intro i j hI; have h1 := (hS i j).2; rw [if_neg (by rw [hI]; decide)] at h1; exact h1
  have hge : ∀ i j, 0 ≤ S i j := by
    intro i j
    cases hI : I i j with
    | true => exact (hz i j hI).ge
    | false => exact (hp i j hI).le
  have hin : ∀ i j w, inner ℝ (N j).1 (V w - V i) = S i j - S w j := by
    intro i j w; rw [inner_sub_right]; linarith [(hS i j).1, (hS w j).1]
  apply Subset.antisymm
  · intro x hx
    refine mem_hull_of_local V hnv x fun i => ?_
    obtain ⟨hJ, hq⟩ := hL i
    have hxi : ∀ a, inner ℝ (N (J i a)).1 (x - V i) ≤ 0 := by
      intro a; rw [inner_sub_right]; linarith [hx (J i a), (hS i (J i a)).1, hz i _ (hJ a)]
    have z0 := hz i _ (hJ 0); have z1 := hz i _ (hJ 1); have z2 := hz i _ (hJ 2); have z3 := hz i _ (hJ 3)
    cases hquad : quad i with
    | false =>
      rw [hquad] at hq
      obtain ⟨a00, a01, a02, a10, a11, a12, a20, a21, a22⟩ := hq
      refine ⟨W i 0, W i 1, W i 2, (N (J i 0)).1, (N (J i 1)).1, (N (J i 2)).1, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
        hxi 0, hxi 1, hxi 2⟩
      · rw [hin, z0, hz _ _ a10]; ring
      · rw [hin, z0, hz _ _ a20]; ring
      · rw [hin, z1, hz _ _ a01]; ring
      · rw [hin, z1, hz _ _ a21]; ring
      · rw [hin, z2, hz _ _ a02]; ring
      · rw [hin, z2, hz _ _ a12]; ring
      · rw [hin, z0]; linarith [hp _ _ a00]
      · rw [hin, z1]; linarith [hp _ _ a11]
      · rw [hin, z2]; linarith [hp _ _ a22]
    | true =>
      rw [hquad] at hq
      obtain ⟨a03, a00, a01, a02, a10, a11, a12, a13, a21, a22, a23, a20, a32, a33, a30, a31⟩ := hq
      have s20 := hp _ _ a20
      have s23 := hp _ _ a23
      -- the plane through the corner and the neighbours 0 and 2
      have hM : ∀ y, inner ℝ (S (W i 2) (J i 3) • (N (J i 0)).1 - S (W i 2) (J i 0) • (N (J i 3)).1) y =
          S (W i 2) (J i 3) * inner ℝ (N (J i 0)).1 y - S (W i 2) (J i 0) * inner ℝ (N (J i 3)).1 y := by
        intro y; rw [inner_sub_left, inner_smul_left, inner_smul_left]; simp
      rcases le_total (inner ℝ (S (W i 2) (J i 3) • (N (J i 0)).1 - S (W i 2) (J i 0) • (N (J i 3)).1) (x - V i)) 0
        with hle | hge'
      · refine ⟨W i 0, W i 2, W i 3, (N (J i 2)).1, (N (J i 3)).1,
          S (W i 2) (J i 3) • (N (J i 0)).1 - S (W i 2) (J i 0) • (N (J i 3)).1, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
          hxi 2, hxi 3, hle⟩
        · rw [hin, z2, hz _ _ a22]; ring
        · rw [hin, z2, hz _ _ a32]; ring
        · rw [hin, z3, hz _ _ a03]; ring
        · rw [hin, z3, hz _ _ a33]; ring
        · rw [hM, hin, hin, z0, z3, hz _ _ a00, hz _ _ a03]; ring
        · rw [hM, hin, hin, z0, z3]; ring
        · rw [hin, z2]; linarith [hp _ _ a02]
        · rw [hin, z3]; linarith [hp _ _ a23]
        · rw [hM, hin, hin, z0, z3, hz _ _ a33]; nlinarith [mul_pos s23 (hp _ _ a30)]
      · refine ⟨W i 0, W i 1, W i 2, (N (J i 1)).1,
          -(S (W i 2) (J i 3) • (N (J i 0)).1 - S (W i 2) (J i 0) • (N (J i 3)).1), (N (J i 0)).1,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, hxi 1, ?_, hxi 0⟩
        · rw [hin, z1, hz _ _ a11]; ring
        · rw [hin, z1, hz _ _ a21]; ring
        · rw [inner_neg_left, hM, hin, hin, z0, z3, hz _ _ a00, hz _ _ a03]; ring
        · rw [inner_neg_left, hM, hin, hin, z0, z3]; ring
        · rw [hin, z0, hz _ _ a00]; ring
        · rw [hin, z0, hz _ _ a10]; ring
        · rw [hin, z1]; linarith [hp _ _ a01]
        · rw [inner_neg_left, hM, hin, hin, z0, z3, hz _ _ a10]; nlinarith [mul_pos s20 (hp _ _ a13)]
        · rw [hin, z0]; linarith [hp _ _ a20]
        · rw [inner_neg_left]; linarith
  · refine convexHull_min ?_ ?_
    · rintro _ ⟨i, rfl⟩ j
      linarith [(hS i j).1, hge i j]
    · have e : {x | ∀ j, inner ℝ (N j).1 x ≤ (N j).2} = ⋂ j, {x | inner ℝ (N j).1 x ≤ (N j).2} := by
        ext x; simp only [mem_setOf_eq, mem_iInter]
      rw [e]
      exact convex_iInter fun j => convex_halfSpace_le (innerSL ℝ (N j).1).isLinear _

end GoldbergRevisited
