module

public import KeyedStackings.MetalStep

@[expose] public section

/-!
# Layers: copies sitting in one layer lie over one position and have one window
-/

namespace KeyedStackings

open Matrix

theorem midOK_true : midOK = true := by decide +kernel
theorem winOK_true : winOK = true := by decide +kernel

theorem V3.ext_iff' (p q : V3) : p = q ↔ p.x = q.x ∧ p.y = q.y ∧ p.z = q.z := by
  cases p; cases q; simp

theorem zero_toE : (⟨0, 0, 0⟩ : V3).toE = 0 := by ext i; fin_cases i <;> simp [V3.toE]

theorem rd_ne_trd : rd ≠ trd := by decide

theorem cellOf_inj {b b' : Bool} (h : cellOf b = cellOf b') : b = b' := by
  cases b <;> cases b' <;> first | rfl | exact absurd h (by decide)

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion} {Ψ : Motion}

theorem sits_atom {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) : M i 0 = Ψ x.toE := by
  obtain ⟨hw, -, σ, hσ, hM⟩ := hs
  rw [hM, RMotion.toFun_zero_of_t _ (sym_facts hσ).2.1, RMotion.toFun_zero_of_t _ (kw_facts hw).2.1, add_zero]

theorem sym_inv {b : Bool} {σ σ' : RMotion} (hσ : σ ∈ symOf b) (hσ' : σ' ∈ symOf b)
    (hs : (σ.comp σ').same idM = true) (v : E3) : σ.toFun (σ'.toFun v) = v := by
  have hq := isG_q (sym_facts hσ).1
  have hq' := isG_q (sym_facts hσ').1
  rw [← RMotion.comp_toFun _ _ hq hq', RMotion.same_toFun _ _ (by simp [RMotion.comp, hq, hq']) (by decide) hs,
    idM_toFun]

theorem sym_strict {b : Bool} {σ : RMotion} (hσ : σ ∈ symOf b) {v : E3} (hv : v ∈ (cellOf b).strict) :
    σ.toFun v ∈ (cellOf b).strict := by
  obtain ⟨hG, ht, ⟨σ', hσ', hsame⟩, -⟩ := sym_facts hσ
  obtain ⟨hG', -, -, hmap'⟩ := sym_facts hσ'
  intro φ hφ
  obtain ⟨φ'', hφ'', hm⟩ := hmap' φ hφ
  have e : σ.toFun φ''.nu.toE = φ.nu.toE := by
    rw [← (RMotion.maps_iff _ (isG_q hG') _ _).mp hm, sym_inv hσ hσ' hsame]
  rw [← e, RMotion.gR_toFun σ hG ht, RMotion.gR_toFun σ hG ht]
  exact hv φ'' hφ''

theorem sits_interior {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) {v : E3}
    (hv : v ∈ (cellOf (wType w)).strict) : Ψ (x.toE + (Kw w).toFun v) ∈ interior (M i '' (τ i).set) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  obtain ⟨-, -, ⟨σ', hσ', hsame⟩, -⟩ := sym_facts hσ
  have hu := sym_strict hσ' hv
  have hmem : M i (σ'.toFun v) ∈ M i '' (τ i).strict := ⟨_, by rw [hτi]; exact hu, rfl⟩
  have := (M i).image_strict_subset (τ i) hmem
  rwa [hM, sym_inv hσ hσ' hsame] at this

theorem midOK_spec {w : Win} (hw : w ∈ windows) :
    (⟨0, 0, 0⟩ : V3).toE ∈ (cellOf (wType w)).strict ∧
      ∀ h ∈ halves, ∃ v : E3, v ∈ (cellOf (wType w)).strict ∧ (Kw w).toFun v = h.toE := by
  have hm := midOK_true
  simp only [midOK, List.all_eq_true, Bool.and_eq_true] at hm
  obtain ⟨h0, hh⟩ := hm w hw
  obtain ⟨hKG, -, hKq, -⟩ := kw_facts hw
  have s0 := strictIn_spec _ _ 1 one_pos h0
  simp only [Nat.cast_one, inv_one, one_smul] at s0
  refine ⟨s0, fun h hmem => ?_⟩
  obtain ⟨hmap, hin⟩ := hh h hmem
  have s1 := strictIn_spec _ _ 1 one_pos hin
  simp only [Nat.cast_one, inv_one, one_smul] at s1
  refine ⟨_, s1, ?_⟩
  rw [← (RMotion.maps_iff _ (isG_q hKG) _ _).mp hmap, kw_invol hw]

theorem sits_atom_interior {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) :
    Ψ x.toE ∈ interior (M i '' (τ i).set) := by
  have := sits_interior hs (midOK_spec hs.1).1
  rwa [zero_toE, RMotion.toFun_zero_of_t _ (kw_facts hs.1).2.1, add_zero] at this

theorem sits_half_interior {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) {h : V3} (hh : h ∈ halves) :
    Ψ (x.toE + h.toE) ∈ interior (M i '' (τ i).set) := by
  obtain ⟨v, hv, hKv⟩ := (midOK_spec hs.1).2 h hh
  have := sits_interior hs hv
  rwa [hKv] at this

/-- two copies whose interiors share a point are one copy -/
theorem same_of_interior (hP : KeyedPacking τ M) {i j : ι} {P : E3} (hi : P ∈ interior (M i '' (τ i).set))
    (hj : P ∈ interior (M j '' (τ j).set)) : i = j := by
  by_contra h
  exact Set.disjoint_left.mp (hP.disjoint i j h) hi hj

/-- in-plane lattice vector `m a₁ + n a₂` (units of `1/24`) -/
def lat (m n : ℤ) : V3 := ⟨24 * m + 12 * n, 12 * n, 0⟩

theorem sits_inplane_step (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks)
    {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) {δ : V3} (hδ : δ ∈ inplane) :
    ∃ j, Sits τ M Ψ j (x.add δ) w := by
  have hδ' : δ ∈ nnList w := by simp [nnList, hδ]
  obtain ⟨j, hj⟩ := step hP hτ hC hs hδ'
  have hz : δ.z = 0 := by simp only [inplane, List.mem_cons, List.not_mem_nil, or_false] at hδ; rcases hδ with
    rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
  refine ⟨j, ?_⟩
  simpa [wnext, hz] using hj

theorem sits_inplane (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks)
    {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) (m n : ℤ) : ∃ j, Sits τ M Ψ j (x.add (lat m n)) w := by
  have hn : ∀ n : ℤ, ∃ j, Sits τ M Ψ j (x.add (lat 0 n)) w := by
    intro n
    induction n using Int.induction_on with
    | zero => exact ⟨i, by rw [show x.add (lat 0 0) = x by rw [V3.ext_iff']; simp [lat, V3.add]]; exact hs⟩
    | succ n ih =>
      obtain ⟨j, hj⟩ := ih
      obtain ⟨j', hj'⟩ := sits_inplane_step hP hτ hC hj (δ := ⟨12, 12, 0⟩) (by simp [inplane])
      exact ⟨j', by rw [show x.add (lat 0 (n + 1)) = (x.add (lat 0 n)).add ⟨12, 12, 0⟩ by
        rw [V3.ext_iff']; simp [lat, V3.add]; constructor <;> ring]; exact hj'⟩
    | pred n ih =>
      obtain ⟨j, hj⟩ := ih
      obtain ⟨j', hj'⟩ := sits_inplane_step hP hτ hC hj (δ := ⟨-12, -12, 0⟩) (by simp [inplane])
      exact ⟨j', by rw [show x.add (lat 0 (-n - 1)) = (x.add (lat 0 (-n))).add ⟨-12, -12, 0⟩ by
        rw [V3.ext_iff']; simp [lat, V3.add]; constructor <;> ring]; exact hj'⟩
  induction m using Int.induction_on with
  | zero => exact hn n
  | succ m ih =>
    obtain ⟨j, hj⟩ := ih
    obtain ⟨j', hj'⟩ := sits_inplane_step hP hτ hC hj (δ := ⟨24, 0, 0⟩) (by simp [inplane])
    exact ⟨j', by rw [show x.add (lat (m + 1) n) = (x.add (lat m n)).add ⟨24, 0, 0⟩ by
      rw [V3.ext_iff']; simp [lat, V3.add]; ring]; exact hj'⟩
  | pred m ih =>
    obtain ⟨j, hj⟩ := ih
    obtain ⟨j', hj'⟩ := sits_inplane_step hP hτ hC hj (δ := ⟨-24, 0, 0⟩) (by simp [inplane])
    exact ⟨j', by rw [show x.add (lat (-m - 1) n) = (x.add (lat (-m) n)).add ⟨-24, 0, 0⟩ by
      rw [V3.ext_iff']; simp [lat, V3.add]; ring]; exact hj'⟩

/-- the integer point `x` is a site of layer `k` over the position `p` -/
def IsAt (x : V3) (p : ZMod 3) (k : ℤ) : Prop :=
  ∃ m n r : ℤ, (r : ZMod 3) = p ∧ x = ⟨24 * m + 12 * n + 12 * r, 12 * n + 4 * r, 24 * k⟩

/-- a copy sitting at a point sits with one window only -/
theorem window_unique (hP : KeyedPacking τ M) {j : ι} {x : V3} {w w' : Win} (hs : Sits τ M Ψ j x w)
    (hs' : Sits τ M Ψ j x w') : w = w' := by
  obtain ⟨hw, hτ1, σ1, hσ1, hM1⟩ := hs
  obtain ⟨hw', hτ2, σ2, hσ2, hM2⟩ := hs'
  have ht : wType w = wType w' := cellOf_inj (hτ1.symm.trans hτ2)
  by_contra hne
  have h := winOK_true
  simp only [winOK, List.all_eq_true, Bool.or_eq_true, beq_iff_eq, bne_iff_ne, ne_eq, List.any_eq_true,
    Bool.and_eq_true] at h
  rcases h w hw w' hw' with (h | h) | h
  · exact hne h
  · exact h ht
  · obtain ⟨v, -, ⟨h1, h2⟩, h3⟩ := h σ1 hσ1 σ2 (ht ▸ hσ2)
    have hq1 : ((Kw w).comp σ1).q ≠ 0 := by
      simp [RMotion.comp, (kw_facts hw).2.2.1, isG_q (sym_facts hσ1).1]
    have hq2 : ((Kw w').comp σ2).q ≠ 0 := by
      simp [RMotion.comp, (kw_facts hw').2.2.1, isG_q (sym_facts (ht ▸ hσ2)).1]
    have e := (hM1 v.toE).symm.trans (hM2 v.toE)
    have e' := add_left_cancel (Ψ.injective e)
    rw [← RMotion.comp_toFun _ _ (by rw [(kw_facts hw).2.2.1]; exact one_ne_zero) (isG_q (sym_facts hσ1).1),
      ← RMotion.comp_toFun _ _ (by rw [(kw_facts hw').2.2.1]; exact one_ne_zero)
        (isG_q (sym_facts (ht ▸ hσ2)).1), (RMotion.maps_iff _ hq1 _ _).mp h1,
      (RMotion.maps_iff _ hq2 _ _).mp h2] at e'
    exact h3 (V3.toE_injective e')

/-- **One layer, one position, one window.** Two copies sitting at sites of one layer lie over the same position
and have the same window. -/
theorem layer_unique (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks)
    {i j : ι} {x x' : V3} {w w' : Win} {p p' : ZMod 3} {k : ℤ} (hs : Sits τ M Ψ i x w) (hx : IsAt x p k)
    (hs' : Sits τ M Ψ j x' w') (hx' : IsAt x' p' k) : p = p' ∧ w = w' := by
  obtain ⟨m, n, r, rfl, rfl⟩ := hx
  obtain ⟨m', n', r', rfl, rfl⟩ := hx'
  set e := r' - r with he
  set t := e / 3
  set ρ := e % 3
  have hρ : e = 3 * t + ρ := (Int.mul_ediv_add_emod e 3).symm
  have hρ0 : 0 ≤ ρ := Int.emod_nonneg e (by norm_num)
  have hρ3 : ρ < 3 := Int.emod_lt_of_pos e (by norm_num)
  obtain ⟨j0, hj0⟩ := sits_inplane hP hτ hC hs (m' - m + t) (n' - n + t)
  obtain ⟨y, hydef⟩ : ∃ y, y = V3.add ⟨24 * m + 12 * n + 12 * r, 12 * n + 4 * r, 24 * k⟩
      (lat (m' - m + t) (n' - n + t)) := ⟨_, rfl⟩
  rw [← hydef] at hj0
  have hyx : y.x = 24 * m + 12 * n + 12 * r + (24 * (m' - m + t) + 12 * (n' - n + t)) := by rw [hydef]; rfl
  have hyy : y.y = 12 * n + 4 * r + 12 * (n' - n + t) := by rw [hydef]; rfl
  have hyz : y.z = 24 * k + 0 := by rw [hydef]; rfl
  interval_cases hρv : ρ
  · -- the same position
    have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', 24 * k⟩ : V3) = y := by
      rw [V3.ext_iff']; refine ⟨by simp only; linarith, by simp only; linarith, by simp only; linarith⟩
    have hpos : (r : ZMod 3) = (r' : ZMod 3) := by
      have : r' = r + 3 * t := by linarith
      rw [this]; push_cast; rw [show (3 : ZMod 3) = 0 from rfl]; ring
    refine ⟨hpos, ?_⟩
    rw [hx'] at hs'
    have := same_of_interior hP (sits_atom_interior hj0) (sits_atom_interior hs')
    subst this
    exact window_unique hP hj0 hs'
  · -- one position on: the midpoint lies in both
    exfalso
    have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', 24 * k⟩ : V3) = y.add ⟨12, 4, 0⟩ := by
      rw [V3.ext_iff']; simp only [V3.add]; refine ⟨by linarith, by linarith, by linarith⟩
    rw [hx'] at hs'
    have h1 := sits_half_interior hj0 (h := ⟨6, 2, 0⟩) (by simp [halves])
    have h2 := sits_half_interior hs' (h := ⟨-6, -2, 0⟩) (by simp [halves])
    have e : (y.add ⟨12, 4, 0⟩).toE + (⟨-6, -2, 0⟩ : V3).toE = y.toE + (⟨6, 2, 0⟩ : V3).toE := by
      rw [← V3.toE_add, ← V3.toE_add]; congr 1; rw [V3.ext_iff']; simp [V3.add] <;> omega
    rw [e] at h2
    have := same_of_interior hP h1 h2
    subst this
    have a := (sits_atom hj0).symm.trans (sits_atom hs')
    have := (V3.ext_iff' _ _).mp (V3.toE_injective (Ψ.injective a))
    simp only [V3.add] at this
    omega
  · exfalso
    have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', 24 * k⟩ : V3) = y.add ⟨24, 8, 0⟩ := by
      rw [V3.ext_iff']; simp only [V3.add]; refine ⟨by linarith, by linarith, by linarith⟩
    obtain ⟨j1, hj1⟩ := sits_inplane_step hP hτ hC hj0 (δ := ⟨24, 0, 0⟩) (by simp [inplane])
    rw [hx'] at hs'
    have h1 := sits_half_interior hj1 (h := ⟨0, 4, 0⟩) (by simp [halves])
    have h2 := sits_half_interior hs' (h := ⟨0, -4, 0⟩) (by simp [halves])
    have e : (y.add ⟨24, 8, 0⟩).toE + (⟨0, -4, 0⟩ : V3).toE = (y.add ⟨24, 0, 0⟩).toE + (⟨0, 4, 0⟩ : V3).toE := by
      rw [← V3.toE_add, ← V3.toE_add]; congr 1; rw [V3.ext_iff']; simp [V3.add] <;> omega
    rw [e] at h2
    have := same_of_interior hP h1 h2
    subst this
    have a := (sits_atom hj1).symm.trans (sits_atom hs')
    have := (V3.ext_iff' _ _).mp (V3.toE_injective (Ψ.injective a))
    simp only [V3.add] at this
    omega

end KeyedStackings
