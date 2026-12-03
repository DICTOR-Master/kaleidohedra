module

public import Mathlib
public import DictoHeptahedra.Builds

@[expose] public section

/-!
# Closed fans from convexity (for builds with many cones)

For a build with many cones the pairwise separation table is replaced by a convexity certificate: each corner `v` gets a
position `p_v = m_v D_v` (a positive integer multiple of its direction); for every triangle `t`, with plane `n_t · x = c_t`
through its three positions, `c_t > 0` and every other corner lies strictly on the centre's side, `n_t · p_v < c_t`. Then
for two cones `t ≠ t'` sharing at most one corner the form `c_{t'} n_t - c_t n_{t'}` separates them (the gauge argument);
that non-partners share at most one corner is checked through vertex incidence lists. `closedFan_of_convex`.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

def chkCoreT (B : BData) (N t : ℕ) : Bool := chkInd B t && chkInj B t && (List.range 3).all (chkWall B N t)

def chkCore (B : BData) (N : ℕ) : Bool := (List.range N).all (chkCoreT B N)

/-- A build passing the core checks (independence, partners, walls) and separated pairwise is a closed fan. -/
theorem closedFan_of_core (B : BData) (N : ℕ) (hc : chkCore B N = true) (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v)
    (hsep : ∀ t t' : Fin N, t ≠ t' → (∀ k, bPart B N t k ≠ t') → SepPair (bSteps B N lam) t t') :
    ClosedFan (bSteps B N lam) (bPart B N) (bSg B N) (bSg' B N) := by
  simp only [chkCore, chkCoreT, List.all_eq_true, List.mem_range, Bool.and_eq_true] at hc
  have hI : ∀ t : Fin N, chkInd B t = true := fun t => (hc t t.2).1.1
  have hJ : ∀ t : Fin N, chkInj B t = true := fun t => (hc t t.2).1.2
  have hW : ∀ (t : Fin N) (k : Fin 3), chkWall B N t k = true := fun t k => (hc t t.2).2 k k.2
  have wall_facts : ∀ (t : Fin N) (k : Fin 3), B.partN t k < N ∧ B.partN t k ≠ t ∧
      (perm6N (B.sgN t k) 2).val = k ∧
      B.triN (B.partN t k) (perm6N (B.sg'N t k) 0).val = B.triN t (perm6N (B.sgN t k) 0).val ∧
      B.triN (B.partN t k) (perm6N (B.sg'N t k) 1).val = B.triN t (perm6N (B.sgN t k) 1).val ∧
      zpPos (B.wN t k).2.2.2 = true ∧ zpPos (B.wN t k).2.2.1 = true ∧
      zvSmul (B.wN t k).2.2.2 (B.dir (B.triN (B.partN t k) (perm6N (B.sg'N t k) 2).val)) =
        zvSub (zvAdd (zvSmul (B.wN t k).1 (B.dir (B.triN t (perm6N (B.sgN t k) 0).val)))
          (zvSmul (B.wN t k).2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 1).val))))
          (zvSmul (B.wN t k).2.2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 2).val))) := fun t k => by
    have h := hW t k
    simp only [chkWall, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩ := h
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩
  have hPv : ∀ (t : Fin N) (k : Fin 3), (bPart B N t k : ℕ) = B.partN t k := fun t k =>
    Nat.mod_eq_of_lt (wall_facts t k).1
  refine ⟨fun t => ?_, fun t k => ?_, fun t k => ?_, fun t => ?_, fun t k => ?_, fun t t' htt hk => ?_⟩
  · -- independence
    intro x hx
    rw [cmap_eq_sum, Fin.sum_univ_three] at hx
    simp only [bSteps, smul_smul] at hx
    have hd := ev_ne_of_chkInd (hI t)
    obtain ⟨c0, c1, c2⟩ := indep_of_det hd (c0 := x 0 * (2 / 3 * lam (B.triN t 0)))
      (c1 := x 1 * (2 / 3 * lam (B.triN t 1))) (c2 := x 2 * (2 / 3 * lam (B.triN t 2))) (by simpa using hx)
    have l0 := hlam (B.triN t 0)
    have l1 := hlam (B.triN t 1)
    have l2 := hlam (B.triN t 2)
    funext i
    rcases fin3_cases i with rfl | rfl | rfl
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c0 with h | h
      · exact h
      · linarith
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c1 with h | h
      · exact h
      · linarith
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c2 with h | h
      · exact h
      · linarith
  · exact Fin.ext (wall_facts t k).2.2.1
  · intro h
    apply (wall_facts t k).2.1
    rw [← hPv, h]
  · intro k k' hkk
    have h := hJ t
    simp only [chkInj, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨h01, h02⟩, h12⟩ := h
    have hv := congrArg Fin.val hkk
    rw [hPv, hPv] at hv
    apply Fin.ext
    rcases fin3_val_cases k with a | a | a <;> rcases fin3_val_cases k' with b | b | b <;> rw [a, b] at hv ⊢ <;>
      first | rfl | (exfalso; omega)
  · obtain ⟨hp, -, -, hl0, hl1, hDn, hG, hid⟩ := wall_facts t k
    set A := (B.wN t k).1
    set Bc := (B.wN t k).2.1
    set G := (B.wN t k).2.2.1
    set Dn := (B.wN t k).2.2.2
    set u := B.triN t (perm6N (B.sgN t k) 0).val
    set w := B.triN t (perm6N (B.sgN t k) 1).val
    set z := B.triN t (perm6N (B.sgN t k) 2).val
    set z' := B.triN (B.partN t k) (perm6N (B.sg'N t k) 2).val
    have hid' := congrArg evV hid
    rw [evV_smul, evV_sub, evV_add, evV_smul, evV_smul, evV_smul] at hid'
    have hDn0 : ev Dn ≠ 0 := (ev_pos hDn).ne'
    have hGp : 0 < ev G := ev_pos hG
    have lu := hlam u
    have lw := hlam w
    have lz := hlam z
    have lz' := hlam z'
    refine ⟨lam z' * ev A / (ev Dn * lam u), lam z' * ev Bc / (ev Dn * lam w), lam z' * ev G / (ev Dn * lam z),
      div_pos (mul_pos lz' hGp) (mul_pos (ev_pos hDn) lz), ?_, ?_, ?_⟩
    · simp only [bSteps, bSg, bSg', hPv]; rw [hl0]
    · simp only [bSteps, bSg, bSg', hPv]; rw [hl1]
    · simp only [bSteps, bSg, bSg', hPv]
      funext i
      have hi := congrFun hid' i
      simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at hi ⊢
      have hZ : evV (B.dir z') i = (ev A * evV (B.dir u) i + ev Bc * evV (B.dir w) i - ev G * evV (B.dir z) i) / ev Dn := by
        rw [eq_div_iff hDn0]; linarith
      rw [hZ]
      field_simp
      ring
  · exact hsep t t' htt hk

/-- Data of a build with a convexity certificate. -/
structure CData where
  dirs : List ZV
  tri : List (ℕ × ℕ × ℕ)
  part : List (ℕ × ℕ × ℕ)
  sg : List (ℕ × ℕ × ℕ)
  sg' : List (ℕ × ℕ × ℕ)
  w : List (WCert × WCert × WCert)
  mult : List ℕ
  inc : List (List ℕ)

namespace CData

def toB (C : CData) : BData := ⟨C.dirs, C.tri, C.part, C.sg, C.sg', C.w, []⟩

/-- The position of corner `v`. -/
def pos (C : CData) (v : ℕ) : ZV := zvSmul ((C.mult.getD v 0 : ℤ), 0) (C.toB.dir v)

/-- The normal of the plane of triangle `t`. -/
def nrm (C : CData) (t : ℕ) : ZV :=
  zvCross (zvSub (C.pos (C.toB.triN t 1)) (C.pos (C.toB.triN t 0)))
    (zvSub (C.pos (C.toB.triN t 2)) (C.pos (C.toB.triN t 0)))

/-- The offset of the plane of triangle `t`. -/
def off (C : CData) (t : ℕ) : ZP := zvDot (C.nrm t) (C.pos (C.toB.triN t 0))

/-- The corner labels of triangle `t`. -/
def labs (C : CData) (t : ℕ) : List ℕ := [C.toB.triN t 0, C.toB.triN t 1, C.toB.triN t 2]

end CData

/-- Convexity: positive multipliers; for every triangle, `c_t > 0`, corners are labels of directions, and every other corner
strictly on the centre's side. -/
def chkConvT (C : CData) (t : ℕ) : Bool :=
  zpPos (C.off t) && (List.range 3).all (fun i => decide (C.toB.triN t i < C.dirs.length)) &&
    (List.range C.dirs.length).all fun v =>
      decide (v ∈ C.labs t) || zpPos (zpSub (C.off t) (zvDot (C.nrm t) (C.pos v)))

def chkConv (C : CData) (N : ℕ) : Bool :=
  (List.range C.dirs.length).all (fun v => decide (1 ≤ C.mult.getD v 0)) && (List.range N).all (chkConvT C)

/-- Incidence: every triangle is listed at its corners; two listed triangles at a corner that are not partners share no
two corners. -/
def chkIncT (C : CData) (t : ℕ) : Bool :=
  (List.range 3).all fun i => decide (t ∈ C.inc.getD (C.toB.triN t i) [])

def chkIncV (C : CData) (v : ℕ) : Bool :=
  (C.inc.getD v []).all fun t => (C.inc.getD v []).all fun t' =>
    decide (t = t') || decide (C.toB.partN t 0 = t') || decide (C.toB.partN t 1 = t') ||
    decide (C.toB.partN t 2 = t') ||
    (List.range 3).all fun i => (List.range 3).all fun j =>
      decide (i = j) || !(decide (C.toB.triN t i ∈ C.labs t') && decide (C.toB.triN t j ∈ C.labs t'))

def chkInc (C : CData) (N : ℕ) : Bool :=
  (List.range N).all (chkIncT C) && (List.range C.dirs.length).all (chkIncV C)

lemma ev_dot_comb (a b : ZP) (u w x : ZV) :
    ev (zvDot (zvSub (zvSmul a u) (zvSmul b w)) x) = ev a * ev (zvDot u x) - ev b * ev (zvDot w x) := by
  simp only [zvDot, zvSub, zvSmul, ev_add, ev_sub, ev_mul]; ring

lemma ev_dot_smul (m : ℤ) (f u : ZV) : ev (zvDot f (zvSmul (m, 0) u)) = (m : ℝ) * ev (zvDot f u) := by
  have hm : ev (m, 0) = m := by simp [ev]
  simp only [zvDot, zvSmul, ev_add, ev_mul, hm]; ring

lemma ev_cross_dot (u w x : ZV) (hx : x = u ∨ x = w) : ev (zvDot (zvCross u w) x) = 0 := by
  rcases hx with rfl | rfl <;> simp only [zvDot, zvCross, ev_add, ev_sub, ev_mul] <;> ring

lemma plane_corner (C : CData) (t : ℕ) {v : ℕ} (hv : v ∈ C.labs t) : ev (zvDot (C.nrm t) (C.pos v)) = ev (C.off t) := by
  simp only [CData.labs, List.mem_cons, List.not_mem_nil, or_false] at hv
  have key : ∀ x : ZV, ev (zvDot (C.nrm t) x) - ev (zvDot (C.nrm t) (C.pos (C.toB.triN t 0))) =
      ev (zvDot (C.nrm t) (zvSub x (C.pos (C.toB.triN t 0)))) := fun x => by
    simp only [zvDot, zvSub, ev_add, ev_sub, ev_mul]; ring
  rcases hv with rfl | rfl | rfl
  · rfl
  · have := key (C.pos (C.toB.triN t 1))
    rw [CData.nrm, ev_cross_dot _ _ _ (Or.inl rfl)] at this
    simp only [CData.off, CData.nrm]; linarith
  · have := key (C.pos (C.toB.triN t 2))
    rw [CData.nrm, ev_cross_dot _ _ _ (Or.inr rfl)] at this
    simp only [CData.off, CData.nrm]; linarith

/-- **Convex builds are closed fans.** -/
theorem closedFan_of_convex (C : CData) (N : ℕ) (hcore : chkCore C.toB N = true) (hconv : chkConv C N = true)
    (hinc : chkInc C N = true) (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps C.toB N lam) (bPart C.toB N) (bSg C.toB N) (bSg' C.toB N) := by
  have hcore' := hcore
  simp only [chkCore, chkCoreT, List.all_eq_true, List.mem_range, Bool.and_eq_true] at hcore'
  have hpart : ∀ (t : Fin N) (k : Fin 3), C.toB.partN t k < N := fun t k => by
    have h := (hcore' t t.2).2 k k.2
    simp only [chkWall, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.1.1.1.1.1.1.1
  simp only [chkConv, chkConvT, List.all_eq_true, List.mem_range, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
    at hconv
  obtain ⟨hmult, hconv⟩ := hconv
  simp only [chkInc, chkIncT, chkIncV, List.all_eq_true, List.mem_range, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq,
    Bool.not_eq_true', Bool.and_eq_false_iff, decide_eq_false_iff_not] at hinc
  obtain ⟨hinc1, hinc2⟩ := hinc
  refine closedFan_of_core C.toB N hcore lam hlam fun t t' htt hk => ?_
  have hkv : ∀ k : Fin 3, C.toB.partN t k ≠ t' := fun k h =>
    hk k (Fin.ext (by simp only [bPart]; rw [Nat.mod_eq_of_lt (hpart t k)]; exact h))
  -- the labels of t' among the corners of t: at most one
  have hlab : ∀ i : ℕ, i < 3 → C.toB.triN t i < C.dirs.length := fun i hi => (hconv t t.2).1.2 i hi
  have hlab' : ∀ i : ℕ, i < 3 → C.toB.triN t' i < C.dirs.length := fun i hi => (hconv t' t'.2).1.2 i hi
  have hmemlabs : ∀ (s : ℕ) (v : ℕ), v ∈ C.labs s → ∃ i, i < 3 ∧ C.toB.triN s i = v := fun s v hv => by
    simp only [CData.labs, List.mem_cons, List.not_mem_nil, or_false] at hv
    rcases hv with h | h | h
    · exact ⟨0, by norm_num, h.symm⟩
    · exact ⟨1, by norm_num, h.symm⟩
    · exact ⟨2, by norm_num, h.symm⟩
  have hone : ∃ k0 : Fin 3, ∀ i : Fin 3, i ≠ k0 → C.toB.triN t i ∉ C.labs t' := by
    by_cases hex : ∃ i0 : Fin 3, C.toB.triN t i0 ∈ C.labs t'
    · obtain ⟨i0, hi0⟩ := hex
      refine ⟨i0, fun i hi hmem => ?_⟩
      obtain ⟨j, hj, hjv⟩ := hmemlabs t' _ hi0
      have ht := hinc1 t t.2 i0 i0.2
      have ht' : (t' : ℕ) ∈ C.inc.getD (C.toB.triN t i0) [] := by rw [← hjv]; exact hinc1 t' t'.2 j hj
      have := hinc2 _ (hlab i0 i0.2) t ht t' ht'
      rcases this with ((((h | h) | h) | h) | h)
      · exact htt (Fin.ext h)
      · exact hkv 0 h
      · exact hkv 1 h
      · exact hkv 2 h
      · rcases (h i i.2 i0 i0.2) with h' | h'
        · exact hi (Fin.ext h')
        · rcases h' with h' | h'
          · exact h' hmem
          · exact h' hi0
    · push_neg at hex
      exact ⟨0, fun i _ => hex i⟩
  obtain ⟨k0, hk0⟩ := hone
  set f := zvSub (zvSmul (C.off t') (C.nrm t)) (zvSmul (C.off t) (C.nrm t'))
  have hct : 0 < ev (C.off t) := ev_pos (hconv t t.2).1.1
  have hct' : 0 < ev (C.off t') := ev_pos (hconv t' t'.2).1.1
  have hm : ∀ v, v < C.dirs.length → (0 : ℝ) < (C.mult.getD v 0 : ℤ) := fun v hv => by
    have := hmult v hv
    exact_mod_cast (show 0 < C.mult.getD v 0 by omega)
  have hstep : ∀ (s : Fin N) (i : Fin 3), fLin f (bSteps C.toB N lam s i) * (C.mult.getD (C.toB.triN s i) 0 : ℤ) =
      (2 / 3 : ℝ) * lam (C.toB.triN s i) * ev (zvDot f (C.pos (C.toB.triN s i))) := fun s i => by
    simp only [bSteps, map_smul, fLin_evV, smul_eq_mul, CData.pos, ev_dot_smul]; ring
  have hsign : ∀ (s : Fin N) (i : Fin 3), (0 ≤ ev (zvDot f (C.pos (C.toB.triN s i))) → 0 ≤ fLin f (bSteps C.toB N lam s i)) ∧
      (0 < ev (zvDot f (C.pos (C.toB.triN s i))) → 0 < fLin f (bSteps C.toB N lam s i)) ∧
      (ev (zvDot f (C.pos (C.toB.triN s i))) ≤ 0 → fLin f (bSteps C.toB N lam s i) ≤ 0) := fun s i => by
    have e := hstep s i
    have l := hlam (C.toB.triN s i)
    have mm := hm (C.toB.triN s i) ((hconv s s.2).1.2 i i.2)
    refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩
    · by_contra hc; push_neg at hc; nlinarith
    · by_contra hc; push_neg at hc; nlinarith
    · by_contra hc; push_neg at hc; nlinarith
  refine ⟨fLin f, k0, fun i => (hsign t i).1 ?_, fun i hi => (hsign t i).2.1 ?_, fun j => (hsign t' j).2.2 ?_⟩
  · rw [ev_dot_comb, plane_corner C t (by simp [CData.labs]; rcases fin3_cases i with rfl | rfl | rfl <;> simp)]
    by_cases hv : C.toB.triN t i ∈ C.labs t'
    · rw [plane_corner C t' hv]; nlinarith
    · have := ev_pos ((hconv t' t'.2).2 _ (hlab i i.2) |>.resolve_left hv)
      rw [ev_sub] at this; nlinarith
  · rw [ev_dot_comb, plane_corner C t (by simp [CData.labs]; rcases fin3_cases i with rfl | rfl | rfl <;> simp)]
    have := ev_pos ((hconv t' t'.2).2 _ (hlab i i.2) |>.resolve_left (hk0 i hi))
    rw [ev_sub] at this; nlinarith
  · rw [ev_dot_comb, plane_corner C t' (by simp [CData.labs]; rcases fin3_cases j with rfl | rfl | rfl <;> simp)]
    by_cases hv : C.toB.triN t' j ∈ C.labs t
    · rw [plane_corner C t hv]; nlinarith
    · have := ev_pos ((hconv t t.2).2 _ (hlab' j j.2) |>.resolve_left hv)
      rw [ev_sub] at this; nlinarith

end DictoHeptahedraProof
