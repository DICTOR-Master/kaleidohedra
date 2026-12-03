module

public import Mathlib
public import DictoStacking.ContactWalk

@[expose] public section

/-!
# Proposition 4 (b), (c), step 2: the integer model of the contacts near a piece (paper #127)

Fix a piece `(t₀, κ₀)` of layer `j = idx t₀`. A point of the model is an integer vector `p` (×6), standing for the point
`core₀ + dl (j - 2) (p / 6)` of the word's tiling: everything is written in the one frame of layer `j - 2`. The kind and layer of
the piece at `p` are read from `s(p)` (`kindOf`, `layOf`); its model neighbours (`mN`) are `p` plus the rule vectors `RA`, `RB`,
`RC` turned `ex` times by `rotZ`, where `ex` counts the h planes between layer `j - 2` and the frame of the rule. Only the
letters of the planes `j - 2, …, j + 1` enter for pieces of layers `j - 1, j, j + 1`.

`transfer`: if a piece of layer `j - 1`, `j` or `j + 1` sits at the model point `p`, the pieces touching it are exactly the
pieces at the model neighbours of `p`, and each model neighbour is a piece (`contacts_exist`).

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh tH tHI)

/-! ## Deciding the reference cores -/

instance decIsH (q : Z3) : Decidable (isH q) :=
  inferInstanceAs (Decidable (q.1 % 12 = 9 ∧ q.2.1 % 12 = 9 ∧ q.2.2 % 12 = 9 ∧ (q.1 + q.2.1 + q.2.2 - 27) % 24 = 0))
instance decIsHI (q : Z3) : Decidable (isHI q) :=
  inferInstanceAs (Decidable (q.1 % 12 = 3 ∧ q.2.1 % 12 = 3 ∧ q.2.2 % 12 = 3 ∧ (q.1 + q.2.1 + q.2.2 - 45) % 24 = 0))
instance decReg (q : Z3) : Decidable (reg q) := inferInstanceAs (Decidable (isH q ∨ isHI q))
instance decTH (e : Z3) : Decidable (tH e) :=
  inferInstanceAs (Decidable ((5 * (e.1 - 9) + (e.2.1 - 9) + (e.2.2 - 9)) % 72 = 0 ∧
    ((e.1 - 9) + 5 * (e.2.1 - 9) - (e.2.2 - 9)) % 72 = 0 ∧ ((e.1 - 9) - (e.2.1 - 9) - (e.2.2 - 9)) % 24 = 0))
instance decTHI (e : Z3) : Decidable (tHI e) :=
  inferInstanceAs (Decidable ((5 * (e.1 - 11) + (e.2.1 - 7) + (e.2.2 - 19)) % 72 = 0 ∧
    ((e.1 - 11) + 5 * (e.2.1 - 7) - (e.2.2 - 19)) % 72 = 0 ∧ ((e.1 - 11) - (e.2.1 - 7) - (e.2.2 - 19)) % 24 = 0))
instance decInTh (e : Z3) : Decidable (inTh e) :=
  inferInstanceAs (Decidable ((sv e < 0 ∧ reg e) ∨ (0 < sv e ∧ (tH e ∨ tHI e))))

/-- Every rule vector leads to a reference core, checked at the base point of each of the 12 classes. -/
theorem ok_inc_H : ∀ v ∈ touch_inc_H, inTh ((9, 21, 21) + v) := by decide
theorem ok_inc_HI : ∀ v ∈ touch_inc_HI, inTh ((15, 27, 27) + v) := by decide
theorem ok_in_H : ∀ v ∈ touch_in_H, inTh ((9, 9, 9) + v) := by decide
theorem ok_in_HI : ∀ v ∈ touch_in_HI, inTh ((15, 15, 15) + v) := by decide
theorem ok_c_lo_H : ∀ v ∈ touch_c_lo_H, inTh ((9, 21, 21) + v) := by decide
theorem ok_c_lo_HI : ∀ v ∈ touch_c_lo_HI, inTh ((15, 27, 27) + v) := by decide
theorem ok_h_lo_H : ∀ v ∈ touch_h_lo_H, inTh ((9, 9, 9) + v) := by decide
theorem ok_h_lo_HI : ∀ v ∈ touch_h_lo_HI, inTh ((15, 15, 15) + v) := by decide
theorem ok_c_up_H : ∀ v ∈ touch_c_up_H, inTh ((9, 9, 9) + v) := by decide
theorem ok_c_up_HI : ∀ v ∈ touch_c_up_HI, inTh ((15, 15, 15) + v) := by decide
theorem ok_h_up_H : ∀ v ∈ touch_h_up_H, inTh ((1, -7, -7) + v) := by decide
theorem ok_h_up_HI : ∀ v ∈ touch_h_up_HI, inTh ((3, -9, 3) + v) := by decide

/-- A reference core in the class of a base point: shifting by the plane lattice keeps `inTh`. -/
theorem inTh_class (base e v : Z3)
    (h : (e.1 - base.1) % 12 = 0 ∧ (e.2.2 - base.2.2) % 12 = 0 ∧ sv e = sv base) (hv : inTh (base + v)) :
    inTh (e + v) := by
  obtain ⟨i, j, rfl⟩ : ∃ i j : ℤ, e = base + (12 * j, 12 * (j - i), 12 * i) := by
    obtain ⟨a, b, c⟩ := e; obtain ⟨a0, b0, c0⟩ := base
    simp only [sv] at h
    exact ⟨(c - c0) / 12, (a - a0) / 12, by simp only [Prod.mk_add_mk, Prod.mk.injEq]; omega⟩
  rw [show base + (12 * j, 12 * (j - i), 12 * i) + v = (base + v) + (12 * j, 12 * (j - i), 12 * i) by abel, inTh_plane]
  exact hv

theorem exA (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dLo b - bk κ) (hv : v ∈ RA b κ) :
    inTh (e + v) := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dLo, bk, Bool.false_eq_true, ↓reduceIte] at hs <;> simp only [RA] at hv
  · exact inTh_class (9, 21, 21) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_inc_H v hv)
  · exact inTh_class (15, 27, 27) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_inc_HI v hv)
  · exact inTh_class (9, 9, 9) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_in_H v hv)
  · exact inTh_class (15, 15, 15) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_in_HI v hv)

theorem exB (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dLo b - bk κ) (hv : v ∈ RB b κ) :
    inTh (e + v) := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dLo, bk, Bool.false_eq_true, ↓reduceIte] at hs <;> simp only [RB] at hv
  · exact inTh_class (9, 21, 21) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_c_lo_H v hv)
  · exact inTh_class (15, 27, 27) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_c_lo_HI v hv)
  · exact inTh_class (9, 9, 9) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_h_lo_H v hv)
  · exact inTh_class (15, 15, 15) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_h_lo_HI v hv)

theorem exC (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dUp b - bk κ) (hv : v ∈ RC b κ) :
    inTh (e + v) := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dUp, bk, Bool.false_eq_true, ↓reduceIte] at hs <;> simp only [RC] at hv
  · exact inTh_class (9, 9, 9) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_c_up_H v hv)
  · exact inTh_class (15, 15, 15) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_c_up_HI v hv)
  · exact inTh_class (1, -7, -7) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_h_up_H v hv)
  · exact inTh_class (3, -9, 3) _ v (by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega) (ok_h_up_HI v hv)

theorem winAB (b κ : Bool) (e v : Z3) (hs : sv e = 24 * dLo b - bk κ) (hv : v ∈ RA b κ ++ RB b κ) : win b (e + v) := by
  rcases List.mem_append.mp hv with h | h
  · have r := (RA_facts b κ).2.2.2 v h
    unfold win; rw [sv_add, hs]
    cases b <;> simp only [dLo, Bool.false_eq_true, ↓reduceIte] at r ⊢ <;> omega
  · have r := (RB_facts b κ).2.2.2 v h
    unfold win; rw [sv_add, hs]
    cases b <;> simp only [dLo, Bool.false_eq_true, ↓reduceIte] at r ⊢ <;> omega

theorem winC (b κ : Bool) (e v : Z3) (hs : sv e = 24 * dUp b - bk κ) (hv : v ∈ RC b κ) : win b (e + v) := by
  have r := (RC_facts b κ).2.2.2 v hv
  unfold win; rw [sv_add, hs]
  cases b <;> simp only [dUp, Bool.false_eq_true, ↓reduceIte] at r ⊢ <;> omega

/-- **Every listed contact is a piece.** At each rule vector of `contacts_explicit` there is a core of the word's tiling. -/
theorem contacts_exist (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) :
    (∀ v ∈ RA (letter w (idx t)) κ ++ RB (letter w (idx t)) κ,
      ∃ t' ∈ fcc, ∃ κ' : Bool, ptw w M t' κ' 0 = ptw w M t κ 0 + dl w M (idx t) (unscale v)) ∧
    (∀ v ∈ RC (letter w (idx t - 1)) κ,
      ∃ t' ∈ fcc, ∃ κ' : Bool, ptw w M t' κ' 0 = ptw w M t κ 0 + dl w M (idx t - 1) (unscale v)) := by
  set j := idx t with hj
  obtain ⟨e, he, -, hs, hxe, -⟩ := pieceSet_ref w M hM j t ht κ (Or.inl rfl)
  obtain ⟨f, hf, -, hsf, hxf, -⟩ := pieceSet_ref w M hM (j - 1) t ht κ (Or.inr (by ring))
  have hsA : sv e = 24 * dLo (letter w j) - bk κ := by rw [hs, ← hj, lift_lo]
  have hsC : sv f = 24 * dUp (letter w (j - 1)) - bk κ := by rw [hsf, ← hj, lift_up]
  have core : ∀ (m : ℤ) (g : Z3), inTh g → win (letter w m) g → ∃ t' ∈ fcc, ∃ κ' : Bool, ptw w M t' κ' 0 = frame w M m g := by
    intro m g hg hw
    obtain ⟨⟨t', ht', κ', hx⟩, -⟩ := ((composition w M hM m).1 (frame w M m g)).mpr ⟨g, hg, hw, rfl⟩
    exact ⟨t', ht', κ', hx.symm⟩
  constructor
  · intro v hv
    have hin : inTh (e + v) := by
      rcases List.mem_append.mp hv with h | h
      · exact exA _ κ e v he hsA h
      · exact exB _ κ e v he hsA h
    obtain ⟨t', ht', κ', hx⟩ := core j (e + v) hin (winAB _ κ e v hsA hv)
    exact ⟨t', ht', κ', by rw [hx, frame_add, ← hxe]⟩
  · intro v hv
    obtain ⟨t', ht', κ', hx⟩ := core (j - 1) (f + v) (exC _ κ f v hf hsC hv) (winC _ κ f v hsC hv)
    exact ⟨t', ht', κ', by rw [hx, frame_add, ← hxf]⟩

/-! ## The model -/

/-- `k` turns by 60° on integer points. -/
def rotN : ℕ → Z3 → Z3
  | 0, v => v
  | k + 1, v => rotZ (rotN k v)

/-- The number of h letters among the planes `j - 2, …, j - 3 + n` (letters `b` counted from `j`). -/
def ex (b : ℤ → Bool) : ℕ → ℕ
  | 0 => 0
  | n + 1 => ex b n + (if b ((n : ℤ) - 2) then 1 else 0)

/-- The kind of the piece at the model point `p` (`true` = HI), from `s(p)`. -/
def kindOf (κ0 : Bool) (p : Z3) : Bool := decide ((sv p - bk κ0) % 24 = 9)

/-- The layer of the piece at the model point `p`, counted from the layer of the centre piece. -/
def layOf (κ0 : Bool) (p : Z3) : ℤ := (sv p - bk κ0 + 15) / 24

/-- The model neighbours of the model point `p`: in its layer and across its top plane in the frame of its layer, across its
bottom plane in the frame of the layer below. -/
def mN (b : ℤ → Bool) (κ0 : Bool) (p : Z3) : List Z3 :=
  (RA (b (layOf κ0 p)) (kindOf κ0 p) ++ RB (b (layOf κ0 p)) (kindOf κ0 p)).map
      (fun v => p + rotN (ex b (layOf κ0 p + 2).toNat) v) ++
    (RC (b (layOf κ0 p - 1)) (kindOf κ0 p)).map (fun v => p + rotN (ex b (layOf κ0 p + 1).toNat) v)

theorem rules_sv3 (b κ : Bool) : (∀ v ∈ RA b κ ++ RB b κ, sv v % 3 = 0) ∧ ∀ v ∈ RC b κ, sv v % 3 = 0 := by
  cases b <;> cases κ <;> decide

theorem sv_rotN (k : ℕ) (v : Z3) (h : (3 : ℤ) ∣ sv v) : sv (rotN k v) = sv v := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [rotN]; rw [sv_rotZ _ (by rw [ih]; exact h), ih]

theorem rotN_spec (k : ℕ) (v : Z3) (h : (3 : ℤ) ∣ sv v) : unscale (rotN k v) = rot^[k] (unscale v) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [rotN]
    rw [rotZ_spec _ (by rw [sv_rotN k v h]; exact h), ih, Function.iterate_succ_apply']

/-- **Frames over several planes.** The displacement part of layer `j - 2 + n` is that of layer `j - 2` after `ex` turns. -/
theorem dl_iter (w : ℕ → Bool) (M : ℕ → P) (j : ℤ) (b : ℤ → Bool) (n : ℕ)
    (hb : ∀ k : ℕ, k < n → b ((k : ℤ) - 2) = letter w (j - 2 + k)) :
    ∀ D : P, dl w M (j - 2 + n) D = dl w M (j - 2) (rot^[ex b n] D) := by
  induction n with
  | zero => intro D; simp [ex]
  | succ n ih =>
    intro D
    have e1 : j - 2 + ((n + 1 : ℕ) : ℤ) = (j - 2 + n) + 1 := by push_cast; ring
    rw [e1, dl_succ, ih (fun k hk => hb k (by omega))]
    have hbn := hb n (by omega)
    simp only [ex]
    rw [hbn]
    by_cases h : letter w (j - 2 + n) = true
    · rw [if_pos h, if_pos h]
      exact congrArg (dl w M (j - 2)) (Function.iterate_succ_apply rot _ D).symm
    · rw [if_neg h, if_neg h, Nat.add_zero]

theorem f2_add (a b : P) : f2 (a + b) = f2 a + f2 b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; simp only [f2, Prod.mk_add_mk]; ring

theorem f2_dl (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (D : P) : f2 (dl w M m D) = f2 D := by
  have h : ∀ a b : P, f2 (a - b) = f2 a - f2 b := by
    intro a b; obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; simp only [f2, Prod.mk_sub_mk]; ring
  unfold dl gZ
  rw [h, f2_gw, f2_gw]
  simp [f2]

theorem f2_unscale (p : Z3) : f2 (unscale p) = (sv p : ℝ) / 6 := by
  obtain ⟨a, b, c⟩ := p; simp only [f2, unscale, sv]; push_cast; ring

theorem dl_zero (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) : dl w M m (unscale 0) = 0 := by
  have : unscale (0 : Z3) = 0 := by ext <;> simp [unscale]
  rw [this]; unfold dl; exact sub_self _

/-- The layer coordinate fixes kind and layer. -/
theorem lay_eq (w : ℕ → Bool) (M : ℕ → P) {t0 : ℤ × ℤ × ℤ} (ht0 : t0 ∈ fcc) (κ0 : Bool) (m : ℤ) (p : Z3)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) (hc : ptw w M t κ 0 = ptw w M t0 κ0 0 + dl w M m (unscale p)) :
    24 * idx t - bk κ = 24 * idx t0 - bk κ0 + sv p := by
  have hf := congrArg f2 hc
  rw [f2_add, f2_dl, f2_unscale, f2_ptw w M ht, f2_ptw w M ht0, sv_zero] at hf
  have h1 : ((24 * idx t - bk κ + 0 : ℤ) : ℝ) = ((24 * idx t0 - bk κ0 + 0 + sv p : ℤ) : ℝ) := by
    push_cast at hf ⊢; linarith
  have h2 : (24 * idx t - bk κ + 0 : ℤ) = 24 * idx t0 - bk κ0 + 0 + sv p := by exact_mod_cast h1
  omega

theorem kind_lay (κ0 κ : Bool) (j i : ℤ) (p : Z3) (h : 24 * i - bk κ = 24 * j - bk κ0 + sv p) :
    kindOf κ0 p = κ ∧ i = j + layOf κ0 p := by
  have key : ((sv p - bk κ0) % 24 = 9) ↔ κ = true := by
    cases κ <;> cases κ0 <;> simp only [bk, Bool.false_eq_true, eq_self_iff_true, iff_false, iff_true] at h ⊢ <;> omega
  refine ⟨?_, ?_⟩
  · unfold kindOf
    by_cases hc : (sv p - bk κ0) % 24 = 9
    · rw [decide_eq_true hc]; exact (key.mp hc).symm
    · rw [decide_eq_false hc]
      cases κ
      · rfl
      · exact absurd (key.mpr rfl) hc
  · unfold layOf
    cases κ <;> cases κ0 <;> simp only [bk] at h ⊢ <;> omega

theorem mem_two {X Y : List Z3} {f f' : Z3 → P} {g g' : Z3 → Z3} {R : Z3 → P} (h : ∀ v ∈ X, f v = R (g v))
    (h' : ∀ v ∈ Y, f' v = R (g' v)) (x : P) : x ∈ X.map f ++ Y.map f' ↔ ∃ q ∈ X.map g ++ Y.map g', x = R q := by
  simp only [List.mem_append, List.mem_map]
  constructor
  · rintro (⟨v, hv, rfl⟩ | ⟨v, hv, rfl⟩)
    · exact ⟨g v, Or.inl ⟨v, hv, rfl⟩, h v hv⟩
    · exact ⟨g' v, Or.inr ⟨v, hv, rfl⟩, h' v hv⟩
  · rintro ⟨q, (⟨v, hv, rfl⟩ | ⟨v, hv, rfl⟩), rfl⟩
    · exact Or.inl ⟨v, hv, h v hv⟩
    · exact Or.inr ⟨v, hv, h' v hv⟩

/-- **Transfer.** Let the piece `(t, κ)` of layer `j - 1`, `j` or `j + 1` (`j = idx t₀`) sit at the model point `p`, and let
`b` give the letters of the planes `j - 2, …, j + 1`. Then its kind and layer are read from `p`, the pieces touching it are
exactly the pieces at the model neighbours of `p`, and every model neighbour is a piece. -/
theorem transfer (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t0 : ℤ × ℤ × ℤ} (ht0 : t0 ∈ fcc) (κ0 : Bool)
    (b : ℤ → Bool) (hbL : ∀ k : ℤ, -2 ≤ k → k ≤ 1 → b k = letter w (idx t0 + k))
    (p : Z3) (hp : (3 : ℤ) ∣ sv p) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool)
    (hc : ptw w M t κ 0 = ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale p))
    (hd1 : idx t0 - 1 ≤ idx t) (hd2 : idx t ≤ idx t0 + 1) :
    kindOf κ0 p = κ ∧ idx t = idx t0 + layOf κ0 p ∧
    (∀ t' ∈ fcc, ∀ κ' : Bool, ((t', κ') ≠ (t, κ) ∧ touches (pieceSet w M t κ) (pieceSet w M t' κ')) ↔
      ∃ q ∈ mN b κ0 p, ptw w M t' κ' 0 = ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale q)) ∧
    (∀ q ∈ mN b κ0 p, (3 : ℤ) ∣ sv q ∧
      ∃ t' ∈ fcc, ∃ κ' : Bool, ptw w M t' κ' 0 = ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale q)) := by
  obtain ⟨hk, hl⟩ := kind_lay κ0 κ (idx t0) (idx t) p (lay_eq w M ht0 κ0 (idx t0 - 2) p ht κ hc)
  have hn1 : idx t = idx t0 - 2 + ((layOf κ0 p + 2).toNat : ℤ) := by omega
  have hn2 : idx t - 1 = idx t0 - 2 + ((layOf κ0 p + 1).toNat : ℤ) := by omega
  have h31 : (layOf κ0 p + 2).toNat ≤ 3 := by omega
  have h32 : (layOf κ0 p + 1).toNat ≤ 3 := by omega
  have hbt : letter w (idx t) = b (layOf κ0 p) := by rw [hbL (layOf κ0 p) (by omega) (by omega), hl]
  have hbc : letter w (idx t - 1) = b (layOf κ0 p - 1) := by
    rw [hbL (layOf κ0 p - 1) (by omega) (by omega)]; congr 1; omega
  have rel : ∀ n : ℕ, n ≤ 3 → ∀ m : ℤ, m = idx t0 - 2 + n → ∀ v : Z3, (3 : ℤ) ∣ sv v →
      ptw w M t κ 0 + dl w M m (unscale v) =
        ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale (p + rotN (ex b n) v)) := by
    intro n hn3 m hm v hv
    have hb' : ∀ k : ℕ, k < n → b ((k : ℤ) - 2) = letter w (idx t0 - 2 + k) := by
      intro k hk
      rw [hbL ((k : ℤ) - 2) (by omega) (by omega)]; congr 1; ring
    rw [hm, dl_iter w M (idx t0) b n hb', ← rotN_spec _ _ hv, hc, add_assoc, ← dl_add, ← unscale_add]
  obtain ⟨s3AB', -⟩ := rules_sv3 (b (layOf κ0 p)) κ
  obtain ⟨-, s3C'⟩ := rules_sv3 (b (layOf κ0 p - 1)) κ
  have d3 : ∀ v : Z3, sv v % 3 = 0 → (3 : ℤ) ∣ sv v := fun v h => Int.dvd_of_emod_eq_zero h
  refine ⟨hk, hl, ?_, ?_⟩
  · intro t' ht' κ'
    rw [contacts_explicit w M hM ht κ t' ht' κ', ← List.map_append]
    unfold mN
    rw [hbt, hbc, hk]
    exact mem_two (R := fun q => ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale q)) (fun v hv => rel _ h31 _ hn1 v (d3 v (s3AB' v hv)))
      (fun v hv => rel _ h32 _ hn2 v (d3 v (s3C' v hv))) _
  · intro q hq
    unfold mN at hq
    rw [hk, ← hbt, ← hbc] at hq
    obtain ⟨eAB, eC⟩ := contacts_exist w M hM ht κ
    have s1 : ∀ v ∈ RA (letter w (idx t)) κ ++ RB (letter w (idx t)) κ, (3 : ℤ) ∣ sv v := by
      intro v hv; rw [hbt] at hv; exact d3 v (s3AB' v hv)
    have s2 : ∀ v ∈ RC (letter w (idx t - 1)) κ, (3 : ℤ) ∣ sv v := by
      intro v hv; rw [hbc] at hv; exact d3 v (s3C' v hv)
    rcases List.mem_append.mp hq with h | h <;> obtain ⟨v, hv, rfl⟩ := List.mem_map.mp h
    · refine ⟨?_, ?_⟩
      · rw [sv_add, sv_rotN _ _ (s1 v hv)]; exact dvd_add hp (s1 v hv)
      · obtain ⟨t', ht', κ', he⟩ := eAB v hv
        exact ⟨t', ht', κ', by rw [he, rel _ h31 _ hn1 v (s1 v hv)]⟩
    · refine ⟨?_, ?_⟩
      · rw [sv_add, sv_rotN _ _ (s2 v hv)]; exact dvd_add hp (s2 v hv)
      · obtain ⟨t', ht', κ', he⟩ := eC v hv
        exact ⟨t', ht', κ', by rw [he, rel _ h32 _ hn2 v (s2 v hv)]⟩

/-- The centre piece sits at the model point `0`. -/
theorem centre_at_zero (w : ℕ → Bool) (M : ℕ → P) (t0 : ℤ × ℤ × ℤ) (κ0 : Bool) :
    ptw w M t0 κ0 0 = ptw w M t0 κ0 0 + dl w M (idx t0 - 2) (unscale 0) := by
  rw [dl_zero, add_zero]

end DictoStacking
