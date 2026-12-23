module

public import Mathlib
public import DictoHeptahedra.Builds
public import DictoHeptahedra.FaceData

@[expose] public section

/-!
# Every skin: the bond network of skin `d` is the Goldberg–Coxeter cage GC(d + 1, 0)

DICTO's heptahedra (paper #126, *The DICTO Heptahedra*, DICTO DOI 10.5281/zenodo.24830778): the bond network of skin `d`
of the icosahedron build is GC(d+1, 0) of C20 (= GP(d+1, 0): C20, C80, C180, C320, …) and that of the dodecahedron build
is GC(d+1, 0) of C60 (= GP(d+1, d+1): C60, C240, C540, C960, …), **for every `d`**.

The cage is defined without pieces or geometry (`gcGraph`): a triangulated surface is given by corner labels
`L t : Fin 3 → Fin nV` of its triangles `t`; a point of the `m`-fold subdivision of triangle `t` is the formal combination
`∑ cᵢ (L t i)` (`lpt`, a function on the labels, so a point on a shared side or corner has one name for all its
triangles); the small triangles of `t` are the up triangles with corners `c + eᵢ` (`c ≥ 0`, `∑ c = m - 1`) and the down
triangles with corners `c + 𝟙 - eᵢ` (`c ≥ 0`, `∑ c = m - 2`), the `m²` triangles of the subdivision; two different small
triangles are joined when they share two corners (a side). This is the dual graph of the class-`(m, 0)` subdivision,
GC(m, 0) of the cubic graph dual to the surface. `dodL_dual_C60` and `icoL_dual_C20` check that the triangles of the
dodecahedron build (the pentakis dodecahedron) and of the icosahedron build are the dual triangulations of the truncated
icosahedron C60 and of the dodecahedron C20 (graphs of #126's Lean entry): a bijection of triangles with cage vertices and
of corner labels with cage faces under which the three corners of every triangle are the three faces at its vertex.

`bond_iso_gc`: for any closed fan whose labels pass four finite checks (`Labels`), the bond graph of skin `d` is
isomorphic to `gcGraph L (d + 1)`, for every `d`; the map sends a member to its small triangle.

Not formalised: that GC(m, 0) of C60 is GP(m, m) (Coxeter's class `(m, m)` net on the icosahedron). This is the
Goldberg–Coxeter product rule (1,1)·(m,0) = (m,m); a proof for all `m` is in the study, and the identity is checked by
computation for `m ≤ 13`; a Lean proof would need a structural formalisation of Coxeter's net for all `m`, which the
entry's `gpNet` (a list computation with duplicate removal) does not give.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

open Function

section GC

variable {N nV : ℕ}

/-- The point `∑ cᵢ Aᵢ` of a subdivided triangle with corner labels `A`, as a function on the labels. -/
def lpt (A : Fin 3 → Fin nV) (c : Z3) : Fin nV → ℤ := fun v => ∑ i, if A i = v then c i else 0

def ones3 : Z3 := fun _ => 1

/-- Corner `i` of a small triangle: up `n + eᵢ`, down `m + 𝟙 - eᵢ`. -/
def tcorner (X : Tile) (i : Fin 3) : Z3 := Sum.elim (fun n => n + eIdx i) (fun m => m + ones3 - eIdx i) X

/-- A small triangle of triangle `A`, as the set of its three corners. -/
def smallTri (A : Fin 3 → Fin nV) (X : Tile) : Finset (Fin nV → ℤ) := Finset.univ.image fun i => lpt A (tcorner X i)

/-- The small triangles of the `m`-fold subdivision of the surface with triangles `L` (for each triangle, the up and
down triangles listed by `skinMembers (m - 1)`: `c ≥ 0` with `∑ c = m - 1`, resp. `m - 2`). -/
def gcVerts (L : Fin N → Fin 3 → Fin nV) (m : ℕ) : Finset (Finset (Fin nV → ℤ)) :=
  (skinMembers (N := N) (m - 1)).image fun P => smallTri (L P.1) P.2

/-- Two corner sets share a side: two different common corners. -/
def ShareSide (S T : Finset (Fin nV → ℤ)) : Prop := ∃ p ∈ S, ∃ q ∈ S, p ≠ q ∧ p ∈ T ∧ q ∈ T

/-- **GC(m, 0)** of the cubic graph dual to the surface `L`: the small triangles of the `m`-fold subdivision, two
different ones joined when they share a side. -/
def gcGraph (L : Fin N → Fin 3 → Fin nV) (m : ℕ) : SimpleGraph (gcVerts L m) where
  Adj S T := S ≠ T ∧ ShareSide S.1 T.1
  symm := ⟨fun S T ⟨h1, p, hp, q, hq, hpq, hpT, hqT⟩ => ⟨Ne.symm h1, p, hpT, q, hqT, hpq, hp, hq⟩⟩
  loopless := ⟨fun S h => h.1 rfl⟩

lemma lpt_self {A : Fin 3 → Fin nV} (hA : Injective A) (c : Z3) (j : Fin 3) : lpt A c (A j) = c j := by
  simp [lpt, hA.eq_iff]

lemma lpt_out {A : Fin 3 → Fin nV} {v : Fin nV} (h : ∀ i, A i ≠ v) (c : Z3) : lpt A c v = 0 := by
  simp [lpt, h]

lemma lpt_inj {A : Fin 3 → Fin nV} (hA : Injective A) {c c' : Z3} (h : lpt A c = lpt A c') : c = c' := by
  funext j; rw [← lpt_self hA c j, ← lpt_self hA c' j, h]

lemma e_pair : ∀ i i' j j' : Fin 3, i ≠ i' → eIdx i - eIdx i' = eIdx j - eIdx j' → i = j ∧ i' = j' := by decide

lemma e_third : ∀ i i' : Fin 3, i ≠ i' → ∃ r, ones3 - eIdx i' - eIdx i = eIdx r := by decide

lemma e_opp : ∀ k : Fin 3, ∃ i1 i2 : Fin 3, i1 ≠ i2 ∧ eIdx i1 = ones3 - eIdx k - eIdx i2 ∧
    eIdx i2 = ones3 - eIdx k - eIdx i1 := by decide

lemma e_k_ne : ∀ k j : Fin 3, eIdx k + eIdx k + eIdx j ≠ ones3 := by decide

lemma e_inj : ∀ a b : Fin 3, eIdx a = eIdx b → a = b := by decide

lemma two_other : ∀ j1 j2 : Fin 3, j1 ≠ j2 → ∃ k, k ≠ j1 ∧ k ≠ j2 ∧ ∀ j, j ≠ k → j = j1 ∨ j = j2 := by decide

lemma e_comp (σ : Equiv.Perm (Fin 3)) (i : Fin 3) : eIdx i ∘ σ = eIdx (σ.symm i) := by
  funext l; simp [eIdx, Equiv.eq_symm_apply]

lemma corner_isum {d : ℕ} {X : Tile} (hX : inSkin d X) (i : Fin 3) : isum (tcorner X i) = d + 1 := by
  rcases X with n | m
  · have h := hX.2
    simp only [tcorner, Sum.elim_inl]
    rcases fin3_cases i with rfl | rfl | rfl <;> simp [isum, eIdx] at h ⊢ <;> omega
  · have h := hX.2
    simp only [tcorner, Sum.elim_inr]
    rcases fin3_cases i with rfl | rfl | rfl <;> simp [isum, eIdx, ones3] at h ⊢ <;> omega

lemma corner_nonneg {d : ℕ} {X : Tile} (hX : inSkin d X) (i l : Fin 3) : 0 ≤ tcorner X i l := by
  rcases X with n | m
  · have := (nonneg_iff n).mp hX.1 l
    simp only [tcorner, Sum.elim_inl, Pi.add_apply, eIdx]; split_ifs <;> omega
  · have := (nonneg_iff m).mp hX.1 l
    simp only [tcorner, Sum.elim_inr, Pi.add_apply, Pi.sub_apply, ones3, eIdx]; split_ifs <;> omega

lemma tcorner_ne (X : Tile) {i i' : Fin 3} (h : i ≠ i') : tcorner X i ≠ tcorner X i' := by
  intro he; apply h; apply e_inj
  rcases X with n | m
  · simp only [tcorner, Sum.elim_inl] at he; linear_combination he
  · simp only [tcorner, Sum.elim_inr] at he; linear_combination -he

lemma exists_gt_lt {c c' : Z3} (hs : isum c = isum c') (hne : c ≠ c') : ∃ j1 j2, c' j1 < c j1 ∧ c j2 < c' j2 := by
  simp only [isum] at hs
  have h1 : ∃ j, c' j < c j := by
    by_contra h; push_neg at h; apply hne; funext j
    have := h 0; have := h 1; have := h 2
    rcases fin3_cases j with rfl | rfl | rfl <;> omega
  have h2 : ∃ j, c j < c' j := by
    by_contra h; push_neg at h; apply hne; funext j
    have := h 0; have := h 1; have := h 2
    rcases fin3_cases j with rfl | rfl | rfl <;> omega
  obtain ⟨j1, hj1⟩ := h1; obtain ⟨j2, hj2⟩ := h2
  exact ⟨j1, j2, hj1, hj2⟩

lemma up_of_two {d : ℕ} {X : Tile} (hX : inSkin d X) {i i' k : Fin 3} (hii : i ≠ i') (h : tcorner X i k = 0)
    (h' : tcorner X i' k = 0) : ∃ n, X = Sum.inl n ∧ n k = 0 := by
  rcases X with n | m
  · refine ⟨n, rfl, ?_⟩
    have := (nonneg_iff n).mp hX.1 k
    simp only [tcorner, Sum.elim_inl, Pi.add_apply, eIdx] at h; split_ifs at h <;> omega
  · exfalso
    have := (nonneg_iff m).mp hX.1 k
    rcases eq_or_ne k i with h1 | h1
    · rcases eq_or_ne k i' with h2 | h2
      · exact hii (h1.symm.trans h2)
      · simp [tcorner, eIdx, ones3, h2] at h' <;> omega
    · simp [tcorner, eIdx, ones3, h1] at h <;> omega

/-- Two different small triangles of one triangle with two common corners are neighbours (`nbr`). -/
lemma cone_pair (partner : Fin N → Fin 3 → Fin N) (σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)) {t : Fin N} {d : ℕ}
    {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) {i i' j j' : Fin 3} (hii : i ≠ i')
    (h1 : tcorner X i = tcorner Y j) (h2 : tcorner X i' = tcorner Y j') :
    ∃ k, (t, Y) = nbr partner σ σ' (t, X) k := by
  rcases X with n | m <;> rcases Y with n' | m' <;> simp only [tcorner, Sum.elim_inl, Sum.elim_inr] at h1 h2
  · have he : eIdx i - eIdx i' = eIdx j - eIdx j' := by linear_combination h1 - h2
    obtain ⟨hj, -⟩ := e_pair _ _ _ _ hii he
    rw [← hj] at h1
    exact (hXY (by rw [add_right_cancel h1])).elim
  · have he : eIdx i - eIdx i' = eIdx j' - eIdx j := by linear_combination h1 - h2
    obtain ⟨-, hj⟩ := e_pair _ _ _ _ hii he
    rw [← hj] at h1
    obtain ⟨r, hr⟩ := e_third i i' hii
    have hn : n = m' + eIdx r := by linear_combination h1 + hr
    have hm := (nonneg_iff m').mp hY.1 r
    have hnr : 1 ≤ n r := by rw [hn]; simp [eIdx] <;> omega
    refine ⟨r, ?_⟩
    simp only [nbr, Sum.elim_inl, if_pos hnr]
    rw [hn, add_sub_cancel_right]
  · have he : eIdx i' - eIdx i = eIdx j - eIdx j' := by linear_combination h1 - h2
    obtain ⟨hj, -⟩ := e_pair _ _ _ _ (Ne.symm hii) he
    rw [← hj] at h1
    obtain ⟨r, hr⟩ := e_third i' i (Ne.symm hii)
    have hn : n' = m + eIdx r := by linear_combination -h1 + hr
    exact ⟨r, by simp only [nbr, Sum.elim_inr, hn]⟩
  · have he : eIdx i' - eIdx i = eIdx j' - eIdx j := by linear_combination h1 - h2
    obtain ⟨-, hj⟩ := e_pair _ _ _ _ (Ne.symm hii) he
    rw [← hj] at h1
    exact (hXY (by rw [show m = m' by linear_combination h1])).elim

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N}
  {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)} {L : Fin N → Fin 3 → Fin nV}

/-- **The label checks** (finite, decided for each build): the corners of a triangle are different; across a wall the
partner triangle carries the two wall labels in the wall positions and a third label that is not a label of the triangle;
a triangle sharing the two labels off position `k` with another triangle is its partner across wall `k`. -/
structure Labels (partner : Fin N → Fin 3 → Fin N) (σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3))
    (L : Fin N → Fin 3 → Fin nV) : Prop where
  inj : ∀ t, Injective (L t)
  wall : ∀ t k i, i ≠ 2 → L (partner t k) (σ' t k i) = L t (σ t k i)
  third : ∀ t k j, L (partner t k) (σ' t k 2) ≠ L t j
  part : ∀ t t' k, t ≠ t' → (∀ j, j ≠ k → ∃ i, L t j = L t' i) → partner t k = t'

lemma notin (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) (t : Fin N) (k : Fin 3) :
    ∀ i, L (partner t k) i ≠ L t k := by
  intro x hx
  have hxa : x = σ' t k ((σ' t k).symm x) := by simp
  by_cases ha : (σ' t k).symm x = 2
  · rw [hxa, ha] at hx; exact hL.third t k k hx
  · rw [hxa, hL.wall t k _ ha] at hx
    have h := hL.inj t hx
    exact ha ((σ t k).injective (h.trans (hF.opp t k).symm))

lemma lpt_wall (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) (t : Fin N) (k : Fin 3) (c : Z3)
    (hc : c k = 0) : lpt (L t) c = lpt (L (partner t k)) ((c ∘ σ t k) ∘ (σ' t k).symm) := by
  funext v
  have e1 : lpt (L t) c v = ∑ a, if L t (σ t k a) = v then c (σ t k a) else 0 :=
    (Equiv.sum_comp (σ t k) (fun i => if L t i = v then c i else 0)).symm
  have e2 : lpt (L (partner t k)) ((c ∘ σ t k) ∘ (σ' t k).symm) v =
      ∑ a, if L (partner t k) (σ' t k a) = v then c (σ t k a) else 0 := by
    have := (Equiv.sum_comp (σ' t k)
      (fun i => if L (partner t k) i = v then ((c ∘ σ t k) ∘ (σ' t k).symm) i else 0)).symm
    simpa [lpt] using this
  rw [e1, e2, Fin.sum_univ_three, Fin.sum_univ_three, hL.wall t k 0 (by decide), hL.wall t k 1 (by decide),
    hF.opp t k, hc]
  simp

/-- **Sharing a side gives a bond partner.** -/
theorem share_imp_nbr (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) {d : ℕ} {P Q : Fin N × Tile}
    (hP : inSkin d P.2) (hQ : inSkin d Q.2) (hPQ : P ≠ Q)
    (h : ShareSide (smallTri (L P.1) P.2) (smallTri (L Q.1) Q.2)) : ∃ k, Q = nbr partner σ σ' P k := by
  obtain ⟨t, X⟩ := P
  obtain ⟨t', Y⟩ := Q
  obtain ⟨p, hp, q, hq, hpq, hpQ, hqQ⟩ := h
  simp only [smallTri, Finset.mem_image, Finset.mem_univ, true_and] at hp hq hpQ hqQ
  obtain ⟨i, rfl⟩ := hp
  obtain ⟨i', rfl⟩ := hq
  obtain ⟨j, hj⟩ := hpQ
  obtain ⟨j', hj'⟩ := hqQ
  have hii : i ≠ i' := fun h => hpq (by rw [h])
  by_cases htt : t = t'
  · subst htt
    have hXY : X ≠ Y := fun h => hPQ (by rw [h])
    exact cone_pair partner σ σ' hP hQ hXY hii (lpt_inj (hL.inj _) hj).symm (lpt_inj (hL.inj _) hj').symm
  have hcc : tcorner X i ≠ tcorner X i' := fun h => hpq (by rw [h])
  obtain ⟨j1, j2, h1, h2⟩ := exists_gt_lt (by rw [corner_isum hP, corner_isum hP]) hcc
  have hj12 : j1 ≠ j2 := by rintro rfl; omega
  have inR : ∀ (e b : Z3) (jj : Fin 3), lpt (L t') b = lpt (L t) e → e jj ≠ 0 → ∃ i, L t jj = L t' i := by
    intro e b jj he hne
    by_contra hn; push_neg at hn
    apply hne; rw [← lpt_self (hL.inj t) e jj, ← he, lpt_out (fun i => (hn i).symm)]
  have hc1 : tcorner X i j1 ≠ 0 := by have := corner_nonneg (X := X) hP i' j1; omega
  have hc2 : tcorner X i' j2 ≠ 0 := by have := corner_nonneg (X := X) hP i j2; omega
  obtain ⟨k, -, -, hk⟩ := two_other j1 j2 hj12
  have hpk : partner t k = t' := hL.part t t' k htt (fun jj hjj => by
    rcases hk jj hjj with rfl | rfl
    · exact inR _ _ jj hj hc1
    · exact inR _ _ jj hj' hc2)
  subst hpk
  have hno := notin hF hL t k
  have ck : ∀ (e b : Z3), lpt (L (partner t k)) b = lpt (L t) e → e k = 0 := fun e b he => by
    rw [← lpt_self (hL.inj t) e k, ← he, lpt_out hno]
  have hthird : ∀ i, L t i ≠ L (partner t k) (σ' t k 2) := fun i h => hL.third t k i h.symm
  have ek : ∀ (e b : Z3), lpt (L (partner t k)) b = lpt (L t) e → b (σ' t k 2) = 0 := fun e b he => by
    rw [← lpt_self (hL.inj (partner t k)) b (σ' t k 2), he, lpt_out hthird]
  have trans : ∀ (e b : Z3), lpt (L (partner t k)) b = lpt (L t) e → e k = 0 → b (σ' t k 2) = 0 →
      e ∘ σ t k = b ∘ σ' t k := by
    intro e b he hek hb; funext a
    by_cases ha : a = 2
    · subst ha; simp only [Function.comp]; rw [hF.opp t k, hek, hb]
    · simp only [Function.comp]
      rw [← lpt_self (hL.inj t) e (σ t k a), ← lpt_self (hL.inj (partner t k)) b (σ' t k a), hL.wall t k a ha, he]
  have hck := ck _ _ hj
  have hc'k := ck _ _ hj'
  have hjj : j ≠ j' := fun h => hpq (by rw [← hj, ← hj', h])
  have hYj := ek _ _ hj
  have hYj' := ek _ _ hj'
  have E1 := trans _ _ hj hck hYj
  have E2 := trans _ _ hj' hc'k hYj'
  obtain ⟨n, rfl, hnk⟩ := up_of_two hP hii hck hc'k
  obtain ⟨n', rfl, -⟩ := up_of_two hQ hjj hYj hYj'
  have key : ∀ (a b : Z3) (x y : Fin 3), (a + eIdx x) ∘ σ t k = (b + eIdx y) ∘ σ' t k →
      a ∘ σ t k + eIdx ((σ t k).symm x) = b ∘ σ' t k + eIdx ((σ' t k).symm y) := by
    intro a b x y h; rw [← e_comp, ← e_comp]; exact h
  have K1 := key n n' i j E1
  have K2 := key n n' i' j' E2
  have he : eIdx ((σ t k).symm i) - eIdx ((σ t k).symm i') = eIdx ((σ' t k).symm j) - eIdx ((σ' t k).symm j') := by
    linear_combination K1 - K2
  obtain ⟨hxy, -⟩ := e_pair _ _ _ _ (fun h => hii ((σ t k).symm.injective h)) he
  rw [hxy] at K1
  have hcomp : n ∘ σ t k = n' ∘ σ' t k := add_right_cancel K1
  have hn' : n' = (n ∘ σ t k) ∘ (σ' t k).symm := by rw [hcomp]; funext l; simp
  refine ⟨k, ?_⟩
  simp only [nbr, Sum.elim_inl, if_neg (show ¬ 1 ≤ n k by omega)]
  rw [hn']

/-- **A bond partner shares a side.** -/
theorem nbr_share (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) {d : ℕ} {P : Fin N × Tile}
    (hP : inSkin d P.2) (k : Fin 3) :
    ShareSide (smallTri (L P.1) P.2) (smallTri (L (nbr partner σ σ' P k).1) (nbr partner σ σ' P k).2) := by
  obtain ⟨t, X⟩ := P
  dsimp only
  have mem : ∀ (A : Fin 3 → Fin nV) (Z : Tile) (i : Fin 3), lpt A (tcorner Z i) ∈ smallTri A Z :=
    fun A Z i => Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩
  rcases X with n | m
  · by_cases hk : 1 ≤ n k
    · have hQ : nbr partner σ σ' (t, Sum.inl n) k = (t, Sum.inr (n - eIdx k)) := by simp [nbr, hk]
      rw [hQ]
      obtain ⟨i1, i2, h12, e1, e2⟩ := e_opp k
      refine ⟨_, mem _ _ i1, _, mem _ _ i2, fun h => tcorner_ne _ h12 (lpt_inj (hL.inj t) h), ?_, ?_⟩
      · have : lpt (L t) (tcorner (Sum.inr (n - eIdx k)) i2) = lpt (L t) (tcorner (Sum.inl n) i1) := by
          congr 1; simp only [tcorner, Sum.elim_inl, Sum.elim_inr]; linear_combination -e1
        rw [← this]; exact mem _ _ i2
      · have : lpt (L t) (tcorner (Sum.inr (n - eIdx k)) i1) = lpt (L t) (tcorner (Sum.inl n) i2) := by
          congr 1; simp only [tcorner, Sum.elim_inl, Sum.elim_inr]; linear_combination -e2
        rw [← this]; exact mem _ _ i1
    · have hnk : n k = 0 := by have := (nonneg_iff n).mp hP.1 k; omega
      have hQ : nbr partner σ σ' (t, Sum.inl n) k =
          (partner t k, Sum.inl ((n ∘ σ t k) ∘ (σ' t k).symm)) := by simp [nbr, hk]
      rw [hQ]
      have step : ∀ a : Fin 3, a ≠ 2 → lpt (L t) (tcorner (Sum.inl n) (σ t k a)) =
          lpt (L (partner t k)) (tcorner (Sum.inl ((n ∘ σ t k) ∘ (σ' t k).symm)) (σ' t k a)) := by
        intro a ha
        have hka : k ≠ σ t k a := fun h => ha ((σ t k).injective ((hF.opp t k).trans h)).symm
        rw [lpt_wall hF hL t k (tcorner (Sum.inl n) (σ t k a)) (by simp [tcorner, eIdx, hnk, hka])]
        congr 1; funext l; simp [tcorner, eIdx, Equiv.symm_apply_eq]
      refine ⟨_, mem _ _ (σ t k 0), _, mem _ _ (σ t k 1),
        fun h => tcorner_ne _ (fun h' => absurd ((σ t k).injective h') (by decide)) (lpt_inj (hL.inj t) h), ?_, ?_⟩
      · rw [step 0 (by decide)]; exact mem _ _ _
      · rw [step 1 (by decide)]; exact mem _ _ _
  · have hQ : nbr partner σ σ' (t, Sum.inr m) k = (t, Sum.inl (m + eIdx k)) := by simp [nbr]
    rw [hQ]
    obtain ⟨i1, i2, h12, e1, e2⟩ := e_opp k
    refine ⟨_, mem _ _ i2, _, mem _ _ i1, fun h => tcorner_ne _ (Ne.symm h12) (lpt_inj (hL.inj t) h), ?_, ?_⟩
    · have : lpt (L t) (tcorner (Sum.inl (m + eIdx k)) i1) = lpt (L t) (tcorner (Sum.inr m) i2) := by
        congr 1; simp only [tcorner, Sum.elim_inl, Sum.elim_inr]; linear_combination e1
      rw [← this]; exact mem _ _ i1
    · have : lpt (L t) (tcorner (Sum.inl (m + eIdx k)) i2) = lpt (L t) (tcorner (Sum.inr m) i1) := by
        congr 1; simp only [tcorner, Sum.elim_inl, Sum.elim_inr]; linear_combination e2
      rw [← this]; exact mem _ _ i2

/-- Different members have different small triangles. -/
theorem smallTri_inj (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) {d : ℕ} {P Q : Fin N × Tile}
    (hP : inSkin d P.2) (hQ : inSkin d Q.2) (h : smallTri (L P.1) P.2 = smallTri (L Q.1) Q.2) : P = Q := by
  by_contra hPQ
  have mem : ∀ (A : Fin 3 → Fin nV) (Z : Tile) (i : Fin 3), lpt A (tcorner Z i) ∈ smallTri A Z :=
    fun A Z i => Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩
  have hs : ShareSide (smallTri (L P.1) P.2) (smallTri (L Q.1) Q.2) := by
    rw [← h]
    exact ⟨_, mem _ _ 0, _, mem _ _ 1, fun e => tcorner_ne _ (by decide) (lpt_inj (hL.inj P.1) e),
      mem _ _ 0, mem _ _ 1⟩
  obtain ⟨k, rfl⟩ := share_imp_nbr hF hL hP hQ hPQ hs
  obtain ⟨t, X⟩ := P
  dsimp only at h hP
  have hk := mem (L t) X k
  rw [h] at hk
  rcases X with n | m
  · by_cases h1 : 1 ≤ n k
    · have hQv : nbr partner σ σ' (t, Sum.inl n) k = (t, Sum.inr (n - eIdx k)) := by simp [nbr, h1]
      rw [hQv] at hk
      simp only [smallTri, Finset.mem_image, Finset.mem_univ, true_and] at hk
      obtain ⟨j, hj⟩ := hk
      have := lpt_inj (hL.inj t) hj
      simp only [tcorner, Sum.elim_inl, Sum.elim_inr] at this
      exact e_k_ne k j (by linear_combination -this)
    · have hQv : nbr partner σ σ' (t, Sum.inl n) k =
          (partner t k, Sum.inl ((n ∘ σ t k) ∘ (σ' t k).symm)) := by simp [nbr, h1]
      rw [hQv] at hk
      simp only [smallTri, Finset.mem_image, Finset.mem_univ, true_and] at hk
      obtain ⟨j, hj⟩ := hk
      have h2 := congrFun hj (L t k)
      rw [lpt_self (hL.inj t), lpt_out (notin hF hL t k)] at h2
      have := (nonneg_iff n).mp hP.1 k
      simp [tcorner, eIdx] at h2 <;> omega
  · have hQv : nbr partner σ σ' (t, Sum.inr m) k = (t, Sum.inl (m + eIdx k)) := by simp [nbr]
    rw [hQv] at hk
    simp only [smallTri, Finset.mem_image, Finset.mem_univ, true_and] at hk
    obtain ⟨j, hj⟩ := hk
    have := lpt_inj (hL.inj t) hj
    simp only [tcorner, Sum.elim_inl, Sum.elim_inr] at this
    exact e_k_ne k j (by linear_combination this)

/-- **Every skin.** For a closed fan whose labels pass the checks, the bond graph of skin `d` (pentagon contacts) is
isomorphic to GC(d + 1, 0) of the surface, for every `d`; a member goes to its small triangle. -/
theorem bond_iso_gc (hF : ClosedFan s partner σ σ') (hL : Labels partner σ σ' L) (d : ℕ) :
    Nonempty (bondGraph s d ≃g gcGraph L (d + 1)) := by
  let f : skinMembers (N := N) d → gcVerts L (d + 1) := fun P =>
    ⟨smallTri (L P.1.1) P.1.2, by
      unfold gcVerts; rw [Nat.add_sub_cancel]
      exact Finset.mem_image_of_mem (fun P : Fin N × Tile => smallTri (L P.1) P.2) P.2⟩
  have hinj : Injective f := fun P Q h => Subtype.ext
    (smallTri_inj hF hL (mem_skinMembers.mp P.2) (mem_skinMembers.mp Q.2) (congrArg Subtype.val h))
  have hsurj : Surjective f := by
    rintro ⟨S, hS⟩
    simp only [gcVerts, Finset.mem_image] at hS
    obtain ⟨P, hP, rfl⟩ := hS
    exact ⟨⟨P, by simpa using hP⟩, rfl⟩
  refine ⟨⟨Equiv.ofBijective f ⟨hinj, hsurj⟩, @fun P Q => ?_⟩⟩
  show (gcGraph L (d + 1)).Adj (f P) (f Q) ↔ (bondGraph s d).Adj P Q
  rw [bondGraph_adj]
  have hP := mem_skinMembers.mp P.2
  have hQ := mem_skinMembers.mp Q.2
  constructor
  · rintro ⟨hne, hs⟩
    have hPQ : P.1 ≠ Q.1 := fun h => hne (Subtype.ext (by
      show smallTri (L P.1.1) P.1.2 = smallTri (L Q.1.1) Q.1.2; rw [h]))
    refine ⟨fun h => hPQ (congrArg Subtype.val h), ?_⟩
    obtain ⟨k, hk⟩ := share_imp_nbr hF hL hP hQ hPQ hs
    exact ((nbr_spec hF d hP).2.2.2 Q.1 hQ (Ne.symm hPQ)).mpr ⟨k, hk⟩
  · rintro ⟨hne, hc⟩
    have hPQ : P.1 ≠ Q.1 := fun h => hne (Subtype.ext h)
    obtain ⟨k, hk⟩ := ((nbr_spec hF d hP).2.2.2 Q.1 hQ (Ne.symm hPQ)).mp hc
    refine ⟨fun h => hPQ (smallTri_inj hF hL hP hQ (congrArg Subtype.val h)), ?_⟩
    show ShareSide (smallTri (L P.1.1) P.1.2) (smallTri (L Q.1.1) Q.1.2)
    rw [hk]; exact nbr_share hF hL hP k

end GC

/-! ## The two builds -/

/-- Corner labels of the icosahedron build (12 vertex directions). -/
def icoL (t : Fin 20) (i : Fin 3) : Fin 12 := ⟨icoData.triN t i % 12, Nat.mod_lt _ (by norm_num)⟩

/-- Corner labels of the dodecahedron build (20 dodecahedron vertices, 12 face centres). -/
def dodL (t : Fin 60) (i : Fin 3) : Fin 32 := ⟨dodData.triN t i % 32, Nat.mod_lt _ (by norm_num)⟩

theorem ico_labels : Labels (bPart icoData 20) (bSg icoData 20) (bSg' icoData 20) icoL :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem dod_labels : Labels (bPart dodData 60) (bSg dodData 60) (bSg' dodData 60) dodL :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Triangle `t` of the icosahedron build ↦ vertex of the dodecahedron C20 (`dodFaces` numbering). -/
def icoToC20 : List ℕ := [0, 9, 8, 4, 15, 10, 1, 16, 14, 2, 11, 3, 17, 6, 12, 18, 13, 5, 19, 7]
/-- Corner label of the icosahedron build ↦ face of C20. -/
def icoLabToC20Face : List ℕ := [0, 1, 2, 8, 6, 7, 5, 3, 4, 9, 10, 11]
/-- Triangle `t` of the dodecahedron build ↦ vertex of the truncated icosahedron C60 (`tiFaces` numbering). -/
def dodToC60 : List ℕ := [0, 36, 48, 24, 12, 14, 26, 38, 2, 50, 6, 42, 18, 30, 54, 13, 25, 49, 1, 37, 40, 4, 52, 28, 16,
  17, 41, 5, 53, 29, 10, 46, 22, 34, 58, 19, 43, 7, 55, 31, 44, 8, 56, 32, 20, 21, 45, 9, 57, 33, 11, 59, 35, 23, 47, 15,
  27, 3, 51, 39]
/-- Corner label of the dodecahedron build ↦ face of C60. -/
def dodLabToC60Face : List ℕ := [22, 21, 26, 15, 16, 23, 30, 31, 25, 12, 14, 13, 29, 27, 18, 20, 24, 28, 19, 17, 0, 2, 6,
  1, 4, 5, 10, 7, 8, 9, 11, 3]

/-- **The icosahedron build's surface is the dual triangulation of C20**: bijections of triangles with the 20 vertices
and of labels with the 12 faces of the dodecahedron, the three corners of every triangle going to the three faces at
its vertex (every vertex lies on exactly three faces). -/
theorem icoL_dual_C20 : icoToC20.Perm (List.range 20) ∧ icoLabToC20Face.Perm (List.range 12) ∧
    (∀ t : Fin 20, ∀ i : Fin 3, icoToC20.getD t 0 ∈ dodFaces.getD (icoLabToC20Face.getD (icoL t i) 0) []) ∧
    (∀ v : Fin 20, ((List.range 12).filter fun f => decide (v.val ∈ dodFaces.getD f [])).length = 3) := by
  decide +kernel

/-- **The dodecahedron build's surface (the pentakis dodecahedron) is the dual triangulation of C60.** -/
theorem dodL_dual_C60 : dodToC60.Perm (List.range 60) ∧ dodLabToC60Face.Perm (List.range 32) ∧
    (∀ t : Fin 60, ∀ i : Fin 3, dodToC60.getD t 0 ∈ tiFaces.getD (dodLabToC60Face.getD (dodL t i) 0) []) ∧
    (∀ v : Fin 60, ((List.range 32).filter fun f => decide (v.val ∈ tiFaces.getD f [])).length = 3) := by
  decide +kernel

/-- **Icosahedron build, every skin `d`: the bond network is GC(d + 1, 0) of C20 = GP(d + 1, 0)** (C20, C80, C180, …). -/
theorem ico_skin_GC (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    Nonempty (bondGraph (bSteps icoData 20 lam) d ≃g gcGraph icoL (d + 1)) :=
  bond_iso_gc (ico_closedFan lam hlam) ico_labels d

/-- **Dodecahedron build, every skin `d`: the bond network is GC(d + 1, 0) of C60** (C60, C240, C540, C960, …). -/
theorem dod_skin_GC (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    Nonempty (bondGraph (bSteps dodData 60 lam) d ≃g gcGraph dodL (d + 1)) :=
  bond_iso_gc (dod_closedFan lam hlam) dod_labels d

end DictoHeptahedraProof
