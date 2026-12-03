module

public import Mathlib
public import DictoStacking.ContactCount
public import DictoStacking.FaceWord

@[expose] public section

/-!
# Two-sided words: every bi-infinite stacking (paper #127)

The words of the other modules are one-sided (`w : ℕ → Bool`; the planes `s = 4n`, `n ≤ 0`, are c). Here a word is two-sided,
`w : ℤ → Bool` (`true` = h), one letter for every plane `s = x - y - z = 4m`, `m ∈ ℤ`, with axes `M : ℤ → P`. The layer between
the planes `s = 0` and `s = 4` (slab 1) stays where it is; at every h plane the layers above are turned by 60° about the line
through `M m` along `(1, -1, -1)` and the layers below by the inverse turn (`G2`, `G2_succ`: the same rule as `gZ_succ`, now at
every plane). So, for example, the bi-infinite Fibonacci word is a word here.

* `G2_extends`: a two-sided word that is c at every plane `m ≤ 0` gives the one-sided word's motions (the definitions agree).
* `word_tiling2` (Theorem 2 (a)): for every two-sided word and every choice of axes the moved pieces cover space, their open
  pieces do not overlap, and each is moved by a motion keeping squared distances.
* `window`, `window_copy` (the window lemma): for every `K`, everything above the plane `s = -4K` (the slabs `m ≥ 1 - K`) is one
  rigid copy (`Psi`: a motion keeping squared distances, lowering `s` by `4K`) of the part above `s = 0` of the tiling of the
  one-sided word `uK w K` (`n ↦ w (n - K)`) with axes `MK M K`, piece by piece (`t ↦ t + VK K`, `VK K = (0, -2K, -2K)`), letter by
  letter (plane `m` ↦ plane `m + K`); the axes stay crossing bonds (`axesOK_K`).
* Theorem 2 (b), (c) (`four_bonds2`, `hexagons2`, `corners2`, `letters_across2`, `letters_inside2`), Proposition 3 (`prop3_h2`,
  `prop3_c2`) and Proposition 4 (`ten_neighbours2`, `prop4_b2`, `prop4_c_local2`, `prop4_c_own_h2`, `prop4_c_own_c2`,
  `prop4_c_regular2`) for every two-sided word whose axes are diamond bonds crossing their planes (`axesOK2`): each statement
  speaks of a few layers around one place, so it is read in the window `K = Kof j` (`j` the layer there), where it is the
  one-sided theorem.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH)

/-! ## The motions of a two-sided word -/

/-- The motions of the slabs above slab 1: `gUp n` (slab `n + 1`) is the product of the turns at the h planes `1, …, n`. -/
noncomputable def gUp (w : ℤ → Bool) (M : ℤ → P) : ℕ → P ≃ P
  | 0 => Equiv.refl P
  | n + 1 => if w ((n : ℤ) + 1) then (turnEquiv (M ((n : ℤ) + 1))).trans (gUp w M n) else gUp w M n

/-- The motions of the slabs below slab 1: `gDn n` (slab `1 - n`) is the product of the inverse turns at the h planes
`0, -1, …, 1 - n`. -/
noncomputable def gDn (w : ℤ → Bool) (M : ℤ → P) : ℕ → P ≃ P
  | 0 => Equiv.refl P
  | n + 1 => if w (-(n : ℤ)) then (turnEquiv (M (-(n : ℤ)))).symm.trans (gDn w M n) else gDn w M n

/-- The motion of slab `m` (between the planes `s = 4(m - 1)` and `s = 4m`) for the two-sided word `w` with axes `M`. -/
noncomputable def G2 (w : ℤ → Bool) (M : ℤ → P) (m : ℤ) : P ≃ P :=
  if 1 ≤ m then gUp w M (m - 1).toNat else gDn w M (1 - m).toNat

theorem G2_le (w : ℤ → Bool) (M : ℤ → P) (m : ℤ) (h : m ≤ 1) : G2 w M m = gDn w M (1 - m).toNat := by
  unfold G2
  by_cases h1 : 1 ≤ m
  · have e : m = 1 := le_antisymm h h1
    subst e
    simp [gUp, gDn]
  · rw [if_neg h1]

/-- **The rule at every plane.** Across the plane `s = 4m` the motion changes by the turn about `M m` exactly when the letter is
h, for every `m ∈ ℤ` (as `gZ_succ` for one-sided words at `m ≥ 1`). -/
theorem G2_succ (w : ℤ → Bool) (M : ℤ → P) (m : ℤ) :
    G2 w M (m + 1) = if w m = true then (turnEquiv (M m)).trans (G2 w M m) else G2 w M m := by
  by_cases hm : 1 ≤ m
  · have e1 : (m + 1 - 1).toNat = (m - 1).toNat + 1 := by omega
    have e2 : (((m - 1).toNat : ℕ) : ℤ) + 1 = m := by omega
    unfold G2
    rw [if_pos (by omega : (1 : ℤ) ≤ m + 1), if_pos hm, e1]
    simp only [gUp]
    rw [e2]
  · rw [G2_le w M (m + 1) (by omega), G2_le w M m (by omega)]
    have e2 : (1 - m).toNat = (1 - (m + 1)).toNat + 1 := by omega
    have e3 : -(((1 - (m + 1)).toNat : ℕ) : ℤ) = m := by omega
    rw [e2]
    simp only [gDn]
    rw [e3]
    by_cases hw : w m = true
    · rw [if_pos hw, if_pos hw]
      exact Equiv.ext fun p => by simp only [Equiv.trans_apply, Equiv.symm_apply_apply]
    · rw [if_neg hw, if_neg hw]

theorem f2_turnInv (M p : P) : f2 ((turnEquiv M).symm p) = f2 p := by
  have h := f2_turn M ((turnEquiv M).symm p)
  have e : turn M ((turnEquiv M).symm p) = p := (turnEquiv M).apply_symm_apply p
  rw [e] at h; exact h.symm

theorem sq_turnInv (M p q : P) : sq ((turnEquiv M).symm p - (turnEquiv M).symm q) = sq (p - q) := by
  have h := sq_turn M ((turnEquiv M).symm p) ((turnEquiv M).symm q)
  have e1 : turn M ((turnEquiv M).symm p) = p := (turnEquiv M).apply_symm_apply p
  have e2 : turn M ((turnEquiv M).symm q) = q := (turnEquiv M).apply_symm_apply q
  rw [e1, e2] at h; exact h.symm

theorem f2_gUp (w : ℤ → Bool) (M : ℤ → P) (n : ℕ) (p : P) : f2 (gUp w M n p) = f2 p := by
  induction n generalizing p with
  | zero => rfl
  | succ n ih =>
    simp only [gUp]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact f2_turn _ _
    · exact ih p

theorem f2_gDn (w : ℤ → Bool) (M : ℤ → P) (n : ℕ) (p : P) : f2 (gDn w M n p) = f2 p := by
  induction n generalizing p with
  | zero => rfl
  | succ n ih =>
    simp only [gDn]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact f2_turnInv _ _
    · exact ih p

theorem sq_gUp (w : ℤ → Bool) (M : ℤ → P) (n : ℕ) (p q : P) : sq (gUp w M n p - gUp w M n q) = sq (p - q) := by
  induction n generalizing p q with
  | zero => rfl
  | succ n ih =>
    simp only [gUp]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact sq_turn _ _ _
    · exact ih p q

theorem sq_gDn (w : ℤ → Bool) (M : ℤ → P) (n : ℕ) (p q : P) : sq (gDn w M n p - gDn w M n q) = sq (p - q) := by
  induction n generalizing p q with
  | zero => rfl
  | succ n ih =>
    simp only [gDn]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact sq_turnInv _ _ _
    · exact ih p q

/-- The motions keep the layer coordinate `s`. -/
theorem f2_G2 (w : ℤ → Bool) (M : ℤ → P) (m : ℤ) (p : P) : f2 (G2 w M m p) = f2 p := by
  unfold G2
  by_cases h : 1 ≤ m
  · rw [if_pos h]; exact f2_gUp w M _ p
  · rw [if_neg h]; exact f2_gDn w M _ p

/-- The motions keep squared distances. -/
theorem sq_G2 (w : ℤ → Bool) (M : ℤ → P) (m : ℤ) (p q : P) : sq (G2 w M m p - G2 w M m q) = sq (p - q) := by
  unfold G2
  by_cases h : 1 ≤ m
  · rw [if_pos h]; exact sq_gUp w M _ p q
  · rw [if_neg h]; exact sq_gDn w M _ p q

/-! ## Theorem 2 (a) for two-sided words -/

/-- **Theorem 2 (a), two-sided words.** For every two-sided word in c and h and every choice of axes, the moved pieces cover
space, their open pieces do not overlap, and each is moved by a motion keeping squared distances. -/
theorem word_tiling2 (w : ℤ → Bool) (M : ℤ → P) :
    (∀ p : P, ∃ t ∈ fcc, shift ((G2 w M (idx t)).symm p) t ∈ H0 ∨ shift ((G2 w M (idx t)).symm p) t ∈ HI0) ∧
    (∀ (p : P) (t s : ℤ × ℤ × ℤ), t ∈ fcc → s ∈ fcc →
      (shift ((G2 w M (idx t)).symm p) t ∈ H0o → shift ((G2 w M (idx s)).symm p) s ∈ H0o → t = s) ∧
      (shift ((G2 w M (idx t)).symm p) t ∈ HI0o → shift ((G2 w M (idx s)).symm p) s ∈ HI0o → t = s) ∧
      ¬ (shift ((G2 w M (idx t)).symm p) t ∈ H0o ∧ shift ((G2 w M (idx s)).symm p) s ∈ HI0o)) ∧
    (∀ (m : ℤ) (p q : P), sq (G2 w M m p - G2 w M m q) = sq (p - q)) := by
  have hg : ∀ m p, f2 (G2 w M m p) = f2 p := fun m p => f2_G2 w M m p
  exact ⟨turned_cover (G2 w M) hg, fun p t s ht hs => turned_disjoint (G2 w M) hg p ht hs, fun m p q => sq_G2 w M m p q⟩

/-! ## One-sided words are two-sided words -/

/-- The one-sided word read from plane `-K` on: `uK w K n = w (n - K)`. -/
def uK (w : ℤ → Bool) (K : ℕ) (n : ℕ) : Bool := w ((n : ℤ) - K)

/-- The shift by `K` planes up: `(0, -2K, -2K)` (a lattice vector, `s = 4K`), and the same point in space. -/
def VK (K : ℕ) : ℤ × ℤ × ℤ := (0, -2 * (K : ℤ), -2 * (K : ℤ))
noncomputable def vK (K : ℕ) : P := (0, -2 * (K : ℝ), -2 * (K : ℝ))

/-- The axes of `uK w K`: `M (n - K)` moved up by `K` planes. -/
noncomputable def MK (M : ℤ → P) (K : ℕ) (n : ℕ) : P := M ((n : ℤ) - K) + vK K

theorem vK_zero : vK 0 = 0 := by
  ext <;> simp [vK]

theorem gUp_eq (w : ℤ → Bool) (M : ℤ → P) (n : ℕ) : gUp w M n = gw (uK w 0) (MK M 0) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [gUp, gw, uK, MK, vK_zero, add_zero, Nat.cast_zero, sub_zero, Nat.cast_add, Nat.cast_one, ih]

theorem gDn_c (w : ℤ → Bool) (M : ℤ → P) (hc : ∀ n : ℤ, n ≤ 0 → w n = false) (n : ℕ) : gDn w M n = Equiv.refl P := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [gDn]
    rw [hc (-(n : ℤ)) (by omega), if_neg Bool.false_ne_true, ih]

/-- **The definitions agree.** A two-sided word that is c at every plane `m ≤ 0` has the motions of the one-sided word
`n ↦ w n` (axes `n ↦ M n`), in every slab. -/
theorem G2_extends (w : ℤ → Bool) (M : ℤ → P) (hc : ∀ n : ℤ, n ≤ 0 → w n = false) (m : ℤ) :
    G2 w M m = gZ (uK w 0) (MK M 0) m := by
  unfold G2 gZ
  by_cases h : 1 ≤ m
  · rw [if_pos h, gUp_eq]
  · rw [if_neg h, gDn_c w M hc, show (m - 1).toNat = 0 by omega] <;> rfl

/-! ## The window lemma -/

/-- The rigid motion carrying the part above `s = 0` of the tiling of `uK w K` to the part above `s = -4K` of the tiling of `w`. -/
noncomputable def Psi (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (y : P) : P := G2 w M (1 - K) (y - vK K)

theorem turnEquiv_shift (M0 p v : P) : (turnEquiv (M0 + v)) (p + v) = (turnEquiv M0) p + v := by
  show turn (M0 + v) (p + v) = turn M0 p + v
  unfold turn
  rw [add_sub_add_right_eq_sub]; abel

theorem letter_uK_eq (w : ℤ → Bool) (K : ℕ) (a n : ℤ) (ha : a = n + K) (h : 1 ≤ a) : letter (uK w K) a = w n := by
  unfold letter uK
  rw [decide_eq_true h, Bool.true_and]
  congr 1; omega

theorem window_nat (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (n : ℕ) (p : P) :
    G2 w M (1 - K + n) p = Psi w M K (gZ (uK w K) (MK M K) (1 + n) (p + vK K)) := by
  induction n generalizing p with
  | zero =>
    simp only [Nat.cast_zero, add_zero]
    have h1 : gZ (uK w K) (MK M K) 1 = Equiv.refl P := by unfold gZ; simp [gw]
    rw [h1, Equiv.refl_apply]
    simp only [Psi, add_sub_cancel_right]
  | succ n ih =>
    rw [show 1 - (K : ℤ) + ((n + 1 : ℕ) : ℤ) = (1 - K + n) + 1 by push_cast; ring,
      show 1 + ((n + 1 : ℕ) : ℤ) = (1 + n) + 1 by push_cast; ring, G2_succ, gZ_succ]
    have hl : letter (uK w K) (1 + (n : ℤ)) = w (1 - K + n) := letter_uK_eq w K _ _ (by ring) (by omega)
    have hMK : MK M K (1 + (n : ℤ)).toNat = M (1 - K + n) + vK K := by
      unfold MK; rw [show (((1 + (n : ℤ)).toNat : ℕ) : ℤ) - K = 1 - K + n by omega]
    rw [hl]
    by_cases hw : w (1 - K + n) = true
    · rw [if_pos hw, if_pos hw]
      simp only [Equiv.trans_apply]
      rw [hMK, turnEquiv_shift, ih]
    · rw [if_neg hw, if_neg hw]
      exact ih p

/-- **The window lemma (motions).** For `m ≥ 1 - K` the motion of slab `m` of the two-sided word is `Psi` after the motion of
slab `m + K` of the one-sided word `uK w K`, the point first moved up by `K` planes. -/
theorem window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (m : ℤ) (hm : 1 - (K : ℤ) ≤ m) (p : P) :
    G2 w M m p = Psi w M K (gZ (uK w K) (MK M K) (m + K) (p + vK K)) := by
  obtain ⟨n, rfl⟩ : ∃ n : ℕ, m = 1 - K + n := ⟨(m - (1 - K)).toNat, by omega⟩
  rw [window_nat, show 1 - (K : ℤ) + n + K = 1 + n by ring]

theorem Psi_inj (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) : Function.Injective (Psi w M K) := by
  intro a b h
  unfold Psi at h
  exact sub_left_injective ((G2 w M (1 - K)).injective h)

theorem sq_Psi (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (a b : P) : sq (Psi w M K a - Psi w M K b) = sq (a - b) := by
  unfold Psi; rw [sq_G2, sub_sub_sub_cancel_right]

theorem f2_Psi (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (y : P) : f2 (Psi w M K y) = f2 y - 4 * (K : ℝ) := by
  unfold Psi; rw [f2_G2]
  obtain ⟨a, b, c⟩ := y
  simp only [f2, vK, Prod.mk_sub_mk]; ring

theorem touches_Psi (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (A B : Set P) :
    touches (Psi w M K '' A) (Psi w M K '' B) ↔ touches A B :=
  touches_image _ (Psi_inj w M K) 1 one_ne_zero (fun x y => by rw [sq_Psi, one_mul]) A B

theorem VK_fcc {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (K : ℕ) : t + VK K ∈ fcc := by
  obtain ⟨t1, t2, t3⟩ := t
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
  simp only at hx hy hz hk
  simp only [fcc, Set.mem_setOf_eq, VK, Prod.mk_add_mk]
  exact ⟨⟨x, by omega⟩, ⟨y - K, by omega⟩, ⟨z - K, by omega⟩, ⟨k - K, by omega⟩⟩

theorem VK_fcc_sub {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (K : ℕ) : t - VK K ∈ fcc := by
  obtain ⟨t1, t2, t3⟩ := t
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
  simp only at hx hy hz hk
  simp only [fcc, Set.mem_setOf_eq, VK, Prod.mk_sub_mk]
  exact ⟨⟨x, by omega⟩, ⟨y + K, by omega⟩, ⟨z + K, by omega⟩, ⟨k + K, by omega⟩⟩

theorem idx_VK (t : ℤ × ℤ × ℤ) (K : ℕ) : idx (t + VK K) = idx t + K := by
  obtain ⟨t1, t2, t3⟩ := t
  simp only [idx, VK, Prod.mk_add_mk]; omega

theorem idx_VK_sub (t : ℤ × ℤ × ℤ) (K : ℕ) : idx (t - VK K) = idx t - K := by
  obtain ⟨t1, t2, t3⟩ := t
  simp only [idx, VK, Prod.mk_sub_mk]; omega

theorem unscale_VK (t : ℤ × ℤ × ℤ) (κ : Bool) (o : Z3) (K : ℕ) :
    unscale (bZ (t + VK K) κ + o) = unscale (bZ t κ + o) + vK K := by
  obtain ⟨t1, t2, t3⟩ := t; obtain ⟨o1, o2, o3⟩ := o
  simp only [unscale, bZ, VK, vK, Prod.mk_add_mk, Prod.mk.injEq]
  push_cast
  refine ⟨by ring, by ring, by ring⟩

theorem shift_VK (q : P) (t : ℤ × ℤ × ℤ) (K : ℕ) : shift (q + vK K) (t + VK K) = shift q t := by
  obtain ⟨q1, q2, q3⟩ := q; obtain ⟨t1, t2, t3⟩ := t
  simp only [shift, vK, VK, Prod.mk_add_mk, Prod.mk.injEq]
  push_cast
  refine ⟨by ring, by ring, by ring⟩

/-- The axes of `uK w K` are crossing bonds when those of `w` are. -/
def axesOK2 (w : ℤ → Bool) (M : ℤ → P) : Prop :=
  ∀ n : ℤ, w n = true → ∃ p : Z3, isH p ∧ sv p = 24 * n - 9 ∧ M n = unscale (p + (3, -3, -3))

theorem axesOK_K (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (K : ℕ) : axesOK (uK w K) (MK M K) := by
  intro n _ hn
  obtain ⟨p, hp, hs, hMp⟩ := hM ((n : ℤ) - K) hn
  obtain ⟨a, b, c⟩ := p
  refine ⟨(a, b, c) + (0, -12 * (K : ℤ), -12 * (K : ℤ)), ?_, ?_, ?_⟩
  · simp only [isH, Prod.mk_add_mk] at hp ⊢; omega
  · simp only [sv, Prod.mk_add_mk] at hs ⊢; omega
  · unfold MK; rw [hMp]
    simp only [unscale, vK, Prod.mk_add_mk, Prod.mk.injEq]
    push_cast
    refine ⟨by ring, by ring, by ring⟩

/-! ## The pieces of a two-sided word -/

/-- The point at offset `o / 6` from the core centre of the piece `(t, κ)`, moved with its layer. -/
noncomputable def ptw2 (w : ℤ → Bool) (M : ℤ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) (o : Z3) : P :=
  G2 w M (idx t) (unscale (bZ t κ + o))

/-- The core centres. -/
noncomputable def cores2 (w : ℤ → Bool) (M : ℤ → P) : Set P := {x | ∃ t ∈ fcc, ∃ κ : Bool, x = ptw2 w M t κ 0}

noncomputable def verts2 (w : ℤ → Bool) (M : ℤ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) : List P := (offV κ).map (ptw2 w M t κ)

/-- The piece at the lattice vector `t`, moved with its layer. -/
noncomputable def pieceSet2 (w : ℤ → Bool) (M : ℤ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) : Set P :=
  {p | shift ((G2 w M (idx t)).symm p) t ∈ (if κ then HI0 else H0)}

/-- The points of the piece `(t, κ)` in the plane `x - y - z = 4m`. -/
noncomputable def faceIn2 (w : ℤ → Bool) (M : ℤ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) (m : ℤ) : Set P :=
  {p | p ∈ pieceSet2 w M t κ ∧ f2 p = 4 * m}

theorem ptw2_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (t : ℤ × ℤ × ℤ) (h : 1 - (K : ℤ) ≤ idx t) (κ : Bool) (o : Z3) :
    ptw2 w M t κ o = Psi w M K (ptw (uK w K) (MK M K) (t + VK K) κ o) := by
  unfold ptw2 ptw
  rw [window w M K (idx t) h, idx_VK, unscale_VK]

theorem verts2_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (t : ℤ × ℤ × ℤ) (h : 1 - (K : ℤ) ≤ idx t) (κ : Bool) :
    verts2 w M t κ = (verts (uK w K) (MK M K) (t + VK K) κ).map (Psi w M K) := by
  unfold verts2 verts
  rw [List.map_map]
  apply List.map_congr_left
  intro o _
  exact ptw2_window w M K t h κ o

theorem pieceSet2_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (t : ℤ × ℤ × ℤ) (h : 1 - (K : ℤ) ≤ idx t) (κ : Bool) :
    pieceSet2 w M t κ = Psi w M K '' pieceSet (uK w K) (MK M K) (t + VK K) κ := by
  ext p
  simp only [pieceSet2, pieceSet, Set.mem_setOf_eq, Set.mem_image]
  rw [idx_VK]
  constructor
  · intro hp
    refine ⟨gZ (uK w K) (MK M K) (idx t + K) ((G2 w M (idx t)).symm p + vK K), ?_, ?_⟩
    · rw [Equiv.symm_apply_apply, shift_VK]; exact hp
    · rw [← window w M K (idx t) h, Equiv.apply_symm_apply]
  · rintro ⟨p', hp', rfl⟩
    have e : (G2 w M (idx t)).symm (Psi w M K p') = (gZ (uK w K) (MK M K) (idx t + K)).symm p' - vK K := by
      rw [Equiv.symm_apply_eq, window w M K (idx t) h, sub_add_cancel, Equiv.apply_symm_apply]
    rw [e]
    have h2 := shift_VK ((gZ (uK w K) (MK M K) (idx t + K)).symm p' - vK K) t K
    rw [sub_add_cancel] at h2
    rw [← h2]; exact hp'

theorem faceIn2_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (t : ℤ × ℤ × ℤ) (h : 1 - (K : ℤ) ≤ idx t) (κ : Bool) (m : ℤ) :
    faceIn2 w M t κ m = Psi w M K '' faceIn (uK w K) (MK M K) (t + VK K) κ (m + K) := by
  ext p
  simp only [faceIn2, faceIn, Set.mem_setOf_eq, Set.mem_image, pieceSet2_window w M K t h]
  constructor
  · rintro ⟨⟨p', hp', rfl⟩, hf⟩
    refine ⟨p', ⟨hp', ?_⟩, rfl⟩
    rw [f2_Psi] at hf; push_cast; linarith
  · rintro ⟨p', ⟨hp', hf⟩, rfl⟩
    refine ⟨⟨p', hp', rfl⟩, ?_⟩
    rw [f2_Psi, hf]; push_cast; ring

/-- **The window lemma.** For every `K`: `Psi` keeps squared distances and lowers `s` by `4K`; every piece of the two-sided word
in a slab `m ≥ 1 - K` is the `Psi` image of the piece `t + VK K` (slab `m + K`) of the one-sided word `uK w K`, whose axes are
crossing bonds when those of `w` are; and the letter of every plane `m ≥ 1 - K` is the letter of the plane `m + K` there. So
any finite range of planes of a two-sided word (take `K` large) is a rigid copy of the same range of a one-sided word, letters
preserved. -/
theorem window_copy (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) :
    (∀ a b : P, sq (Psi w M K a - Psi w M K b) = sq (a - b)) ∧
    (∀ y : P, f2 (Psi w M K y) = f2 y - 4 * (K : ℝ)) ∧
    (axesOK2 w M → axesOK (uK w K) (MK M K)) ∧
    (∀ t : ℤ × ℤ × ℤ, 1 - (K : ℤ) ≤ idx t → ∀ κ : Bool,
      (t ∈ fcc → t + VK K ∈ fcc) ∧ idx (t + VK K) = idx t + K ∧
      pieceSet2 w M t κ = Psi w M K '' pieceSet (uK w K) (MK M K) (t + VK K) κ) ∧
    (∀ m : ℤ, 1 - (K : ℤ) ≤ m → letter (uK w K) (m + K) = w m) :=
  ⟨sq_Psi w M K, f2_Psi w M K, fun hM => axesOK_K w M hM K,
    fun t h κ => ⟨fun ht => VK_fcc ht K, idx_VK t K, pieceSet2_window w M K t h κ⟩,
    fun m h => letter_uK_eq w K (m + K) m rfl (by omega)⟩

/-! ## Reading a statement in a window -/

/-- The window used around layer `j`: `K = Kof j ≥ 5 - j`, so the slabs `≥ j - 4` are inside and plane `j` is read at `j + K ≥ 5`. -/
def Kof (j : ℤ) : ℕ := (5 - j).toNat

theorem Kof_ge (j : ℤ) : 5 - j ≤ (Kof j : ℤ) := by unfold Kof; omega

theorem Kof_geR (j : ℤ) : (5 : ℝ) - j ≤ (Kof j : ℝ) := by
  have h := Kof_ge j
  have h' : ((5 - j : ℤ) : ℝ) ≤ ((Kof j : ℤ) : ℝ) := Int.cast_le.mpr h
  push_cast at h'; exact h'

theorem f2_ptw2 (w : ℤ → Bool) (M : ℤ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) (o : Z3) :
    f2 (ptw2 w M t κ o) = ((24 * idx t - bk κ + sv o : ℤ) : ℝ) / 6 := by
  unfold ptw2; rw [f2_G2, ← sv_bZ t κ ht, ← sv_add]
  generalize bZ t κ + o = q
  obtain ⟨a, b, c⟩ := q
  simp only [f2, unscale, sv]; push_cast; ring

theorem f2_core2 (w : ℤ → Bool) (M : ℤ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) :
    f2 (ptw2 w M t κ 0) = ((24 * idx t - bk κ : ℤ) : ℝ) / 6 := by
  rw [f2_ptw2 w M ht, sv_zero, add_zero]

theorem f2_core1 (w : ℕ → Bool) (M : ℕ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) :
    f2 (ptw w M t κ 0) = ((24 * idx t - bk κ : ℤ) : ℝ) / 6 := by
  rw [f2_ptw w M ht, sv_zero, add_zero]

/-- Two points at bond distance: their `6 s` differ by at most 18. -/
theorem near_bond {a b : ℤ} {x y : P} (hx : f2 x = (a : ℝ) / 6) (hy : f2 y = (b : ℝ) / 6) (h : sq (y - x) = 3) :
    b - a ≤ 18 ∧ a - b ≤ 18 := by
  obtain ⟨h1, h2⟩ := sdist x y h
  rw [hx, hy] at h1 h2
  constructor
  · have : ((b - a : ℤ) : ℝ) ≤ ((18 : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  · have : ((a - b : ℤ) : ℝ) ≤ ((18 : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this

theorem eq_int {a b : ℤ} {x y : P} (hx : f2 x = (a : ℝ) / 6) (hy : f2 y = (b : ℝ) / 6) (h : x = y) : a = b := by
  rw [h, hy] at hx
  have : (a : ℝ) = b := by linarith
  exact_mod_cast this

/-- A core of the two-sided word above `s = -4K` is the `Psi` image of a core of `uK w K`. -/
theorem core_win (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) {x : P} (hx : x ∈ cores2 w M) (hf : -4 * (K : ℝ) < f2 x) :
    ∃ x' ∈ cores (uK w K) (MK M K), x = Psi w M K x' := by
  obtain ⟨t, ht, κ, rfl⟩ := hx
  have hb := bk_cases κ
  rw [f2_core2 w M ht κ] at hf
  have h2 : -24 * (K : ℤ) < 24 * idx t - bk κ := by
    have : ((-24 * (K : ℤ) : ℤ) : ℝ) < ((24 * idx t - bk κ : ℤ) : ℝ) := by
      push_cast at hf ⊢; linarith
    exact_mod_cast this
  have h1 : 1 - (K : ℤ) ≤ idx t := by omega
  exact ⟨_, ⟨t + VK K, VK_fcc ht K, κ, rfl⟩, ptw2_window w M K t h1 κ 0⟩

/-! ## Theorem 2 (b), (c) for two-sided words -/

/-- **Four bonds, two-sided words.** -/
theorem four_bonds2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) {x : P} (hx : x ∈ cores2 w M) :
    ∃ L : List P, L.length = 4 ∧ L.Nodup ∧ ∀ y, (y ∈ cores2 w M ∧ sq (y - x) = 3) ↔ y ∈ L := by
  obtain ⟨t, ht, κ, rfl⟩ := hx
  have hK := Kof_ge (idx t)
  set K := Kof (idx t) with hKdef
  have hi := idx_VK t K
  have hb1 := bk_cases κ
  have hx' : ptw (uK w K) (MK M K) (t + VK K) κ 0 ∈ cores (uK w K) (MK M K) := ⟨t + VK K, VK_fcc ht K, κ, rfl⟩
  obtain ⟨L, hl, hnd, hL⟩ := four_bonds (uK w K) (MK M K) (axesOK_K w M hM K) hx'
  refine ⟨L.map (Psi w M K), by rw [List.length_map, hl], hnd.map (Psi_inj w M K), fun y => ?_⟩
  constructor
  · rintro ⟨⟨t', ht', κ', rfl⟩, hsq⟩
    obtain ⟨hn1, hn2⟩ := near_bond (f2_core2 w M ht κ) (f2_core2 w M ht' κ') hsq
    have hb2 := bk_cases κ'
    rw [ptw2_window w M K t (by omega) κ 0, ptw2_window w M K t' (by omega) κ' 0, sq_Psi] at hsq
    rw [ptw2_window w M K t' (by omega) κ' 0]
    exact List.mem_map.mpr ⟨ptw (uK w K) (MK M K) (t' + VK K) κ' 0, (hL _).mp ⟨⟨t' + VK K, VK_fcc ht' K, κ', rfl⟩, hsq⟩, rfl⟩
  · intro hy
    obtain ⟨y', hy', rfl⟩ := List.mem_map.mp hy
    obtain ⟨⟨t', ht', κ', rfl⟩, hsq⟩ := (hL y').mpr hy'
    obtain ⟨hn1, hn2⟩ := near_bond (f2_core1 (uK w K) (MK M K) (VK_fcc ht K) κ) (f2_core1 (uK w K) (MK M K) ht' κ') hsq
    have hb2 := bk_cases κ'
    have hi' := idx_VK_sub t' K
    refine ⟨⟨t' - VK K, VK_fcc_sub ht' K, κ', ?_⟩, ?_⟩
    · rw [ptw2_window w M K (t' - VK K) (by omega) κ' 0, sub_add_cancel]
    · rw [ptw2_window w M K t (by omega) κ 0, sq_Psi]; exact hsq

theorem dot_sq (a b c : P) : dotR (a - c) (b - c) = (sq (a - c) + sq (b - c) - sq (a - b)) / 2 := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; obtain ⟨c1, c2, c3⟩ := c
  simp only [dotR, sq, Prod.mk_sub_mk]; ring

theorem dot_iso (Ψ : P → P) (hΨ : ∀ a b, sq (Ψ a - Ψ b) = sq (a - b)) (a b c : P) :
    dotR (Ψ a - Ψ c) (Ψ b - Ψ c) = dotR (a - c) (b - c) := by
  rw [dot_sq, dot_sq, hΨ, hΨ, hΨ]

theorem facingR_map (Ψ : P → P) (hΨ : ∀ a b, sq (Ψ a - Ψ b) = sq (a - b)) (L : List P) (x y : P) :
    facingR (L.map Ψ) (Ψ x) (Ψ y) = (facingR L x y).map Ψ := by
  unfold facingR
  rw [List.filter_map]
  congr 1
  apply List.filter_congr
  intro p _
  simp only [Function.comp_apply]
  rw [decide_eq_decide]
  simp only [List.forall_mem_map, dot_iso Ψ hΨ]

/-- **Whole shared hexagons, two-sided words.** -/
theorem hexagons2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) {t t' : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (ht' : t' ∈ fcc)
    (κ κ' : Bool) (hb : sq (ptw2 w M t' κ' 0 - ptw2 w M t κ 0) = 3) :
    (facingR (verts2 w M t κ) (ptw2 w M t κ 0) (ptw2 w M t' κ' 0)).length = 6 ∧
    (facingR (verts2 w M t κ) (ptw2 w M t κ 0) (ptw2 w M t' κ' 0)).Perm
      (facingR (verts2 w M t' κ') (ptw2 w M t' κ' 0) (ptw2 w M t κ 0)) := by
  obtain ⟨hn1, hn2⟩ := near_bond (f2_core2 w M ht κ) (f2_core2 w M ht' κ') hb
  have hb1 := bk_cases κ; have hb2 := bk_cases κ'
  have hK := Kof_ge (idx t)
  set K := Kof (idx t)
  have w1 : 1 - (K : ℤ) ≤ idx t := by omega
  have w2 : 1 - (K : ℤ) ≤ idx t' := by omega
  rw [verts2_window w M K t w1, verts2_window w M K t' w2, ptw2_window w M K t w1 κ 0, ptw2_window w M K t' w2 κ' 0,
    facingR_map _ (sq_Psi w M K), facingR_map _ (sq_Psi w M K)]
  rw [ptw2_window w M K t w1 κ 0, ptw2_window w M K t' w2 κ' 0, sq_Psi] at hb
  obtain ⟨h1, h2⟩ := hexagons (uK w K) (MK M K) (axesOK_K w M hM K) (VK_fcc ht K) (VK_fcc ht' K) κ κ' hb
  exact ⟨by rw [List.length_map]; exact h1, h2.map _⟩

/-- **Corners in pairs, two-sided words.** -/
theorem corners2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) {o : Z3}
    (ho : o ∈ offS κ) :
    ∃ t' ∈ fcc, ∃ κ' : Bool, (t', κ') ≠ (t, κ) ∧ (∃ o' ∈ offS κ', ptw2 w M t' κ' o' = ptw2 w M t κ o) ∧
      ∀ t'' ∈ fcc, ∀ κ'' : Bool, ∀ o'' ∈ offS κ'', ptw2 w M t'' κ'' o'' = ptw2 w M t κ o →
        (t'', κ'') = (t, κ) ∨ (t'', κ'') = (t', κ') := by
  have hK := Kof_ge (idx t)
  set K := Kof (idx t)
  have w0 : 1 - (K : ℤ) ≤ idx t := by omega
  have hi := idx_VK t K
  obtain ⟨t1, ht1, κ1, hne, ⟨o1, ho1, he1⟩, huniq⟩ :=
    corners (uK w K) (MK M K) (axesOK_K w M hM K) (VK_fcc ht K) κ ho
  have hs := offS_bound κ o ho; have hs1 := offS_bound κ1 o1 ho1
  have hb := bk_cases κ; have hb1 := bk_cases κ1
  have he := eq_int (f2_ptw (uK w K) (MK M K) ht1 κ1 o1) (f2_ptw (uK w K) (MK M K) (VK_fcc ht K) κ o) he1
  have hi1 := idx_VK_sub t1 K
  refine ⟨t1 - VK K, VK_fcc_sub ht1 K, κ1, ?_, ⟨o1, ho1, ?_⟩, ?_⟩
  · intro e
    apply hne
    rw [Prod.mk.injEq] at e ⊢
    exact ⟨eq_add_of_sub_eq e.1, e.2⟩
  · rw [ptw2_window w M K (t1 - VK K) (by omega) κ1 o1, ptw2_window w M K t w0 κ o, sub_add_cancel, he1]
  · intro t'' ht'' κ'' o'' ho'' he''
    have hs2 := offS_bound κ'' o'' ho''; have hb2 := bk_cases κ''
    have he2 := eq_int (f2_ptw2 w M ht'' κ'' o'') (f2_ptw2 w M ht κ o) he''
    have w2 : 1 - (K : ℤ) ≤ idx t'' := by omega
    rw [ptw2_window w M K t'' w2 κ'' o'', ptw2_window w M K t w0 κ o] at he''
    rcases huniq (t'' + VK K) (VK_fcc ht'' K) κ'' o'' ho'' (Psi_inj w M K he'') with e | e
    · left
      rw [Prod.mk.injEq] at e ⊢
      exact ⟨add_right_cancel e.1, e.2⟩
    · right
      rw [Prod.mk.injEq] at e ⊢
      exact ⟨eq_sub_of_add_eq e.1, e.2⟩

/-- **The letters across a plane, two-sided words.** -/
theorem letters_across2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (m : ℤ) {x y a b : P}
    (hx : x ∈ cores2 w M) (hy : y ∈ cores2 w M) (hxy : sq (y - x) = 3) (hpl : f2 x < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 y)
    (ha : a ∈ cores2 w M) (hax : sq (a - x) = 3) (hay : a ≠ y)
    (hb : b ∈ cores2 w M) (hby : sq (b - y) = 3) (hbx : b ≠ x) :
    (w m = true → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3) ∧
    (w m = false → sq (a - b) = 11 ∨ sq (a - b) = 19) := by
  obtain ⟨t, ht, κ, hxt⟩ := hx
  have hK := Kof_geR (idx t)
  set K := Kof (idx t)
  have hb0 := bk_cases κ
  have hfx : 4 * (idx t : ℝ) - 3 ≤ f2 x := by
    rw [hxt, f2_core2 w M ht κ]; rcases hb0 with h | h <;> rw [h] <;> push_cast <;> linarith
  obtain ⟨y1, y2⟩ := sdist x y hxy
  obtain ⟨a1, a2⟩ := sdist x a hax
  obtain ⟨b1, b2⟩ := sdist y b hby
  obtain ⟨x', hx', rfl⟩ := core_win w M K ⟨t, ht, κ, hxt⟩ (by linarith)
  obtain ⟨y', hy', rfl⟩ := core_win w M K hy (by linarith)
  obtain ⟨a', ha', rfl⟩ := core_win w M K ha (by linarith)
  obtain ⟨b', hb', rfl⟩ := core_win w M K hb (by linarith)
  rw [sq_Psi] at hxy hax hby ⊢
  rw [f2_Psi, f2_Psi] at hpl
  rw [f2_Psi] at hfx
  have hm4 : (4 : ℝ) < (m : ℝ) + K := by linarith
  have hm : (4 : ℤ) < m + K := by exact_mod_cast hm4
  have L := letters_across (uK w K) (MK M K) (axesOK_K w M hM K) (m + K) hx' hy' hxy
    ⟨by push_cast; linarith, by push_cast; linarith⟩ ha' hax (fun e => hay (by rw [e])) hb' hby (fun e => hbx (by rw [e]))
  rw [letter_uK_eq w K (m + K) m rfl (by omega)] at L
  exact L

/-- **Bonds inside a layer are staggered, two-sided words.** -/
theorem letters_inside2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) {x y a b : P}
    (hx : x ∈ cores2 w M) (hy : y ∈ cores2 w M) (hxy : sq (y - x) = 3)
    (hin : ∀ m : ℤ, ¬ (f2 x < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 y) ∧ ¬ (f2 y < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 x))
    (ha : a ∈ cores2 w M) (hax : sq (a - x) = 3) (hay : a ≠ y)
    (hb : b ∈ cores2 w M) (hby : sq (b - y) = 3) (hbx : b ≠ x) :
    sq (a - b) = 11 ∨ sq (a - b) = 19 := by
  obtain ⟨t, ht, κ, hxt⟩ := hx
  have hK := Kof_geR (idx t)
  set K := Kof (idx t)
  have hb0 := bk_cases κ
  have hfx : 4 * (idx t : ℝ) - 3 ≤ f2 x := by
    rw [hxt, f2_core2 w M ht κ]; rcases hb0 with h | h <;> rw [h] <;> push_cast <;> linarith
  obtain ⟨y1, y2⟩ := sdist x y hxy
  obtain ⟨a1, a2⟩ := sdist x a hax
  obtain ⟨b1, b2⟩ := sdist y b hby
  obtain ⟨x', hx', rfl⟩ := core_win w M K ⟨t, ht, κ, hxt⟩ (by linarith)
  obtain ⟨y', hy', rfl⟩ := core_win w M K hy (by linarith)
  obtain ⟨a', ha', rfl⟩ := core_win w M K ha (by linarith)
  obtain ⟨b', hb', rfl⟩ := core_win w M K hb (by linarith)
  rw [sq_Psi] at hxy hax hby ⊢
  refine letters_inside (uK w K) (MK M K) (axesOK_K w M hM K) hx' hy' hxy (fun m => ?_) ha' hax
    (fun e => hay (by rw [e])) hb' hby (fun e => hbx (by rw [e]))
  have h := hin (m - K)
  rw [f2_Psi, f2_Psi] at h
  push_cast at h
  constructor
  · rintro ⟨h1, h2⟩; exact h.1 ⟨by linarith, by linarith⟩
  · rintro ⟨h1, h2⟩; exact h.2 ⟨by linarith, by linarith⟩

/-! ## Proposition 3 for two-sided words -/

/-- **Proposition 3, h plane, two-sided words.** -/
theorem prop3_h2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (m : ℤ) (hm : w m = true)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (idx t = m →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet2 w M t true) (pieceSet2 w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet2 w M t true) (pieceSet2 w M t' κ') →
        faceIn2 w M t true m = faceIn2 w M t' κ' m) ∧
    (idx t = m + 1 →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet2 w M t false) (pieceSet2 w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet2 w M t false) (pieceSet2 w M t' κ') →
        faceIn2 w M t false m = faceIn2 w M t' κ' m) := by
  have hK := Kof_ge m
  set K := Kof m
  have hm' : letter (uK w K) (m + K) = true := by rw [letter_uK_eq w K (m + K) m rfl (by omega)]; exact hm
  obtain ⟨P1, P2⟩ := prop3_h (uK w K) (MK M K) (axesOK_K w M hM K) (m + K) hm' (VK_fcc ht K)
  have hi := idx_VK t K
  refine ⟨fun hit => ?_, fun hit => ?_⟩
  · obtain ⟨⟨t1, ht1, κ1, hi1, htc⟩, hall⟩ := P1 (by omega)
    have hi1' := idx_VK_sub t1 K
    refine ⟨⟨t1 - VK K, VK_fcc_sub ht1 K, κ1, by omega, ?_⟩, fun t' ht' κ' hit' htc' => ?_⟩
    · rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K (t1 - VK K) (by omega), sub_add_cancel,
        touches_Psi]
      exact htc
    · have hi' := idx_VK t' K
      rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K t' (by omega), touches_Psi] at htc'
      rw [faceIn2_window w M K t (by omega), faceIn2_window w M K t' (by omega),
        hall (t' + VK K) (VK_fcc ht' K) κ' (by omega) htc']
  · obtain ⟨⟨t1, ht1, κ1, hi1, htc⟩, hall⟩ := P2 (by omega)
    have hi1' := idx_VK_sub t1 K
    refine ⟨⟨t1 - VK K, VK_fcc_sub ht1 K, κ1, by omega, ?_⟩, fun t' ht' κ' hit' htc' => ?_⟩
    · rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K (t1 - VK K) (by omega), sub_add_cancel,
        touches_Psi]
      exact htc
    · have hi' := idx_VK t' K
      rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K t' (by omega), touches_Psi] at htc'
      rw [faceIn2_window w M K t (by omega), faceIn2_window w M K t' (by omega),
        hall (t' + VK K) (VK_fcc ht' K) κ' (by omega) htc']

/-- **Proposition 3, c plane, two-sided words.** -/
theorem prop3_c2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (m : ℤ) (hm : w m = false)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (idx t = m →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet2 w M t true) (pieceSet2 w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet2 w M t true) (pieceSet2 w M t' κ') →
        faceIn2 w M t true m ⊆ faceIn2 w M t' κ' m) ∧
    (idx t = m + 1 →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet2 w M t false) (pieceSet2 w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet2 w M t false) (pieceSet2 w M t' κ') →
        faceIn2 w M t false m ⊆ faceIn2 w M t' κ' m) := by
  have hK := Kof_ge m
  set K := Kof m
  have hm' : letter (uK w K) (m + K) = false := by rw [letter_uK_eq w K (m + K) m rfl (by omega)]; exact hm
  obtain ⟨P1, P2⟩ := prop3_c (uK w K) (MK M K) (axesOK_K w M hM K) (m + K) hm' (VK_fcc ht K)
  have hi := idx_VK t K
  refine ⟨fun hit => ?_, fun hit => ?_⟩
  · obtain ⟨⟨t1, ht1, κ1, hi1, htc⟩, hall⟩ := P1 (by omega)
    have hi1' := idx_VK_sub t1 K
    refine ⟨⟨t1 - VK K, VK_fcc_sub ht1 K, κ1, by omega, ?_⟩, fun t' ht' κ' hit' htc' => ?_⟩
    · rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K (t1 - VK K) (by omega), sub_add_cancel,
        touches_Psi]
      exact htc
    · have hi' := idx_VK t' K
      rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K t' (by omega), touches_Psi] at htc'
      rw [faceIn2_window w M K t (by omega), faceIn2_window w M K t' (by omega)]
      intro p hp
      obtain ⟨p', hp', rfl⟩ := hp
      exact ⟨p', hall (t' + VK K) (VK_fcc ht' K) κ' (by omega) htc' hp', rfl⟩
  · obtain ⟨⟨t1, ht1, κ1, hi1, htc⟩, hall⟩ := P2 (by omega)
    have hi1' := idx_VK_sub t1 K
    refine ⟨⟨t1 - VK K, VK_fcc_sub ht1 K, κ1, by omega, ?_⟩, fun t' ht' κ' hit' htc' => ?_⟩
    · rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K (t1 - VK K) (by omega), sub_add_cancel,
        touches_Psi]
      exact htc
    · have hi' := idx_VK t' K
      rw [pieceSet2_window w M K t (by omega), pieceSet2_window w M K t' (by omega), touches_Psi] at htc'
      rw [faceIn2_window w M K t (by omega), faceIn2_window w M K t' (by omega)]
      intro p hp
      obtain ⟨p', hp', rfl⟩ := hp
      exact ⟨p', hall (t' + VK K) (VK_fcc ht' K) κ' (by omega) htc' hp', rfl⟩

/-! ## Proposition 4 for two-sided words: the contact network -/

/-- **The contact network** of the tiling of a two-sided word. -/
noncomputable def contactGraph2 (w : ℤ → Bool) (M : ℤ → P) : SimpleGraph Piece where
  Adj a b := a ≠ b ∧ touches (pieceSet2 w M a.1.1 a.1.2) (pieceSet2 w M b.1.1 b.1.2)
  symm := ⟨fun _ _ h => ⟨h.1.symm, (touches_comm _ _).mp h.2⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

/-- The core centre of a piece. -/
noncomputable def coreP2 (w : ℤ → Bool) (M : ℤ → P) (y : Piece) : P := ptw2 w M y.1.1 y.1.2 0

/-- A piece moved up by `K` planes, and back. -/
def shP (K : ℕ) (x : Piece) : Piece := ⟨(x.1.1 + VK K, x.1.2), VK_fcc x.2 K⟩
def unP (K : ℕ) (x : Piece) : Piece := ⟨(x.1.1 - VK K, x.1.2), VK_fcc_sub x.2 K⟩

theorem shP_unP (K : ℕ) (x : Piece) : shP K (unP K x) = x := Subtype.ext (Prod.ext (sub_add_cancel _ _) rfl)
theorem unP_shP (K : ℕ) (x : Piece) : unP K (shP K x) = x := Subtype.ext (Prod.ext (add_sub_cancel_right _ _) rfl)
theorem shP_k (K : ℕ) (x : Piece) : (shP K x).1.2 = x.1.2 := rfl

/-- The window of a piece. -/
def Kx (x : Piece) : ℕ := Kof (idx x.1.1)

/-- The point of the tiling at the model point `q` around the piece `x`, read in its window. -/
noncomputable def Rm2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) (q : Z3) : P :=
  Psi w M (Kx x) (Rm (uK w (Kx x)) (MK M (Kx x)) (shP (Kx x) x) q)

theorem coreP2_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (y : Piece) (h : 1 - (K : ℤ) ≤ idx y.1.1) :
    coreP2 w M y = Psi w M K (coreP (uK w K) (MK M K) (shP K y)) :=
  ptw2_window w M K y.1.1 h y.1.2 0

theorem coreP_inj2 (w : ℤ → Bool) (M : ℤ → P) {y z : Piece} (h : coreP2 w M y = coreP2 w M z) : y = z := by
  have hf := congrArg f2 h
  unfold coreP2 at hf
  rw [f2_core2 w M y.2 y.1.2, f2_core2 w M z.2 z.1.2] at hf
  have hi : 24 * idx y.1.1 - bk y.1.2 = 24 * idx z.1.1 - bk z.1.2 := by
    have : ((24 * idx y.1.1 - bk y.1.2 : ℤ) : ℝ) = ((24 * idx z.1.1 - bk z.1.2 : ℤ) : ℝ) := by linarith
    exact_mod_cast this
  have hb1 := bk_cases y.1.2; have hb2 := bk_cases z.1.2
  have hK := Kof_ge (idx y.1.1)
  set K := Kof (idx y.1.1)
  have hyw : 1 - (K : ℤ) ≤ idx y.1.1 := by omega
  have hzw : 1 - (K : ℤ) ≤ idx z.1.1 := by omega
  rw [coreP2_window w M K y hyw, coreP2_window w M K z hzw] at h
  have e := congrArg (unP K) (coreP_inj (uK w K) (MK M K) (Psi_inj w M K h))
  rwa [unP_shP, unP_shP] at e

theorem Rm_inj2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) {q q' : Z3} (h : Rm2 w M x q = Rm2 w M x q') : q = q' :=
  Rm_inj _ _ _ (Psi_inj w M _ h)

theorem centre_Rm2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) : coreP2 w M x = Rm2 w M x 0 := by
  have hK : 5 - idx x.1.1 ≤ (Kx x : ℤ) := Kof_ge _
  rw [coreP2_window w M (Kx x) x (by omega)]
  show Psi w M (Kx x) (coreP _ _ (shP (Kx x) x)) = Psi w M (Kx x) (Rm _ _ (shP (Kx x) x) 0)
  rw [← centre_Rm]

theorem pieceSet2_slab (w : ℤ → Bool) (M : ℤ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) {p : P}
    (hp : p ∈ pieceSet2 w M t κ) : 4 * (idx t : ℝ) - 4 ≤ f2 p ∧ f2 p ≤ 4 * (idx t : ℝ) := by
  have h1 : shift ((G2 w M (idx t)).symm p) t ∈ H0 ∨ shift ((G2 w M (idx t)).symm p) t ∈ HI0 := by
    simp only [pieceSet2, Set.mem_ofPred_eq] at hp; cases κ <;> simp_all
  obtain ⟨hd, hlo, hhi⟩ := free_planes ht h1
  have hf : f2 ((G2 w M (idx t)).symm p) = f2 p := by
    have := f2_G2 w M (idx t) ((G2 w M (idx t)).symm p)
    rw [Equiv.apply_symm_apply] at this; exact this.symm
  rw [hf] at hlo hhi
  have hi : ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) = 4 * (idx t : ℝ) := by
    have : t.1 - t.2.1 - t.2.2 = 4 * idx t := by simp only [idx]; omega
    rw [this]; push_cast; ring
  rw [hi] at hlo hhi
  exact ⟨hlo, hhi⟩

theorem touch_near {A B : Set P} {i j : ℤ} (hA : ∀ p ∈ A, 4 * (i : ℝ) - 4 ≤ f2 p ∧ f2 p ≤ 4 * (i : ℝ))
    (hB : ∀ p ∈ B, 4 * (j : ℝ) - 4 ≤ f2 p ∧ f2 p ≤ 4 * (j : ℝ)) (h : touches A B) : i - 1 ≤ j ∧ j ≤ i + 1 := by
  obtain ⟨a, _, _, haA, haB, _⟩ := h
  obtain ⟨h1, h2⟩ := hA a haA
  obtain ⟨h3, h4⟩ := hB a haB
  constructor
  · have : ((i - 1 : ℤ) : ℝ) ≤ (j : ℝ) := by push_cast; linarith
    exact_mod_cast this
  · have : (j : ℝ) ≤ ((i + 1 : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this

theorem adj2_near (w : ℤ → Bool) (M : ℤ → P) {y z : Piece} (h : (contactGraph2 w M).Adj y z) :
    idx y.1.1 - 1 ≤ idx z.1.1 ∧ idx z.1.1 ≤ idx y.1.1 + 1 :=
  touch_near (fun _ hp => pieceSet2_slab w M y.2 _ hp) (fun _ hp => pieceSet2_slab w M z.2 _ hp) h.2

theorem adj1_near (w : ℕ → Bool) (M : ℕ → P) {y z : Piece} (h : (contactGraph w M).Adj y z) :
    idx y.1.1 - 1 ≤ idx z.1.1 ∧ idx z.1.1 ≤ idx y.1.1 + 1 :=
  touch_near (fun _ hp => pieceSet_slab w M y.2 _ hp) (fun _ hp => pieceSet_slab w M z.2 _ hp) h.2

theorem adj_window (w : ℤ → Bool) (M : ℤ → P) (K : ℕ) (y z : Piece) (hy : 1 - (K : ℤ) ≤ idx y.1.1)
    (hz : 1 - (K : ℤ) ≤ idx z.1.1) :
    (contactGraph2 w M).Adj y z ↔ (contactGraph (uK w K) (MK M K)).Adj (shP K y) (shP K z) := by
  show (y ≠ z ∧ touches (pieceSet2 w M y.1.1 y.1.2) (pieceSet2 w M z.1.1 z.1.2)) ↔
    (shP K y ≠ shP K z ∧ touches (pieceSet (uK w K) (MK M K) (y.1.1 + VK K) y.1.2)
      (pieceSet (uK w K) (MK M K) (z.1.1 + VK K) z.1.2))
  rw [pieceSet2_window w M K y.1.1 hy, pieceSet2_window w M K z.1.1 hz, touches_Psi]
  have e : y ≠ z ↔ shP K y ≠ shP K z := by
    constructor
    · intro h e; apply h; rw [← unP_shP K y, e, unP_shP]
    · intro h e; exact h (by rw [e])
  rw [e]

/-- The letters of the four planes nearest the piece `x`, as a function on `-2, -1, 0, 1`. -/
def winB2 (w : ℤ → Bool) (x : Piece) : ℤ → Bool :=
  pat (w (idx x.1.1 - 2)) (w (idx x.1.1 - 1)) (w (idx x.1.1)) (w (idx x.1.1 + 1))

theorem winB_shift (w : ℤ → Bool) (K : ℕ) (x : Piece) (hK : 3 - idx x.1.1 ≤ (K : ℤ)) :
    winB (uK w K) (shP K x) = winB2 w x := by
  have hi : idx (shP K x).1.1 = idx x.1.1 + K := idx_VK x.1.1 K
  unfold winB winB2
  rw [letter_uK_eq w K (idx (shP K x).1.1 - 2) (idx x.1.1 - 2) (by omega) (by omega),
    letter_uK_eq w K (idx (shP K x).1.1 - 1) (idx x.1.1 - 1) (by omega) (by omega),
    letter_uK_eq w K (idx (shP K x).1.1) (idx x.1.1) (by omega) (by omega),
    letter_uK_eq w K (idx (shP K x).1.1 + 1) (idx x.1.1 + 1) (by omega) (by omega)]

/-- A piece of layer `j - 1`, `j` or `j + 1` at a model point: its neighbours are the pieces at the model neighbours, and each
model neighbour is a piece (two-sided words, read in the window of `x`). -/
theorem good_nbrs2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece) (p : Z3) (hp : (3 : ℤ) ∣ sv p) (y : Piece)
    (hy : coreP2 w M y = Rm2 w M x p) (h1 : idx x.1.1 - 1 ≤ idx y.1.1) (h2 : idx y.1.1 ≤ idx x.1.1 + 1) :
    (∀ z : Piece, (contactGraph2 w M).Adj y z ↔ ∃ q ∈ mN (winB2 w x) x.1.2 p, coreP2 w M z = Rm2 w M x q) ∧
    (∀ q ∈ mN (winB2 w x) x.1.2 p, (3 : ℤ) ∣ sv q ∧ ∃ z : Piece, coreP2 w M z = Rm2 w M x q) := by
  set K := Kx x with hKdef
  have hK : 5 - idx x.1.1 ≤ (K : ℤ) := Kof_ge _
  have hRm : ∀ q, Rm2 w M x q = Psi w M K (Rm (uK w K) (MK M K) (shP K x) q) := fun q => rfl
  have hyw : 1 - (K : ℤ) ≤ idx y.1.1 := by omega
  have hy' : coreP (uK w K) (MK M K) (shP K y) = Rm (uK w K) (MK M K) (shP K x) p := by
    apply Psi_inj w M K
    rw [← coreP2_window w M K y hyw, ← hRm]; exact hy
  have hix : idx (shP K x).1.1 = idx x.1.1 + K := idx_VK x.1.1 K
  have hiy : idx (shP K y).1.1 = idx y.1.1 + K := idx_VK y.1.1 K
  have T := good_nbrs (uK w K) (MK M K) (axesOK_K w M hM K) (shP K x) p hp (shP K y) hy' (by omega) (by omega)
  rw [winB_shift w K x (by omega), shP_k] at T
  obtain ⟨T1, T2⟩ := T
  -- the pieces at the model neighbours, pulled back from the window
  have back : ∀ q ∈ mN (winB2 w x) x.1.2 p, ∃ z1 : Piece, 1 - (K : ℤ) ≤ idx (unP K z1).1.1 ∧
      (contactGraph (uK w K) (MK M K)).Adj (shP K y) z1 ∧ coreP2 w M (unP K z1) = Rm2 w M x q := by
    intro q hq
    obtain ⟨_, z1, hz1⟩ := T2 q hq
    have hadj1 := (T1 z1).mpr ⟨q, hq, hz1⟩
    obtain ⟨n1, n2⟩ := adj1_near (uK w K) (MK M K) hadj1
    have hiz : idx (unP K z1).1.1 = idx z1.1.1 - K := idx_VK_sub z1.1.1 K
    have hzw : 1 - (K : ℤ) ≤ idx (unP K z1).1.1 := by omega
    refine ⟨z1, hzw, hadj1, ?_⟩
    rw [coreP2_window w M K _ hzw, shP_unP, hz1, hRm]
  refine ⟨fun z => ⟨fun hadj => ?_, fun hex => ?_⟩, fun q hq => ?_⟩
  · obtain ⟨n1, n2⟩ := adj2_near w M hadj
    have hzw : 1 - (K : ℤ) ≤ idx z.1.1 := by omega
    obtain ⟨q, hq, hcz⟩ := (T1 (shP K z)).mp ((adj_window w M K y z hyw hzw).mp hadj)
    exact ⟨q, hq, by rw [coreP2_window w M K z hzw, hcz, hRm]⟩
  · obtain ⟨q, hq, hcz⟩ := hex
    obtain ⟨z1, hzw, hadj1, hz2⟩ := back q hq
    have e : z = unP K z1 := coreP_inj2 w M (hcz.trans hz2.symm)
    rw [e, adj_window w M K y _ hyw hzw, shP_unP]
    exact hadj1
  · obtain ⟨h3, -⟩ := T2 q hq
    obtain ⟨z1, -, -, hz2⟩ := back q hq
    exact ⟨h3, unP K z1, hz2⟩

theorem piece_layer2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) (q : Z3) (z : Piece) (h : coreP2 w M z = Rm2 w M x q) :
    idx z.1.1 = idx x.1.1 + layOf x.1.2 q := by
  have hf := congrArg f2 h
  have hix : idx (shP (Kx x) x).1.1 = idx x.1.1 + Kx x := idx_VK x.1.1 (Kx x)
  unfold coreP2 Rm2 at hf
  rw [f2_core2 w M z.2 z.1.2, f2_Psi] at hf
  unfold Rm at hf
  rw [f2_add, f2_dl, f2_unscale] at hf
  unfold coreP at hf
  rw [f2_core1 _ _ (shP (Kx x) x).2 (shP (Kx x) x).1.2, hix, shP_k] at hf
  have hi : 24 * idx z.1.1 - bk z.1.2 = 24 * idx x.1.1 - bk x.1.2 + sv q := by
    have : ((24 * idx z.1.1 - bk z.1.2 : ℤ) : ℝ) = ((24 * idx x.1.1 - bk x.1.2 + sv q : ℤ) : ℝ) := by
      push_cast at hf ⊢; linarith
    exact_mod_cast this
  exact (kind_lay x.1.2 z.1.2 (idx x.1.1) (idx z.1.1) q hi).2

open Classical in
/-- The piece at a model point (any piece if there is none). -/
noncomputable def pc2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) (q : Z3) : Piece :=
  if h : ∃ z : Piece, coreP2 w M z = Rm2 w M x q then Classical.choose h else x

theorem pc_spec2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) {q : Z3} (h : ∃ z : Piece, coreP2 w M z = Rm2 w M x q) :
    coreP2 w M (pc2 w M x q) = Rm2 w M x q := by
  unfold pc2; rw [dif_pos h]; exact Classical.choose_spec h

theorem pc_eq2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) (z : Piece) {q : Z3} (h : coreP2 w M z = Rm2 w M x q) :
    pc2 w M x q = z :=
  coreP_inj2 w M (by rw [pc_spec2 w M x ⟨z, h⟩, h])

theorem nbrs_finite2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (v : Piece) :
    ((contactGraph2 w M).neighborSet v).Finite := by
  have T := good_nbrs2 w M hM v 0 dvd_sv_zero v (centre_Rm2 w M v) (by omega) (by omega)
  apply Set.Finite.subset ((mN (winB2 w v) v.1.2 0).toFinset.finite_toSet.image (pc2 w M v))
  intro z hz
  obtain ⟨q, hq, hz'⟩ := (T.1 z).mp hz
  exact ⟨q, by simpa using hq, pc_eq2 w M v z hz'⟩

theorem sum_nbrs2 (w : ℤ → Bool) (M : ℤ → P) [(contactGraph2 w M).LocallyFinite] (x y : Piece) (L : List Z3)
    (hnd : L.Nodup) (hadj : ∀ z : Piece, (contactGraph2 w M).Adj y z ↔ ∃ q ∈ L, coreP2 w M z = Rm2 w M x q)
    (hex : ∀ q ∈ L, ∃ z : Piece, coreP2 w M z = Rm2 w M x q) (g : Piece → ℕ) :
    ∑ z ∈ (contactGraph2 w M).neighborFinset y, g z = (L.map (fun q => g (pc2 w M x q))).sum := by
  have hN : (contactGraph2 w M).neighborFinset y = L.toFinset.image (pc2 w M x) := by
    ext z
    rw [SimpleGraph.mem_neighborFinset, hadj z, Finset.mem_image]
    constructor
    · rintro ⟨q, hq, hz⟩; exact ⟨q, List.mem_toFinset.mpr hq, pc_eq2 w M x z hz⟩
    · rintro ⟨q, hq, rfl⟩
      have hq' := List.mem_toFinset.mp hq
      exact ⟨q, hq', pc_spec2 w M x (hex q hq')⟩
  rw [hN, Finset.sum_image, List.sum_toFinset _ hnd]
  intro q1 h1 q2 h2 he
  have h1' : q1 ∈ L := by simpa using h1
  have h2' : q2 ∈ L := by simpa using h2
  exact Rm_inj2 w M x (by rw [← pc_spec2 w M x (hex q1 h1'), he, pc_spec2 w M x (hex q2 h2')])

theorem ncard_pc2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) (L : List Z3) (hnd : L.Nodup)
    (hex : ∀ q ∈ L, ∃ z : Piece, coreP2 w M z = Rm2 w M x q) : (pc2 w M x '' {q | q ∈ L}).ncard = L.length := by
  rw [Set.InjOn.ncard_image, ← List.coe_toFinset, Set.ncard_coe_finset, List.toFinset_card_of_nodup hnd]
  intro q1 h1 q2 h2 he
  exact Rm_inj2 w M x (by rw [← pc_spec2 w M x (hex q1 h1), he, pc_spec2 w M x (hex q2 h2)])

/-- **The counts at a piece are the model's.** For every word (crossing-bond axes) and every piece `x` of layer `j`: `x` has
10 neighbours in the contact network, and (pieces at distance 2, closed walks of length 3, closed walks of length 4 at `x`)
is `vals` of the letters of the planes `j - 2, j - 1, j, j + 1` and the kind of `x`. -/
theorem prop4_counts2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece) :
    ((contactGraph2 w M).neighborSet x).ncard = 10 ∧
    ({y | (contactGraph2 w M).dist x y = 2}.ncard,
      {p : (contactGraph2 w M).Walk x x | p.length = 3}.ncard,
      {p : (contactGraph2 w M).Walk x x | p.length = 4}.ncard) =
      vals (w (idx x.1.1 - 2)) (w (idx x.1.1 - 1)) (w (idx x.1.1)) (w (idx x.1.1 + 1))
        x.1.2 := by
  have hok : (mN (winB2 w x) x.1.2 0).length = 10 ∧ (mN (winB2 w x) x.1.2 0).Nodup ∧
      ∀ a ∈ mN (winB2 w x) x.1.2 0, (mN (winB2 w x) x.1.2 a).Nodup ∧ -1 ≤ layOf x.1.2 a ∧ layOf x.1.2 a ≤ 1 :=
    of_decide_eq_true (mOK_all (w (idx x.1.1 - 2)) (w (idx x.1.1 - 1)) (w (idx x.1.1))
      (w (idx x.1.1 + 1)) x.1.2)
  classical
  haveI : (contactGraph2 w M).LocallyFinite := fun v => (nbrs_finite2 w M hM v).fintype
  have T0 := good_nbrs2 w M hM x 0 dvd_sv_zero x (centre_Rm2 w M x) (by omega) (by omega)
  have ex0 : ∀ a ∈ mN (winB2 w x) x.1.2 0, ∃ z : Piece, coreP2 w M z = Rm2 w M x a := fun a ha => (T0.2 a ha).2
  have TA : ∀ a ∈ mN (winB2 w x) x.1.2 0,
      (∀ z : Piece, (contactGraph2 w M).Adj (pc2 w M x a) z ↔ ∃ q ∈ mN (winB2 w x) x.1.2 a, coreP2 w M z = Rm2 w M x q) ∧
      (∀ q ∈ mN (winB2 w x) x.1.2 a, (3 : ℤ) ∣ sv q ∧ ∃ z : Piece, coreP2 w M z = Rm2 w M x q) := by
    intro a ha
    have hc := pc_spec2 w M x (ex0 a ha)
    have hl := piece_layer2 w M x a _ hc
    have hb3 := (hok.2.2 a ha).2
    exact good_nbrs2 w M hM x a (T0.2 a ha).1 _ hc (by omega) (by omega)
  refine ⟨?_, ?_⟩
  · -- ten neighbours
    have hset : (contactGraph2 w M).neighborSet x = pc2 w M x '' {q | q ∈ mN (winB2 w x) x.1.2 0} := by
      ext z
      simp only [SimpleGraph.mem_neighborSet, Set.mem_image, Set.mem_setOf_eq]
      rw [T0.1 z]
      constructor
      · rintro ⟨q, hq, hz⟩; exact ⟨q, hq, pc_eq2 w M x z hz⟩
      · rintro ⟨q, hq, rfl⟩; exact ⟨q, hq, pc_spec2 w M x (ex0 q hq)⟩
    rw [hset, ncard_pc2 w M x _ hok.2.1 ex0, hok.1]
  have hv : vals (w (idx x.1.1 - 2)) (w (idx x.1.1 - 1)) (w (idx x.1.1)) (w (idx x.1.1 + 1))
      x.1.2 = ((mS2 (winB2 w x) x.1.2).length, mW3 (winB2 w x) x.1.2, mW4 (winB2 w x) x.1.2) := rfl
  rw [hv, Prod.mk.injEq, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩
  · -- pieces at distance 2
    have key : ∀ y : Piece, (contactGraph2 w M).dist x y = 2 ↔ ∃ q ∈ mS2 (winB2 w x) x.1.2, pc2 w M x q = y := by
      intro y
      have hd : (contactGraph2 w M).dist x y = 2 ↔ (contactGraph2 w M).edist x y = 2 := by
        unfold SimpleGraph.dist; rw [ENat.toNat_eq_iff two_ne_zero]; norm_cast
      rw [hd, SimpleGraph.edist_eq_two_iff]
      constructor
      · rintro ⟨hne, hna, ⟨a, ha⟩⟩
        rw [SimpleGraph.mem_commonNeighbors] at ha
        obtain ⟨a', ha', hca⟩ := (T0.1 a).mp ha.1
        have hpa : pc2 w M x a' = a := pc_eq2 w M x a hca
        obtain ⟨q, hq, hcy⟩ := ((TA a' ha').1 y).mp (by rw [hpa]; exact ha.2.symm)
        refine ⟨q, ?_, pc_eq2 w M x y hcy⟩
        unfold mS2
        simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq]
        refine ⟨⟨a', ha', hq⟩, ?_, ?_⟩
        · rintro rfl
          exact hne (coreP_inj2 w M (hcy.trans (centre_Rm2 w M x).symm)).symm
        · intro hqN
          exact hna ((T0.1 y).mpr ⟨q, hqN, hcy⟩)
      · rintro ⟨q, hq, rfl⟩
        unfold mS2 at hq
        simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq] at hq
        obtain ⟨⟨a', ha', hqa⟩, hq0, hqN⟩ := hq
        have hcq := pc_spec2 w M x ((TA a' ha').2 q hqa).2
        refine ⟨?_, ?_, ⟨pc2 w M x a', ?_⟩⟩
        · intro e
          apply hq0
          exact Rm_inj2 w M x (hcq.symm.trans ((congrArg (coreP2 w M) e).symm.trans (centre_Rm2 w M x)))
        · intro hadj
          obtain ⟨r, hr, hcr⟩ := (T0.1 _).mp hadj
          exact hqN (by rw [Rm_inj2 w M x (hcq.symm.trans hcr)]; exact hr)
        · rw [SimpleGraph.mem_commonNeighbors]
          exact ⟨(T0.1 _).mpr ⟨a', ha', pc_spec2 w M x (ex0 a' ha')⟩, (((TA a' ha').1 _).mpr ⟨q, hqa, hcq⟩).symm⟩
    have hset : {y | (contactGraph2 w M).dist x y = 2} = pc2 w M x '' {q | q ∈ mS2 (winB2 w x) x.1.2} := by
      ext y
      rw [Set.mem_setOf_eq, key y]
      simp only [Set.mem_image, Set.mem_setOf_eq]
    have hex2 : ∀ q ∈ mS2 (winB2 w x) x.1.2, ∃ z : Piece, coreP2 w M z = Rm2 w M x q := by
      intro q hq
      unfold mS2 at hq
      simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq] at hq
      obtain ⟨⟨a', ha', hqa⟩, -, -⟩ := hq
      exact ((TA a' ha').2 q hqa).2
    rw [hset, ncard_pc2 w M x (mS2 (winB2 w x) x.1.2) (List.Nodup.filter _ (List.nodup_dedup _)) hex2]
  · -- closed walks of length 3
    rw [← SimpleGraph.coe_finsetWalkLength_eq, Set.ncard_coe_finset, card_fwl_three]
    rw [sum_nbrs2 w M x x _ hok.2.1 T0.1 ex0]
    unfold mW3
    congr 1
    apply List.map_congr_left
    intro a ha
    rw [sum_nbrs2 w M x (pc2 w M x a) _ (hok.2.2 a ha).1 (TA a ha).1 (fun q hq => ((TA a ha).2 q hq).2)]
    congr 1
    apply List.map_congr_left
    intro q hq
    apply ite_one_congr
    have hcq := pc_spec2 w M x ((TA a ha).2 q hq).2
    constructor
    · intro h
      obtain ⟨r, hr, hcr⟩ := (T0.1 _).mp h.symm
      rw [Rm_inj2 w M x (hcq.symm.trans hcr)]; exact hr
    · intro h
      exact ((T0.1 _).mpr ⟨q, h, hcq⟩).symm
  · -- closed walks of length 4
    rw [← SimpleGraph.coe_finsetWalkLength_eq, Set.ncard_coe_finset, card_fwl_four]
    rw [sum_nbrs2 w M x x _ hok.2.1 T0.1 ex0]
    unfold mW4
    congr 1
    apply List.map_congr_left
    intro a ha
    rw [sum_nbrs2 w M x (pc2 w M x a) _ (hok.2.2 a ha).1 (TA a ha).1 (fun q hq => ((TA a ha).2 q hq).2)]
    congr 1
    apply List.map_congr_left
    intro q hq
    rw [sum_nbrs2 w M x x _ hok.2.1 T0.1 ex0]
    congr 1
    apply List.map_congr_left
    intro c hc
    apply ite_one_congr
    have hcq := pc_spec2 w M x ((TA a ha).2 q hq).2
    constructor
    · intro h
      obtain ⟨r, hr, hcr⟩ := ((TA c hc).1 _).mp h
      rw [Rm_inj2 w M x (hcq.symm.trans hcr)]; exact hr
    · intro h
      exact ((TA c hc).1 _).mpr ⟨q, h, hcq⟩

/-- (pieces at network distance 2, closed walks of length 3, closed walks of length 4) at the piece `x`. -/
noncomputable def counts2 (w : ℤ → Bool) (M : ℤ → P) (x : Piece) : ℕ × ℕ × ℕ :=
  ({y | (contactGraph2 w M).dist x y = 2}.ncard,
    {p : (contactGraph2 w M).Walk x x | p.length = 3}.ncard,
    {p : (contactGraph2 w M).Walk x x | p.length = 4}.ncard)

theorem counts_eq2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece) :
    counts2 w M x =
      vals (w (idx x.1.1 - 2)) (w (idx x.1.1 - 1)) (w (idx x.1.1)) (w (idx x.1.1 + 1)) x.1.2 :=
  (prop4_counts2 w M hM x).2

/-- **Proposition 4 (a), as a graph.** Every piece has exactly ten neighbours in the contact network. -/
theorem ten_neighbours2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece) :
    ((contactGraph2 w M).neighborSet x).ncard = 10 :=
  (prop4_counts2 w M hM x).1

/-- **Proposition 4 (b).** At every piece of every stacking the counts are one of the six sets. -/
theorem prop4_b2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece) : counts2 w M x ∈ six := by
  rw [counts_eq2 w M hM x]; exact vals_six _ _ _ _ _

/-- **Proposition 4 (c): the four nearest planes decide.** Two pieces of the same kind, in any two stackings, whose four
nearest planes have the same letters, have the same counts. -/
theorem prop4_c_local2 (w w' : ℤ → Bool) (M M' : ℤ → P) (hM : axesOK2 w M) (hM' : axesOK2 w' M') (x x' : Piece)
    (hk : x.1.2 = x'.1.2) (h0 : w (idx x.1.1 - 2) = w' (idx x'.1.1 - 2))
    (h1 : w (idx x.1.1 - 1) = w' (idx x'.1.1 - 1)) (h2 : w (idx x.1.1) = w' (idx x'.1.1))
    (h3 : w (idx x.1.1 + 1) = w' (idx x'.1.1 + 1)) : counts2 w M x = counts2 w' M' x' := by
  rw [counts_eq2 w M hM x, counts_eq2 w' M' hM' x', hk, h0, h1, h2, h3]

/-- **Proposition 4 (c).** An h among the piece's own two planes: never the regular set. -/
theorem prop4_c_own_h2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece)
    (h : w (idx x.1.1 - 1) = true ∨ w (idx x.1.1) = true) : counts2 w M x ≠ (33, 18, 334) := by
  rw [counts_eq2 w M hM x]; exact vals_own_h _ _ _ _ _ h

/-- **Proposition 4 (c).** Own two planes c: the regular set, or `(34; 18, 332)` exactly when the plane beyond on the piece's
side is h (above for an H piece, below for an HI piece). -/
theorem prop4_c_own_c2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (x : Piece)
    (h1 : w (idx x.1.1 - 1) = false) (h2 : w (idx x.1.1) = false) :
    (counts2 w M x = (33, 18, 334) ∨ counts2 w M x = (34, 18, 332)) ∧
    (counts2 w M x = (34, 18, 332) ↔
      (if x.1.2 then w (idx x.1.1 - 2) else w (idx x.1.1 + 1)) = true) := by
  rw [counts_eq2 w M hM x, h1, h2]
  exact ⟨vals_own_c _ _ _, vals_side _ _ _⟩

/-- **Proposition 4 (c).** Both pieces at a lattice vector have the regular set exactly when the four nearest planes are c. -/
theorem prop4_c_regular2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (∀ κ : Bool, counts2 w M ⟨(t, κ), ht⟩ = (33, 18, 334)) ↔
      (w (idx t - 2) = false ∧ w (idx t - 1) = false ∧ w (idx t) = false ∧
        w (idx t + 1) = false) := by
  have e : ∀ κ : Bool, counts2 w M ⟨(t, κ), ht⟩ =
      vals (w (idx t - 2)) (w (idx t - 1)) (w (idx t)) (w (idx t + 1)) κ :=
    fun κ => counts_eq2 w M hM ⟨(t, κ), ht⟩
  simp only [e]
  exact vals_regular _ _ _ _

end DictoStacking
