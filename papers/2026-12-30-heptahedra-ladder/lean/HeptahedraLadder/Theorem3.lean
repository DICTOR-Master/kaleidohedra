module

public import Mathlib
public import HeptahedraLadder.CornerRoute
public import HeptahedraLadder.DiscreteRank
public import HeptahedraLadder.HalfLemma

@[expose] public section

/-!
# Theorem 3: no tiling in which every D (I, C) piece lies in a cluster and in a parallelepiped

DICTO, *From Cube to C60* (draft of 30 December 2026), Theorem 3: "There is no tiling of space, periodic or not,
by D pieces together with any other tiles, in which every D piece lies both in a 60-piece cluster round its kept
corner and in a parallelepiped made of it and one other convex tile. The same holds for I with 20-piece clusters,
and for C with 24-piece clusters."

What the theorem needs, and no more:
* `IsTiling T`: a family of closed tiles covering space, distinct tiles with disjoint interiors (the family may be
  of any size; nothing periodic is assumed);
* `place c g S = {c + g y : y ∈ S}` for an orthogonal `g` (`Orth g`, proper or improper);
* `IsCopy P S`: `S` is a placed copy of one of the body pieces `P k` (`dPiece`, `iPiece`, `cPiece` of
  `CornerRoute`: all are congruent);
* `InCluster P T i`: for some placement `(c, g)`, every body piece placed by `(c, g)` is a tile, and tile `i` is one
  of them (the whole body round the kept corner `c`);
* `InParallelepiped T i`: some other convex tile `j` makes `T i ∪ T j` a parallelepiped.

`theorem3_D`, `theorem3_I`, `theorem3_C`: if `T` is a tiling with at least one tile a copy of a piece, then not every
such tile is in a cluster and in a parallelepiped (`¬ TwoGroupings`).

The proof follows the paper. (i) is `half_lemma_affine`: the partner is the point reflection, with kept corner
moved by `t = (2/3)(A + B + C)`. (ii) `shift`: the partner is a copy, so it lies in a cluster; an isometry between
pieces fixes the kept corner and permutes the body (`iso_piece`, exact certificates), so the cluster centres are
closed under adding each `t`, in a common orientation. (iii) for D and I the translations generate a subgroup of
rank 6 (`rank6_D`, `rank6_I`), which is not discrete (`exists_small_of_four`), so two clusters of the same
orientation have kept corners closer than the size of a piece and their corner tiles overlap; for C two of the
translations differ by `(0, 1/2, 1/2)` in the frame of a piece, again an overlap (the paper's density argument,
replaced by this overlap).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set Matrix

/-! ### What Theorem 3 needs -/

/-- An orthogonal matrix (an isometry fixing the origin, proper or improper). -/
def Orth (g : Matrix (Fin 3) (Fin 3) ℝ) : Prop := g.transpose * g = 1

/-- The set `S` placed by the isometry `y ↦ c + g y`. -/
def place (c : R3) (g : Matrix (Fin 3) (Fin 3) ℝ) (S : Set R3) : Set R3 := (fun y => c + g *ᵥ y) '' S

/-- A tiling of space: closed tiles covering space, distinct tiles with disjoint interiors. -/
def IsTiling {ι : Type} (T : ι → Set R3) : Prop :=
  (∀ i, IsClosed (T i)) ∧ ⋃ i, T i = univ ∧ ∀ i j, i ≠ j → Disjoint (interior (T i)) (interior (T j))

/-- `S` is a placed copy of one of the body pieces. -/
def IsCopy {κ : Type} (P : κ → Set R3) (S : Set R3) : Prop := ∃ c g k, Orth g ∧ S = place c g (P k)

/-- Tile `i` lies in a cluster: the whole body placed round one kept corner, all its pieces tiles. -/
def InCluster {κ ι : Type} (P : κ → Set R3) (T : ι → Set R3) (i : ι) : Prop :=
  ∃ c g, Orth g ∧ (∀ m, ∃ j, T j = place c g (P m)) ∧ ∃ k, T i = place c g (P k)

/-- Tile `i` lies in a parallelepiped made of it and one other convex tile. -/
def InParallelepiped {ι : Type} (T : ι → Set R3) (i : ι) : Prop :=
  ∃ j, j ≠ i ∧ Convex ℝ (T j) ∧ IsParallelepiped (T i ∪ T j)

/-- Every tile that is a copy of a piece lies in a cluster and in a parallelepiped. -/
def TwoGroupings {κ ι : Type} (P : κ → Set R3) (T : ι → Set R3) : Prop :=
  ∀ i, IsCopy P (T i) → InCluster P T i ∧ InParallelepiped T i

/-! ### The proof -/

variable {κ : Type} [Fintype κ] [DecidableEq κ]

lemma Orth.right {g : Matrix (Fin 3) (Fin 3) ℝ} (h : Orth g) : g * g.transpose = 1 := mul_eq_one_comm.1 h

lemma Orth.det_ne {g : Matrix (Fin 3) (Fin 3) ℝ} (h : Orth g) : g.det ≠ 0 := by
  intro h0; have := congrArg Matrix.det h
  rw [Matrix.det_mul, Matrix.det_transpose, h0, mul_zero, Matrix.det_one] at this; norm_num at this

/-- The affine map of a placed piece. -/
noncomputable def pAff (K : Kind κ) (g : Matrix (Fin 3) (Fin 3) ℝ) (k : κ) : Matrix (Fin 3) (Fin 3) ℝ :=
  (2 / 3 : ℝ) • (g * K.L k)

lemma pAff_det (K : Kind κ) (hK : KindOK K) {g : Matrix (Fin 3) (Fin 3) ℝ} (hg : Orth g) (k : κ) :
    (pAff K g k).det ≠ 0 := by
  rw [pAff, Matrix.det_smul, Matrix.det_mul]
  exact mul_ne_zero (pow_ne_zero _ (by norm_num)) (mul_ne_zero hg.det_ne (Kind.L_det hK k))

lemma pAff_apply (K : Kind κ) (g : Matrix (Fin 3) (Fin 3) ℝ) (k : κ) (y : R3) :
    pAff K g k *ᵥ y = g *ᵥ frameMap (K.L k) y := by
  rw [pAff, Matrix.smul_mulVec, frameMap, Matrix.mulVec_smul, Matrix.mulVec_mulVec]

lemma place_PK (K : Kind κ) (c : R3) (g : Matrix (Fin 3) (Fin 3) ℝ) (k : κ) :
    place c g (K.PK k) = (fun y => pAff K g k *ᵥ y + c) '' Q := by
  rw [place, Kind.PK_eq, Set.image_image]
  congr 1; funext y; rw [pAff_apply, add_comm]

/-- The partner translation of piece `k`: `t = (2/3)(A + B + C)`. -/
noncomputable def tvec (K : Kind κ) (k : κ) : R3 := frameMap (K.L k) one3

lemma place_Qbar (K : Kind κ) (c : R3) (g : Matrix (Fin 3) (Fin 3) ℝ) (k : κ) :
    (fun y => pAff K g k *ᵥ y + c) '' Qbar = place (c + g *ᵥ tvec K k) g ((fun x => -x) '' K.PK k) := by
  rw [Qbar_eq, place, Kind.PK_eq, Set.image_image, Set.image_image, Set.image_image]
  congr 1; funext y
  simp only [pAff_apply, tvec, frameMap, Matrix.mulVec_sub, Matrix.mulVec_neg, Matrix.mulVec_smul, smul_sub]
  rw [show (one3 : R3) = fun _ => 1 from rfl]
  abel

/-- The kept-corner frames of the clusters. -/
def Frames (K : Kind κ) {ι : Type} (T : ι → Set R3) (c : R3) (g : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  Orth g ∧ ∀ m, ∃ j, T j = place c g (K.PK m)

/-- **(ii): the cluster corners are closed under adding each partner translation, in the same orientation.** -/
theorem shift (K : Kind κ) (hK : KindOK K) {ι : Type} {T : ι → Set R3} (hT : IsTiling T) (hTG : TwoGroupings K.PK T)
    {c : R3} {g : Matrix (Fin 3) (Fin 3) ℝ} (hF : Frames K T c g) (k : κ) :
    Frames K T (c + g *ᵥ tvec K k) g := by
  obtain ⟨hg, hcl⟩ := hF
  obtain ⟨i, hi⟩ := hcl k
  have hcopy : IsCopy K.PK (T i) := ⟨c, g, k, hg, hi⟩
  obtain ⟨j, hji, hjcv, hpar⟩ := (hTG i hcopy).2
  -- (i): the partner is the point reflection
  have hj : T j = place (c + g *ᵥ tvec K k) g (K.PK (K.anti k)) := by
    rw [← Kind.neg_PK hK, ← place_Qbar]
    rw [hi, place_PK] at hpar
    have hdis := hT.2.2 i j (Ne.symm hji)
    rw [hi, place_PK] at hdis
    exact half_lemma_affine _ (pAff_det K hK hg k) c (hT.1 j) hjcv hdis hpar
  -- the partner lies in a cluster
  obtain ⟨c', g', hg', hcl', k', hk'⟩ := (hTG j ⟨_, g, _, hg, hj⟩).1
  set c1 := c + g *ᵥ tvec K k
  have heq : (fun y => g'.transpose *ᵥ (c1 - c') + (g'.transpose * g) *ᵥ y) '' K.PK (K.anti k) = K.PK k' := by
    have e := congrArg (fun S => (fun x => g'.transpose *ᵥ (x - c')) '' S) (hj.symm.trans hk')
    simp only [place, Set.image_image] at e
    rw [show (fun y => g'.transpose *ᵥ (c' + g' *ᵥ y - c')) = id by
      funext y; rw [add_sub_cancel_left, Matrix.mulVec_mulVec, hg', Matrix.one_mulVec]; rfl, Set.image_id] at e
    rw [← e]; congr 1; funext y
    rw [show c1 + g *ᵥ y - c' = (c1 - c') + g *ᵥ y by abel, Matrix.mulVec_add, Matrix.mulVec_mulVec]
  have hψ : (g'.transpose * g).transpose * (g'.transpose * g) = 1 := by
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc, ← Matrix.mul_assoc g',
      hg'.right, Matrix.one_mul]; exact hg
  obtain ⟨hz, hperm⟩ := Kind.iso_piece hK hψ heq
  have hc' : c' = c1 := by
    have := congrArg (fun v => g' *ᵥ v) hz
    simp only [Matrix.mulVec_mulVec, hg'.right, Matrix.one_mulVec, Matrix.mulVec_zero] at this
    exact (sub_eq_zero.mp this).symm
  refine ⟨hg, fun m => ?_⟩
  obtain ⟨m', hm'⟩ := hperm m
  obtain ⟨j', hj'⟩ := hcl' m'
  refine ⟨j', ?_⟩
  rw [hj', ← hm', hc', place, place, Set.image_image]
  congr 1; funext y
  rw [Matrix.mulVec_mulVec, ← Matrix.mul_assoc, hg'.right, Matrix.one_mul]

/-- **Theorem 3, generic form**: for a body whose certificates hold (`KindOK`), and whose partner translations (in
the frame of piece `k0`) generate a subgroup with a non-zero element `δ` moving a point of the open half-cube to
another, no tiling has every copy of a piece in a cluster and in a parallelepiped. -/
theorem no_twoGroupings (K : Kind κ) (hK : KindOK K) (tp : κ → R3)
    (htp : ∀ k, tvec K k = frameMap (K.L K.k0) (tp k)) (hanti : ∀ k, tp (K.anti k) = -tp k)
    (hδ : ∃ δ ∈ AddSubgroup.closure (Set.range tp), δ ≠ 0 ∧ ∃ y ∈ Qo, y - δ ∈ Qo)
    {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy K.PK (T i)) : ¬ TwoGroupings K.PK T := by
  intro hTG
  obtain ⟨i, hi⟩ := h1
  obtain ⟨c, g, hg, hcl, -⟩ := (hTG i hi).1
  have hF : Frames K T c g := ⟨hg, hcl⟩
  have fadd : ∀ x y, frameMap (K.L K.k0) (x + y) = frameMap (K.L K.k0) x + frameMap (K.L K.k0) y := by
    intro x y; simp only [frameMap, Matrix.mulVec_add, smul_add]
  have fneg : ∀ x, frameMap (K.L K.k0) (-x) = -frameMap (K.L K.k0) x := by
    intro x; simp only [frameMap, Matrix.mulVec_neg, smul_neg]
  -- all of the subgroup moves frames to frames
  let P : R3 → Prop := fun x => ∀ c g, Frames K T c g → Frames K T (c + g *ᵥ frameMap (K.L K.k0) x) g
  have hP : ∀ x ∈ AddSubgroup.closure (Set.range tp), P x ∧ P (-x) := by
    intro x hx
    induction hx using AddSubgroup.closure_induction with
    | mem x hx =>
      obtain ⟨k, rfl⟩ := hx
      refine ⟨fun c g h => by rw [← htp]; exact shift K hK hT hTG h k, fun c g h => ?_⟩
      rw [← hanti, ← htp]; exact shift K hK hT hTG h _
    | zero =>
      refine ⟨fun c g h => ?_, fun c g h => ?_⟩ <;>
        simpa [frameMap] using h
    | add x y _ _ hx hy =>
      refine ⟨fun c g h => ?_, fun c g h => ?_⟩
      · rw [fadd, Matrix.mulVec_add, ← add_assoc]; exact hy.1 _ _ (hx.1 c g h)
      · rw [neg_add, fadd, Matrix.mulVec_add, ← add_assoc]; exact hy.2 _ _ (hx.2 c g h)
    | neg x _ hx => exact ⟨hx.2, by rw [neg_neg]; exact hx.1⟩
  obtain ⟨δ, hδm, hδ0, y, hy, hyδ⟩ := hδ
  obtain ⟨hg2, hcl2⟩ := (hP δ hδm).1 c g hF
  obtain ⟨i1, hi1⟩ := hcl K.k0
  obtain ⟨i2, hi2⟩ := hcl2 K.k0
  rw [place_PK] at hi1 hi2
  set A := pAff K g K.k0
  have hA := pAff_det K hK hg K.k0
  set fδ := frameMap (K.L K.k0) δ
  have hAδ : A *ᵥ δ = g *ᵥ fδ := pAff_apply K g K.k0 δ
  -- the two tiles share an interior point
  set h1 := affHomeo A hA c
  set h2 := affHomeo A hA (c + g *ᵥ fδ)
  have hp1 : h1 y ∈ interior (T i1) := by
    rw [hi1, show (fun y => A *ᵥ y + c) = (h1 : R3 → R3) from rfl, ← h1.image_interior]
    exact ⟨y, interior_maximal Qo_sub Qo_open hy, rfl⟩
  have hp2 : h1 y ∈ interior (T i2) := by
    rw [hi2, show (fun y => A *ᵥ y + (c + g *ᵥ fδ)) = (h2 : R3 → R3) from rfl, ← h2.image_interior]
    refine ⟨y - δ, interior_maximal Qo_sub Qo_open hyδ, ?_⟩
    simp only [h1, h2, affHomeo_apply, Matrix.mulVec_sub, hAδ]; abel
  have hii : i1 = i2 := by
    by_contra hne
    exact Set.disjoint_left.mp (hT.2.2 i1 i2 hne) hp1 hp2
  rw [hii, hi2] at hi1
  -- so `Q = Q + δ`, impossible for `δ ≠ 0`
  have hinj : ∀ u v, A *ᵥ u = A *ᵥ v → u = v := by
    intro u v h
    have := congrArg (fun w => A⁻¹ *ᵥ w) h
    simpa only [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul A (isUnit_iff_ne_zero.mpr hA),
      Matrix.one_mulVec] using this
  have h0 : (0 : R3) ∈ Q := ⟨fun i => by simp, by norm_num⟩
  have hδQ : δ ∈ Q := by
    have hm : A *ᵥ 0 + (c + g *ᵥ fδ) ∈ (fun y => A *ᵥ y + c) '' Q := by rw [← hi1]; exact ⟨0, h0, rfl⟩
    obtain ⟨u, hu, he⟩ := hm
    have he' : A *ᵥ u + c = A *ᵥ δ + c := by
      simp only at he; rw [he, Matrix.mulVec_zero, zero_add, hAδ, add_comm]
    rwa [← hinj _ _ (add_right_cancel he')]
  have hδQ' : -δ ∈ Q := by
    have hm : A *ᵥ 0 + c ∈ (fun y => A *ᵥ y + (c + g *ᵥ fδ)) '' Q := by rw [hi1]; exact ⟨0, h0, rfl⟩
    obtain ⟨u, hu, he⟩ := hm
    have he' : A *ᵥ (u + δ) + c = A *ᵥ 0 + c := by
      simp only at he; rw [Matrix.mulVec_add, hAδ, ← he]; abel
    have hu' : u = -δ := eq_neg_of_add_eq_zero_left (by rw [hinj _ _ (add_right_cancel he')])
    rwa [← hu']
  apply hδ0
  funext k
  have a := (hδQ.1 k).1
  have b := (hδQ'.1 k).1
  simp only [Pi.neg_apply] at b
  simp only [Pi.zero_apply]; linarith

/-! ### The three bodies -/

lemma tvec_eq {κ' : Type} [Fintype κ'] [DecidableEq κ'] (K : Kind κ') (tp5 : κ' → V5)
    (h : ∀ k, add5 (add5 (K.tet k 0) (K.tet k 1)) (K.tet k 2) = mulVec5 (fun i s => K.tet K.k0 s i) (tp5 k))
    (k : κ') : tvec K k = frameMap (K.L K.k0) (toV (tp5 k)) := by
  simp only [tvec, frameMap]
  congr 1
  have e := congrArg toV (h k)
  rw [toV_add5, toV_add5, toV_mulVec5] at e
  have hL : toM (fun i s => K.tet K.k0 s i) = K.L K.k0 := by
    ext i j; simp [toM, Kind.L, colMat, toV]
  rw [hL] at e
  rw [← e, Kind.L, colMat_mulVec]
  simp [one3]

end HeptahedraLadder
