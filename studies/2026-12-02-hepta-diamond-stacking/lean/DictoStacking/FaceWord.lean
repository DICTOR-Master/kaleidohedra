module

public import Mathlib
public import DictoStacking.FaceShare
public import DictoStacking.ContactBall

@[expose] public section

/-!
# Proposition 3 for every word: the faces in the layer planes (paper #127)

`faceIn w M t κ m` is the set of points of the piece `(t, κ)` of the word's tiling in the plane `x - y - z = 4m`. Every piece of
the two layers at that plane is the frame image of a reference piece (`pieceSet_ref`), and the reference label of a piece is a
plane-lattice translate of one of the eight reference labels of `FaceShare` (`class_lo`, `class_up`); a plane-lattice translation
moves the face in its plane (`face3_shift`). So (`faces_top`, `faces_bot`): the face of a piece in its top (bottom) plane is
`frameR m '' ((· + d) '' F)`, `F` the reference face of its class, and the face of each piece touching it across that plane is the
image of the reference partner face under the SAME map; the touching pieces across the plane correspond exactly to the rule vectors
`RB` (`RC`). The map is a translation inside the plane followed by a frame (`frameR_sq`: all squared distances times 1/36), so the
shares of `FaceShare` (`share_*`: shoelace areas of certified vertex cycles, in the plane coordinates `(y, z)`) are the shares of
the faces of every word.

* `prop3_h`: at an h plane the top face of every `HI0` piece below the plane is the bottom face of the piece touching it across the
  plane, and the bottom face of every `H0` piece above the plane is the top face of the piece touching it across the plane (the
  triangles meet whole); such a piece exists.
* `prop3_c`: at a c plane these faces lie inside the face of the piece touching them across the plane (the triangle lies on the
  pentagon); such a piece exists.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh tH tHI)

/-- The points of the piece `(t, κ)` of the word's tiling in the plane `x - y - z = 4m`. -/
noncomputable def faceIn (w : ℕ → Bool) (M : ℕ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) (m : ℤ) : Set P :=
  {p | p ∈ pieceSet w M t κ ∧ f2 p = 4 * m}

/-- The points of the reference piece with core `e` in the plane `s = c` (coordinates ×6). -/
def face3 (c : ℤ) (e : Z3) : Set P := {p | p ∈ refPiece e ∧ f2 p = c}

theorem face3_emb (c : ℤ) (e : Z3) : face3 c e = emb c '' Poly (faceH c e) := face_set c e

theorem f2_frameR (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (q : P) :
    f2 (frameR w M m q) = f2 q / 6 + 4 * (lift w m : ℝ) := by
  unfold frameR gZ; rw [f2_gw]
  obtain ⟨a, b, c⟩ := q
  simp only [f2]; ring

theorem f2_castZ (d : Z3) : f2 (castZ d) = (sv d : ℝ) := by
  obtain ⟨a, b, c⟩ := d
  simp only [f2, castZ, sv]; push_cast; ring

/-- The face of a piece of the word in the plane `s = 4m` is the frame image of its reference face. -/
theorem faceIn_ref (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) {t : ℤ × ℤ × ℤ} {κ : Bool} {e : Z3}
    (hpe : pieceSet w M t κ = frameR w M m '' refPiece e) :
    faceIn w M t κ m = frameR w M m '' face3 (24 * (m - lift w m)) e := by
  ext p
  simp only [faceIn, face3, hpe, Set.mem_ofPred_eq, Set.mem_image]
  constructor
  · rintro ⟨⟨q, hq, rfl⟩, hs⟩
    refine ⟨q, ⟨hq, ?_⟩, rfl⟩
    rw [f2_frameR] at hs
    push_cast
    linarith
  · rintro ⟨q, ⟨hq, hs⟩, rfl⟩
    refine ⟨⟨q, hq, rfl⟩, ?_⟩
    rw [f2_frameR, hs]
    push_cast
    ring

/-- **Plane-lattice shift.** Moving the core by a vector `d` with `s(d) = 0` and the same shape moves its face in the plane by `d`. -/
theorem face3_shift (c : ℤ) (x d : Z3) (hd : sv d = 0) (hsh : shapeOf (x + d) = shapeOf x) :
    face3 c (x + d) = (fun p => p + castZ d) '' face3 c x := by
  have h0 : f2 (castZ d) = 0 := by rw [f2_castZ, hd]; simp
  ext p
  simp only [face3, refPiece_shift x d hsh, Set.mem_ofPred_eq, Set.mem_image]
  constructor
  · rintro ⟨⟨q, hq, rfl⟩, hs⟩
    refine ⟨q, ⟨hq, ?_⟩, rfl⟩
    rw [f2_add, h0, add_zero] at hs
    exact hs
  · rintro ⟨q, ⟨hq, hs⟩, rfl⟩
    exact ⟨⟨q, hq, rfl⟩, by rw [f2_add, h0, add_zero, hs]⟩

/-! ## The reference labels and their classes -/

/-- The reference labels of `FaceShare`: below the plane (`baseLo`, top faces) and above it (`baseUp`, bottom faces), by the
letter of the plane (`true` = h) and the kind of the piece (`true` = HI). -/
def baseLo : Bool → Bool → Z3
  | true, false => (9, 9, 9) | true, true => (15, 15, 15) | false, false => (9, 21, 21) | false, true => (15, 27, 27)
def baseUp : Bool → Bool → Z3
  | true, false => (1, -7, -7) | true, true => (3, -9, 3) | false, false => (9, 9, 9) | false, true => (15, 15, 15)

theorem plane_of (base e : Z3) (h : (e.1 - base.1) % 12 = 0 ∧ (e.2.2 - base.2.2) % 12 = 0 ∧ sv e = sv base) :
    ∃ d : Z3, sv d = 0 ∧ (∀ x : Z3, shapeOf (x + d) = shapeOf x) ∧ e = base + d := by
  obtain ⟨a, b, c⟩ := e; obtain ⟨a0, b0, c0⟩ := base
  simp only [sv] at h
  refine ⟨(12 * ((a - a0) / 12), 12 * ((a - a0) / 12 - (c - c0) / 12), 12 * ((c - c0) / 12)), ?_,
    fun x => shapeOf_plane x ((c - c0) / 12) ((a - a0) / 12), ?_⟩
  · simp only [sv]; ring
  · simp only [Prod.mk_add_mk, Prod.mk.injEq]; omega

theorem class_lo (b κ : Bool) (e : Z3) (he : inTh e) (hs : sv e = 24 * dLo b - bk κ) :
    ∃ d : Z3, sv d = 0 ∧ (∀ x : Z3, shapeOf (x + d) = shapeOf x) ∧ e = baseLo b κ + d := by
  apply plane_of
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dLo, bk, baseLo, Bool.false_eq_true, ↓reduceIte] at hs ⊢ <;>
    simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢ <;> omega

theorem class_up (b κ : Bool) (e : Z3) (he : inTh e) (hs : sv e = 24 * dUp b - bk κ) :
    ∃ d : Z3, sv d = 0 ∧ (∀ x : Z3, shapeOf (x + d) = shapeOf x) ∧ e = baseUp b κ + d := by
  apply plane_of
  obtain ⟨e1, e2, e3⟩ := e
  cases b <;> cases κ <;> simp only [dUp, bk, baseUp, Bool.false_eq_true, ↓reduceIte] at hs ⊢ <;>
    simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he hs ⊢ <;> omega

theorem dUp_dLo (b : Bool) : dUp b = dLo b + 1 := by cases b <;> rfl

/-! ## Every word: the faces in a plane are one map's images of the reference faces -/

/-- **Top faces.** For a piece of layer `m`, its face in the plane `s = 4m` and the faces there of the pieces touching it across
the plane are the images of the reference face and of the reference partner faces (rule `RB`) under one map
`frameR m ∘ (· + d)`; the touching pieces correspond exactly to the rule vectors. -/
theorem faces_top (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool)
    (hidx : idx t = m) :
    ∃ d : Z3, sv d = 0 ∧
      faceIn w M t κ m =
        frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseLo (letter w m) κ)) ∧
      (∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet w M t κ) (pieceSet w M t' κ') →
        ∃ v ∈ RB (letter w m) κ, faceIn w M t' κ' m =
          frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseLo (letter w m) κ + v))) ∧
      (∀ v ∈ RB (letter w m) κ, ∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧
        touches (pieceSet w M t κ) (pieceSet w M t' κ') ∧ faceIn w M t' κ' m =
          frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseLo (letter w m) κ + v))) := by
  obtain ⟨e, he, -, hs, hxe, hpe⟩ := pieceSet_ref w M hM m t ht κ (Or.inl hidx)
  have hL : m - lift w m = dLo (letter w m) := lift_lo w m
  have hsA : sv e = 24 * dLo (letter w m) - bk κ := by rw [hs, hidx, hL]
  obtain ⟨d, hd0, hsh, rfl⟩ := class_lo (letter w m) κ e he hsA
  have hface : ∀ (t' : ℤ × ℤ × ℤ) (κ' : Bool) (v : Z3),
      pieceSet w M t' κ' = frameR w M m '' refPiece (baseLo (letter w m) κ + d + v) →
      faceIn w M t' κ' m =
        frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseLo (letter w m) κ + v)) := by
    intro t' κ' v hp
    rw [faceIn_ref w M m hp, hL, show baseLo (letter w m) κ + d + v = (baseLo (letter w m) κ + v) + d by abel,
      face3_shift _ _ d hd0 (hsh _)]
  obtain ⟨-, -, zB, rB⟩ := RB_facts (letter w m) κ
  have zB' : ∀ v ∈ RB (letter w m) κ, v ≠ 0 := by
    intro v hv h0; have := zB v hv; rw [h0] at this; simp at this
  have gB := group w M hM m (m + 1) (Or.inr rfl) ht _ hxe hpe (RB (letter w m) κ)
    (fun v hv0 hT hlo hhi => clsB (letter w m) κ _ v he hsA hv0 hT
      (by rw [show m + 1 - lift w m = dLo (letter w m) + 1 by omega] at hlo; omega)
      (by rw [show m + 1 - lift w m = dLo (letter w m) + 1 by omega] at hhi; omega)) zB'
  refine ⟨d, hd0, ?_, ?_, ?_⟩
  · have := hface t κ 0 (by rw [add_zero]; exact hpe)
    rwa [add_zero] at this
  · intro t' ht' κ' hj' htch
    have hne : (t', κ') ≠ (t, κ) := by
      intro h; simp only [Prod.mk.injEq] at h; rw [h.1] at hj'; omega
    obtain ⟨v, hv, hpv⟩ := (gB t' ht' κ' hj').mp ⟨hne, htch⟩
    obtain ⟨e', -, -, -, hxe', hpe'⟩ := pieceSet_ref w M hM m t' ht' κ' (Or.inr hj')
    have he' : e' = baseLo (letter w m) κ + d + v := frame_inj w M m (hxe'.symm.trans hpv)
    exact ⟨v, hv, hface t' κ' v (by rw [← he']; exact hpe')⟩
  · intro v hv
    have hT : inTh (baseLo (letter w m) κ + d + v) := exB _ κ _ v he hsA hv
    have hW : win (letter w m) (baseLo (letter w m) κ + d + v) := winAB _ κ _ v hsA (List.mem_append_right _ hv)
    obtain ⟨⟨t', ht', κ', hx⟩, -⟩ :=
      ((composition w M hM m).1 (frame w M m (baseLo (letter w m) κ + d + v))).mpr ⟨_, hT, hW, rfl⟩
    have hj' : idx t' = m + 1 := by
      apply idx_of_f2 w M ht' κ' (m + 1)
      rw [← hx]
      apply f2_frame_layer
      all_goals (rw [sv_add, hsA, show m + 1 - lift w m = dLo (letter w m) + 1 by omega]; have := rB v hv; omega)
    obtain ⟨-, htch⟩ := (gB t' ht' κ' hj').mpr ⟨v, hv, hx.symm⟩
    obtain ⟨e', -, -, -, hxe', hpe'⟩ := pieceSet_ref w M hM m t' ht' κ' (Or.inr hj')
    have he' : e' = baseLo (letter w m) κ + d + v := frame_inj w M m (hxe'.symm.trans hx.symm)
    exact ⟨t', ht', κ', hj', htch, hface t' κ' v (by rw [← he']; exact hpe')⟩

/-- **Bottom faces.** For a piece of layer `m + 1`, its face in the plane `s = 4m` and the faces there of the pieces touching it
across the plane are the images of the reference face and of the reference partner faces (rule `RC`) under one map
`frameR m ∘ (· + d)`; the touching pieces correspond exactly to the rule vectors. -/
theorem faces_bot (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool)
    (hidx : idx t = m + 1) :
    ∃ d : Z3, sv d = 0 ∧
      faceIn w M t κ m =
        frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseUp (letter w m) κ)) ∧
      (∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet w M t κ) (pieceSet w M t' κ') →
        ∃ v ∈ RC (letter w m) κ, faceIn w M t' κ' m =
          frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseUp (letter w m) κ + v))) ∧
      (∀ v ∈ RC (letter w m) κ, ∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧
        touches (pieceSet w M t κ) (pieceSet w M t' κ') ∧ faceIn w M t' κ' m =
          frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseUp (letter w m) κ + v))) := by
  obtain ⟨e, he, -, hs, hxe, hpe⟩ := pieceSet_ref w M hM m t ht κ (Or.inr hidx)
  have hL : m - lift w m = dLo (letter w m) := lift_lo w m
  have hU := dUp_dLo (letter w m)
  have hsC : sv e = 24 * dUp (letter w m) - bk κ := by rw [hs, hidx]; omega
  obtain ⟨d, hd0, hsh, rfl⟩ := class_up (letter w m) κ e he hsC
  have hface : ∀ (t' : ℤ × ℤ × ℤ) (κ' : Bool) (v : Z3),
      pieceSet w M t' κ' = frameR w M m '' refPiece (baseUp (letter w m) κ + d + v) →
      faceIn w M t' κ' m =
        frameR w M m '' ((fun p => p + castZ d) '' face3 (24 * dLo (letter w m)) (baseUp (letter w m) κ + v)) := by
    intro t' κ' v hp
    rw [faceIn_ref w M m hp, hL, show baseUp (letter w m) κ + d + v = (baseUp (letter w m) κ + v) + d by abel,
      face3_shift _ _ d hd0 (hsh _)]
  obtain ⟨-, -, zC, rC⟩ := RC_facts (letter w m) κ
  have zC' : ∀ v ∈ RC (letter w m) κ, v ≠ 0 := by
    intro v hv h0; have := zC v hv; rw [h0] at this; simp at this
  have gC := group w M hM m m (Or.inl rfl) ht _ hxe hpe (RC (letter w m) κ)
    (fun v hv0 hT hlo hhi => clsC (letter w m) κ _ v he hsC hv0 hT (by omega) (by omega)) zC'
  refine ⟨d, hd0, ?_, ?_, ?_⟩
  · have := hface t κ 0 (by rw [add_zero]; exact hpe)
    rwa [add_zero] at this
  · intro t' ht' κ' hj' htch
    have hne : (t', κ') ≠ (t, κ) := by
      intro h; simp only [Prod.mk.injEq] at h; rw [h.1] at hj'; omega
    obtain ⟨v, hv, hpv⟩ := (gC t' ht' κ' hj').mp ⟨hne, htch⟩
    obtain ⟨e', -, -, -, hxe', hpe'⟩ := pieceSet_ref w M hM m t' ht' κ' (Or.inl hj')
    have he' : e' = baseUp (letter w m) κ + d + v := frame_inj w M m (hxe'.symm.trans hpv)
    exact ⟨v, hv, hface t' κ' v (by rw [← he']; exact hpe')⟩
  · intro v hv
    have hT : inTh (baseUp (letter w m) κ + d + v) := exC _ κ _ v he hsC hv
    have hW : win (letter w m) (baseUp (letter w m) κ + d + v) := winC _ κ _ v hsC hv
    obtain ⟨⟨t', ht', κ', hx⟩, -⟩ :=
      ((composition w M hM m).1 (frame w M m (baseUp (letter w m) κ + d + v))).mpr ⟨_, hT, hW, rfl⟩
    have hj' : idx t' = m := by
      apply idx_of_f2 w M ht' κ' m
      rw [← hx]
      apply f2_frame_layer
      all_goals (rw [sv_add, hsC]; have := rC v hv; omega)
    obtain ⟨-, htch⟩ := (gC t' ht' κ' hj').mpr ⟨v, hv, hx.symm⟩
    obtain ⟨e', -, -, -, hxe', hpe'⟩ := pieceSet_ref w M hM m t' ht' κ' (Or.inl hj')
    have he' : e' = baseUp (letter w m) κ + d + v := frame_inj w M m (hxe'.symm.trans hx.symm)
    exact ⟨t', ht', κ', hj', htch, hface t' κ' v (by rw [← he']; exact hpe')⟩

/-! ## The reference claims in these terms -/

theorem ref_h_lo : face3 (24 * dLo true) (baseLo true true) = face3 (24 * dLo true) (baseLo true true + (10, -10, -10)) := by
  have h0 : (24 * dLo true : ℤ) = 0 := by simp [dLo]
  rw [h0, face3_emb, face3_emb]
  simp only [baseLo]
  rw [h_triangles_whole.1]

theorem ref_h_up : face3 (24 * dLo true) (baseUp true false) = face3 (24 * dLo true) (baseUp true false + (-10, 10, 10)) := by
  have h0 : (24 * dLo true : ℤ) = 0 := by simp [dLo]
  rw [h0, face3_emb, face3_emb]
  simp only [baseUp]
  rw [h_triangles_whole.2]

theorem ref_c_lo : face3 (24 * dLo false) (baseLo false true) ⊆ face3 (24 * dLo false) (baseLo false true + (0, -12, -12)) := by
  have h0 : (24 * dLo false : ℤ) = -24 := by simp [dLo]
  rw [h0, face3_emb, face3_emb]
  simp only [baseLo]
  exact Set.image_mono c_triangle_in_pentagon.1

theorem ref_c_up : face3 (24 * dLo false) (baseUp false false) ⊆ face3 (24 * dLo false) (baseUp false false + (0, 12, 12)) := by
  have h0 : (24 * dLo false : ℤ) = -24 := by simp [dLo]
  rw [h0, face3_emb, face3_emb]
  simp only [baseUp]
  exact Set.image_mono c_triangle_in_pentagon.2

/-! ## Proposition 3 for every word -/

theorem prop3_h_lo (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = true)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hidx : idx t = m) :
    (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet w M t true) (pieceSet w M t' κ')) ∧
    ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet w M t true) (pieceSet w M t' κ') →
      faceIn w M t true m = faceIn w M t' κ' m := by
  obtain ⟨d, -, hF, hall, hex⟩ := faces_top w M hM m ht true hidx
  rw [hm] at hF hall hex
  refine ⟨?_, fun t' ht' κ' hj htch => ?_⟩
  · obtain ⟨t', ht', κ', hj, htch, -⟩ := hex (10, -10, -10) (by simp [RB, touch_h_lo_HI])
    exact ⟨t', ht', κ', hj, htch⟩
  · obtain ⟨v, hv, hF'⟩ := hall t' ht' κ' hj htch
    have hv' : v = (10, -10, -10) := by simpa [RB, touch_h_lo_HI] using hv
    rw [hF, hF', hv', ref_h_lo]

theorem prop3_h_up (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = true)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hidx : idx t = m + 1) :
    (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet w M t false) (pieceSet w M t' κ')) ∧
    ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet w M t false) (pieceSet w M t' κ') →
      faceIn w M t false m = faceIn w M t' κ' m := by
  obtain ⟨d, -, hF, hall, hex⟩ := faces_bot w M hM m ht false hidx
  rw [hm] at hF hall hex
  refine ⟨?_, fun t' ht' κ' hj htch => ?_⟩
  · obtain ⟨t', ht', κ', hj, htch, -⟩ := hex (-10, 10, 10) (by simp [RC, touch_h_up_H])
    exact ⟨t', ht', κ', hj, htch⟩
  · obtain ⟨v, hv, hF'⟩ := hall t' ht' κ' hj htch
    have hv' : v = (-10, 10, 10) := by simpa [RC, touch_h_up_H] using hv
    rw [hF, hF', hv', ref_h_up]

theorem prop3_c_lo (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = false)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hidx : idx t = m) :
    (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet w M t true) (pieceSet w M t' κ')) ∧
    ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet w M t true) (pieceSet w M t' κ') →
      faceIn w M t true m ⊆ faceIn w M t' κ' m := by
  obtain ⟨d, -, hF, hall, hex⟩ := faces_top w M hM m ht true hidx
  rw [hm] at hF hall hex
  refine ⟨?_, fun t' ht' κ' hj htch => ?_⟩
  · obtain ⟨t', ht', κ', hj, htch, -⟩ := hex (0, -12, -12) (by simp [RB, touch_c_lo_HI])
    exact ⟨t', ht', κ', hj, htch⟩
  · obtain ⟨v, hv, hF'⟩ := hall t' ht' κ' hj htch
    have hv' : v = (0, -12, -12) := by simpa [RB, touch_c_lo_HI] using hv
    rw [hF, hF', hv']
    exact Set.image_mono (Set.image_mono ref_c_lo)

theorem prop3_c_up (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = false)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hidx : idx t = m + 1) :
    (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet w M t false) (pieceSet w M t' κ')) ∧
    ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet w M t false) (pieceSet w M t' κ') →
      faceIn w M t false m ⊆ faceIn w M t' κ' m := by
  obtain ⟨d, -, hF, hall, hex⟩ := faces_bot w M hM m ht false hidx
  rw [hm] at hF hall hex
  refine ⟨?_, fun t' ht' κ' hj htch => ?_⟩
  · obtain ⟨t', ht', κ', hj, htch, -⟩ := hex (0, 12, 12) (by simp [RC, touch_c_up_H])
    exact ⟨t', ht', κ', hj, htch⟩
  · obtain ⟨v, hv, hF'⟩ := hall t' ht' κ' hj htch
    have hv' : v = (0, 12, 12) := by simpa [RC, touch_c_up_H] using hv
    rw [hF, hF', hv']
    exact Set.image_mono (Set.image_mono ref_c_up)

/-- **Proposition 3, h plane, every word.** At an h plane `x - y - z = 4m` the triangles meet whole: the face of an `HI0` piece of
layer `m` in its top plane is the face there of the piece touching it across the plane, and the face of an `H0` piece of layer
`m + 1` in its bottom plane is the face there of the piece touching it across the plane; such a piece exists. -/
theorem prop3_h (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = true)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (idx t = m →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet w M t true) (pieceSet w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet w M t true) (pieceSet w M t' κ') →
        faceIn w M t true m = faceIn w M t' κ' m) ∧
    (idx t = m + 1 →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet w M t false) (pieceSet w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet w M t false) (pieceSet w M t' κ') →
        faceIn w M t false m = faceIn w M t' κ' m) :=
  ⟨prop3_h_lo w M hM m hm ht, prop3_h_up w M hM m hm ht⟩

/-- **Proposition 3, c plane, every word.** At a c plane `x - y - z = 4m` a triangle lies on the face across the plane: the face of
an `HI0` piece of layer `m` in its top plane lies inside the face there of the piece touching it across the plane, and the face of
an `H0` piece of layer `m + 1` in its bottom plane lies inside the face there of the piece touching it across the plane; such a
piece exists. -/
theorem prop3_c (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (hm : letter w m = false)
    {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (idx t = m →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m + 1 ∧ touches (pieceSet w M t true) (pieceSet w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m + 1 → touches (pieceSet w M t true) (pieceSet w M t' κ') →
        faceIn w M t true m ⊆ faceIn w M t' κ' m) ∧
    (idx t = m + 1 →
      (∃ t' ∈ fcc, ∃ κ' : Bool, idx t' = m ∧ touches (pieceSet w M t false) (pieceSet w M t' κ')) ∧
      ∀ t' ∈ fcc, ∀ κ' : Bool, idx t' = m → touches (pieceSet w M t false) (pieceSet w M t' κ') →
        faceIn w M t false m ⊆ faceIn w M t' κ' m) :=
  ⟨prop3_c_lo w M hM m hm ht, prop3_c_up w M hM m hm ht⟩

end DictoStacking
