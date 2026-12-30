module

public import Mathlib
public import HeptahedraLadder.Lattice
public import HeptahedraLadder.HalfCube

@[expose] public section

/-!
# Theorem 1 of "From Cube to C60": exactly four free-diagonal tilings are face-to-face

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2, Theorem 1. Exact counterpart of the
face-to-face test in `halfcube_two_groupings.py`.

**The tilings (Proposition 2).** Each unit cube `C_k = k + [0,1]³`, `k ∈ ℤ³`, is cut by the plane through its
centre perpendicular to one of its four body diagonals. A diagonal is named by `d : Fin 4`, through its end
`corner d ∈ {0,1}³` (with first coordinate 0); its other end is `1 − corner d`. A free-diagonal tiling is a choice
function `σ : ℤ³ → Fin 4`. Its tiles are `piece k (σ k) b`, `b : Bool`, the two halves
`C_k ∩ {±φ ≥ 0}` with `φ(x) = u · (x − centre)`, `u = 1 − 2 · corner d` (`piece_zero_eq_Q`: the half at the origin
for the main diagonal is the half-cube `Q` of `HalfCube`).

**Face-to-face, geometrically (`IsFaceToFace`).** Any two tiles `A`, `B` meet in a common face of both:
`A ∩ B` is an exposed face of `A` and of `B` (Mathlib's `IsExposed`: the empty set, or the set where a linear
functional takes its maximum on the tile; for convex polytopes these are exactly the faces: the polytope
itself, its facets, edges and vertices). All pairs of tiles over all of `ℝ³` are tested.

**Face-to-face, combinatorially (`CombF2F`).** Across every shared square the two diagonals end at the same
corner of the square (`endUp`, `endLow`: the end of a diagonal on the upper / lower square across axis `i`;
`endUp_mem`, `eq_endUp`: it is the one end on that square). This is the step of the paper's proof.

**Results.**
* `endUp_eq_endLow_iff`: across axis `i`, the condition holds iff the next diagonal is `tau i` of this one.
* `combF2F_iff`: `CombF2F σ ↔ ∃ a, σ = pat a` (forcing along face adjacency); `pat` is injective.
* `neighbour_iff`: for two face-neighbouring cubes, all four pairs of their halves meet in common faces iff the
  combinatorial condition holds on their shared square (the local geometric lemma).
* `pat_isFaceToFace`: each `pat a` is face-to-face for all pairs of tiles (through one continuous function
  `Phi a`, equal to `±φ` on every cube).
* **Theorem 1**: `isFaceToFace_iff`, `theorem1_ncard` (exactly 4), `theorem1_eq` (the four are the
  truncated-octahedron tiling `toTiling` and its translates by `e 0`, `e 1`, `e 2`).
* `ends_subset_B_iff`: `toTiling` is the tiling of Proposition 1(c): the one diagonal of `C_k` with both ends
  in the bcc lattice `B`; `ends_subset_shift_B_iff`: the four tilings have their diagonal ends in `B + v`.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder
namespace F2F

/-! ### Diagonals and their ends -/

/-- The four body diagonals of a unit cube. -/
abbrev Diag := Fin 4

/-- The end `c ∈ {0,1}³` (first coordinate 0) of diagonal `d`; the other end is `1 − c`. -/
def corner : Diag → Z3 := ![![0, 0, 0], ![0, 1, 0], ![0, 0, 1], ![0, 1, 1]]

/-- `(1,1,1)`. -/
def one3 : Z3 := fun _ => 1

@[simp] lemma one3_apply (j : Fin 3) : one3 j = 1 := rfl

/-- The unit vector `e i`. -/
def e (i : Fin 3) : Z3 := Pi.single i 1

/-- The two ends of diagonal `d` of the cube `C_k`. -/
def ends (k : Z3) (d : Diag) : Set Z3 := {k + corner d, k + (one3 - corner d)}

/-- The end of diagonal `d` of `C_k` on its upper square `x_i = k_i + 1`. -/
def endUp (k : Z3) (d : Diag) (i : Fin 3) : Z3 :=
  if corner d i = 1 then k + corner d else k + (one3 - corner d)

/-- The end of diagonal `d` of `C_k` on its lower square `x_i = k_i`. -/
def endLow (k : Z3) (d : Diag) (i : Fin 3) : Z3 :=
  if corner d i = 0 then k + corner d else k + (one3 - corner d)

lemma corner_01 (d : Diag) (i : Fin 3) : corner d i = 0 ∨ corner d i = 1 := by
  revert d i; decide

lemma endUp_mem (k : Z3) (d : Diag) (i : Fin 3) : endUp k d i ∈ ends k d ∧ endUp k d i i = k i + 1 := by
  unfold endUp ends; rcases corner_01 d i with h | h <;> simp [h, one3]

lemma endLow_mem (k : Z3) (d : Diag) (i : Fin 3) : endLow k d i ∈ ends k d ∧ endLow k d i i = k i := by
  unfold endLow ends; rcases corner_01 d i with h | h <;> simp [h, one3]

/-- The end on the upper square is the only end there. -/
lemma eq_endUp {k : Z3} {d : Diag} {i : Fin 3} {p : Z3} (hp : p ∈ ends k d) (hi : p i = k i + 1) :
    p = endUp k d i := by
  unfold endUp
  simp only [ends, Set.mem_insert_iff, Set.mem_singleton_iff] at hp
  rcases hp with rfl | rfl <;> rcases corner_01 d i with h | h <;> simp [h, one3] at hi ⊢

/-- The end on the lower square is the only end there. -/
lemma eq_endLow {k : Z3} {d : Diag} {i : Fin 3} {p : Z3} (hp : p ∈ ends k d) (hi : p i = k i) :
    p = endLow k d i := by
  unfold endLow
  simp only [ends, Set.mem_insert_iff, Set.mem_singleton_iff] at hp
  rcases hp with rfl | rfl <;> rcases corner_01 d i with h | h <;> simp [h, one3] at hi ⊢

/-! ### The combinatorial condition and the forcing argument -/

/-- **Combinatorial face-to-face**: across every shared square the two diagonals end at the same corner. -/
def CombF2F (σ : Z3 → Diag) : Prop :=
  ∀ k i, endUp k (σ k) i = endLow (k + e i) (σ (k + e i)) i

/-- The forced next diagonal across axis `i`. -/
def tau : Fin 3 → Diag → Diag := ![![3, 2, 1, 0], ![1, 0, 3, 2], ![2, 3, 0, 1]]

lemma tau_tau (i : Fin 3) (d : Diag) : tau i (tau i d) = d := by revert i d; decide

lemma tau_comm (i j : Fin 3) (d : Diag) : tau i (tau j d) = tau j (tau i d) := by revert i j d; decide

/-- The end on the upper square, relative to `k`. -/
def up (d : Diag) (i : Fin 3) : Z3 := if corner d i = 1 then corner d else one3 - corner d

/-- The end on the lower square, relative to `k`. -/
def low (d : Diag) (i : Fin 3) : Z3 := if corner d i = 0 then corner d else one3 - corner d

lemma endUp_eq (k : Z3) (d : Diag) (i : Fin 3) : endUp k d i = k + up d i := by
  unfold endUp up; split_ifs <;> rfl

lemma endLow_eq (k : Z3) (d : Diag) (i : Fin 3) : endLow k d i = k + low d i := by
  unfold endLow low; split_ifs <;> rfl

lemma up_low_iff : ∀ (i : Fin 3) (d d' : Diag), up d i = e i + low d' i ↔ d' = tau i d := by decide

/-- **The shared square of `C_k` and `C_{k+e_i}`**: the two diagonals end at the same corner of it iff the
second diagonal is `tau i` of the first. -/
theorem endUp_eq_endLow_iff (k : Z3) (i : Fin 3) (d d' : Diag) :
    endUp k d i = endLow (k + e i) d' i ↔ d' = tau i d := by
  rw [endUp_eq, endLow_eq, add_assoc, add_right_inj, up_low_iff]

/-- Parity step: `d` if `n` is even, `tau i d` if `n` is odd. -/
def Tz (i : Fin 3) (n : ℤ) (d : Diag) : Diag := if n % 2 = 0 then d else tau i d

/-- The free-diagonal tiling forced by the diagonal `a` of `C_0`. -/
def pat (a : Diag) (k : Z3) : Diag := Tz 2 (k 2) (Tz 1 (k 1) (Tz 0 (k 0) a))

lemma Tz_succ (i : Fin 3) (n : ℤ) (d : Diag) : Tz i (n + 1) d = tau i (Tz i n d) := by
  unfold Tz
  rcases Int.emod_two_eq_zero_or_one n with h | h
  · have : (n + 1) % 2 ≠ 0 := by omega
    simp [h, this]
  · have : (n + 1) % 2 = 0 := by omega
    simp [h, this, tau_tau]

lemma Tz_tau (i j : Fin 3) (n : ℤ) (d : Diag) : Tz i n (tau j d) = tau j (Tz i n d) := by
  unfold Tz; split_ifs <;> simp [tau_comm]

lemma step {σ : Z3 → Diag} (h : ∀ k i, σ (k + e i) = tau i (σ k)) (k : Z3) (i : Fin 3) (n : ℤ) :
    σ (k + n • e i) = Tz i n (σ k) := by
  induction n using Int.induction_on with
  | zero => simp [Tz]
  | succ n ih =>
    rw [show k + ((n : ℤ) + 1) • e i = (k + (n : ℤ) • e i) + e i by rw [add_smul, one_smul, add_assoc],
      h, ih, Tz_succ]
  | pred n ih =>
    have h1 := h (k + (-(n : ℤ) - 1) • e i) i
    rw [show k + (-(n : ℤ) - 1) • e i + e i = k + (-(n : ℤ)) • e i by
      funext j; simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring] at h1
    have h2 : σ (k + (-(n : ℤ) - 1) • e i) = tau i (Tz i (-(n : ℤ)) (σ k)) := by
      rw [← ih, h1, tau_tau]
    rw [h2]
    have h3 := Tz_succ i (-(n : ℤ) - 1) (σ k)
    rw [show -(n : ℤ) - 1 + 1 = -(n : ℤ) by ring] at h3
    rw [h3, tau_tau]

lemma decomp (k : Z3) : k = ((0 + k 0 • e 0) + k 1 • e 1) + k 2 • e 2 := by
  funext j; fin_cases j <;> simp [e]

lemma pat_rec (a : Diag) (k : Z3) (i : Fin 3) : pat a (k + e i) = tau i (pat a k) := by
  fin_cases i <;> simp [pat, e, Tz_succ, Tz_tau]

lemma pat_zero (a : Diag) : pat a 0 = a := by simp [pat, Tz]

lemma pat_injective : Function.Injective pat := by
  intro a a' h; rw [← pat_zero a, ← pat_zero a', h]

/-- **The forcing argument**: the combinatorial condition holds exactly for the tilings `pat a`. -/
theorem combF2F_iff (σ : Z3 → Diag) : CombF2F σ ↔ ∃ a, σ = pat a := by
  constructor
  · intro h
    have hr : ∀ k i, σ (k + e i) = tau i (σ k) := fun k i => (endUp_eq_endLow_iff _ _ _ _).1 (h k i)
    refine ⟨σ 0, funext fun k => ?_⟩
    rw [decomp k, step hr, step hr, step hr]
    simp [pat, e]
  · rintro ⟨a, rfl⟩ k i
    rw [endUp_eq_endLow_iff]; exact pat_rec a k i

/-- **Theorem 1, combinatorial form**: exactly four choice functions satisfy the condition. -/
theorem combF2F_ncard : {σ : Z3 → Diag | CombF2F σ}.ncard = 4 := by
  have : {σ : Z3 → Diag | CombF2F σ} = Set.range pat := by
    ext σ; simp [combF2F_iff, eq_comm]
  rw [this, Set.ncard_range_of_injective pat_injective]; simp

/-! ### The truncated-octahedron tiling and its translates -/

/-- The truncated-octahedron tiling of Proposition 1(c). -/
def toTiling : Z3 → Diag := pat 0

/-- The tiling `σ` translated by `v`: the cube `C_{k}` carries the diagonal of `C_{k−v}`. -/
def shift (v : Z3) (σ : Z3 → Diag) : Z3 → Diag := fun k => σ (k - v)

lemma parity_cases (n : ℤ) : (n % 2 = 0 ∧ (n - 1) % 2 = 1) ∨ (n % 2 = 1 ∧ (n - 1) % 2 = 0) := by omega

theorem pat_eq_shift :
    pat 3 = shift (e 0) toTiling ∧ pat 1 = shift (e 1) toTiling ∧ pat 2 = shift (e 2) toTiling := by
  refine ⟨funext fun k => ?_, funext fun k => ?_, funext fun k => ?_⟩ <;>
  rcases parity_cases (k 0) with ⟨a0, b0⟩ | ⟨a0, b0⟩ <;>
  rcases parity_cases (k 1) with ⟨a1, b1⟩ | ⟨a1, b1⟩ <;>
  rcases parity_cases (k 2) with ⟨a2, b2⟩ | ⟨a2, b2⟩ <;>
  simp [shift, toTiling, pat, Tz, e, a0, b0, a1, b1, a2, b2, tau]

/-- `toTiling` is the tiling of Proposition 1(c): the diagonal of `C_k` is the one with both ends in `B`. -/
theorem ends_subset_B_iff (k : Z3) (d : Diag) : ends k d ⊆ (B : Set Z3) ↔ d = toTiling k := by
  simp only [ends, Set.insert_subset_iff, Set.singleton_subset_iff, SetLike.mem_coe, mem_B]
  rcases Int.emod_two_eq_zero_or_one (k 0) with h0 | h0 <;>
  rcases Int.emod_two_eq_zero_or_one (k 1) with h1 | h1 <;>
  rcases Int.emod_two_eq_zero_or_one (k 2) with h2 | h2 <;>
  fin_cases d <;> simp [toTiling, pat, Tz, h0, h1, h2, tau, corner, Matrix.vecHead, Matrix.vecTail] <;> omega

/-- The diagonal ends of `shift v toTiling` lie in `B + v`, and that determines it. -/
theorem ends_subset_shift_B_iff (v k : Z3) (d : Diag) :
    ends k d ⊆ {p | p - v ∈ B} ↔ d = shift v toTiling k := by
  rw [shift, ← ends_subset_B_iff]
  simp only [ends, Set.insert_subset_iff, Set.singleton_subset_iff, Set.mem_ofPred_eq, SetLike.mem_coe]
  rw [show k + corner d - v = k - v + corner d by abel,
    show k + (one3 - corner d) - v = k - v + (one3 - corner d) by abel]

/-! ### The geometry: cubes, halves, faces -/

noncomputable section

/-- The unit cube `C_k = k + [0,1]³`. -/
def cube (k : Z3) : Set R3 := {x | ∀ j, (k j : ℝ) ≤ x j ∧ x j ≤ k j + 1}

/-- The direction `u = 1 − 2c` of diagonal `d`. -/
def u (d : Diag) (j : Fin 3) : ℝ := 1 - 2 * (corner d j : ℝ)

/-- The cutting plane of `C_k` for diagonal `d`: `φ(x) = u · (x − centre)`. -/
def phi (k : Z3) (d : Diag) (x : R3) : ℝ := ∑ j, u d j * (x j - (k j + 1 / 2))

/-- The two halves of `C_k` cut perpendicular to diagonal `d` through the centre. -/
def piece (k : Z3) (d : Diag) (b : Bool) : Set R3 := {x | x ∈ cube k ∧ 0 ≤ sg b * phi k d x}

/-- The tiles of the free-diagonal tiling `σ`: the two halves of every cube. -/
def tile (σ : Z3 → Diag) (t : Z3 × Bool) : Set R3 := piece t.1 (σ t.1) t.2

/-- `A ∩ B` is a face (exposed face, possibly empty) of `A` and of `B`. -/
def MutualFace (A B : Set R3) : Prop := IsExposed ℝ A (A ∩ B) ∧ IsExposed ℝ B (A ∩ B)

/-- **Face-to-face**: any two tiles meet in a common face of both (or not at all). -/
def IsFaceToFace (σ : Z3 → Diag) : Prop := ∀ t t' : Z3 × Bool, MutualFace (tile σ t) (tile σ t')

/-- The half at the origin for the main diagonal is the half-cube `Q`. -/
theorem piece_zero_eq_Q : piece 0 0 true = Q := by
  ext x
  have hsg : sg true = -1 := by simp [sg]
  have hu : ∀ j, u 0 j = 1 := by intro j; fin_cases j <;> simp [u, corner]
  simp only [piece, cube, phi, hu, hsg, Q, Set.mem_ofPred_eq, Fin.sum_univ_three, Pi.zero_apply,
    Int.cast_zero, zero_add]
  constructor <;> rintro ⟨h, hs⟩ <;> exact ⟨h, by linarith⟩

/-- A linear functional on `ℝ³` from its weights. -/
def lin (w : Fin 3 → ℝ) : R3 →L[ℝ] ℝ := ∑ j, w j • ContinuousLinearMap.proj j

lemma lin_apply (w x : Fin 3 → ℝ) : lin w x = ∑ j, w j * x j := by simp [lin]

lemma exposed_slice {A : Set R3} (L : R3 →L[ℝ] ℝ) (h : ℝ) (hle : ∀ y ∈ A, L y ≤ h) :
    IsExposed ℝ A {x ∈ A | L x = h} := by
  rintro ⟨x0, hx0, hx0h⟩
  refine ⟨L, ?_⟩
  ext x; constructor
  · rintro ⟨hx, hxh⟩; exact ⟨hx, fun y hy => hxh ▸ hle y hy⟩
  · rintro ⟨hx, hmax⟩; exact ⟨hx, le_antisymm (hle x hx) (hx0h ▸ hmax x0 hx0)⟩

/-- A set holding three points `p, m₁, m₂` but not `m₁ + m₂ − p ∈ A` is not an exposed face of `A`. -/
lemma not_exposed {A S : Set R3} {p m₁ m₂ z : R3} (hS : S ⊆ A) (hp : p ∈ S) (h1 : m₁ ∈ S)
    (h2 : m₂ ∈ S) (hz : z ∈ A) (hzS : z ∉ S) (hzeq : z = m₁ + m₂ - p) : ¬ IsExposed ℝ A S := by
  intro hE
  obtain ⟨l, hl⟩ := hE ⟨p, hp⟩
  have mem : ∀ {x}, x ∈ S → ∀ y ∈ A, l y ≤ l x := fun hx => by
    rw [hl] at hx; exact hx.2
  have a1 := mem h1 p (hS hp); have b1 := mem hp m₁ (hS h1)
  have a2 := mem h2 p (hS hp); have b2 := mem hp m₂ (hS h2)
  have lz : l z = l m₁ + l m₂ - l p := by rw [hzeq, map_sub, map_add]
  apply hzS; rw [hl]; refine ⟨hz, fun y hy => ?_⟩
  have := mem hp y hy; linarith

/-! #### Common faces of two cubes -/

/-- Weights of the functional exposing `C_k ∩ C_{k'}` in `C_k`. -/
def wt (k k' : Z3) (j : Fin 3) : ℝ :=
  if k' j = k j + 1 then 1 else if k' j + 1 = k j then -1 else 0

/-- Its maximum, coordinate by coordinate. -/
def ht (k k' : Z3) (j : Fin 3) : ℝ :=
  if k' j = k j + 1 then (k j : ℝ) + 1 else if k' j + 1 = k j then -(k j : ℝ) else 0

lemma coord_face (k k' : Z3) (j : Fin 3) (hj : |k' j - k j| ≤ 1) (t : ℝ) (h0 : (k j : ℝ) ≤ t)
    (h1 : t ≤ k j + 1) :
    wt k k' j * t ≤ ht k k' j ∧ (wt k k' j * t = ht k k' j ↔ (k' j : ℝ) ≤ t ∧ t ≤ k' j + 1) := by
  unfold wt ht
  rw [abs_le] at hj
  split_ifs with h h'
  · have hc : ((k' j : ℤ) : ℝ) = k j + 1 := by exact_mod_cast h
    rw [hc]
    exact ⟨by linarith, fun he => ⟨by linarith, by linarith⟩, fun hh => by linarith [hh.1]⟩
  · have hc : ((k' j : ℤ) : ℝ) + 1 = k j := by exact_mod_cast h'
    exact ⟨by linarith, fun he => ⟨by linarith, by linarith⟩, fun hh => by linarith [hh.2]⟩
  · have hc : ((k' j : ℤ) : ℝ) = k j := by exact_mod_cast (by omega : k' j = k j)
    rw [hc]
    exact ⟨by linarith, fun _ => ⟨h0, h1⟩, fun _ => by ring⟩

lemma box_face (k k' : Z3) (hk : ∀ j, |k' j - k j| ≤ 1) {x : R3} (hx : x ∈ cube k) :
    lin (wt k k') x ≤ ∑ j, ht k k' j ∧ (lin (wt k k') x = ∑ j, ht k k' j ↔ x ∈ cube k') := by
  have hx' : ∀ j, (k j : ℝ) ≤ x j ∧ x j ≤ k j + 1 := hx
  have c0 := coord_face k k' 0 (hk 0) (x 0) (hx' 0).1 (hx' 0).2
  have c1 := coord_face k k' 1 (hk 1) (x 1) (hx' 1).1 (hx' 1).2
  have c2 := coord_face k k' 2 (hk 2) (x 2) (hx' 2).1 (hx' 2).2
  rw [lin_apply]; simp only [Fin.sum_univ_three]
  refine ⟨by linarith [c0.1, c1.1, c2.1], fun heq => ?_, fun hc => ?_⟩
  · intro j
    fin_cases j
    · exact c0.2.1 (by linarith [c0.1, c1.1, c2.1])
    · exact c1.2.1 (by linarith [c0.1, c1.1, c2.1])
    · exact c2.2.1 (by linarith [c0.1, c1.1, c2.1])
  · have hc' : ∀ j, (k' j : ℝ) ≤ x j ∧ x j ≤ k' j + 1 := hc
    linarith [c0.2.2 (hc' 0), c1.2.2 (hc' 1), c2.2.2 (hc' 2)]

lemma phi_eq_lin (k : Z3) (d : Diag) (x : R3) :
    phi k d x = lin (u d) x - ∑ j, u d j * ((k j : ℝ) + 1 / 2) := by
  rw [lin_apply]; simp only [phi, Fin.sum_univ_three]; ring

lemma sg_cases (b : Bool) : sg b = 1 ∨ sg b = -1 := by cases b <;> simp [sg]

/-- **Two halves of two cubes**: if on the common part of the cubes the two cutting functions agree up to
sign, the halves meet in a face of the first. -/
lemma face_left (k k' : Z3) (d d' : Diag) (b b' : Bool) (ε : ℝ) (hε : ε = 1 ∨ ε = -1)
    (hphi : ∀ x ∈ cube k ∩ cube k', phi k' d' x = ε * phi k d x) :
    IsExposed ℝ (piece k d b) (piece k d b ∩ piece k' d' b') := by
  by_cases hk : ∀ j, |k' j - k j| ≤ 1
  swap
  · push Not at hk
    obtain ⟨j, hj⟩ := hk
    have hempty : piece k d b ∩ piece k' d' b' = ∅ := by
      ext x
      simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
      intro ha hb
      have h1 : (k j : ℝ) ≤ x j ∧ x j ≤ k j + 1 := ha.1 j
      have h2 : (k' j : ℝ) ≤ x j ∧ x j ≤ k' j + 1 := hb.1 j
      rcases lt_abs.1 hj with h | h
      · have : (k' j : ℝ) - k j ≥ 2 := by exact_mod_cast (by omega : k' j - k j ≥ 2)
        linarith
      · have : (k j : ℝ) - k' j ≥ 2 := by exact_mod_cast (by omega : k j - k' j ≥ 2)
        linarith
    rw [hempty]; intro h; exact absurd h Set.not_nonempty_empty
  have hs := sg_cases b
  have hs' := sg_cases b'
  have hsign : sg b' * ε = sg b ∨ sg b' * ε = -sg b := by
    rcases hs with h | h <;> rcases hs' with h' | h' <;> rcases hε with rfl | rfl <;>
      simp [h, h']
  rcases hsign with hsg | hsg
  · -- the two halves lie on the same side: they meet in the whole common part
    have hEq : piece k d b ∩ piece k' d' b' =
        {x ∈ piece k d b | lin (wt k k') x = ∑ j, ht k k' j} := by
      ext x; constructor
      · rintro ⟨ha, hb⟩; exact ⟨ha, (box_face k k' hk ha.1).2.2 hb.1⟩
      · rintro ⟨ha, hL⟩
        have hc' := (box_face k k' hk ha.1).2.1 hL
        refine ⟨ha, hc', ?_⟩
        rw [hphi x ⟨ha.1, hc'⟩, ← mul_assoc, hsg]; exact ha.2
    rw [hEq]; exact exposed_slice _ _ (fun y hy => (box_face k k' hk hy.1).1)
  · -- opposite sides: they meet in the common part of the cutting plane
    obtain ⟨C, hC⟩ : ∃ C : ℝ, C = ∑ j, u d j * ((k j : ℝ) + 1 / 2) := ⟨_, rfl⟩
    have hL : ∀ x, (lin (wt k k') - sg b • lin (u d)) x = lin (wt k k') x - sg b * (phi k d x + C) := by
      intro x; rw [phi_eq_lin, ← hC]
      rw [show (lin (wt k k') - sg b • lin (u d)) x = lin (wt k k') x - sg b * lin (u d) x from rfl]; ring
    have hEq : piece k d b ∩ piece k' d' b' =
        {x ∈ piece k d b | (lin (wt k k') - sg b • lin (u d)) x = ∑ j, ht k k' j - sg b * C} := by
      ext x; constructor
      · rintro ⟨ha, hb⟩
        refine ⟨ha, ?_⟩
        have hbox := (box_face k k' hk ha.1).2.2 hb.1
        have h1 : 0 ≤ sg b * phi k d x := ha.2
        have h2 : 0 ≤ sg b' * phi k' d' x := hb.2
        rw [hphi x ⟨ha.1, hb.1⟩, ← mul_assoc, hsg] at h2
        rw [hL, hbox]; linarith
      · rintro ⟨ha, hx⟩
        rw [hL] at hx
        have hle := (box_face k k' hk ha.1).1
        have h1 : 0 ≤ sg b * phi k d x := ha.2
        have hbox : lin (wt k k') x = ∑ j, ht k k' j := by linarith
        have hz : sg b * phi k d x = 0 := by linarith
        have hc' := (box_face k k' hk ha.1).2.1 hbox
        refine ⟨ha, hc', ?_⟩
        rw [hphi x ⟨ha.1, hc'⟩, ← mul_assoc, hsg]; linarith
    rw [hEq]
    refine exposed_slice _ _ (fun y hy => ?_)
    rw [hL]
    have := (box_face k k' hk hy.1).1
    have h1 : 0 ≤ sg b * phi k d y := hy.2
    linarith

lemma mutual_of_phi (k k' : Z3) (d d' : Diag) (b b' : Bool) (ε : ℝ) (hε : ε = 1 ∨ ε = -1)
    (hphi : ∀ x ∈ cube k ∩ cube k', phi k' d' x = ε * phi k d x) :
    MutualFace (piece k d b) (piece k' d' b') := by
  refine ⟨face_left k k' d d' b b' ε hε hphi, ?_⟩
  rw [Set.inter_comm]
  refine face_left k' k d' d b' b ε hε (fun x hx => ?_)
  rw [hphi x ⟨hx.2, hx.1⟩]; rcases hε with rfl | rfl <;> ring

/-! #### Neighbouring cubes: the local geometric lemma -/

lemma xi_eq {k : Z3} {i : Fin 3} {x : R3} (hx : x ∈ cube k ∩ cube (k + e i)) : x i = k i + 1 := by
  have h1 : (k i : ℝ) ≤ x i ∧ x i ≤ k i + 1 := hx.1 i
  have h2 : ((k + e i) i : ℝ) ≤ x i ∧ x i ≤ (k + e i) i + 1 := hx.2 i
  simp [e] at h2; linarith [h2.1]

lemma phi_neighbour (k : Z3) (i : Fin 3) (d : Diag) : ∃ ε : ℝ, (ε = 1 ∨ ε = -1) ∧
    ∀ x ∈ cube k ∩ cube (k + e i), phi (k + e i) (tau i d) x = ε * phi k d x := by
  fin_cases i <;> fin_cases d <;>
  first
  | (refine ⟨1, Or.inl rfl, fun x hx => ?_⟩
     have := xi_eq hx
     simp [phi, u, corner, tau, e, Pi.single_apply, Fin.sum_univ_three] at this ⊢; linarith)
  | (refine ⟨-1, Or.inr rfl, fun x hx => ?_⟩
     have := xi_eq hx
     simp [phi, u, corner, tau, e, Pi.single_apply, Fin.sum_univ_three] at this ⊢; linarith)

/-- The corner of the shared square cut off by the half of `C_k` that does not hold the diagonal's end. -/
def pP (k : Z3) (d : Diag) (i : Fin 3) : R3 := fun j => k j + if j = i then 1 else 1 - (up d i j : ℝ)

/-- A midpoint of an edge of the shared square, on the cut. -/
def pM (k : Z3) (d : Diag) (i j0 : Fin 3) : R3 := Function.update (pP k d i) j0 (k j0 + 1 / 2)

/-- The centre of the shared square. -/
def pZ (k : Z3) (i : Fin 3) : R3 := fun j => k j + if j = i then 1 else 1 / 2

lemma pZ_eq (k : Z3) (d : Diag) (i : Fin 3) : pZ k i = pM k d i (i + 1) + pM k d i (i + 2) - pP k d i := by
  funext j; fin_cases i <;> fin_cases j <;> simp [pZ, pM, pP, Function.update]

set_option maxHeartbeats 4000000 in
/-- **Local lemma, necessity**: if the halves of `C_k` meet those of `C_{k+e_i}` in faces of the latter, the two
diagonals end at the same corner of the shared square. Otherwise the triangle cut off by one cube lies inside a
pentagon of the other, a proper part of a facet of it. -/
theorem endpoint_of_faces {k : Z3} {i : Fin 3} {d d' : Diag}
    (h : ∀ b b', IsExposed ℝ (piece (k + e i) d' b') (piece k d b ∩ piece (k + e i) d' b')) :
    endUp k d i = endLow (k + e i) d' i := by
  rw [endUp_eq_endLow_iff]
  by_contra hne
  refine not_exposed (p := pP k d i) (m₁ := pM k d i (i + 1)) (m₂ := pM k d i (i + 2))
    Set.inter_subset_right ?_ ?_ ?_ ?_ ?_ (pZ_eq k d i) (h (decide (corner d i = 0)) (decide (corner d' i = 0)))
  all_goals
    fin_cases i <;> fin_cases d <;> fin_cases d' <;> simp [tau] at hne ⊢ <;>
    simp [piece, cube, phi, u, corner, sg, pP, pM, pZ, up, one3, e, Pi.single_apply, Function.update,
      Fin.sum_univ_three, Fin.forall_fin_succ] <;> norm_num

/-- **Local lemma**: all four pairs of halves of the face-neighbours `C_k`, `C_{k+e_i}` meet in common faces iff
the two diagonals end at the same corner of the shared square. -/
theorem neighbour_iff (k : Z3) (i : Fin 3) (d d' : Diag) :
    (∀ b b', MutualFace (piece k d b) (piece (k + e i) d' b')) ↔
      endUp k d i = endLow (k + e i) d' i := by
  constructor
  · intro h; exact endpoint_of_faces (fun b b' => (h b b').2)
  · intro h b b'
    rw [endUp_eq_endLow_iff] at h; subst h
    obtain ⟨ε, hε, hφ⟩ := phi_neighbour k i d
    exact mutual_of_phi _ _ _ _ b b' ε hε hφ

/-! #### The four tilings are face-to-face: one continuous cutting function -/

/-- `(−1)ⁿ`. -/
def sgnR (n : ℤ) : ℝ := if n % 2 = 0 then 1 else -1

lemma sgnR_succ (n : ℤ) : sgnR (n + 1) = -sgnR n := by
  unfold sgnR; split_ifs <;> (try norm_num) <;> omega

lemma sgnR_sub (m n : ℤ) : sgnR (m - n) = sgnR m * sgnR n := by
  unfold sgnR; split_ifs <;> (try norm_num) <;> omega

/-- The triangle wave `f(t) = (−1)^⌊t⌋ (t − ⌊t⌋ − 1/2)`, continuous. -/
noncomputable def fw (t : ℝ) : ℝ := sgnR ⌊t⌋ * (t - ⌊t⌋ - 1 / 2)

lemma fw_eq (n : ℤ) (t : ℝ) (h1 : (n : ℝ) ≤ t) (h2 : t ≤ n + 1) : fw t = sgnR n * (t - n - 1 / 2) := by
  rcases lt_or_eq_of_le h2 with h | h
  · have : ⌊t⌋ = n := Int.floor_eq_iff.2 ⟨h1, h⟩
    simp [fw, this]
  · have : ⌊t⌋ = n + 1 := by
      rw [h, show (n : ℝ) + 1 = ((n + 1 : ℤ) : ℝ) by push_cast; ring, Int.floor_intCast]
    rw [fw, this, sgnR_succ, h]; push_cast; ring

lemma u_pat (a : Diag) (k : Z3) : ∃ s : ℝ, (s = 1 ∨ s = -1) ∧
    ∀ j, u (pat a k) j = s * (sgnR (k j) * sgnR (corner a j)) := by
  rcases Int.emod_two_eq_zero_or_one (k 0) with h0 | h0 <;>
  rcases Int.emod_two_eq_zero_or_one (k 1) with h1 | h1 <;>
  rcases Int.emod_two_eq_zero_or_one (k 2) with h2 | h2 <;>
  fin_cases a <;>
  first
  | (refine ⟨1, Or.inl rfl, fun j => ?_⟩
     fin_cases j <;> simp [u, pat, Tz, tau, corner, sgnR, h0, h1, h2] <;> norm_num <;> done)
  | (refine ⟨-1, Or.inr rfl, fun j => ?_⟩
     fin_cases j <;> simp [u, pat, Tz, tau, corner, sgnR, h0, h1, h2] <;> norm_num <;> done)

/-- The global cutting function of `pat a`. -/
noncomputable def Phi (a : Diag) (x : R3) : ℝ := ∑ j, fw (x j - corner a j)

lemma phi_pat (a : Diag) (k : Z3) : ∃ s : ℝ, (s = 1 ∨ s = -1) ∧
    ∀ x ∈ cube k, phi k (pat a k) x = s * Phi a x := by
  obtain ⟨s, hs, hu⟩ := u_pat a k
  refine ⟨s, hs, fun x hx => ?_⟩
  have hx' : ∀ j, (k j : ℝ) ≤ x j ∧ x j ≤ k j + 1 := hx
  have hf : ∀ j, fw (x j - corner a j) = sgnR (k j) * sgnR (corner a j) * (x j - (k j + 1 / 2)) := by
    intro j
    rw [fw_eq (k j - corner a j) _ (by push_cast; linarith [(hx' j).1])
      (by push_cast; linarith [(hx' j).2]), sgnR_sub]
    push_cast; ring
  simp only [phi, Phi, hu, hf, Fin.sum_univ_three]; ring

lemma phi_pat_pair (a : Diag) (k k' : Z3) : ∃ ε : ℝ, (ε = 1 ∨ ε = -1) ∧
    ∀ x ∈ cube k ∩ cube k', phi k' (pat a k') x = ε * phi k (pat a k) x := by
  obtain ⟨s, hs, h⟩ := phi_pat a k
  obtain ⟨s', hs', h'⟩ := phi_pat a k'
  refine ⟨s' * s, ?_, fun x hx => ?_⟩
  · rcases hs with rfl | rfl <;> rcases hs' with rfl | rfl <;> norm_num
  · rw [h' x hx.2, h x hx.1]; rcases hs with rfl | rfl <;> ring

/-- Each `pat a` is face-to-face: any two of its tiles meet in a common face of both. -/
theorem pat_isFaceToFace (a : Diag) : IsFaceToFace (pat a) := by
  rintro ⟨k, b⟩ ⟨k', b'⟩
  obtain ⟨ε, hε, h⟩ := phi_pat_pair a k k'
  exact mutual_of_phi k k' _ _ b b' ε hε h

/-! ### Theorem 1 -/

theorem combF2F_of_isFaceToFace {σ : Z3 → Diag} (h : IsFaceToFace σ) : CombF2F σ := fun k i =>
  endpoint_of_faces (fun b b' => (h (k, b) (k + e i, b')).2)

/-- The geometric and the combinatorial face-to-face conditions agree. -/
theorem isFaceToFace_iff_combF2F (σ : Z3 → Diag) : IsFaceToFace σ ↔ CombF2F σ := by
  refine ⟨combF2F_of_isFaceToFace, fun h => ?_⟩
  obtain ⟨a, rfl⟩ := (combF2F_iff σ).1 h
  exact pat_isFaceToFace a

theorem isFaceToFace_iff (σ : Z3 → Diag) : IsFaceToFace σ ↔ ∃ a, σ = pat a := by
  rw [isFaceToFace_iff_combF2F, combF2F_iff]

/-- **Theorem 1**: exactly four free-diagonal tilings are face-to-face. -/
theorem theorem1_ncard : {σ : Z3 → Diag | IsFaceToFace σ}.ncard = 4 := by
  have : {σ : Z3 → Diag | IsFaceToFace σ} = {σ | CombF2F σ} := by
    ext σ; exact isFaceToFace_iff_combF2F σ
  rw [this, combF2F_ncard]

/-- **Theorem 1**: they are the truncated-octahedron tiling and its translates by `e 0`, `e 1`, `e 2`. -/
theorem theorem1_eq : {σ : Z3 → Diag | IsFaceToFace σ} =
    {toTiling, shift (e 0) toTiling, shift (e 1) toTiling, shift (e 2) toTiling} := by
  obtain ⟨h3, h1, h2⟩ := pat_eq_shift
  ext σ
  simp only [Set.mem_ofPred_eq, isFaceToFace_iff, Set.mem_insert_iff, Set.mem_singleton_iff, ← h1, ← h2, ← h3]
  rw [show toTiling = pat 0 from rfl]
  constructor
  · rintro ⟨a, rfl⟩; fin_cases a <;> simp
  · rintro (h | h | h | h) <;> exact ⟨_, h⟩

end

end F2F
end HeptahedraLadder
