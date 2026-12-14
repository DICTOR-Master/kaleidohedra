import Mathlib

/-!
# Body-diagonal diamond nodes in n dimensions (DICTO, 14 Dec 2026; with Claude (Anthropic))

A diamond-type node through faces on the body diagonals of the n-cube needs n + 1 diagonal vectors (entries ±1) with every
pairwise dot product equal to -1 (a regular simplex about the centre). Classical background, credited: regular simplices
with vertices among those of a cube correspond to Hadamard matrices.

* `dot_parity`: for ±1 vectors, the dot product has the parity of n. So no pair has dot -1 when n is even (4D, 6D, ...).
* `flip_dot`: multiplying all vectors entrywise by one ±1 vector keeps every dot product (lets the first vector be all ones).
* `no_simplex_five`: in dimension 5 no five vectors with three -1 entries each (dot -1 with the all-ones vector) have pairwise
  dot -1; with `flip_dot` this is: no regular simplex of diagonals in dimension 5.
* `no_simplex_dim5`: the bridge, for ALL ±1 vectors: no regular simplex of diagonals in dimension 5.
* `simplex_three`, `simplex_seven`: witnesses in dimensions 3 and 7.
-/

namespace DictoDiamond

/-- a ±1 vector -/
def IsSign {n : ℕ} (v : Fin n → ℤ) : Prop := ∀ i, v i = 1 ∨ v i = -1

def dot {n : ℕ} (v w : Fin n → ℤ) : ℤ := ∑ i, v i * w i

/-- the dot product of two ±1 vectors has the parity of n -/
theorem dot_parity {n : ℕ} (v w : Fin n → ℤ) (hv : IsSign v) (hw : IsSign w) : (dot v w - n) % 2 = 0 := by
  have key : ∀ i, (v i * w i - 1) % 2 = 0 := by
    intro i; rcases hv i with h | h <;> rcases hw i with h' | h' <;> simp [h, h']
  have : dot v w - n = ∑ i, (v i * w i - 1) := by
    simp [dot, Finset.sum_sub_distrib]
  rw [this, Finset.sum_int_mod]
  simp [key]

/-- in even dimension no two ±1 vectors have dot product -1 -/
theorem no_dot_neg_one_even {n : ℕ} (he : Even n) (v w : Fin n → ℤ) (hv : IsSign v) (hw : IsSign w) : dot v w ≠ -1 := by
  intro h
  have := dot_parity v w hv hw
  rw [h] at this
  obtain ⟨k, hk⟩ := he
  subst hk
  omega

/-- entrywise flipping by one ±1 vector keeps dot products -/
theorem flip_dot {n : ℕ} (v w c : Fin n → ℤ) (hc : IsSign c) : dot (v * c) (w * c) = dot v w := by
  unfold dot
  refine Finset.sum_congr rfl fun i _ => ?_
  have : c i * c i = 1 := by rcases hc i with h | h <;> simp [h]
  simp only [Pi.mul_apply]
  calc v i * c i * (w i * c i) = v i * w i * (c i * c i) := by ring
    _ = v i * w i := by rw [this, mul_one]

/-- the ten ±1 vectors in dimension 5 with exactly three entries -1 (dot -1 with the all-ones vector), as Bool masks -/
def five : List (Fin 5 → ℤ) :=
  ((List.finRange 32).filter fun m => (List.finRange 5).countP (fun i => m.val.testBit i.val) = 3).map
    fun m i => if m.val.testBit i.val then -1 else 1

theorem five_length : five.length = 10 := by decide

/-- no five of them have pairwise dot product -1 -/
theorem no_simplex_five :
    ∀ S ∈ five.sublistsLen 5, ¬ (S.Pairwise fun a b => dot a b = -1) := by
  decide +kernel

/-- the same, as finsets (for the bridge) -/
theorem no_simplex_five' : ∀ T ∈ (five.toFinset).powersetCard 5,
    ¬ (∀ a ∈ T, ∀ b ∈ T, a ≠ b → dot a b = -1) := by
  decide +kernel

/-- a ±1 vector of dimension 5 with entry sum -1 is one of the ten -/
theorem mem_five_of_sum (u : Fin 5 → ℤ) (hu : IsSign u) (hs : ∑ k, u k = -1) : u ∈ five := by
  have key : ∀ b : Fin 5 → Bool, (∑ k, (if b k then (-1 : ℤ) else 1)) = -1 →
      (fun k => if b k then (-1 : ℤ) else 1) ∈ five := by decide +kernel
  have hu' : u = fun k => if decide (u k = -1) then (-1 : ℤ) else 1 := by
    funext k; rcases hu k with h | h <;> simp [h]
  rw [hu'] at hs ⊢; exact key _ hs

/-- THE 5D IMPOSSIBILITY: no six ±1 vectors in dimension 5 have pairwise dot product -1 -/
theorem no_simplex_dim5 (v : Fin 6 → Fin 5 → ℤ) (hv : ∀ i, IsSign (v i)) :
    ¬ ∀ i j, i ≠ j → dot (v i) (v j) = -1 := by
  intro h
  set w : Fin 6 → Fin 5 → ℤ := fun i => v i * v 0 with hw
  have hwd : ∀ i j, dot (w i) (w j) = dot (v i) (v j) := fun i j => flip_dot _ _ _ (hv 0)
  have hsign : ∀ i, IsSign (w i) := by
    intro i k; simp only [hw, Pi.mul_apply]
    rcases hv i k with a | a <;> rcases hv 0 k with b | b <;> simp [a, b]
  have hw0 : w 0 = fun _ => 1 := by
    funext k; simp only [hw, Pi.mul_apply]; rcases hv 0 k with b | b <;> simp [b]
  have hmem : ∀ i : Fin 5, w i.succ ∈ five := by
    intro i
    refine mem_five_of_sum _ (hsign _) ?_
    have := hwd 0 i.succ
    rw [h 0 i.succ (Fin.succ_ne_zero i).symm, hw0] at this
    simpa [dot] using this
  have hinj : Function.Injective fun i : Fin 5 => w i.succ := by
    intro i j hij
    by_contra hne
    have h1 := hwd i.succ j.succ
    rw [h _ _ (fun e => hne (Fin.succ_injective _ e))] at h1
    simp only at hij; rw [hij] at h1
    have h2 : dot (w j.succ) (w j.succ) = 5 := by
      unfold dot; rw [show (5 : ℤ) = ∑ _k : Fin 5, (1 : ℤ) by simp]
      refine Finset.sum_congr rfl fun k _ => ?_
      rcases hsign j.succ k with c | c <;> simp [c]
    omega
  refine no_simplex_five' (Finset.univ.image fun i : Fin 5 => w i.succ) ?_ ?_
  · rw [Finset.mem_powersetCard]
    refine ⟨?_, ?_⟩
    · intro x hx; rw [Finset.mem_image] at hx; obtain ⟨i, -, rfl⟩ := hx
      exact List.mem_toFinset.2 (hmem i)
    · rw [Finset.card_image_of_injective _ hinj]; simp
  · intro a ha b hb hab
    rw [Finset.mem_image] at ha hb; obtain ⟨i, -, rfl⟩ := ha; obtain ⟨j, -, rfl⟩ := hb
    have hij : i ≠ j := fun e => hab (by rw [e])
    rw [hwd]; exact h _ _ (fun e => hij (Fin.succ_injective _ e))

def simplex3 : Fin 4 → Fin 3 → ℤ := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1], ![-1, -1, 1]]

theorem simplex_three : ∀ i j : Fin 4, i ≠ j → dot (simplex3 i) (simplex3 j) = -1 := by decide +kernel

/-- parity of the number of set bits of m below 2^3 -/
def bitPar (m : ℕ) : Bool := ((List.range 3).countP fun i => m.testBit i) % 2 == 1

/-- the Sylvester Hadamard matrix of order 8, its all-ones first column dropped: 8 vectors in dimension 7 -/
def simplex7 : Fin 8 → Fin 7 → ℤ := fun r c => if bitPar (r.val &&& (c.val + 1)) then -1 else 1

theorem simplex_seven : ∀ i j : Fin 8, i ≠ j → dot (simplex7 i) (simplex7 j) = -1 := by decide +kernel

end DictoDiamond
