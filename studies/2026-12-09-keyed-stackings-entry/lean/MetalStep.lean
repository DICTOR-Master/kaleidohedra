module

public import KeyedStackings.MetalData

@[expose] public section

/-!
# The global step for the close-packed cells: a copy sitting at a site has copies sitting at all its neighbours
-/

namespace KeyedStackings

open Matrix

theorem symOK_true : symOK = true := by decide +kernel
theorem kwOK_true : kwOK = true := by decide +kernel
theorem wnextOK_true : wnextOK = true := by decide +kernel
theorem unitOK_true : unitOK = true := by decide +kernel
theorem coverOK_true : coverOK = true := by decide +kernel

theorem sym_facts {b : Bool} {σ : RMotion} (hσ : σ ∈ symOf b) :
    σ.isG = true ∧ σ.t = ⟨0, 0, 0⟩ ∧ (∃ σ' ∈ symOf b, (σ.comp σ').same idM = true) ∧
      ∀ φ ∈ (cellOf b).faces, ∃ φ' ∈ (cellOf b).faces, σ.maps φ.nu φ'.nu = true := by
  have h := symOK_true
  simp only [symOK, List.all_eq_true, List.mem_cons, List.not_mem_nil, or_false, Bool.and_eq_true, beq_iff_eq,
    List.any_eq_true] at h
  have := h b (by cases b <;> simp) σ hσ
  exact ⟨this.1.1.1, this.1.1.2, this.1.2, this.2⟩

theorem kw_facts {w : Win} (hw : w ∈ windows) :
    (Kw w).isG = true ∧ (Kw w).t = ⟨0, 0, 0⟩ ∧ (Kw w).q = 1 ∧ ((Kw w).comp (Kw w)).same idM = true := by
  have h := kwOK_true
  simp only [kwOK, List.all_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  have := h w hw
  exact ⟨this.1.1.1, this.1.1.2, this.1.2, this.2⟩

theorem idM_toFun (x : E3) : idM.toFun x = x := by
  have h : idM = RMotion.trans ⟨0, 0, 0⟩ := rfl
  rw [h, RMotion.trans_toFun]
  have : (⟨0, 0, 0⟩ : V3).toE = 0 := by ext i; fin_cases i <;> simp [V3.toE]
  rw [this, add_zero]

theorem isG_q {p : RMotion} (h : p.isG = true) : p.q ≠ 0 := p.isG_q h

theorem RMotion.toFun_zero_of_t (p : RMotion) (ht : p.t = ⟨0, 0, 0⟩) : p.toFun 0 = 0 := by
  have : (⟨0, 0, 0⟩ : V3).toE = 0 := by ext i; fin_cases i <;> simp [V3.toE]
  simp [RMotion.toFun, ht, this]

/-- `Kw w` is an involution -/
theorem kw_invol {w : Win} (hw : w ∈ windows) (x : E3) : (Kw w).toFun ((Kw w).toFun x) = x := by
  obtain ⟨hG, -, hq, hs⟩ := kw_facts hw
  rw [← RMotion.comp_toFun _ _ (isG_q hG) (isG_q hG),
    RMotion.same_toFun _ _ (by simp [RMotion.comp, hq]) (by decide) hs, idM_toFun]

/-- the linear part of a motion with `t = 0` preserves the inner product -/
theorem RMotion.gR_toFun (p : RMotion) (hG : p.isG = true) (ht : p.t = ⟨0, 0, 0⟩) (u v : E3) :
    gR (p.toFun u) (p.toFun v) = gR u v := by
  have hz := p.toFun_zero_of_t ht
  have e : ∀ y, p.toFun y = (p.toMotion hG).L *ᵥ y := by
    intro y
    rw [← p.toMotion_apply hG, Motion.apply]
    have : (p.toMotion hG).T = 0 := by
      have := p.toMotion_apply hG 0
      rw [Motion.apply, mulVec_zero, zero_add, hz] at this
      exact this
    rw [this, add_zero]
  rw [e, e, Motion.gR_map]

/-- **Sitting.** Copy `i` sits at the integer point `x` with window `w` (in the frame `Ψ`): its cell is the cell of
the window's letter and its motion is `Ψ ∘ (x + ·) ∘ Kw w ∘ σ` for a keyed symmetry `σ`. -/
def Sits {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (Ψ : Motion) (i : ι) (x : V3) (w : Win) : Prop :=
  w ∈ windows ∧ τ i = cellOf (wType w) ∧
    ∃ σ ∈ symOf (wType w), ∀ y, M i y = Ψ (x.toE + (Kw w).toFun (σ.toFun y))

theorem cellOf_trd (A : Cell) (h : A = rd ∨ A = trd) : cellOf (A == trd) = A := by
  rcases h with rfl | rfl <;> decide

theorem RMotion.maps_unique (m : RMotion) (hq : m.q ≠ 0) {v a b : V3} (ha : m.maps v a = true)
    (hb : m.maps v b = true) : a = b := by
  rw [RMotion.maps_iff _ hq] at ha hb
  exact V3.toE_injective (ha.symm.trans hb)

/-- the metal cells pass the per-pair data checks (proved face by face in the check modules) -/
def MetalChecks : Prop := ∀ A ∈ [rd, trd], ∀ B ∈ [rd, trd], pairOK A B metalExtra = true

/-- **The step.** A copy sitting at `x` with window `w` has, for each of the twelve neighbours `δ` of the window, a
copy sitting at `x + δ`, with the window `wnext w δ`. -/
theorem step {ι : Type*} {τ : ι → Cell} {M : ι → Motion} (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hC : MetalChecks) {Ψ : Motion} {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) {δ : V3}
    (hδ : δ ∈ nnList w) :
    ∃ j, Sits τ M Ψ j (x.add δ) (wnext w δ (τ j == trd)) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  obtain ⟨hσG, hσt, -, -⟩ := sym_facts hσ
  obtain ⟨hKG, -, hKq, -⟩ := kw_facts hw
  -- the face towards δ
  have hcov := coverOK_true
  simp only [coverOK, List.all_eq_true, List.any_eq_true] at hcov
  obtain ⟨f, hf, hfδ⟩ := hcov w hw σ hσ δ hδ
  have hfi : f ∈ (τ i).faces := by rw [hτi]; exact hf
  obtain ⟨j, hji, g, hg, p, hp, hpG, hex, hMj⟩ :=
    contact hP [rd, trd] (fun i => by rcases hτ i with h | h <;> simp [h]) metalExtra hC i f hfi
  -- the closure check for (w, σ, p)
  have hcl : closeOne w σ (τ j == trd) f p = true := by
    simp only [metalExtra, List.all_eq_true, List.mem_filter, beq_iff_eq] at hex
    exact hex w ⟨hw, hτi.symm⟩ σ hσ
  simp only [closeOne, Bool.and_eq_true, List.any_eq_true] at hcl
  obtain ⟨h1, s, hs, hsame⟩ := hcl
  have hmδ := h1.1.1.2
  have htype := h1.2
  set m := (Kw w).comp σ with hm
  have hmq : m.q ≠ 0 := by simp [hm, RMotion.comp, hKq, isG_q hσG]
  have hδeq : m.ap f.nu = δ := m.maps_unique hmq hmδ hfδ
  rw [hδeq] at htype hsame
  set w' := wnext w δ (τ j == trd) with hw'
  have hwn := wnextOK_true
  simp only [wnextOK, List.all_eq_true, List.mem_cons, List.not_mem_nil, or_false, Bool.or_eq_true,
    Bool.not_eq_true', Bool.and_eq_true, beq_iff_eq, List.contains_iff_mem] at hwn
  have hw'mem : w' ∈ windows ∧ wType w' = (τ j == trd) := by
    have := hwn w hw δ hδ (τ j == trd) (by cases (τ j == trd) <;> simp)
    rcases this with h | h
    · rw [htype] at h; exact absurd h (by decide)
    · exact h
  obtain ⟨hw'w, hw't⟩ := hw'mem
  obtain ⟨hK'G, -, hK'q, -⟩ := kw_facts hw'w
  have hsym : s ∈ symOf (wType w') := by rw [hw't]; exact hs
  obtain ⟨hsG, -, -, -⟩ := sym_facts hsym
  refine ⟨j, hw'w, ?_, s, hsym, fun y => ?_⟩
  · rw [hw't, cellOf_trd _ (hτ j)]
  -- the motion of j
  have hpq := isG_q hpG
  have hσ'q : ((Kw w').comp ((RMotion.trans (δ.smul (-1))).comp (m.comp p))).q ≠ 0 := by
    simp [RMotion.comp, RMotion.trans, hK'q, hm, hKq, isG_q hσG, hpq]
  have e1 := congrFun (RMotion.same_toFun _ _ (isG_q hsG) hσ'q hsame) y
  rw [RMotion.comp_toFun _ _ (by rw [hK'q]; exact one_ne_zero) (by simp [RMotion.comp, RMotion.trans, hm, hKq,
    isG_q hσG, hpq]), RMotion.comp_toFun _ _ (by simp [RMotion.trans]) (by simp [RMotion.comp, hm, hKq,
    isG_q hσG, hpq]), RMotion.trans_toFun] at e1
  have e2 : (m.comp p).toFun y = δ.toE + (Kw w').toFun (s.toFun y) := by
    rw [e1, kw_invol hw'w, V3.toE_smul, Int.cast_neg, Int.cast_one, neg_one_smul]; abel
  have hKq0 : (Kw w).q ≠ 0 := by rw [hKq]; exact one_ne_zero
  rw [hMj, hM, V3.toE_add, add_assoc, ← e2, RMotion.comp_toFun m p hmq hpq, hm,
    RMotion.comp_toFun _ _ hKq0 (isG_q hσG)]

end KeyedStackings
