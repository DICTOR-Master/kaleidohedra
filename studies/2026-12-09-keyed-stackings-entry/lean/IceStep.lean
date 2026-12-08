module

public import KeyedStackings.IceGlobalData
public import KeyedStackings.MetalSites

@[expose] public section

/-!
# The global step for the ice cells: the eclipsed placements cannot occur; a copy sitting at an atom has copies
sitting at its four bonded neighbours
-/

namespace KeyedStackings

open Matrix

theorem iKwOK_true : iKwOK = true := by decide +kernel
theorem iSymOK_true : iSymOK = true := by decide +kernel
theorem iCoverOK_true : iCoverOK = true := by decide +kernel
theorem iSideOK_true : iSideOK = true := by decide +kernel
theorem iMidOK_true : iMidOK = true := by decide +kernel
theorem iWinOK_true : iWinOK = true := by decide +kernel
theorem iWinValid_true : iWinValid = true := by decide +kernel
theorem iNbrOK_true : iNbrOK = true := by decide +kernel
theorem farkasAll_true : farkasAll = true := by decide +kernel

theorem idI_eq : idI = idM := rfl

theorem ikw_facts {w : IWin} (hw : w ∈ iceWins) :
    (iKw w).isG = true ∧ (iKw w).t = ⟨0, 0, 0⟩ ∧ (iKw w).inv.isG = true ∧ (iKw w).inv.t = ⟨0, 0, 0⟩ ∧
      ((iKw w).comp (iKw w).inv).same idI = true ∧ ((iKw w).inv.comp (iKw w)).same idI = true := by
  have h := iKwOK_true
  simp only [iKwOK, List.all_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨⟨⟨a, b⟩, c⟩, d⟩, e⟩, f⟩ := h w hw
  exact ⟨a, b, c, d, e, f⟩

theorem RMotion.left_inverse (p r : RMotion) (hp : p.q ≠ 0) (hr : r.q ≠ 0) (h : (p.comp r).same idI = true)
    (x : E3) : p.toFun (r.toFun x) = x := by
  rw [← RMotion.comp_toFun _ _ hp hr, RMotion.same_toFun _ _ (by simp [RMotion.comp, hp, hr]) (by decide) h,
    idI_eq, idM_toFun]

theorem ikw_inv {w : IWin} (hw : w ∈ iceWins) (x : E3) : (iKw w).toFun ((iKw w).inv.toFun x) = x :=
  let h := ikw_facts hw
  RMotion.left_inverse _ _ (isG_q h.1) (isG_q h.2.2.1) h.2.2.2.2.1 x

theorem inv_ikw {w : IWin} (hw : w ∈ iceWins) (x : E3) : (iKw w).inv.toFun ((iKw w).toFun x) = x :=
  let h := ikw_facts hw
  RMotion.left_inverse _ _ (isG_q h.2.2.1) (isG_q h.1) h.2.2.2.2.2 x

theorem isym_facts {A : Cell} (hA : A ∈ iceCells) {σ : RMotion} (hσ : σ ∈ iSym A) :
    σ.isG = true ∧ σ.t = ⟨0, 0, 0⟩ ∧ (∃ σ' ∈ iSym A, (σ.comp σ').same idI = true) ∧
      ∀ φ ∈ A.faces, ∃ φ' ∈ A.faces, σ.maps φ.nu φ'.nu = true := by
  have h := iSymOK_true
  simp only [iSymOK, List.all_eq_true, Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at h
  have := h A hA σ hσ
  exact ⟨this.1.1.1, this.1.1.2, this.1.2, this.2⟩

theorem iType_mem {w : IWin} : iType w ∈ iceCells := by
  unfold iType iceCellOf; split <;> decide

/-- **Sitting** (ice): copy `i` sits at the integer point `x` with window `w` in the frame `Ψ`. -/
def SitsI {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (Ψ : Motion) (i : ι) (x : V3) (w : IWin) : Prop :=
  w ∈ iceWins ∧ τ i = iType w ∧ ∃ σ ∈ iSym (iType w), ∀ y, M i y = Ψ (x.toE + (iKw w).toFun (σ.toFun y))

/-- the ice cells pass the per-pair data checks -/
def IceChecks : Prop := ∀ A ∈ iceCells, ∀ B ∈ iceCells, pairOK A B iceExtra = true

theorem strictInMotion_spec {B : Cell} {p : RMotion} (hp : p.isG = true) {Z : V3} {d : ℕ} (hd : 0 < d)
    (h : strictInMotion B p Z d = true) :
    p.inv.toFun ((d : ℝ)⁻¹ • Z.toE) ∈ B.strict ∧ p.toFun (p.inv.toFun ((d : ℝ)⁻¹ • Z.toE)) = (d : ℝ)⁻¹ • Z.toE := by
  simp only [strictInMotion, Bool.and_eq_true] at h
  have hq := isG_q hp
  have hiq : p.inv.q ≠ 0 := by simp [RMotion.inv, hq]
  exact ⟨strictInImage_spec _ _ _ _ hd hiq h.2, RMotion.left_inverse _ _ hq hiq h.1 _⟩

theorem toFun_zero (p : RMotion) : p.toFun 0 = (p.q : ℝ)⁻¹ • p.t.toE := by
  simp [RMotion.toFun]

/-- **The eclipsed placements cannot occur.** If `p` is excluded on the cell of copy `i`, it does not place a
neighbour `j` of `i`. -/
theorem excluded_false {ι : Type*} {τ : ι → Cell} {M : ι → Motion} (hP : KeyedPacking τ M)
    (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) {i j : ι} (hji : j ≠ i) {p : RMotion} (hp : p.isG = true)
    (hM : ∀ x, M j x = M i (p.toFun x)) (hex : excluded (τ i) (τ j) p = true) : False := by
  simp only [excluded, List.any_eq_true, Bool.and_eq_true, List.all_eq_true, beq_iff_eq, bne_iff_ne, ne_eq,
    decide_eq_true_eq] at hex
  obtain ⟨t, ht, -, hall⟩ := hex
  obtain ⟨k, hki, g', hg', q, hq, hqG, -, hMk⟩ := contact hP iceCells hτ iceExtra hC i t ht
  obtain ⟨⟨⟨hne, hd⟩, h1⟩, h2⟩ := hall (τ k) (hτ k) g' hg' q hq
  obtain ⟨hz1, hz1'⟩ := strictInMotion_spec hp hd h1
  obtain ⟨hz2, hz2'⟩ := strictInMotion_spec hqG hd h2
  obtain ⟨z, hz⟩ : ∃ z, z = (((witnessN p q).2 : ℕ) : ℝ)⁻¹ • (witnessN p q).1.toE := ⟨_, rfl⟩
  rw [← hz] at hz1 hz1' hz2 hz2'
  have i1 : M i z ∈ interior (M j '' (τ j).set) := by
    rw [← hz1', ← hM]; exact (M j).image_strict_subset _ ⟨_, hz1, rfl⟩
  have i2 : M i z ∈ interior (M k '' (τ k).set) := by
    rw [← hz2', ← hMk]; exact (M k).image_strict_subset _ ⟨_, hz2, rfl⟩
  have hjk := same_of_interior hP i1 i2
  subst hjk
  have e := (hM 0).symm.trans (hMk 0)
  have e' := (M i).injective e
  rw [toFun_zero, toFun_zero] at e'
  have hpq := isG_q hp
  have hqq := isG_q hqG
  apply hne
  apply V3.toE_injective
  rw [V3.toE_smul, V3.toE_smul]
  have h1' : (p.q : ℝ) ≠ 0 := by exact_mod_cast hpq
  have h2' : (q.q : ℝ) ≠ 0 := by exact_mod_cast hqq
  have := congrArg (fun v => ((p.q : ℝ) * q.q) • v) e'
  simp only [smul_smul] at this
  rw [show (p.q : ℝ) * q.q * (q.q : ℝ)⁻¹ = p.q by field_simp,
    show (p.q : ℝ) * q.q * (p.q : ℝ)⁻¹ = q.q by field_simp] at this
  exact this.symm

theorem iceCells_cases {A : Cell} (h : A ∈ iceCells) : A = iceCC ∨ A = iceHH ∨ A = iceHC ∨ A = iceCH := by
  simpa [iceCells] using h

/-- **The step** (ice). A copy sitting at `x` with window `w` has, for each of its four bonds `δ`, a copy sitting at
`x + δ` with the window `iWnext w δ`. -/
theorem stepI {ι : Type*} {τ : ι → Cell} {M : ι → Motion} (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells)
    (hC : IceChecks) {Ψ : Motion} {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) {δ : V3}
    (hδ : δ ∈ iBondVecs w) : ∃ j, SitsI τ M Ψ j (x.add δ) (iWnext w δ (τ j)) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  obtain ⟨hσG, hσt, -, -⟩ := isym_facts iType_mem hσ
  obtain ⟨hKG, -, hKiG, -, -, -⟩ := ikw_facts hw
  have hcov := iCoverOK_true
  simp only [iCoverOK, List.all_eq_true, List.any_eq_true, Bool.and_eq_true] at hcov
  obtain ⟨f, hf, hfb, hfδ⟩ := hcov w hw σ hσ δ hδ
  have hfi : f ∈ (τ i).faces := by rw [hτi]; exact hf
  obtain ⟨j, hji, g, hg, p, hp, hpG, hex, hMj⟩ := contact hP iceCells hτ iceExtra hC i f hfi
  simp only [iceExtra, Bool.or_eq_true, Bool.not_eq_true', List.all_eq_true, List.mem_filter, beq_iff_eq] at hex
  rcases hex with (h | h) | h
  · rw [hfb] at h; exact absurd h (by decide)
  · exact (excluded_false hP hτ hC hji hpG hMj h).elim
  have hcl := h w ⟨hw, hτi.symm⟩ σ (by rw [hτi]; exact hσ)
  simp only [closeOneI, Bool.and_eq_true, List.any_eq_true, beq_iff_eq, List.contains_iff_mem] at hcl
  obtain ⟨h1, s, hs, hsame⟩ := hcl
  have hmδ := h1.1.1.2
  have hw' := h1.1.2
  have htype := h1.2
  set m := (iKw w).comp σ with hm
  have hmq : m.q ≠ 0 := by simp [hm, RMotion.comp, isG_q hKG, isG_q hσG]
  have hδeq : m.ap f.nu = δ := m.maps_unique hmq hmδ hfδ
  rw [hδeq] at hw' htype hsame
  set w' := iWnext w δ (τ j)
  obtain ⟨hK'G, -, hK'iG, -, -, -⟩ := ikw_facts hw'
  have hsym : s ∈ iSym (iType w') := by rw [htype]; exact hs
  obtain ⟨hsG, -, -, -⟩ := isym_facts iType_mem hsym
  refine ⟨j, hw', htype.symm, s, hsym, fun y => ?_⟩
  have hpq := isG_q hpG
  have hc1 : (RMotion.trans (δ.smul (-1))).q ≠ 0 := by simp [RMotion.trans]
  have hc2 : (m.comp p).q ≠ 0 := by simp [RMotion.comp, hm, isG_q hKG, isG_q hσG, hpq]
  have hc3 : ((RMotion.trans (δ.smul (-1))).comp (m.comp p)).q ≠ 0 := by
    simp [RMotion.comp, RMotion.trans, hm, isG_q hKG, isG_q hσG, hpq]
  have e1 := congrFun (RMotion.same_toFun _ _ (isG_q hsG) (by simp [RMotion.comp, RMotion.trans, hm, RMotion.inv,
    isG_q hK'G, isG_q hKG, isG_q hσG, hpq]) hsame) y
  rw [RMotion.comp_toFun _ _ (isG_q hK'iG) hc3, RMotion.comp_toFun _ _ hc1 hc2, RMotion.trans_toFun] at e1
  have e2 : (m.comp p).toFun y = δ.toE + (iKw w').toFun (s.toFun y) := by
    rw [e1, ikw_inv hw', V3.toE_smul, Int.cast_neg, Int.cast_one, neg_one_smul]; abel
  rw [hMj, hM, V3.toE_add, add_assoc, ← e2, RMotion.comp_toFun m p hmq hpq, hm,
    RMotion.comp_toFun _ _ (isG_q hKG) (isG_q hσG)]

end KeyedStackings
