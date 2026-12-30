module

public import Mathlib
public import HeptahedraLadder.Halves
public import HeptahedraLadder.Lattice

@[expose] public section

/-!
# The half-cube and the truncated octahedron (Proposition 1 of "From Cube to C60")

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2. Exact counterpart of `halfcube_two_groupings.py`.

* `Q` = the half of the unit cube with `x + y + z ≤ 3/2`; it is #126's first half `half1` of the unit cube
  (`Q_eq_half1`), and `Q` with its point reflection makes the cube (`cube_eq_Q_union_refl`, from #126's `Halves`).
* **Proposition 1(a)**: the truncated octahedron `TO = [−1,1]³ ∩ {|x|+|y|+|z| ≤ 3/2}` is the union of the eight
  mirror images `s · Q`, `s ∈ {±1}³` (`TO_eq_iUnion`); two different ones meet only in a coordinate plane
  (`sQ_inter_subset`), so their interiors are disjoint (`sQ_interior_disjoint`); each is the image of `Q` under the
  linear isometry `diag(s)` (`sQ` is defined so; `sMap_isometry`).
* **Proposition 1(b)**: `TO` is the Voronoi cell of the bcc lattice B (`TO_eq_voronoi`).
* **Proposition 1(d)**, the part "the six permutations keep Q" (`perm_Q`).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

abbrev R3 := Fin 3 → ℝ

/-- The half-cube `Q = [0,1]³ ∩ {x + y + z ≤ 3/2}`. -/
def Q : Set R3 := {x | (∀ i, 0 ≤ x i ∧ x i ≤ 1) ∧ x 0 + x 1 + x 2 ≤ 3 / 2}

/-- The truncated octahedron `[−1,1]³ ∩ {|x| + |y| + |z| ≤ 3/2}`. -/
def TO : Set R3 := {x | (∀ i, |x i| ≤ 1) ∧ |x 0| + |x 1| + |x 2| ≤ 3 / 2}

/-- The sign `±1` of a Boolean. -/
def sg (b : Bool) : ℝ := if b then -1 else 1

lemma sg_mul_self (b : Bool) : sg b * sg b = 1 := by cases b <;> simp [sg]

/-- The diagonal sign map `diag(s)`, `s ∈ {±1}³` (a signed permutation with trivial permutation). -/
def sMap (s : Fin 3 → Bool) (x : R3) : R3 := fun i => sg (s i) * x i

lemma sMap_sMap (s : Fin 3 → Bool) (x : R3) : sMap s (sMap s x) = x := by
  funext i; simp only [sMap, ← mul_assoc, sg_mul_self, one_mul]

/-- `diag(s)` is linear and preserves the Euclidean dot product. -/
theorem sMap_isometry (s : Fin 3 → Bool) :
    (∀ (a b : ℝ) (x y : R3), sMap s (a • x + b • y) = a • sMap s x + b • sMap s y) ∧
    ∀ x y : R3, dotR (sMap s x) (sMap s y) = dotR x y := by
  refine ⟨fun a b x y => ?_, fun x y => ?_⟩
  · funext i; simp [sMap]; ring
  · simp only [dotR, sMap]
    have h0 := sg_mul_self (s 0); have h1 := sg_mul_self (s 1); have h2 := sg_mul_self (s 2)
    linear_combination (x 0 * y 0) * h0 + (x 1 * y 1) * h1 + (x 2 * y 2) * h2

/-- The mirror image `s · Q`. -/
def sQ (s : Fin 3 → Bool) : Set R3 := sMap s '' Q

lemma mem_sQ (s : Fin 3 → Bool) (x : R3) : x ∈ sQ s ↔ sMap s x ∈ Q := by
  constructor
  · rintro ⟨y, hy, rfl⟩; rwa [sMap_sMap]
  · intro h; exact ⟨sMap s x, h, sMap_sMap s x⟩

lemma abs_eq_sg (b : Bool) (t : ℝ) (h : 0 ≤ sg b * t) : |t| = sg b * t := by
  cases b <;> simp [sg] at h ⊢ <;> linarith

/-- **Proposition 1(a), covering: the eight mirror images of Q make the truncated octahedron.** -/
theorem TO_eq_iUnion : TO = ⋃ s : Fin 3 → Bool, sQ s := by
  ext x
  simp only [Set.mem_iUnion, mem_sQ, TO, Q, sMap, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨hb, hs⟩
    refine ⟨fun i => decide (x i < 0), fun i => ?_, ?_⟩
    · by_cases h : x i < 0
      · simp [h, sg]; have := hb i; rw [abs_of_neg h] at this; constructor <;> linarith
      · simp [h, sg]; push Not at h; have := hb i; rw [abs_of_nonneg h] at this
        exact ⟨h, this⟩
    · have e : ∀ i, sg (decide (x i < 0)) * x i = |x i| := by
        intro i
        by_cases h : x i < 0
        · simp [h, sg, abs_of_neg h]
        · push Not at h; simp [sg, abs_of_nonneg h, not_lt.mpr h]
      rw [e 0, e 1, e 2]; exact hs
  · rintro ⟨s, hb, hs⟩
    have e : ∀ i, |x i| = sg (s i) * x i := fun i => abs_eq_sg _ _ (hb i).1
    refine ⟨fun i => by rw [e i]; exact (hb i).2, by rw [e 0, e 1, e 2]; exact hs⟩

/-- Two different mirror images meet only in a coordinate plane. -/
theorem sQ_inter_subset {s t : Fin 3 → Bool} (hst : s ≠ t) :
    sQ s ∩ sQ t ⊆ {x | ∃ i, x i = 0} := by
  rintro x ⟨hs, ht⟩
  rw [mem_sQ] at hs ht
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hst
  refine ⟨i, ?_⟩
  have h1 := (hs.1 i).1
  have h2 := (ht.1 i).1
  simp only [sMap] at h1 h2
  cases hsi : s i <;> cases hti : t i <;> simp_all [sg] <;> linarith

lemma interior_coordPlane (i : Fin 3) : interior {x : R3 | x i = 0} = ∅ := by
  let P : Submodule ℝ R3 := LinearMap.ker (LinearMap.proj i)
  have hP : (P : Set R3) = {x : R3 | x i = 0} := by ext x; simp [P]
  rw [← hP]
  by_contra hne
  have htop : P = ⊤ := P.eq_top_of_nonempty_interior' (Set.nonempty_iff_ne_empty.mpr hne)
  have : (Pi.single i 1 : R3) ∈ P := by rw [htop]; trivial
  simp [P] at this

lemma interior_planes : interior {x : R3 | ∃ i, x i = 0} = ∅ := by
  have e : {x : R3 | ∃ i, x i = 0} = {x | x 0 = 0} ∪ ({x | x 1 = 0} ∪ {x | x 2 = 0}) := by
    ext x; simp only [Set.mem_ofPred_eq, Set.mem_union]
    constructor
    · rintro ⟨i, hi⟩; fin_cases i <;> simp_all
    · rintro (h | h | h) <;> exact ⟨_, h⟩
  have hc : ∀ i : Fin 3, IsClosed {x : R3 | x i = 0} := fun i =>
    isClosed_eq (continuous_apply i) continuous_const
  rw [e, interior_union_isClosed_of_interior_empty (hc 0) ?_, interior_coordPlane]
  rw [interior_union_isClosed_of_interior_empty (hc 1) (interior_coordPlane 2), interior_coordPlane]

/-- **Proposition 1(a), disjointness: the eight mirror images have pairwise disjoint interiors.** -/
theorem sQ_interior_disjoint {s t : Fin 3 → Bool} (hst : s ≠ t) :
    Disjoint (interior (sQ s)) (interior (sQ t)) := by
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  exact Set.subset_eq_empty (interior_mono (sQ_inter_subset hst)) interior_planes

/-- `Q` is #126's first half of the unit cube (corner 0, edges the unit vectors). -/
theorem Q_eq_half1 :
    Q = DictoHeptahedra.half1 (0 : R3) (Pi.single 0 1) (Pi.single 1 1) (Pi.single 2 1) := by
  ext x
  simp only [Q, DictoHeptahedra.half1, DictoHeptahedra.pt, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨hb, hs⟩
    refine ⟨x 0, x 1, x 2, (hb 0).1, (hb 1).1, (hb 2).1, hs, (hb 0).2, (hb 1).2, (hb 2).2, ?_⟩
    funext i; fin_cases i <;> simp
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    refine ⟨fun i => ?_, by simp; linarith⟩
    fin_cases i <;> simp <;> constructor <;> assumption

/-- **Q and its point reflection make the unit cube** (#126's `par_eq_union`, `half2_eq_refl`). -/
theorem cube_eq_Q_union_refl :
    DictoHeptahedra.par (0 : R3) (Pi.single 0 1) (Pi.single 1 1) (Pi.single 2 1) =
      Q ∪ DictoHeptahedra.refl (0 : R3) (Pi.single 0 1) (Pi.single 1 1) (Pi.single 2 1) '' Q := by
  rw [DictoHeptahedra.par_eq_union, DictoHeptahedra.half2_eq_refl, Q_eq_half1]

/-- **Proposition 1(d), in part: every permutation of the coordinates keeps Q.** -/
theorem perm_Q (σ : Equiv.Perm (Fin 3)) : (fun x : R3 => x ∘ σ) '' Q = Q := by
  have key : ∀ (τ : Equiv.Perm (Fin 3)) (x : R3), x ∈ Q → x ∘ τ ∈ Q := by
    intro τ x ⟨hb, hs⟩
    refine ⟨fun i => hb (τ i), ?_⟩
    have : (x ∘ τ) 0 + (x ∘ τ) 1 + (x ∘ τ) 2 = x 0 + x 1 + x 2 := by
      have h := Equiv.sum_comp τ x
      simp only [Fin.sum_univ_three] at h
      simpa using h
    rw [this]; exact hs
  ext y
  constructor
  · rintro ⟨x, hx, rfl⟩; exact key σ x hx
  · intro hy
    refine ⟨y ∘ σ.symm, key σ.symm y hy, ?_⟩
    funext i; simp

/-! ### Proposition 1(b): TO is the Voronoi cell of B -/

lemma int_abs_le_sq (m : ℤ) : (|(m : ℝ)|) ≤ (m : ℝ) ^ 2 := by
  have : |m| ≤ m ^ 2 := by
    rcases eq_or_ne m 0 with h | h
    · simp [h]
    · have h1 : 1 ≤ |m| := Int.one_le_abs h
      nlinarith [sq_abs m, abs_nonneg m]
  have h2 : ((|m| : ℤ) : ℝ) ≤ ((m ^ 2 : ℤ) : ℝ) := by exact_mod_cast this
  simpa using h2

/-- Even coordinate `2m`: `2 t (2m) ≤ (2m)²` for `|t| ≤ 1`. -/
lemma even_coord (t : ℝ) (m : ℤ) (ht : |t| ≤ 1) : 2 * t * (2 * m) ≤ (2 * (m : ℝ)) ^ 2 := by
  have h1 := int_abs_le_sq m
  have h2 : t * m ≤ |t| * |(m : ℝ)| := by rw [← abs_mul]; exact le_abs_self _
  have h3 : |t| * |(m : ℝ)| ≤ |(m : ℝ)| := by
    have := abs_nonneg (m : ℝ); nlinarith
  nlinarith

/-- Odd coordinate `q`: `2 t q ≤ q² − 1 + 2|t|` for `|t| ≤ 1`. -/
lemma odd_coord (t : ℝ) (q : ℤ) (hq : q % 2 = 1) (ht : |t| ≤ 1) :
    2 * t * q ≤ (q : ℝ) ^ 2 - 1 + 2 * |t| := by
  have hq1 : (1 : ℤ) ≤ |q| := Int.one_le_abs (by omega)
  have ha : (1 : ℝ) ≤ |(q : ℝ)| := by exact_mod_cast hq1
  have h2 : t * q ≤ |t| * |(q : ℝ)| := by rw [← abs_mul]; exact le_abs_self _
  have hsq : (q : ℝ) ^ 2 = |(q : ℝ)| ^ 2 := (sq_abs _).symm
  have := abs_nonneg t
  nlinarith

/-- **Proposition 1(b): the truncated octahedron is the Voronoi cell of the bcc lattice B**: the points at
least as near 0 as to every point of B. -/
theorem TO_eq_voronoi : TO = {x : R3 | ∀ q ∈ B, dotR x x ≤ dotR (x - castZ q) (x - castZ q)} := by
  ext x
  have expand : ∀ q : Z3, dotR (x - castZ q) (x - castZ q) =
      dotR x x - 2 * dotR x (castZ q) + dotR (castZ q) (castZ q) := by
    intro q; simp only [dotR, Pi.sub_apply]; ring
  simp only [Set.mem_ofPred_eq, expand]
  constructor
  · rintro ⟨hb, hs⟩ q hq
    rw [mem_B] at hq
    simp only [dotR, castZ]
    by_cases h0 : q 0 % 2 = 0
    · obtain ⟨m0, e0⟩ : ∃ m, q 0 = 2 * m := ⟨q 0 / 2, by omega⟩
      obtain ⟨m1, e1⟩ : ∃ m, q 1 = 2 * m := ⟨q 1 / 2, by omega⟩
      obtain ⟨m2, e2⟩ : ∃ m, q 2 = 2 * m := ⟨q 2 / 2, by omega⟩
      have a0 := even_coord (x 0) m0 (hb 0)
      have a1 := even_coord (x 1) m1 (hb 1)
      have a2 := even_coord (x 2) m2 (hb 2)
      rw [e0, e1, e2]; push_cast; nlinarith
    · have a0 := odd_coord (x 0) (q 0) (by omega) (hb 0)
      have a1 := odd_coord (x 1) (q 1) (by omega) (hb 1)
      have a2 := odd_coord (x 2) (q 2) (by omega) (hb 2)
      nlinarith
  · intro h
    have hq : ∀ q : Z3, q ∈ B → 2 * dotR x (castZ q) ≤ dotR (castZ q) (castZ q) := by
      intro q hq; have := h q hq; linarith
    have box : ∀ i, |x i| ≤ 1 := by
      intro i
      fin_cases i
      · have p := hq ![2, 0, 0] (by simp [mem_B]); have n := hq ![-2, 0, 0] (by simp [mem_B])
        simp [dotR, castZ] at p n; show |x 0| ≤ 1; rw [abs_le]; constructor <;> linarith
      · have p := hq ![0, 2, 0] (by simp [mem_B]); have n := hq ![0, -2, 0] (by simp [mem_B])
        simp [dotR, castZ] at p n; show |x 1| ≤ 1; rw [abs_le]; constructor <;> linarith
      · have p := hq ![0, 0, 2] (by simp [mem_B]); have n := hq ![0, 0, -2] (by simp [mem_B])
        simp [dotR, castZ] at p n; show |x 2| ≤ 1; rw [abs_le]; constructor <;> linarith
    refine ⟨box, ?_⟩
    have odd : ∀ a b c : ℤ, a % 2 = 1 → b % 2 = 1 → c % 2 = 1 →
        2 * (x 0 * a + x 1 * b + x 2 * c) ≤ (a : ℝ) ^ 2 + b ^ 2 + c ^ 2 := by
      intro a b c ha hb hc
      have := hq ![a, b, c] (by simp [mem_B]; omega)
      simp [dotR, castZ] at this; nlinarith
    rcases le_or_gt 0 (x 0) with h0 | h0 <;> rcases le_or_gt 0 (x 1) with h1 | h1 <;>
      rcases le_or_gt 0 (x 2) with h2 | h2 <;>
      simp only [abs_of_nonneg, abs_of_neg, *] <;>
      first
      | (have := odd 1 1 1 (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd 1 1 (-1) (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd 1 (-1) 1 (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd 1 (-1) (-1) (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd (-1) 1 1 (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd (-1) 1 (-1) (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd (-1) (-1) 1 (by decide) (by decide) (by decide); norm_num at this; linarith)
      | (have := odd (-1) (-1) (-1) (by decide) (by decide) (by decide); norm_num at this; linarith)

end HeptahedraLadder
