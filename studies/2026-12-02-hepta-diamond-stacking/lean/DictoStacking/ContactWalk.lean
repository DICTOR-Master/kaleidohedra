module

public import Mathlib
public import DictoStacking.ContactTen

@[expose] public section

/-!
# Proposition 4 (b), (c), step 1: frames across planes (paper #127)

The displacement part `dl m` of the motion of layer `m` is linear and keeps lengths (`dl_add`, `dl_sq`); across the plane
`s = 4m` it changes by the 60° turn exactly when the letter of the plane is h (`dl_succ`). The ten contacts of every piece are
its core moved by `dl` of integer rule vectors (`contacts_explicit`): with `dl_succ`, every piece within two steps of a given
piece sits at an integer position of one common frame, which is what the finite count of shells and walks needs.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh tH tHI)

theorem dl_add (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (D E : P) : dl w M m (D + E) = dl w M m D + dl w M m E := by
  unfold dl
  rw [gZ_add w M m D E]; unfold dl; abel

theorem dl_sq (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (D : P) : sq (dl w M m D) = sq D := by
  unfold dl gZ; rw [sq_gw, sub_zero]

/-- **Frames across a plane.** The displacement part of the next layer's motion is this layer's, after the 60° turn exactly
when the plane between them is h. -/
theorem dl_succ (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (D : P) :
    dl w M (m + 1) D = dl w M m (if letter w m = true then rot D else D) := by
  unfold dl; rw [gZ_succ]
  by_cases hl : letter w m = true
  · rw [if_pos hl, if_pos hl]; simp only [Equiv.trans_apply]
    show gZ w M m (turn (M m.toNat) D) - gZ w M m (turn (M m.toNat) 0) = _
    have h1 : turn (M m.toNat) D = turn (M m.toNat) 0 + rot D := by
      have := turn_add (M m.toNat) 0 D; rwa [zero_add] at this
    rw [h1, gZ_add]; unfold dl; abel
  · rw [if_neg hl, if_neg hl]

/-- **The ten contacts, explicitly.** The cores of the pieces touching the piece `(t, κ)` of layer `j` are its core moved by
`dl j` of the in-layer and top-plane rule vectors and by `dl (j - 1)` of the bottom-plane rule vectors (vectors ×6). -/
theorem contacts_explicit (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) :
    ∀ t' ∈ fcc, ∀ κ' : Bool, ((t', κ') ≠ (t, κ) ∧ touches (pieceSet w M t κ) (pieceSet w M t' κ')) ↔
      ptw w M t' κ' 0 ∈
        (RA (letter w (idx t)) κ).map (fun v => ptw w M t κ 0 + dl w M (idx t) (unscale v)) ++
        (RB (letter w (idx t)) κ).map (fun v => ptw w M t κ 0 + dl w M (idx t) (unscale v)) ++
        (RC (letter w (idx t - 1)) κ).map (fun v => ptw w M t κ 0 + dl w M (idx t - 1) (unscale v)) := by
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
  have hgA : (fun v => ptw w M t κ 0 + dl w M j (unscale v)) = (fun v => frame w M j (e + v)) := by
    funext v; rw [frame_add, ← hxe]
  have hgC : (fun v => ptw w M t κ 0 + dl w M (j - 1) (unscale v)) = (fun v => frame w M (j - 1) (f + v)) := by
    funext v; rw [frame_add, ← hxf]
  rw [hgA, hgC]
  intro t' ht' κ'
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
