module

public import Mathlib
public import HeptahedraLadder.Q5Core

@[expose] public section

/-!
# Bodies of pieces round a kept corner, and their isometries (for Theorem 3 of "From Cube to C60")

A *kind* (`Kind`) is the exact data of a body: the centre tetrahedra `tet k` (`k : κ`) of a Platonic solid, whose
pieces `PK k` surround the common kept corner `O`, together with certificates (checked by `decide +kernel` in the
data modules, packed in `KindOK`):
* every tetrahedron has the Gram matrix `G5` (in slot order);
* three mirror reflections `r5 i` map tetrahedra to tetrahedra (`actK`, `actS`), and words in them reach every
  tetrahedron from tetrahedron `k0` (`words`) and realise each slot permutation `a ∈ autL` keeping `G5` (`autW`);
* the `G`-distances between the ten corners of `Q` single out `0` (`zq`) and the unit points up to `autL`.

Main results:
* `affineG`: an affine bijection of `Q` preserving the form `G` is a slot permutation `Pm a`, `a ∈ autL`;
* `iso_piece`: **if an isometry `y ↦ z + ψ y` maps a piece `PK k` onto a piece `PK m`, then `z = 0` (the kept corner
  goes to the kept corner) and `ψ` permutes all the pieces of the body** (`SetPerm ψ`);
* `piece_congr`: each piece is the image of `PK k0` under an orthogonal map (a word in the reflections);
* `neg_PK`: the point reflection of a piece is a piece (`anti`).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Matrix Set

/-! ### The data of a kind and its checks -/

structure Kind (κ : Type) where
  tet : κ → Fin 3 → V5
  k0 : κ
  G5 : M5
  r5 : Fin 3 → M5
  actK : Fin 3 → κ → κ
  actS : Fin 3 → κ → Fin 6
  words : κ → List (Fin 3)
  autL : List (Fin 6)
  autW : Fin 6 → List (Fin 3)
  anti : κ → κ
  antiS : κ → Fin 6
  zq : Fin 10 → Fin 10

variable {κ : Type} [Fintype κ] [DecidableEq κ]

namespace Kind

variable (K : Kind κ)

/-- The tetrahedron and slot permutation reached from `k0` by a word (applied right to left). -/
def track : List (Fin 3) → κ × Fin 6
  | [] => (K.k0, 0)
  | i :: w => (K.actK i (track w).1, comp6 (K.actS i (track w).1) (track w).2)

/-- The slot permutation reached by the word of tetrahedron `k`. -/
def sig (k : κ) : Fin 6 := (K.track (K.words k)).2

/-- The `G`-distance (squared) between two corners of `Q`. -/
def gd5 (i j : Fin 10) : Q5 :=
  let d := fun s => qcQ i s - qcQ j s
  Q5.ofQ (d 0 * d 0) * K.G5 0 0 + Q5.ofQ (d 0 * d 1) * K.G5 0 1 + Q5.ofQ (d 0 * d 2) * K.G5 0 2 +
  Q5.ofQ (d 1 * d 0) * K.G5 1 0 + Q5.ofQ (d 1 * d 1) * K.G5 1 1 + Q5.ofQ (d 1 * d 2) * K.G5 1 2 +
  Q5.ofQ (d 2 * d 0) * K.G5 2 0 + Q5.ofQ (d 2 * d 1) * K.G5 2 1 + Q5.ofQ (d 2 * d 2) * K.G5 2 2

def det5 (m : M5) : Q5 :=
  m 0 0 * (m 1 1 * m 2 2 - m 1 2 * m 2 1) - m 0 1 * (m 1 0 * m 2 2 - m 1 2 * m 2 0) +
    m 0 2 * (m 1 0 * m 2 1 - m 1 1 * m 2 0)

end Kind

/-- The certificates of a kind (each checked by `decide +kernel`). -/
structure KindOK (K : Kind κ) : Prop where
  gram : ∀ k s t, dot5 (K.tet k s) (K.tet k t) = K.G5 s t
  detG : Kind.det5 K.G5 ≠ 0
  refl : ∀ i, mul5 (K.r5 i) (K.r5 i) = one5 ∧ tr5 (K.r5 i) = K.r5 i
  act : ∀ i k s, mulVec5 (K.r5 i) (K.tet k s) = K.tet (K.actK i k) (app6 (K.actS i k) s)
  words : ∀ k, (K.track (K.words k)).1 = k
  autW : ∀ a ∈ K.autL, K.track (K.autW a) = (K.k0, a)
  autClosed : ∀ k m, ∀ a ∈ K.autL, comp6 (inv6 (K.sig m)) (comp6 a (K.sig k)) ∈ K.autL
  anti : ∀ k s, neg5 (K.tet k s) = K.tet (K.anti k) (app6 (K.antiS k) s)
  zcert : ∀ c : Fin 10, c ≠ 0 → ∀ q, K.gd5 c q ≠ K.gd5 0 (K.zq c)
  tcert : ∀ c1 c2 c3 : Fin 10, (∀ i, K.gd5 0 (![c1, c2, c3] i) = K.gd5 0 (eIdx i)) →
    (∀ i j, K.gd5 (![c1, c2, c3] i) (![c1, c2, c3] j) = K.gd5 (eIdx i) (eIdx j)) →
    ∃ a ∈ K.autL, ∀ i, ![c1, c2, c3] i = eIdx (app6 a i)

namespace Kind

variable (K : Kind κ)

/-! ### Real objects -/

/-- The matrix of tetrahedron `k` (columns: its outer corners). -/
noncomputable def L (k : κ) : Matrix (Fin 3) (Fin 3) ℝ := colMat fun s => toV (K.tet k s)

/-- **The piece of tetrahedron `k`.** -/
noncomputable def PK (k : κ) : Set R3 := piece5 (K.tet k)

noncomputable def G : Matrix (Fin 3) (Fin 3) ℝ := toM K.G5

noncomputable def rM (i : Fin 3) : Matrix (Fin 3) (Fin 3) ℝ := toM (K.r5 i)

/-- The product of the reflections of a word. -/
noncomputable def evalWord : List (Fin 3) → Matrix (Fin 3) (Fin 3) ℝ
  | [] => 1
  | i :: w => K.rM i * evalWord w

lemma PK_eq (k : κ) : K.PK k = frameMap (K.L k) '' Q := by
  unfold PK L piece5; exact piece_eq_image _

variable {K}

lemma L_gram (hK : KindOK K) (k : κ) : (K.L k).transpose * K.L k = K.G := by
  rw [L, colMat_gram]; ext s t
  simp only [Matrix.of_apply, G, toM, dotR_toV, hK.gram]

lemma toR_det5 (m : M5) : (det5 m).toR = (toM m).det := by
  rw [Matrix.det_fin_three]; simp [det5, toM]; ring

lemma G_det (hK : KindOK K) : K.G.det ≠ 0 := by
  rw [G, ← toR_det5]; intro h; apply hK.detG; apply Q5.toR_inj; rw [h, Q5.toR_zero]

lemma L_det (hK : KindOK K) (k : κ) : (K.L k).det ≠ 0 := by
  intro h
  have := congrArg Matrix.det (L_gram hK k)
  rw [Matrix.det_mul, Matrix.det_transpose, h, mul_zero] at this
  exact G_det hK this.symm

lemma rM_sq (hK : KindOK K) (i : Fin 3) : K.rM i * K.rM i = 1 := by
  rw [rM, ← toM_mul5, (hK.refl i).1, toM_one5]

lemma rM_tr (hK : KindOK K) (i : Fin 3) : (K.rM i).transpose = K.rM i := by
  rw [rM, ← toM_tr5, (hK.refl i).2]

lemma rM_L (hK : KindOK K) (i : Fin 3) (k : κ) : K.rM i * K.L k = K.L (K.actK i k) * Pm (K.actS i k) := by
  rw [L, L, mul_colMat, colMat_mul_Pm]
  congr 1; funext s
  rw [rM, ← toV_mulVec5, hK.act]

lemma track_spec (hK : KindOK K) (w : List (Fin 3)) :
    K.evalWord w * K.L K.k0 = K.L (K.track w).1 * Pm (K.track w).2 := by
  induction w with
  | nil => simp [evalWord, track]; ext i j; rw [mul_Pm]; simp [app6]; fin_cases j <;> rfl
  | cons i w ih =>
    simp only [evalWord, track]
    rw [Matrix.mul_assoc, ih, ← Matrix.mul_assoc, rM_L hK, Matrix.mul_assoc, Pm_mul_Pm]

lemma evalWord_tr (hK : KindOK K) (w : List (Fin 3)) : (K.evalWord w).transpose = K.evalWord w.reverse := by
  induction w with
  | nil => simp [evalWord]
  | cons i w ih =>
    simp only [evalWord, Matrix.transpose_mul, ih, rM_tr hK, List.reverse_cons]
    clear ih
    induction w.reverse with
    | nil => simp [evalWord]
    | cons j v ihv => simp only [List.cons_append, evalWord, Matrix.mul_assoc, ihv]

lemma evalWord_orth (hK : KindOK K) (w : List (Fin 3)) : K.evalWord w * (K.evalWord w).transpose = 1 := by
  induction w with
  | nil => simp [evalWord]
  | cons i w ih =>
    simp only [evalWord, Matrix.transpose_mul, rM_tr hK]
    rw [Matrix.mul_assoc, ← Matrix.mul_assoc (K.evalWord w), ih, Matrix.one_mul, rM_sq hK]

lemma evalWord_orth' (hK : KindOK K) (w : List (Fin 3)) : (K.evalWord w).transpose * K.evalWord w = 1 := by
  induction w with
  | nil => simp [evalWord]
  | cons i w ih =>
    simp only [evalWord, Matrix.transpose_mul, rM_tr hK]
    rw [Matrix.mul_assoc, ← Matrix.mul_assoc (K.rM i), rM_sq hK, Matrix.one_mul, ih]

/-! ### Images of pieces -/

lemma image_PK_of {g : Matrix (Fin 3) (Fin 3) ℝ} {k k' : κ} {a : Fin 6} (h : g * K.L k = K.L k' * Pm a) :
    (fun x => g *ᵥ x) '' K.PK k = K.PK k' := by
  rw [PK_eq, PK_eq, Set.image_image]
  conv_rhs => rw [← Pm_image_Q a, Set.image_image]
  congr 1; funext y
  simp only [frameMap, Matrix.mulVec_smul]
  rw [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, h]

/-- An orthogonal map permuting the pieces of the body. -/
def SetPerm (g : Matrix (Fin 3) (Fin 3) ℝ) : Prop := ∀ k, ∃ k', (fun x => g *ᵥ x) '' K.PK k = K.PK k'

lemma SetPerm.mul {g h : Matrix (Fin 3) (Fin 3) ℝ} (hg : K.SetPerm g) (hh : K.SetPerm h) : K.SetPerm (g * h) := by
  intro k
  obtain ⟨k1, e1⟩ := hh k
  obtain ⟨k2, e2⟩ := hg k1
  refine ⟨k2, ?_⟩
  rw [← e2, ← e1, Set.image_image]; congr 1; funext x; rw [Matrix.mulVec_mulVec]

lemma setPerm_evalWord (hK : KindOK K) (w : List (Fin 3)) : K.SetPerm (K.evalWord w) := by
  induction w with
  | nil => intro k; exact ⟨k, by simp [evalWord]⟩
  | cons i w ih =>
    refine SetPerm.mul ?_ ih
    intro k; exact ⟨_, image_PK_of (rM_L hK i k)⟩

/-- **Every piece is the image of the piece `k0` under an orthogonal map.** -/
theorem piece_congr (hK : KindOK K) (k : κ) :
    (K.evalWord (K.words k)).transpose * K.evalWord (K.words k) = 1 ∧
      (fun x => K.evalWord (K.words k) *ᵥ x) '' K.PK K.k0 = K.PK k := by
  refine ⟨evalWord_orth' hK _, image_PK_of (k' := k) (a := K.sig k) ?_⟩
  have := track_spec hK (K.words k)
  rwa [hK.words k] at this

/-- **The point reflection of a piece is a piece.** -/
theorem neg_PK (hK : KindOK K) (k : κ) : (fun x => -x) '' K.PK k = K.PK (K.anti k) := by
  have h : (-1 : Matrix (Fin 3) (Fin 3) ℝ) * K.L k = K.L (K.anti k) * Pm (K.antiS k) := by
    rw [L, L, mul_colMat, colMat_mul_Pm]; congr 1; funext s
    rw [← hK.anti, toV_neg5, Matrix.neg_mulVec, Matrix.one_mulVec]
  rw [← image_PK_of h]; congr 1; funext x; rw [Matrix.neg_mulVec, Matrix.one_mulVec]

/-! ### Affine maps of `Q` preserving `G` -/

lemma gd_bridge (i j : Fin 10) :
    (qc i - qc j) ⬝ᵥ (K.G *ᵥ (qc i - qc j)) = (K.gd5 i j).toR := by
  simp only [gd5, dotProduct, Matrix.mulVec, Fin.sum_univ_three, G, toM, Matrix.of_apply, qc, Pi.sub_apply,
    Q5.toR_add, Q5.toR_mul, Q5.toR_ofQ]
  push_cast; ring

lemma form_pres {M : Matrix (Fin 3) (Fin 3) ℝ} (hG : M.transpose * K.G * M = K.G) (v : R3) :
    (M *ᵥ v) ⬝ᵥ (K.G *ᵥ (M *ᵥ v)) = v ⬝ᵥ (K.G *ᵥ v) := by
  have e : (M *ᵥ v) ⬝ᵥ (K.G *ᵥ (M *ᵥ v)) = v ⬝ᵥ (M.transpose *ᵥ (K.G *ᵥ (M *ᵥ v))) := by
    conv_rhs => rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
  rw [e, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, hG]

/-- **An affine bijection of `Q` that preserves the form `G` is a slot permutation of `autL`.** -/
theorem affineG (hK : KindOK K) {M : Matrix (Fin 3) (Fin 3) ℝ} {z : R3} (hM : M.det ≠ 0)
    (hG : M.transpose * K.G * M = K.G) (h : (fun y => M *ᵥ y + z) '' Q = Q) :
    z = 0 ∧ ∃ a ∈ K.autL, M = Pm a := by
  have hext : ∀ i, ∃ j, M *ᵥ qc i + z = qc j := fun i =>
    extreme_eq_qc (extreme_image_inj hM h (qc_extreme i))
  choose φ hφ using hext
  have pres : ∀ a b, K.gd5 (φ a) (φ b) = K.gd5 a b := by
    intro a b
    apply Q5.toR_inj
    rw [← gd_bridge, ← gd_bridge, ← hφ, ← hφ]
    have : M *ᵥ qc a + z - (M *ᵥ qc b + z) = M *ᵥ (qc a - qc b) := by
      rw [Matrix.mulVec_sub]; abel
    rw [this, form_pres hG]
  have h0 : φ 0 = 0 := by
    by_contra hne
    exact hK.zcert (φ 0) hne (φ (K.zq (φ 0))) (by rw [pres])
  have hz : z = 0 := by
    have := hφ 0
    rw [h0, qc_zero, Matrix.mulVec_zero, zero_add] at this
    exact this
  refine ⟨hz, ?_⟩
  have pc : ∀ i, ![φ (eIdx 0), φ (eIdx 1), φ (eIdx 2)] i = φ (eIdx i) := by intro i; fin_cases i <;> rfl
  obtain ⟨a, ha, hc⟩ := hK.tcert (φ (eIdx 0)) (φ (eIdx 1)) (φ (eIdx 2))
    (fun i => by rw [pc]; have := pres 0 (eIdx i); rw [h0] at this; exact this)
    (fun i j => by rw [pc, pc, pres])
  refine ⟨a, ha, ?_⟩
  have col : ∀ i, M *ᵥ Pi.single i 1 = Pi.single (app6 a i) 1 := by
    intro i
    have e := hφ (eIdx i)
    rw [hz, add_zero, qc_eIdx] at e
    have hci : φ (eIdx i) = eIdx (app6 a i) := by
      rw [← pc]; exact hc i
    rw [e, hci, qc_eIdx]
  ext r i
  have := congrFun (col i) r
  simp only [Matrix.mulVec, dotProduct, Pi.single_apply, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true] at this
  rw [this]; simp only [Pm, Matrix.of_apply]
  by_cases hr : r = app6 a i
  · subst hr; simp
  · simp [hr, Ne.symm hr]

/-! ### Isometries between pieces -/

lemma Pm_mul_inv (a : Fin 6) : Pm a * Pm (inv6 a) = 1 := by
  have h := Pm_inv (inv6 a)
  have e : inv6 (inv6 a) = a := (by decide : ∀ b : Fin 6, inv6 (inv6 b) = b) a
  rwa [e] at h

lemma comp6_assoc : ∀ a b c : Fin 6, comp6 (comp6 a b) c = comp6 a (comp6 b c) := by decide

/-- **An isometry mapping one piece onto another fixes the kept corner and permutes the pieces of the body.** -/
theorem iso_piece (hK : KindOK K) {k m : κ} {ψ : Matrix (Fin 3) (Fin 3) ℝ} {z : R3}
    (hψ : ψ.transpose * ψ = 1) (h : (fun y => z + ψ *ᵥ y) '' K.PK k = K.PK m) :
    z = 0 ∧ K.SetPerm ψ := by
  set Lm := K.L m
  set Lk := K.L k
  have hLm : IsUnit Lm.det := isUnit_iff_ne_zero.mpr (L_det hK m)
  have hLk : IsUnit Lk.det := isUnit_iff_ne_zero.mpr (L_det hK k)
  set M := Lm⁻¹ * ψ * Lk with hMdef
  set z' : R3 := (3 / 2 : ℝ) • (Lm⁻¹ *ᵥ z) with hz'
  have e1 : Lm * M = ψ * Lk := by
    rw [hMdef, ← Matrix.mul_assoc, ← Matrix.mul_assoc, Matrix.mul_nonsing_inv Lm hLm, Matrix.one_mul]
  have e2 : Lm *ᵥ z' = (3 / 2 : ℝ) • z := by
    rw [hz', Matrix.mulVec_smul, Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv Lm hLm, Matrix.one_mulVec]
  have frame : ∀ y, frameMap Lm (M *ᵥ y + z') = z + ψ *ᵥ frameMap Lk y := by
    intro y
    simp only [frameMap]
    rw [Matrix.mulVec_add, Matrix.mulVec_mulVec, e1, e2, smul_add, smul_smul, Matrix.mulVec_smul,
      Matrix.mulVec_mulVec]
    norm_num; rw [add_comm]
  have himg : (fun y => M *ᵥ y + z') '' Q = Q := by
    apply Set.image_injective.mpr (frameMap_injective (L_det hK m))
    rw [Set.image_image, ← PK_eq]
    rw [show (fun y => frameMap Lm (M *ᵥ y + z')) = fun y => z + ψ *ᵥ frameMap Lk y from funext frame]
    rw [← h, PK_eq, Set.image_image]
  have hdetψ : ψ.det ≠ 0 := by
    intro h0; have := congrArg Matrix.det hψ
    rw [Matrix.det_mul, Matrix.det_transpose, h0, mul_zero, Matrix.det_one] at this; norm_num at this
  have hinv : (Lm⁻¹).det ≠ 0 := by
    intro h0; have := congrArg Matrix.det (Matrix.nonsing_inv_mul Lm hLm)
    rw [Matrix.det_mul, h0, zero_mul, Matrix.det_one] at this; norm_num at this
  have hMdet : M.det ≠ 0 := by
    rw [hMdef, Matrix.det_mul, Matrix.det_mul]
    exact mul_ne_zero (mul_ne_zero hinv hdetψ) (L_det hK k)
  have hMG : M.transpose * K.G * M = K.G := by
    calc M.transpose * K.G * M = M.transpose * (Lm.transpose * Lm) * M := by rw [L_gram hK m]
      _ = (Lm * M).transpose * (Lm * M) := by simp only [Matrix.transpose_mul, Matrix.mul_assoc]
      _ = Lk.transpose * (ψ.transpose * ψ) * Lk := by
          rw [e1]; simp only [Matrix.transpose_mul, Matrix.mul_assoc]
      _ = K.G := by rw [hψ, Matrix.mul_one, L_gram hK k]
  obtain ⟨hz0, a, ha, hMa⟩ := affineG hK hMdet hMG himg
  have hz : z = 0 := by
    have h1 : Lm⁻¹ *ᵥ z = 0 := by
      rcases smul_eq_zero.mp (hz'.symm.trans hz0) with h | h
      · norm_num at h
      · exact h
    calc z = Lm *ᵥ (Lm⁻¹ *ᵥ z) := by
          rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv Lm hLm, Matrix.one_mulVec]
      _ = 0 := by rw [h1, Matrix.mulVec_zero]
  refine ⟨hz, ?_⟩
  -- `ψ L_k = L_m P_a`
  have hψL : ψ * Lk = Lm * Pm a := by
    rw [← hMa, hMdef, ← Matrix.mul_assoc, ← Matrix.mul_assoc, Matrix.mul_nonsing_inv Lm hLm, Matrix.one_mul]
  -- words
  set Wk := K.evalWord (K.words k)
  set Wm := K.evalWord (K.words m)
  have hWk : Wk * K.L K.k0 = Lk * Pm (K.sig k) := by
    have := track_spec hK (K.words k); rw [hK.words k] at this; exact this
  have hWm : Wm * K.L K.k0 = Lm * Pm (K.sig m) := by
    have := track_spec hK (K.words m); rw [hK.words m] at this; exact this
  set a'' := comp6 (inv6 (K.sig m)) (comp6 a (K.sig k))
  have ha'' : a'' ∈ K.autL := hK.autClosed k m a ha
  set U := K.evalWord (K.autW a'')
  have hU : U * K.L K.k0 = K.L K.k0 * Pm a'' := by
    have := track_spec hK (K.autW a''); rw [hK.autW a'' ha''] at this; exact this
  have hLm' : Lm = Wm * K.L K.k0 * Pm (inv6 (K.sig m)) := by
    rw [hWm, Matrix.mul_assoc, Pm_mul_inv, Matrix.mul_one]
  have key : ψ * Wk * K.L K.k0 = Wm * U * K.L K.k0 := by
    rw [Matrix.mul_assoc, hWk, ← Matrix.mul_assoc, hψL, hLm', Matrix.mul_assoc Wm U, hU]
    simp only [Matrix.mul_assoc, Pm_mul_Pm, comp6_assoc]; rfl
  have hL0 : IsUnit (K.L K.k0).det := isUnit_iff_ne_zero.mpr (L_det hK K.k0)
  have key2 : ψ * Wk = Wm * U := by
    have := congrArg (· * (K.L K.k0)⁻¹) key
    simpa only [Matrix.mul_assoc, Matrix.mul_nonsing_inv _ hL0, Matrix.mul_one] using this
  have hψ' : ψ = Wm * U * Wk.transpose := by
    rw [← key2, Matrix.mul_assoc, evalWord_orth hK, Matrix.mul_one]
  rw [hψ', evalWord_tr hK]
  exact SetPerm.mul (SetPerm.mul (setPerm_evalWord hK _) (setPerm_evalWord hK _)) (setPerm_evalWord hK _)

end Kind

end HeptahedraLadder
