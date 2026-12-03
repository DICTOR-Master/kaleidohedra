module

public import Mathlib
public import DictoStacking.ContactRule

@[expose] public section

/-!
# Proposition 4 (a): every piece touches exactly 10 pieces, in every stacking

A piece of layer `j` touches 7 pieces of its own layer, and across its top and bottom planes 2 and 1 (an H piece) or 1 and 2
(an HI piece), whatever the letters of the two planes. `ten_contacts` lists them by their cores.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh tH tHI)

/-- The rules: in the layer (`RA`), across the top plane (`RB`), across the bottom plane (`RC`), by the letter of the plane of
the window (`true` = h) and the kind of the piece (`true` = HI). -/
def RA : Bool → Bool → List Z3
  | true, false => touch_in_H | true, true => touch_in_HI | false, false => touch_inc_H | false, true => touch_inc_HI
def RB : Bool → Bool → List Z3
  | true, false => touch_h_lo_H | true, true => touch_h_lo_HI | false, false => touch_c_lo_H | false, true => touch_c_lo_HI
def RC : Bool → Bool → List Z3
  | true, false => touch_h_up_H | true, true => touch_h_up_HI | false, false => touch_c_up_H | false, true => touch_c_up_HI

/-- `j - lift` of the window of a piece's top plane (0 at h, -1 at c), and of its bottom plane (1 at h, 0 at c). -/
def dLo (b : Bool) : ℤ := if b then 0 else -1
def dUp (b : Bool) : ℤ := if b then 1 else 0

theorem RA_facts (b κ : Bool) : (RA b κ).Nodup ∧ (RA b κ).length = 7 ∧ (∀ v ∈ RA b κ, v.1 ≠ 0 ∨ v.2.1 ≠ 0 ∨ v.2.2 ≠ 0) ∧
    ∀ v ∈ RA b κ, 24 * dLo b - 24 < 24 * dLo b - bk κ + sv v ∧ 24 * dLo b - bk κ + sv v < 24 * dLo b := by
  cases b <;> cases κ <;> decide
theorem RB_facts (b κ : Bool) : (RB b κ).Nodup ∧ (RB b κ).length = (if κ then 1 else 2) ∧ (∀ v ∈ RB b κ, v.1 ≠ 0 ∨ v.2.1 ≠ 0 ∨ v.2.2 ≠ 0) ∧
    ∀ v ∈ RB b κ, 24 * dLo b < 24 * dLo b - bk κ + sv v ∧ 24 * dLo b - bk κ + sv v < 24 * dLo b + 24 := by
  cases b <;> cases κ <;> decide
theorem RC_facts (b κ : Bool) : (RC b κ).Nodup ∧ (RC b κ).length = (if κ then 2 else 1) ∧ (∀ v ∈ RC b κ, v.1 ≠ 0 ∨ v.2.1 ≠ 0 ∨ v.2.2 ≠ 0) ∧
    ∀ v ∈ RC b κ, 24 * dUp b - 48 < 24 * dUp b - bk κ + sv v ∧ 24 * dUp b - bk κ + sv v < 24 * dUp b - 24 := by
  cases b <;> cases κ <;> decide

theorem lift_lo (w : ℕ → Bool) (j : ℤ) : j - lift w j = dLo (letter w j) := by
  unfold lift dLo; split_ifs <;> simp_all
theorem lift_up (w : ℕ → Bool) (j : ℤ) : j - lift w (j - 1) = dUp (letter w (j - 1)) := by
  unfold lift dUp; split_ifs <;> simp_all <;> omega

/-- The class rules, by letter and kind. -/
theorem clsA (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dLo b - bk κ) (hv0 : v ≠ 0) (hT : inTh (e + v))
    (hlo : 24 * dLo b - 24 < sv (e + v)) (hhi : sv (e + v) < 24 * dLo b) :
    touches (refPiece e) (refPiece (e + v)) ↔ v ∈ RA b κ := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dLo, bk, Bool.false_eq_true, ↓reduceIte] at hs hlo hhi <;> simp only [RA]
  · exact cls_inc_H _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_inc_HI _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_in_H _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_in_HI _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)

theorem clsB (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dLo b - bk κ) (hv0 : v ≠ 0) (hT : inTh (e + v))
    (hlo : 24 * dLo b < sv (e + v)) (hhi : sv (e + v) < 24 * dLo b + 24) :
    touches (refPiece e) (refPiece (e + v)) ↔ v ∈ RB b κ := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dLo, bk, Bool.false_eq_true, ↓reduceIte] at hs hlo hhi <;> simp only [RB]
  · exact cls_c_lo_H _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_c_lo_HI _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_h_lo_H _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_h_lo_HI _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)

theorem clsC (b κ : Bool) (e v : Z3) (he : inTh e) (hs : sv e = 24 * dUp b - bk κ) (hv0 : v ≠ 0) (hT : inTh (e + v))
    (hlo : 24 * dUp b - 48 < sv (e + v)) (hhi : sv (e + v) < 24 * dUp b - 24) :
    touches (refPiece e) (refPiece (e + v)) ↔ v ∈ RC b κ := by
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dUp, bk, Bool.false_eq_true, ↓reduceIte] at hs hlo hhi <;> simp only [RC]
  · exact cls_c_up_H _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_c_up_HI _ v ⟨by simp only [inTh, reg, isH, isHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT (by omega) (by omega)
  · exact cls_h_up_H _ v ⟨by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT
      (by omega) (by omega)
  · exact cls_h_up_HI _ v ⟨by simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢; omega, by omega⟩ hv0 hT
      (by omega) (by omega)

/-- A piece lies in its slab. -/
theorem pieceSet_slab (w : ℕ → Bool) (M : ℕ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) {p : P}
    (hp : p ∈ pieceSet w M t κ) : 4 * (idx t : ℝ) - 4 ≤ f2 p ∧ f2 p ≤ 4 * (idx t : ℝ) := by
  have h1 : shift ((gZ w M (idx t)).symm p) t ∈ H0 ∨ shift ((gZ w M (idx t)).symm p) t ∈ HI0 := by
    simp only [pieceSet, Set.mem_ofPred_eq] at hp; cases κ <;> simp_all
  obtain ⟨hd, hlo, hhi⟩ := free_planes ht h1
  have hf : f2 ((gZ w M (idx t)).symm p) = f2 p := by
    have := f2_gw w M ((idx t) - 1).toNat ((gZ w M (idx t)).symm p)
    unfold gZ at this ⊢; rw [Equiv.apply_symm_apply] at this; exact this.symm
  rw [hf] at hlo hhi
  have hi : ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) = 4 * (idx t : ℝ) := by
    have : t.1 - t.2.1 - t.2.2 = 4 * idx t := by simp only [idx]; omega
    rw [this]; push_cast; ring
  rw [hi] at hlo hhi
  exact ⟨hlo, hhi⟩

theorem f2_frame_layer (w : ℕ → Bool) (M : ℕ → P) (m jT : ℤ) (e : Z3) (h1 : 24 * (jT - lift w m) - 24 < sv e)
    (h2 : sv e < 24 * (jT - lift w m)) : 4 * (jT : ℝ) - 4 < f2 (frame w M m e) ∧ f2 (frame w M m e) < 4 * (jT : ℝ) := by
  rw [f2_frame]
  have a1 : ((24 * (jT - lift w m) - 24 : ℤ) : ℝ) < (sv e : ℝ) := by exact_mod_cast h1
  have a2 : (sv e : ℝ) < ((24 * (jT - lift w m) : ℤ) : ℝ) := by exact_mod_cast h2
  push_cast at a1 a2
  constructor <;> linarith

theorem idx_of_f2 (w : ℕ → Bool) (M : ℕ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) (jT : ℤ)
    (h : 4 * (jT : ℝ) - 4 < f2 (ptw w M t κ 0) ∧ f2 (ptw w M t κ 0) < 4 * (jT : ℝ)) : idx t = jT := by
  rw [f2_ptw w M ht, sv_zero] at h
  have hbk := bk_cases κ
  have i1 : 24 * jT - 24 < 24 * idx t - bk κ + 0 := by
    have : ((24 * jT - 24 : ℤ) : ℝ) < ((24 * idx t - bk κ + 0 : ℤ) : ℝ) := by push_cast at h ⊢; linarith [h.1]
    exact_mod_cast this
  have i2 : 24 * idx t - bk κ + 0 < 24 * jT := by
    have : ((24 * idx t - bk κ + 0 : ℤ) : ℝ) < ((24 * jT : ℤ) : ℝ) := by push_cast at h ⊢; linarith [h.2]
    exact_mod_cast this
  omega

/-- **Proposition 4 (a).** In the tiling of every word whose axes are crossing bonds, every piece touches exactly ten pieces
along a positive area; they are listed by their cores. -/
theorem ten_contacts (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) :
    ∃ L : List P, L.length = 10 ∧ L.Nodup ∧ ∀ t' ∈ fcc, ∀ κ' : Bool,
      ((t', κ') ≠ (t, κ) ∧ touches (pieceSet w M t κ) (pieceSet w M t' κ')) ↔ ptw w M t' κ' 0 ∈ L := by
  set j := idx t with hj
  obtain ⟨e, he, -, hs, hxe, hpe⟩ := pieceSet_ref w M hM j t ht κ (Or.inl rfl)
  obtain ⟨f, hf, -, hsf, hxf, hpf⟩ := pieceSet_ref w M hM (j - 1) t ht κ (Or.inr (by ring))
  set b := letter w j with hb
  set c := letter w (j - 1) with hc
  have hsA : sv e = 24 * dLo b - bk κ := by rw [hs, ← hj, lift_lo]
  have hsC : sv f = 24 * dUp c - bk κ := by rw [hsf, ← hj, lift_up]
  have hLj : j - lift w j = dLo b := lift_lo w j
  have hLc : j - lift w (j - 1) = dUp c := lift_up w j
  obtain ⟨nA, lA, zA, rA⟩ := RA_facts b κ
  obtain ⟨nB, lB, zB, rB⟩ := RB_facts b κ
  obtain ⟨nC, lC, zC, rC⟩ := RC_facts c κ
  have nz : ∀ (R : List Z3), (∀ v ∈ R, v.1 ≠ 0 ∨ v.2.1 ≠ 0 ∨ v.2.2 ≠ 0) → ∀ v ∈ R, v ≠ 0 := by
    intro R hR v hv h0; have := hR v hv; rw [h0] at this; simp at this
  replace zA := nz _ zA; replace zB := nz _ zB; replace zC := nz _ zC
  -- the three groups
  have gA := group w M hM j j (Or.inl rfl) ht e hxe hpe (RA b κ)
    (fun v hv0 hT hlo hhi => clsA b κ e v he hsA hv0 hT (by rw [hLj] at hlo; exact hlo) (by rw [hLj] at hhi; exact hhi)) zA
  have gB := group w M hM j (j + 1) (Or.inr rfl) ht e hxe hpe (RB b κ)
    (fun v hv0 hT hlo hhi => clsB b κ e v he hsA hv0 hT (by rw [show j + 1 - lift w j = dLo b + 1 by omega] at hlo; omega)
      (by rw [show j + 1 - lift w j = dLo b + 1 by omega] at hhi; omega)) zB
  have gC := group w M hM (j - 1) (j - 1) (Or.inl rfl) ht f hxf hpf (RC c κ)
    (fun v hv0 hT hlo hhi => clsC c κ f v hf hsC hv0 hT (by rw [show j - 1 - lift w (j - 1) = dUp c - 1 by omega] at hlo; omega)
      (by rw [show j - 1 - lift w (j - 1) = dUp c - 1 by omega] at hhi; omega)) zC
  -- the layers of the listed cores
  have layA : ∀ v ∈ RA b κ, 4 * (j : ℝ) - 4 < f2 (frame w M j (e + v)) ∧ f2 (frame w M j (e + v)) < 4 * (j : ℝ) := by
    intro v hv; apply f2_frame_layer; all_goals (rw [sv_add, hsA, hLj]; have := rA v hv; omega)
  have layB : ∀ v ∈ RB b κ, 4 * ((j + 1 : ℤ) : ℝ) - 4 < f2 (frame w M j (e + v)) ∧
      f2 (frame w M j (e + v)) < 4 * ((j + 1 : ℤ) : ℝ) := by
    intro v hv; apply f2_frame_layer; all_goals (rw [sv_add, hsA, show j + 1 - lift w j = dLo b + 1 by omega]; have := rB v hv; omega)
  have layC : ∀ v ∈ RC c κ, 4 * ((j - 1 : ℤ) : ℝ) - 4 < f2 (frame w M (j - 1) (f + v)) ∧
      f2 (frame w M (j - 1) (f + v)) < 4 * ((j - 1 : ℤ) : ℝ) := by
    intro v hv; apply f2_frame_layer
    all_goals (rw [sv_add, hsC, show j - 1 - lift w (j - 1) = dUp c - 1 by omega]; have := rC v hv; omega)
  refine ⟨(RA b κ).map (fun v => frame w M j (e + v)) ++ (RB b κ).map (fun v => frame w M j (e + v)) ++
    (RC c κ).map (fun v => frame w M (j - 1) (f + v)), ?_, ?_, ?_⟩
  · simp only [List.length_append, List.length_map, lA, lB, lC]; cases κ <;> rfl
  · have injA : Function.Injective (fun v => frame w M j (e + v)) := fun a b h => add_left_cancel (frame_inj w M j h)
    have injC : Function.Injective (fun v => frame w M (j - 1) (f + v)) :=
      fun a b h => add_left_cancel (frame_inj w M (j - 1) h)
    rw [List.nodup_append, List.nodup_append]
    refine ⟨⟨nA.map injA, nB.map injA, ?_⟩, nC.map injC, ?_⟩
    · intro x hx y hy hxy; subst hxy
      obtain ⟨v, hv, rfl⟩ := List.mem_map.mp hx
      obtain ⟨u, hu, hu'⟩ := List.mem_map.mp hy
      have h1 := layA v hv; have h2 := layB u hu; rw [hu'] at h2; push_cast at h2; linarith [h1.2, h2.1]
    · intro x hx y hy hxy; subst hxy
      obtain ⟨u, hu, hu'⟩ := List.mem_map.mp hy
      have h3 := layC u hu; rw [hu'] at h3; push_cast at h3
      rcases List.mem_append.mp hx with hx | hx
      · obtain ⟨v, hv, rfl⟩ := List.mem_map.mp hx; have h1 := layA v hv; linarith [h1.1, h3.2]
      · obtain ⟨v, hv, rfl⟩ := List.mem_map.mp hx; have h2 := layB v hv; push_cast at h2; linarith [h2.1, h3.2]
  · intro t' ht' κ'
    simp only [List.mem_append, List.mem_map]
    constructor
    · rintro ⟨hne, htch⟩
      -- a common point puts the two pieces in neighbouring slabs
      obtain ⟨a, _, _, ha, ha', _⟩ := id htch
      have s1 := pieceSet_slab w M ht κ ha
      have s2 := pieceSet_slab w M ht' κ' ha'
      have hj' : idx t' = j ∨ idx t' = j + 1 ∨ idx t' = j - 1 := by
        rw [← hj] at s1
        have c1 : ((idx t' : ℤ) : ℝ) ≤ (j : ℝ) + 1 := by linarith [s1.2, s2.1]
        have c2 : (j : ℝ) ≤ ((idx t' : ℤ) : ℝ) + 1 := by linarith [s1.1, s2.2]
        have d1 : idx t' ≤ j + 1 := by exact_mod_cast c1
        have d2 : j ≤ idx t' + 1 := by exact_mod_cast c2
        omega
      rcases hj' with h | h | h
      · obtain ⟨v, hv, hpv⟩ := (gA t' ht' κ' h).mp ⟨hne, htch⟩; exact Or.inl (Or.inl ⟨v, hv, hpv.symm⟩)
      · obtain ⟨v, hv, hpv⟩ := (gB t' ht' κ' h).mp ⟨hne, htch⟩; exact Or.inl (Or.inr ⟨v, hv, hpv.symm⟩)
      · obtain ⟨v, hv, hpv⟩ := (gC t' ht' κ' h).mp ⟨hne, htch⟩; exact Or.inr ⟨v, hv, hpv.symm⟩
    · rintro ((⟨v, hv, hpv⟩ | ⟨v, hv, hpv⟩) | ⟨v, hv, hpv⟩)
      · have h := idx_of_f2 w M ht' κ' j (by rw [← hpv]; exact layA v hv)
        exact (gA t' ht' κ' h).mpr ⟨v, hv, hpv.symm⟩
      · have h := idx_of_f2 w M ht' κ' (j + 1) (by rw [← hpv]; exact layB v hv)
        exact (gB t' ht' κ' h).mpr ⟨v, hv, hpv.symm⟩
      · have h := idx_of_f2 w M ht' κ' (j - 1) (by rw [← hpv]; exact layC v hv)
        exact (gC t' ht' κ' h).mpr ⟨v, hv, hpv.symm⟩

end DictoStacking
