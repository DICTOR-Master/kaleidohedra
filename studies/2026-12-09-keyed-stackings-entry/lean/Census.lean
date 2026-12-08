module

public import KeyedStackings.Basic

@[expose] public section

/-!
# The census: a motion carrying the corners of one face onto those of another is one of the listed placements
-/

namespace KeyedStackings

open Matrix

theorem M3.ofCols_mulVec (a b c : V3) (y : E3) :
    (M3.ofCols a b c).toM *ᵥ y = y 0 • a.toR + y 1 • b.toR + y 2 • c.toR := by
  ext i; fin_cases i <;> simp [M3.toM, M3.ofCols, V3.toR, mulVec, dotProduct, Fin.sum_univ_three] <;> ring

theorem gInv_cross_toR (p q : V3) : ((p.cross q).gInv).toR = (6 : ℝ) • (Gi *ᵥ crossProduct p.toR q.toR) := by
  ext i; fin_cases i <;> simp [V3.toR, V3.gInv, V3.cross, Gi, crossProduct, mulVec_diagonal] <;> ring

theorem Motion.sub_apply (M : Motion) (x y : E3) : M x - M y = M.L *ᵥ (x - y) := by
  rw [Motion.apply, Motion.apply, mulVec_sub]; abel

/-- **Determination.** A motion carrying corners `0, 1, 2` of `g` to corners `p0, p1, p2` of `f` is the candidate
`cand f g p0 p1 p2 e` for `e = ±1` (its determinant), provided corners `0, 1, 2` of `g` span a plane. -/
theorem determine (R : Motion) (f g : Face) (p0 p1 p2 : ℕ)
    (h0 : R (g.corner 0).toE = (f.corner p0).toE) (h1 : R (g.corner 1).toE = (f.corner p1).toE)
    (h2 : R (g.corner 2).toE = (f.corner p2).toE)
    (hC : (M3.ofCols ((g.corner 1).sub (g.corner 0)) ((g.corner 2).sub (g.corner 0))
      (((g.corner 1).sub (g.corner 0)).cross ((g.corner 2).sub (g.corner 0))).gInv).det ≠ 0) :
    ∃ e : ℤ, (e = 1 ∨ e = -1) ∧ ∀ x, R x = (cand f g p0 p1 p2 e).toFun x := by
  set u1 := (g.corner 1).sub (g.corner 0) with hu1
  set u2 := (g.corner 2).sub (g.corner 0) with hu2
  set a := (f.corner p1).sub (f.corner p0) with ha
  set b := (f.corner p2).sub (f.corner p0) with hb
  set C := M3.ofCols u1 u2 (u1.cross u2).gInv with hCdef
  have e24 : ∀ v : V3, v.toR = (24 : ℝ) • v.toE := fun v => by
    rw [V3.toE_eq, smul_smul]; norm_num
  have La : R.L *ᵥ u1.toR = a.toR := by
    have := R.sub_apply (g.corner 1).toE (g.corner 0).toE
    rw [h1, h0, ← V3.toE_sub, ← V3.toE_sub] at this
    rw [e24, e24 a, mulVec_smul, ← this]
  have Lb : R.L *ᵥ u2.toR = b.toR := by
    have := R.sub_apply (g.corner 2).toE (g.corner 0).toE
    rw [h2, h0, ← V3.toE_sub, ← V3.toE_sub] at this
    rw [e24, e24 b, mulVec_smul, ← this]
  obtain ⟨e, he, hed⟩ : ∃ e : ℤ, (e = 1 ∨ e = -1) ∧ (e : ℝ) = R.L.det := by
    have hs := R.det_sq
    have : R.L.det = 1 ∨ R.L.det = -1 := by
      have : (R.L.det - 1) * (R.L.det + 1) = 0 := by ring_nf; linarith
      rcases mul_eq_zero.mp this with h | h
      · left; linarith
      · right; linarith
    rcases this with h | h
    · exact ⟨1, Or.inl rfl, by rw [h]; norm_num⟩
    · exact ⟨-1, Or.inr rfl, by rw [h]; norm_num⟩
  refine ⟨e, he, ?_⟩
  have Ln : R.L *ᵥ ((u1.cross u2).gInv).toR = (((a.cross b).gInv).smul e).toR := by
    rw [V3.toR_smul, gInv_cross_toR, gInv_cross_toR, mulVec_smul, R.normal_map, La, Lb, ← hed]
    exact smul_comm _ _ _
  set D := M3.ofCols a b (((a.cross b).gInv).smul e) with hD
  have key : ∀ y : E3, R.L *ᵥ (C.toM *ᵥ y) = D.toM *ᵥ y := by
    intro y
    rw [hCdef, hD, M3.ofCols_mulVec, M3.ofCols_mulVec, mulVec_add, mulVec_add, mulVec_smul, mulVec_smul,
      mulVec_smul, La, Lb, Ln]
  have hq : (C.det : ℝ) ≠ 0 := by exact_mod_cast hC
  have Lx : ∀ x : E3, R.L *ᵥ x = (C.det : ℝ)⁻¹ • ((D.mul C.adj).toM *ᵥ x) := by
    intro x
    have hx : C.toM *ᵥ (C.adj.toM *ᵥ x) = (C.det : ℝ) • x := by
      rw [mulVec_mulVec, M3.toM_mul_adj, smul_mulVec, one_mulVec]
    have := key (C.adj.toM *ᵥ x)
    rw [hx, mulVec_smul, mulVec_mulVec, ← M3.toM_mul] at this
    rw [← this, smul_smul, inv_mul_cancel₀ hq, one_smul]
  have hT : R.T = (f.corner p0).toE - R.L *ᵥ (g.corner 0).toE := by
    rw [← h0, Motion.apply]; abel
  intro x
  simp only [cand, RMotion.toFun]
  rw [Motion.apply, hT, Lx, Lx, ← hu1, ← hu2, ← ha, ← hb, ← hCdef, ← hD, V3.toE_sub, V3.toE_smul,
    ← M3.toM_mulVec_toE]
  rw [smul_add, smul_sub, smul_smul, inv_mul_cancel₀ hq, one_smul]

/-- the face spans a plane at corners `0, 1, 2`, its corners are distinct, and it has at least three -/
def Face.ok (g : Face) : Bool :=
  decide (3 ≤ g.corners.length) && decide g.corners.Nodup &&
    (M3.ofCols ((g.corner 1).sub (g.corner 0)) ((g.corner 2).sub (g.corner 0))
      (((g.corner 1).sub (g.corner 0)).cross ((g.corner 2).sub (g.corner 0))).gInv).det != 0

theorem dist2_toE (p q : V3) : gR (p.toE - q.toE) (p.toE - q.toE) = (dist2 p q : ℝ) / 1728 := by
  rw [← V3.toE_sub, gR_toE]; rfl

theorem Face.corner_eq (f : Face) {k : ℕ} (hk : k < f.corners.length) : f.corner k = f.corners[k] := by
  unfold Face.corner; rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hk, Option.getD_some]

theorem Face.corner_mem (f : Face) {k : ℕ} (hk : k < f.corners.length) : f.corner k ∈ f.corners := by
  rw [f.corner_eq hk]; exact List.getElem_mem hk

theorem Face.mem_cornerSet (f : Face) {k : ℕ} (hk : k < f.corners.length) : (f.corner k).toE ∈ f.cornerSet :=
  ⟨_, f.corner_mem hk, rfl⟩

theorem Face.exists_index (f : Face) {c : V3} (hc : c ∈ f.corners) : ∃ m < f.corners.length, f.corner m = c := by
  obtain ⟨m, hm, rfl⟩ := List.getElem_of_mem hc
  exact ⟨m, hm, f.corner_eq hm⟩

theorem Face.corner_inj (f : Face) (hf : f.corners.Nodup) {k m : ℕ} (hk : k < f.corners.length)
    (hm : m < f.corners.length) (h : f.corner k = f.corner m) : k = m := by
  rw [f.corner_eq hk, f.corner_eq hm] at h
  exact (List.Nodup.getElem_inj_iff hf).mp h

/-- **The census.** A motion carrying the corners of face `g` onto the corners of face `f` is one of the listed
motions `placementsBoth f g`. -/
theorem census (R : Motion) (f g : Face) (hR : R '' g.cornerSet = f.cornerSet) (hg : g.ok = true)
    (hf : f.corners.Nodup) : ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  simp only [Face.ok, Bool.and_eq_true, decide_eq_true_eq, bne_iff_ne, ne_eq] at hg
  obtain ⟨⟨hg3, hgn⟩, hC⟩ := hg
  have himg : ∀ k < g.corners.length, ∃ m < f.corners.length, R (g.corner k).toE = (f.corner m).toE := by
    intro k hk
    have : R (g.corner k).toE ∈ f.cornerSet := hR ▸ ⟨_, g.mem_cornerSet hk, rfl⟩
    obtain ⟨c, hc, he⟩ := this
    obtain ⟨m, hm, rfl⟩ := f.exists_index hc
    exact ⟨m, hm, he⟩
  have hpre : ∀ m < f.corners.length, ∃ k < g.corners.length, R (g.corner k).toE = (f.corner m).toE := by
    intro m hm
    have : (f.corner m).toE ∈ R '' g.cornerSet := hR ▸ f.mem_cornerSet hm
    obtain ⟨x, ⟨c, hc, rfl⟩, he⟩ := this
    obtain ⟨k, hk, rfl⟩ := g.exists_index hc
    exact ⟨k, hk, he⟩
  have hlen : f.corners.length = g.corners.length := by
    apply le_antisymm
    · choose! κ hκ using hpre
      have hinj : Function.Injective
          (fun m : Fin f.corners.length => (⟨κ m, (hκ m m.2).1⟩ : Fin g.corners.length)) := by
        intro m m' h
        simp only [Fin.mk.injEq] at h
        have := (hκ m m.2).2
        rw [h, (hκ m' m'.2).2] at this
        exact Fin.ext (f.corner_inj hf m'.2 m.2 (V3.toE_injective this)).symm
      simpa using Fintype.card_le_of_injective _ hinj
    · choose! π hπ using himg
      have hinj : Function.Injective
          (fun k : Fin g.corners.length => (⟨π k, (hπ k k.2).1⟩ : Fin f.corners.length)) := by
        intro k k' h
        simp only [Fin.mk.injEq] at h
        have := (hπ k k.2).2
        rw [h, ← (hπ k' k'.2).2] at this
        exact Fin.ext (g.corner_inj hgn k.2 k'.2 (V3.toE_injective (R.injective this)))
      simpa using Fintype.card_le_of_injective _ hinj
  choose! π hπ using himg
  have hd : ∀ k < g.corners.length, ∀ k' < g.corners.length,
      dist2 (f.corner (π k)) (f.corner (π k')) = dist2 (g.corner k) (g.corner k') := by
    intro k hk k' hk'
    have := R.gR_sub (g.corner k).toE (g.corner k').toE
    rw [(hπ k hk).2, (hπ k' hk').2, dist2_toE, dist2_toE] at this
    exact_mod_cast (div_left_inj' (by norm_num : (1728 : ℝ) ≠ 0)).mp this
  have h0 := hπ 0 (by omega)
  have h1 := hπ 1 (by omega)
  have h2 := hπ 2 (by omega)
  obtain ⟨e, he, hRe⟩ := determine R f g (π 0) (π 1) (π 2) h0.2 h1.2 h2.2 hC
  refine ⟨cand f g (π 0) (π 1) (π 2) e, ?_, hRe⟩
  have htri : (π 0, π 1, π 2) ∈ triples f g := by
    simp only [triples, List.mem_flatMap, List.mem_range]
    refine ⟨π 0, h0.1, π 1, h1.1, ?_⟩
    rw [if_pos (by simpa using hd 1 (by omega) 0 (by omega))]
    simp only [List.mem_filterMap, List.mem_range]
    refine ⟨π 2, h2.1, ?_⟩
    rw [if_pos]
    simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, List.any_eq_true]
    refine ⟨⟨hd 2 (by omega) 0 (by omega), hd 2 (by omega) 1 (by omega)⟩, ?_⟩
    intro h hh
    obtain ⟨k, hk, rfl⟩ := g.exists_index hh
    exact ⟨f.corner (π k), f.corner_mem (hπ k hk).1,
      ⟨⟨hd k hk 0 (by omega), hd k hk 1 (by omega)⟩, hd k hk 2 (by omega)⟩⟩
  have hq : (cand f g (π 0) (π 1) (π 2) e).q ≠ 0 := hC
  simp only [placementsBoth, hlen, if_true, List.mem_filter, List.mem_flatMap]
  refine ⟨⟨_, htri, by rcases he with rfl | rfl <;> simp⟩, ?_⟩
  simp only [placesOn, Bool.and_eq_true, bne_iff_ne, ne_eq, List.all_eq_true, List.any_eq_true]
  refine ⟨hq, fun h hh => ?_⟩
  obtain ⟨k, hk, rfl⟩ := g.exists_index hh
  refine ⟨f.corner (π k), f.corner_mem (hπ k hk).1, ?_⟩
  rw [RMotion.maps_iff _ hq, ← hRe, (hπ k hk).2]

end KeyedStackings
