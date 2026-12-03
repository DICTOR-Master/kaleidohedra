module

public import Mathlib
public import DictoStacking.ContactRef

@[expose] public section

/-!
# Every piece touches exactly 10 pieces, in every stacking (paper #127, Proposition 4 (a))

The pieces of the tiling of a word (`pieceSet`: the piece `H0 + t` or `HI0 + t` moved with its layer) are the images of the
reference pieces under the rigid frames of `composition` (`pieceSet_ref`), and a frame keeps contacts (`touches_image`). So the
pieces touching a given piece are read from the contact rule of the reference tiling (`ContactRef`): in its own layer (window
of its top plane), across its top plane (the same window) and across its bottom plane (the window of that plane).

* `ten_contacts`: for every word with crossing-bond axes and every piece, the pieces touching it along a positive area are exactly
  ten, listed by their cores.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh inThM back3M ex3 div3 tH tHI any_axis)

/-- The piece at the lattice vector `t` (`H0 + t`, or `HI0 + t` for `κ = true`), moved with its layer. -/
noncomputable def pieceSet (w : ℕ → Bool) (M : ℕ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) : Set P :=
  {p | shift ((gZ w M (idx t)).symm p) t ∈ (if κ then HI0 else H0)}

/-- The frame of `composition` on real points (coordinates ×6), and its inverse. -/
noncomputable def frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (q : P) : P :=
  gZ w M m (q.1 / 6, (q.2.1 - 12 * lift w m) / 6, (q.2.2 - 12 * lift w m) / 6)
noncomputable def frameInv (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (p : P) : P :=
  (6 * ((gZ w M m).symm p).1, 6 * ((gZ w M m).symm p).2.1 + 12 * lift w m, 6 * ((gZ w M m).symm p).2.2 + 12 * lift w m)

theorem frameR_frameInv (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (p : P) : frameR w M m (frameInv w M m p) = p := by
  unfold frameR frameInv
  have : ((6 * ((gZ w M m).symm p).1) / 6, (6 * ((gZ w M m).symm p).2.1 + 12 * lift w m - 12 * lift w m) / 6,
      (6 * ((gZ w M m).symm p).2.2 + 12 * lift w m - 12 * lift w m) / 6) = (gZ w M m).symm p := by
    obtain ⟨a, b, c⟩ := (gZ w M m).symm p
    simp only [Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩
  rw [this, Equiv.apply_symm_apply]

theorem frameInv_frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (q : P) : frameInv w M m (frameR w M m q) = q := by
  unfold frameR frameInv
  rw [Equiv.symm_apply_apply]
  obtain ⟨a, b, c⟩ := q
  simp only [Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

theorem mem_image_frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (S : Set P) (p : P) :
    p ∈ frameR w M m '' S ↔ frameInv w M m p ∈ S := by
  constructor
  · rintro ⟨q, hq, rfl⟩; rwa [frameInv_frameR]
  · intro h; exact ⟨_, h, frameR_frameInv w M m p⟩

theorem frame_eq_frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (e : Z3) : frame w M m e = frameR w M m (castZ e) := by
  unfold frame frameR
  congr 1
  obtain ⟨a, b, c⟩ := e
  simp only [unscale, castZ, Prod.mk_add_mk, Prod.mk.injEq]; push_cast; refine ⟨by ring, by ring, by ring⟩

theorem frameR_sq (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (q q' : P) :
    sq (frameR w M m q - frameR w M m q') = (1 / 36) * sq (q - q') := by
  unfold frameR gZ; rw [sq_gw]
  obtain ⟨a, b, c⟩ := q; obtain ⟨a', b', c'⟩ := q'
  simp only [sq, Prod.mk_sub_mk]; ring

theorem frameR_inj (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) : Function.Injective (frameR w M m) := by
  intro q q' h
  have := congrArg (frameInv w M m) h
  rwa [frameInv_frameR, frameInv_frameR] at this

/-- A frame keeps contacts. -/
theorem touches_frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (A B : Set P) :
    touches (frameR w M m '' A) (frameR w M m '' B) ↔ touches A B :=
  touches_image _ (frameR_inj w M m) (1 / 36) (by norm_num) (frameR_sq w M m) A B

theorem castZ_rotZ (d : Z3) (h : (3 : ℤ) ∣ sv d) : castZ (rotZ d) = rot (castZ d) := by
  have := rotZ_spec d h
  obtain ⟨a, b, c⟩ := d
  simp only [unscale, rot, castZ, Prod.mk.injEq] at this ⊢
  obtain ⟨h1, h2, h3⟩ := this
  refine ⟨by linarith, by linarith, by linarith⟩

/-! ## The pieces of the word are frame images of reference pieces -/

theorem pieceSet_lower (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (t : ℤ × ℤ × ℤ) (κ : Bool)
    (hi : idx t = m ∨ (idx t = m + 1 ∧ letter w m = false))
    (hs : shapeOf (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) = if κ then SHIn else SHn) :
    pieceSet w M t κ = frameR w M m '' refPiece (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) := by
  have hg : gZ w M (idx t) = gZ w M m := by
    rcases hi with h | ⟨h, hl⟩
    · rw [h]
    · rw [h, gZ_succ]; simp [hl]
  ext p
  rw [mem_image_frameR]
  simp only [pieceSet, Set.mem_ofPred_eq, hg]
  unfold frameInv
  generalize (gZ w M m).symm p = x
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨t1, t2, t3⟩ := t
  cases κ
  · simp only [Bool.false_eq_true, ↓reduceIte] at hs ⊢
    rw [ineqs_SHn _ _ hs]
    simp only [H0, Set.mem_ofPred_eq, f1, f2, f3, f4, shift, bZ, bk, Prod.mk_add_mk]
    push_cast
    constructor
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
  · simp only [↓reduceIte] at hs ⊢
    rw [ineqs_SHIn _ _ hs]
    simp only [HI0, Set.mem_ofPred_eq, f1, f2, f3, f4, shift, bZ, bk, Prod.mk_add_mk]
    push_cast
    constructor
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

set_option maxHeartbeats 2000000 in
theorem pieceSet_upper (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (t : ℤ × ℤ × ℤ) (κ : Bool)
    (hl : letter w m = true) (hi : idx t = m + 1) (p : Z3) (hMp : M m.toNat = unscale (p + (3, -3, -3)))
    (hq : (3 : ℤ) ∣ sv (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))))
    (hs : shapeOf (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
      rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) = if κ then STHIn else STHn) :
    pieceSet w M t κ = frameR w M m '' refPiece (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
      rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) := by
  have hg : gZ w M (idx t) = (turnEquiv (M m.toNat)).trans (gZ w M m) := by
    rw [hi, gZ_succ]; simp [hl]
  have hL : lift w m = m := by simp [lift, hl]
  ext q
  rw [mem_image_frameR]
  simp only [pieceSet, Set.mem_ofPred_eq, hg, Equiv.symm_trans_apply]
  have hti : ∀ y, (turnEquiv (M m.toNat)).symm y = turnInv (M m.toNat) y := fun _ => rfl
  rw [hti, hMp]
  unfold frameInv
  rw [hL]
  generalize (gZ w M m).symm q = x
  have hce : castZ (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
      rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) =
      castZ (p + (0, 12 * m, 12 * m) + (3, -3, -3)) +
        rot (castZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) := by
    rw [← castZ_rotZ _ hq]
    generalize rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))) = r
    obtain ⟨r1, r2, r3⟩ := r; obtain ⟨p1, p2, p3⟩ := p
    simp only [castZ, Prod.mk_add_mk, Prod.mk.injEq]; push_cast; refine ⟨by ring, by ring, by ring⟩
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨t1, t2, t3⟩ := t; obtain ⟨p1, p2, p3⟩ := p
  cases κ
  · simp only [Bool.false_eq_true, ↓reduceIte] at hs ⊢
    rw [ineqs_STHn _ _ hs]
    have c1 := congrArg Prod.fst hce
    have c2 := congrArg (fun z : P => z.2.1) hce
    have c3 := congrArg (fun z : P => z.2.2) hce
    simp only [castZ] at c1 c2 c3
    rw [c1, c2, c3]
    simp only [H0, Set.mem_ofPred_eq, f1, f2, f3, f4, shift, bZ, bk, turnInv, rotInv, rot, unscale, castZ, Prod.mk_add_mk,
      Prod.mk_sub_mk, Prod.fst_add, Prod.snd_add]
    push_cast
    constructor
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
  · simp only [↓reduceIte] at hs ⊢
    rw [ineqs_STHIn _ _ hs]
    have c1 := congrArg Prod.fst hce
    have c2 := congrArg (fun z : P => z.2.1) hce
    have c3 := congrArg (fun z : P => z.2.2) hce
    simp only [castZ] at c1 c2 c3
    rw [c1, c2, c3]
    simp only [HI0, Set.mem_ofPred_eq, f1, f2, f3, f4, shift, bZ, bk, turnInv, rotInv, rot, unscale, castZ, Prod.mk_add_mk,
      Prod.mk_sub_mk, Prod.fst_add, Prod.snd_add]
    push_cast
    constructor
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩
    · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
      exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

/-- Every piece of the two layers at the plane `s = 4m` is the frame image of the reference piece of its label. -/
theorem pieceSet_ref (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (t : ℤ × ℤ × ℤ) (ht : t ∈ fcc) (κ : Bool)
    (hi : idx t = m ∨ idx t = m + 1) :
    ∃ e, inTh e ∧ win (letter w m) e ∧ sv e = 24 * (idx t - lift w m) - bk κ ∧ ptw w M t κ 0 = frame w M m e ∧
      pieceSet w M t κ = frameR w M m '' refPiece e := by
  obtain ⟨e1, he1, hw1, hs1, hpt1⟩ := piece_ref w M hM m t ht κ hi
  have hx1 : ptw w M t κ 0 = frame w M m e1 := by rw [hpt1 0 dvd_sv_zero, Kf_zero, add_zero]
  refine ⟨e1, he1, hw1, hs1, hx1, ?_⟩
  have hsv := sv_bZ t κ ht
  have hbk := bk_cases κ
  by_cases hc : idx t = m ∨ letter w m = false
  · have hi' : idx t = m ∨ (idx t = m + 1 ∧ letter w m = false) := by
      rcases hc with h | h
      · exact Or.inl h
      · rcases hi with h' | h'
        · exact Or.inl h'
        · exact Or.inr ⟨h', h⟩
    have hx2 : ptw w M t κ 0 = frame w M m (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) := by
      rw [ptw_lower w M m t κ 0 hi', add_zero]
    have he : e1 = bZ t κ + (0, 12 * lift w m, 12 * lift w m) := frame_inj w M m (hx1.symm.trans hx2)
    rw [he]
    apply pieceSet_lower w M m t κ hi'
    have hs2 : sv (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) = 24 * (idx t - lift w m) - bk κ := by
      rw [← he]; exact hs1
    have hneg : sv (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) < 0 := by
      rw [hs2]
      have : idx t ≤ lift w m := by
        unfold lift; split_ifs with hl
        · rcases hi' with h | ⟨h, h'⟩
          · omega
          · rw [hl] at h'; simp at h'
        · omega
      omega
    unfold shapeOf; rw [if_pos hneg]
    cases κ
    · simp only [bk] at hs2; rw [if_pos (by omega)]; rfl
    · simp only [bk] at hs2; rw [if_neg (by omega)]; rfl
  · push Not at hc
    obtain ⟨hne, hl⟩ := hc
    have hl' : letter w m = true := by simpa using hl
    have hidx : idx t = m + 1 := by omega
    have hm1 : 1 ≤ m ∧ w m.toNat = true := by simpa [letter] using hl'
    obtain ⟨p, hpH, hpsv, hMp⟩ := hM m.toNat (by omega) hm1.2
    have hmn : (m.toNat : ℤ) = m := Int.toNat_of_nonneg (by omega)
    rw [hmn] at hpsv
    have hsvq : sv (bZ t κ + (0, 12 * m, 12 * m)) = 24 - bk κ := by
      rw [sv_add, hsv, hidx]; simp only [sv]; ring
    have hsvMs : sv (p + (0, 12 * m, 12 * m) + (3, -3, -3)) = 0 := by
      rw [sv_add, sv_add, hpsv]; simp only [sv]; ring
    have h3 : (3 : ℤ) ∣ sv (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))) := by
      rw [sv_sub, hsvq, hsvMs]; rcases hbk with h | h <;> rw [h] <;> norm_num
    have hx2 := ptw_upper w M m t κ 0 hl' hidx p hMp h3 dvd_sv_zero
    rw [rotZ_zero, add_zero] at hx2
    have he := frame_inj w M m (hx1.symm.trans hx2)
    rw [he]
    apply pieceSet_upper w M m t κ hl' hidx p hMp h3
    have hsve : sv (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
        rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) = 24 - bk κ := by
      rw [sv_add, sv_rotZ _ h3, sv_sub, hsvq, hsvMs]; ring
    unfold shapeOf
    rw [if_neg (by rw [hsve]; omega)]
    cases κ
    · simp only [bk] at hsve; rw [if_pos (by omega)]; rfl
    · simp only [bk] at hsve; rw [if_neg (by omega)]; rfl

/-! ## From the reference rule to the pieces of the word -/

/-- One group of contacts: pieces of the layer `jT` (in the window of the plane `s = 4m`) touching the piece `(t, κ)` whose
label is `e`, read from a reference rule `R`. -/
theorem group (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m jT : ℤ) (hj : jT = m ∨ jT = m + 1)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) {κ : Bool} (e : Z3) (hxe : ptw w M t κ 0 = frame w M m e)
    (hpe : pieceSet w M t κ = frameR w M m '' refPiece e) (R : List Z3)
    (cls : ∀ v, v ≠ 0 → inTh (e + v) → 24 * (jT - lift w m) - 24 < sv (e + v) → sv (e + v) < 24 * (jT - lift w m) →
      (touches (refPiece e) (refPiece (e + v)) ↔ v ∈ R))
    (hR : ∀ v ∈ R, v ≠ 0) :
    ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = jT →
      (((t', κ') ≠ (t, κ) ∧ touches (pieceSet w M t κ) (pieceSet w M t' κ')) ↔
        ∃ v ∈ R, ptw w M t' κ' 0 = frame w M m (e + v)) := by
  intro t' ht' κ' hj'
  obtain ⟨e', he', -, hs', hx', hp'⟩ := pieceSet_ref w M hM m t' ht' κ' (by rw [hj']; exact hj)
  rw [hpe, hp', touches_frameR]
  obtain ⟨v, rfl⟩ : ∃ v, e' = e + v := ⟨e' - e, by abel⟩
  have hbk := bk_cases κ'
  have hlo : 24 * (jT - lift w m) - 24 < sv (e + v) := by rw [hs', hj']; omega
  have hhi : sv (e + v) < 24 * (jT - lift w m) := by rw [hs', hj']; omega
  constructor
  · rintro ⟨hne, htch⟩
    have hv0 : v ≠ 0 := by
      rintro rfl
      apply hne
      exact core_inj w M ht' ht (by rw [hx', hxe, add_zero])
    exact ⟨v, (cls v hv0 he' hlo hhi).mp htch, hx'⟩
  · rintro ⟨v0, hv0, heq⟩
    have hvv : v = v0 := by
      have := frame_inj w M m (hx'.symm.trans heq)
      exact add_left_cancel this
    subst hvv
    refine ⟨fun h => ?_, (cls v (hR v hv0) he' hlo hhi).mpr hv0⟩
    simp only [Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    apply hR v hv0
    have := frame_inj w M m (hx'.symm.trans hxe)
    have h2 : e + v - e = e - e := by rw [this]
    simpa using h2

end DictoStacking
