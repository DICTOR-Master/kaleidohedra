import DictoHeptahedra.Shells
import CornerVariants.Coning

/-!
# Theorem 1: growth from any common apex (assembly of the cones)

Tetrahedra `X k` (`k : ι`, any index type) with one common apex `A`; the steps of cone `k` are `aᵢ = (2/3)(Xᵢ - A)` (`stp`).
A piece is a moved piece (`half1` of #126, translated by `Σ nᵢ aᵢ`, `n ≥ 0`) or a turned piece (`half2`, translated the same
way) of one cone; it belongs to whole shell `Σ nᵢ` (moved) or `Σ nᵢ + 1` (turned).

* `growth_disjoint` (Theorem 1(a)): if the cones have disjoint interiors (`scone`, all coordinates positive), the open parts of
  two different pieces never meet, whatever their shells. Step 3 is `piece_open_scone` with the hypothesis; Step 2 is #126's
  `disjoint11`, `disjoint12`, `disjoint22`.
* `window_cover_closed` (Step 4, closed region): every cone point with `s + t + r ≤ d + 1` lies in a piece of the filled build
  of depth `d`; #126's `window_cover` gives the open region `< d + 1`, the boundary is added here.
* `growth_cover` (Theorem 1(b)): for a point `p` of a tetrahedron and `0 ≤ μ ≤ 2(d + 1)/3`, the point `A + μ (p - A)` lies in a
  piece of shell at most `d` of that cone; with the tetrahedra covering a solid `P` (Coning.lean), the filled build contains
  `P` scaled by `2(d + 1)/3` about `A`.

#126's lemmas are used unchanged (vendored verbatim in `DictoHeptahedra/`, from DICTO's #126, commit 48e84416).

With Claude (Anthropic).
-/

namespace CornerVariants

open DictoHeptahedra Finset

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {ι : Type*}

/-- The steps of the cone over `X`: `aᵢ = (2/3)(Xᵢ - A)`. -/
noncomputable def stp (A : V) (X : Fin 3 → V) (i : Fin 3) : V := (2 / 3 : ℝ) • (X i - A)

/-- A piece: its cone, whether it is moved (`true`) or turned (`false`), and its lattice vector `n ≥ 0`. -/
structure Piece (ι : Type*) where
  cone : ι
  moved : Bool
  n : ℕ × ℕ × ℕ
  deriving DecidableEq

/-- The whole shell of a piece: `Σ nᵢ` for a moved piece, `Σ nᵢ + 1` for a turned piece. -/
def Piece.shell (p : Piece ι) : ℕ := p.n.1 + p.n.2.1 + p.n.2.2 + (bif p.moved then 0 else 1)

/-- The translation of a piece. -/
noncomputable def Piece.lat (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : V :=
  latv (stp A (X p.cone) 0) (stp A (X p.cone) 1) (stp A (X p.cone) 2) p.n.1 p.n.2.1 p.n.2.2

/-- The (closed) piece. -/
def pieceSet (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : Set V :=
  {x | x - p.lat A X ∈ (bif p.moved then half1 else half2) A (stp A (X p.cone) 0) (stp A (X p.cone) 1)
    (stp A (X p.cone) 2)}

/-- Its open part (all coordinates strict). -/
def pieceOpen (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : Set V :=
  {x | x - p.lat A X ∈ (bif p.moved then open1 else open2) A (stp A (X p.cone) 0) (stp A (X p.cone) 1)
    (stp A (X p.cone) 2)}

lemma pt_latv_cpt (A : V) (X : Fin 3 → V) (s t r : ℝ) (i j k : ℕ) :
    pt A (stp A X 0) (stp A X 1) (stp A X 2) s t r + latv (stp A X 0) (stp A X 1) (stp A X 2) i j k =
      cpt A X ![2 / 3 * (s + i), 2 / 3 * (t + j), 2 / 3 * (r + k)] := by
  simp only [pt, latv, cpt, stp, Fin.sum_univ_three, Int.cast_natCast]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons]
  module

/-- **Step 3, first half**: the open part of a piece lies in the interior of its cone. -/
theorem piece_open_scone (A : V) (X : ι → Fin 3 → V) (p : Piece ι) {x : V} (hx : x ∈ pieceOpen A X p) :
    x ∈ scone A (X p.cone) := by
  obtain ⟨k, b, i, j, l⟩ := p
  have key : ∀ s t r : ℝ, 0 < s → 0 < t → 0 < r →
      x - latv (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) i j l =
        pt A (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) s t r → x ∈ scone A (X k) := by
    intro s t r hs ht hr e
    refine ⟨![2 / 3 * (s + i), 2 / 3 * (t + j), 2 / 3 * (r + l)], ?_, ?_⟩
    · intro q; fin_cases q
      · show 0 < 2 / 3 * (s + i); positivity
      · show 0 < 2 / 3 * (t + j); positivity
      · show 0 < 2 / 3 * (r + l); positivity
    · rw [← pt_latv_cpt, ← e]; abel
  cases b
  · obtain ⟨s, t, r, h1, -, h3, -, h5, -, -, e⟩ := hx
    exact key s t r h1 h3 h5 e
  · obtain ⟨s, t, r, h1, -, h3, -, h5, -, -, e⟩ := hx
    exact key s t r h1 h3 h5 e

/-- **Theorem 1(a)**: with disjoint cone interiors, the open parts of two different pieces never meet. -/
theorem growth_disjoint (A : V) (X : ι → Fin 3 → V)
    (hind : ∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (hdisj : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k')
    {p p' : Piece ι} {x : V} (h1 : x ∈ pieceOpen A X p) (h2 : x ∈ pieceOpen A X p') : p = p' := by
  have hk : p.cone = p'.cone := hdisj _ _ x (piece_open_scone A X p h1) (piece_open_scone A X p' h2)
  obtain ⟨k, b, i, j, l⟩ := p
  obtain ⟨k', b', i', j', l'⟩ := p'
  simp only at hk
  subst hk
  cases b <;> cases b'
  · obtain ⟨e1, e2, e3⟩ := disjoint22 A _ _ _ (hind k) x i j l i' j' l' h1 h2
    simp only [Nat.cast_inj] at e1 e2 e3
    subst e1 e2 e3; rfl
  · exact (disjoint12 A _ _ _ (hind k) x i' j' l' i j l h2 h1).elim
  · exact (disjoint12 A _ _ _ (hind k) x i j l i' j' l' h1 h2).elim
  · obtain ⟨e1, e2, e3⟩ := disjoint11 A _ _ _ (hind k) x i j l i' j' l' h1 h2
    simp only [Nat.cast_inj] at e1 e2 e3
    subst e1 e2 e3; rfl

/-- Every piece has a nonempty open part (so different pieces are different sets with disjoint open parts). -/
theorem pieceOpen_nonempty (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : (pieceOpen A X p).Nonempty := by
  obtain ⟨k, b, i, j, l⟩ := p
  cases b
  · refine ⟨pt A (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) (3 / 4) (3 / 4) (3 / 4) +
      latv (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) i j l, 3 / 4, 3 / 4, 3 / 4, ?_⟩
    refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, ?_⟩
    simp only [Piece.lat]; abel
  · refine ⟨pt A (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) (1 / 4) (1 / 4) (1 / 4) +
      latv (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) i j l, 1 / 4, 1 / 4, 1 / 4, ?_⟩
    refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, ?_⟩
    simp only [Piece.lat]; abel

/-- A lattice point of the cone with `n₁ + n₂ + n₃ = d + 1` is a corner of a moved piece of shell `d`. -/
lemma corner_case (o a b c : V) (d i j l : ℕ) (h : i + j + l = d + 1) :
    ∃ i' j' l' : ℕ, i' + j' + l' ≤ d ∧ pt o a b c i j l - latv a b c i' j' l' ∈ half1 o a b c := by
  rcases i with _ | i
  · rcases j with _ | j
    · rcases l with _ | l
      · omega
      · refine ⟨0, 0, l, by omega, 0, 0, 1, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
          by norm_num, ?_⟩
        simp only [pt, latv]; push_cast; module
    · refine ⟨0, j, l, by omega, 0, 1, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
        by norm_num, ?_⟩
      simp only [pt, latv]; push_cast; module
  · refine ⟨i, j, l, by omega, 1, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
      by norm_num, ?_⟩
    simp only [pt, latv]; push_cast; module

/-- **Step 4, closed region**: a cone point with `s + t + r ≤ d + 1` lies in a moved piece of shell `≤ d` or a turned piece of
shell `≤ d` (lattice vector sum `≤ d - 1`). -/
theorem window_cover_closed (o a b c : V) (d : ℕ) {s t r : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hr : 0 ≤ r)
    (hsum : s + t + r ≤ d + 1) :
    (∃ i j k : ℕ, i + j + k ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half1 o a b c) ∨
    (∃ i j k : ℕ, i + j + k + 1 ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half2 o a b c) := by
  rcases lt_or_eq_of_le hsum with hlt | heq
  · exact window_cover o a b c d hs ht hr hlt
  · have hi1 := Nat.floor_le hs
    have hj1 := Nat.floor_le ht
    have hk1 := Nat.floor_le hr
    have hi2 := Nat.lt_floor_add_one s
    have hj2 := Nat.lt_floor_add_one t
    have hk2 := Nat.lt_floor_add_one r
    generalize ⌊s⌋₊ = i at hi1 hi2
    generalize ⌊t⌋₊ = j at hj1 hj2
    generalize ⌊r⌋₊ = k at hk1 hk2
    have hn : i + j + k ≤ d + 1 := by
      have h' : ((i + j + k : ℕ) : ℝ) ≤ d + 1 := by push_cast; linarith
      exact_mod_cast h'
    have hx : pt o a b c s t r - latv a b c i j k = pt o a b c (s - i) (t - j) (r - k) := by
      simp only [pt, latv, Int.cast_natCast]; module
    by_cases h : i + j + k + 1 ≤ d
    · by_cases hh : (s - i) + (t - j) + (r - k) ≤ 3 / 2
      · left
        exact ⟨i, j, k, by omega, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, hh, by linarith,
          by linarith, by linarith, rfl⟩⟩
      · right
        exact ⟨i, j, k, h, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, by linarith, by linarith,
          by linarith, le_of_lt (not_le.mp hh), rfl⟩⟩
    · by_cases h' : i + j + k = d
      · left
        have hd' : (i : ℝ) + j + k = d := by exact_mod_cast h'
        exact ⟨i, j, k, by omega, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, by linarith,
          by linarith, by linarith, by linarith, rfl⟩⟩
      · left
        have hd : i + j + k = d + 1 := by omega
        have hd' : (i : ℝ) + j + k = d + 1 := by exact_mod_cast hd
        have es : s = i := by linarith
        have et : t = j := by linarith
        have er : r = k := by linarith
        rw [es, et, er]
        exact corner_case o a b c d i j k hd

/-- **Theorem 1(b)**: for `p` in the tetrahedron of cone `k` and `0 ≤ μ ≤ 2(d + 1)/3`, the point `A + μ (p - A)` lies in a piece
of cone `k` of whole shell at most `d`. -/
theorem growth_cover (A : V) (X : ι → Fin 3 → V) (d : ℕ) {k : ι} {p : V} (hp : p ∈ tet A (X k)) {μ : ℝ}
    (hμ0 : 0 ≤ μ) (hμ : μ ≤ 2 * (d + 1) / 3) :
    ∃ q : Piece ι, q.cone = k ∧ q.shell ≤ d ∧ A + μ • (p - A) ∈ pieceSet A X q := by
  obtain ⟨l, hl0, hl1, rfl⟩ := hp
  rw [Fin.sum_univ_three] at hl1
  have hx : A + μ • (cpt A (X k) l - A) =
      pt A (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) (3 / 2 * μ * l 0) (3 / 2 * μ * l 1) (3 / 2 * μ * l 2) := by
    simp only [cpt, pt, stp, Fin.sum_univ_three]; module
  have h0 := hl0 0
  have h1 := hl0 1
  have h2 := hl0 2
  have hsum : 3 / 2 * μ * l 0 + 3 / 2 * μ * l 1 + 3 / 2 * μ * l 2 ≤ d + 1 := by
    have : μ * (l 0 + l 1 + l 2) ≤ μ := mul_le_of_le_one_right hμ0 hl1
    nlinarith
  rcases window_cover_closed A (stp A (X k) 0) (stp A (X k) 1) (stp A (X k) 2) d (by positivity) (by positivity)
    (by positivity) hsum with ⟨i, j, l', hd, hm⟩ | ⟨i, j, l', hd, hm⟩
  · refine ⟨⟨k, true, i, j, l'⟩, rfl, by simp [Piece.shell]; omega, ?_⟩
    simp only [pieceSet, Piece.lat, Set.mem_ofPred_eq, Bool.cond_true]
    rw [hx]; exact hm
  · refine ⟨⟨k, false, i, j, l'⟩, rfl, by simp [Piece.shell]; omega, ?_⟩
    simp only [pieceSet, Piece.lat, Set.mem_ofPred_eq, Bool.cond_false]
    rw [hx]; exact hm

end CornerVariants
