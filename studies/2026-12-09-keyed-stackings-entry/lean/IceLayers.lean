module

public import KeyedStackings.IceStep

@[expose] public section

/-!
# Ice: copies sitting at one height lie over one position with one window
-/

namespace KeyedStackings

open Matrix

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion} {Ψ : Motion}

theorem sitsI_atom {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) : M i 0 = Ψ x.toE := by
  obtain ⟨hw, -, σ, hσ, hM⟩ := hs
  rw [hM, RMotion.toFun_zero_of_t _ (isym_facts iType_mem hσ).2.1,
    RMotion.toFun_zero_of_t _ (ikw_facts hw).2.1, add_zero]

theorem isym_inv {A : Cell} (hA : A ∈ iceCells) {σ σ' : RMotion} (hσ : σ ∈ iSym A) (hσ' : σ' ∈ iSym A)
    (hs : (σ.comp σ').same idI = true) (v : E3) : σ.toFun (σ'.toFun v) = v :=
  RMotion.left_inverse _ _ (isG_q (isym_facts hA hσ).1) (isG_q (isym_facts hA hσ').1) hs v

theorem isym_strict {A : Cell} (hA : A ∈ iceCells) {σ : RMotion} (hσ : σ ∈ iSym A) {v : E3}
    (hv : v ∈ A.strict) : σ.toFun v ∈ A.strict := by
  obtain ⟨hG, ht, ⟨σ', hσ', hsame⟩, -⟩ := isym_facts hA hσ
  obtain ⟨hG', -, -, hmap'⟩ := isym_facts hA hσ'
  intro φ hφ
  obtain ⟨φ'', hφ'', hm⟩ := hmap' φ hφ
  have e : σ.toFun φ''.nu.toE = φ.nu.toE := by
    rw [← (RMotion.maps_iff _ (isG_q hG') _ _).mp hm, isym_inv hA hσ hσ' hsame]
  rw [← e, RMotion.gR_toFun σ hG ht, RMotion.gR_toFun σ hG ht]
  exact hv φ'' hφ''

theorem isym_set {A : Cell} (hA : A ∈ iceCells) {σ : RMotion} (hσ : σ ∈ iSym A) {v : E3} (hv : v ∈ A.set) :
    σ.toFun v ∈ A.set := by
  obtain ⟨hG, ht, ⟨σ', hσ', hsame⟩, -⟩ := isym_facts hA hσ
  obtain ⟨hG', -, -, hmap'⟩ := isym_facts hA hσ'
  intro φ hφ
  obtain ⟨φ'', hφ'', hm⟩ := hmap' φ hφ
  have e : σ.toFun φ''.nu.toE = φ.nu.toE := by
    rw [← (RMotion.maps_iff _ (isG_q hG') _ _).mp hm, isym_inv hA hσ hσ' hsame]
  rw [← e, RMotion.gR_toFun σ hG ht, RMotion.gR_toFun σ hG ht]
  exact hv φ'' hφ''

theorem isym_image_set {A : Cell} (hA : A ∈ iceCells) {σ : RMotion} (hσ : σ ∈ iSym A) :
    σ.toFun '' A.set = A.set := by
  obtain ⟨-, -, ⟨σ', hσ', hsame⟩, -⟩ := isym_facts hA hσ
  ext v; constructor
  · rintro ⟨u, hu, rfl⟩; exact isym_set hA hσ hu
  · intro hv; exact ⟨σ'.toFun v, isym_set hA hσ' hv, isym_inv hA hσ hσ' hsame v⟩

theorem sitsI_interior {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) {v : E3}
    (hv : v ∈ (iType w).strict) : Ψ (x.toE + (iKw w).toFun v) ∈ interior (M i '' (τ i).set) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  obtain ⟨-, -, ⟨σ', hσ', hsame⟩, -⟩ := isym_facts iType_mem hσ
  have hu := isym_strict iType_mem hσ' hv
  have hmem : M i (σ'.toFun v) ∈ M i '' (τ i).strict := ⟨_, by rw [hτi]; exact hu, rfl⟩
  have := (M i).image_strict_subset (τ i) hmem
  rwa [hM, isym_inv iType_mem hσ hσ' hsame] at this

theorem sitsI_set {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) :
    M i '' (τ i).set = Ψ '' ((fun v => x.toE + (iKw w).toFun v) '' (iType w).set) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  ext z; constructor
  · rintro ⟨y, hy, rfl⟩
    refine ⟨x.toE + (iKw w).toFun (σ.toFun y), ⟨σ.toFun y, ?_, rfl⟩, (hM y).symm⟩
    rw [hτi] at hy; exact isym_set iType_mem hσ hy
  · rintro ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    rw [← isym_image_set iType_mem hσ] at hv
    obtain ⟨y, hy, rfl⟩ := hv
    exact ⟨y, by rw [hτi]; exact hy, hM y⟩

theorem iMid_spec {w : IWin} (hw : w ∈ iceWins) :
    (⟨0, 0, 0⟩ : V3).toE ∈ (iType w).strict ∧
      ∀ h ∈ iHalves, ∃ v : E3, v ∈ (iType w).strict ∧ (iKw w).toFun v = h.toE := by
  have hm := iMidOK_true
  simp only [iMidOK, List.all_eq_true, Bool.and_eq_true] at hm
  obtain ⟨h0, hh⟩ := hm w hw
  have s0 := strictIn_spec _ _ 1 one_pos h0
  simp only [Nat.cast_one, inv_one, one_smul] at s0
  refine ⟨s0, fun h hmem => ?_⟩
  obtain ⟨hmap, hin⟩ := hh h hmem
  have s1 := strictIn_spec _ _ 1 one_pos hin
  simp only [Nat.cast_one, inv_one, one_smul] at s1
  refine ⟨_, s1, ?_⟩
  rw [← (RMotion.maps_iff _ (isG_q (ikw_facts hw).2.2.1) _ _).mp hmap, ikw_inv hw]

theorem sitsI_atom_interior {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) :
    Ψ x.toE ∈ interior (M i '' (τ i).set) := by
  have := sitsI_interior hs (iMid_spec hs.1).1
  rwa [zero_toE, RMotion.toFun_zero_of_t _ (ikw_facts hs.1).2.1, add_zero] at this

theorem sitsI_half_interior {i : ι} {x : V3} {w : IWin} (hs : SitsI τ M Ψ i x w) {h : V3} (hh : h ∈ iHalves) :
    Ψ (x.toE + h.toE) ∈ interior (M i '' (τ i).set) := by
  obtain ⟨v, hv, hKv⟩ := (iMid_spec hs.1).2 h hh
  have := sitsI_interior hs hv
  rwa [hKv] at this

theorem windowI_unique (hP : KeyedPacking τ M) {j : ι} {x : V3} {w w' : IWin} (hs : SitsI τ M Ψ j x w)
    (hs' : SitsI τ M Ψ j x w') : w = w' := by
  obtain ⟨hw, hτ1, σ1, hσ1, hM1⟩ := hs
  obtain ⟨hw', hτ2, σ2, hσ2, hM2⟩ := hs'
  have ht : iType w = iType w' := hτ1.symm.trans hτ2
  by_contra hne
  have h := iWinOK_true
  simp only [iWinOK, List.all_eq_true, Bool.or_eq_true, beq_iff_eq, bne_iff_ne, ne_eq, List.any_eq_true,
    Bool.and_eq_true] at h
  rcases h w hw w' hw' with (h | h) | h
  · exact hne h
  · exact h ht
  · obtain ⟨v, -, ⟨h1, h2⟩, h3⟩ := h σ1 hσ1 σ2 (ht ▸ hσ2)
    have hq1 : ((iKw w).comp σ1).q ≠ 0 := by
      simp [RMotion.comp, isG_q (ikw_facts hw).1, isG_q (isym_facts iType_mem hσ1).1]
    have hq2 : ((iKw w').comp σ2).q ≠ 0 := by
      simp [RMotion.comp, isG_q (ikw_facts hw').1, isG_q (isym_facts iType_mem (ht ▸ hσ2)).1]
    have e := (hM1 v.toE).symm.trans (hM2 v.toE)
    have e' := add_left_cancel (Ψ.injective e)
    rw [← RMotion.comp_toFun _ _ (isG_q (ikw_facts hw).1) (isG_q (isym_facts iType_mem hσ1).1),
      ← RMotion.comp_toFun _ _ (isG_q (ikw_facts hw').1) (isG_q (isym_facts iType_mem (ht ▸ hσ2)).1),
      (RMotion.maps_iff _ hq1 _ _).mp h1, (RMotion.maps_iff _ hq2 _ _).mp h2] at e'
    exact h3 (V3.toE_injective e')

theorem ibond_z {w : IWin} (hw : w ∈ iceWins) {δ : V3} (hδ : δ ∈ iBondVecs w) :
    (w.up = true ∧ (δ.z = -18 ∨ δ.z = 6)) ∨ (w.up = false ∧ (δ.z = 18 ∨ δ.z = -6)) := by
  have h : ∀ w ∈ iceWins, ∀ δ ∈ iBondVecs w,
      (w.up = true ∧ (δ.z = -18 ∨ δ.z = 6)) ∨ (w.up = false ∧ (δ.z = 18 ∨ δ.z = -6)) := by decide
  exact h w hw δ hδ

theorem iWnext_side {w : IWin} {δ : V3} (h : (w.up = true ∧ δ.z = 6) ∨ (w.up = false ∧ δ.z = -6)) (B B' : Cell) :
    iWnext w δ B = iWnext w δ B' := by
  rcases h with ⟨hu, hz⟩ | ⟨hu, hz⟩ <;> simp [iWnext, hu, hz]

/-- in-plane steps through the bilayer -/
theorem sitsI_latstep (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) {i : ι} {x : V3}
    {w : IWin} (hs : SitsI τ M Ψ i x w) {l : V3} (hl : l ∈ iLatSteps) : ∃ j, SitsI τ M Ψ j (x.add l) w := by
  have h := iSideOK_true
  simp only [iSideOK, List.all_eq_true, List.any_eq_true, Bool.and_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at h
  obtain ⟨δ, hδ, hδz, δ', hδ', ⟨⟨hz', hsum⟩, hback⟩⟩ := h w hs.1 l hl
  have hside : (w.up = true ∧ δ.z = 6) ∨ (w.up = false ∧ δ.z = -6) := by
    rcases ibond_z hs.1 hδ with ⟨hu, h | h⟩ | ⟨hu, h | h⟩
    · exact absurd h (by simpa [hu] using hδz)
    · exact Or.inl ⟨hu, h⟩
    · exact absurd h (by simpa [hu] using hδz)
    · exact Or.inr ⟨hu, h⟩
  obtain ⟨j1, hj1⟩ := stepI hP hτ hC hs hδ
  rw [iWnext_side hside _ iceCC] at hj1
  have hside' : ((iWnext w δ iceCC).up = true ∧ δ'.z = 6) ∨ ((iWnext w δ iceCC).up = false ∧ δ'.z = -6) := by
    rcases hside with ⟨hu, h⟩ | ⟨hu, h⟩
    · right; refine ⟨by simp [iWnext, hu, h], by simp [hz', h]⟩
    · left; refine ⟨by simp [iWnext, hu, h], by simp [hz', h]⟩
  obtain ⟨j2, hj2⟩ := stepI hP hτ hC hj1 hδ'
  rw [iWnext_side hside' _ iceCC, hback] at hj2
  refine ⟨j2, ?_⟩
  rw [← hsum]
  have : (x.add δ).add δ' = x.add (δ.add δ') := by rw [V3.ext_iff']; simp [V3.add]; omega
  rwa [this] at hj2

theorem sitsI_lat (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) {i : ι} {x : V3} {w : IWin}
    (hs : SitsI τ M Ψ i x w) (m n : ℤ) : ∃ j, SitsI τ M Ψ j (x.add (lat m n)) w := by
  have hn : ∀ n : ℤ, ∃ j, SitsI τ M Ψ j (x.add (lat 0 n)) w := by
    intro n
    induction n using Int.induction_on with
    | zero => exact ⟨i, by rw [show x.add (lat 0 0) = x by rw [V3.ext_iff']; simp [lat, V3.add]]; exact hs⟩
    | succ n ih =>
      obtain ⟨j, hj⟩ := ih
      obtain ⟨j', hj'⟩ := sitsI_latstep hP hτ hC hj (l := ⟨12, 12, 0⟩) (by simp [iLatSteps])
      exact ⟨j', by rw [show x.add (lat 0 (n + 1)) = (x.add (lat 0 n)).add ⟨12, 12, 0⟩ by
        rw [V3.ext_iff']; simp [lat, V3.add]; constructor <;> ring]; exact hj'⟩
    | pred n ih =>
      obtain ⟨j, hj⟩ := ih
      obtain ⟨j', hj'⟩ := sitsI_latstep hP hτ hC hj (l := ⟨-12, -12, 0⟩) (by simp [iLatSteps])
      exact ⟨j', by rw [show x.add (lat 0 (-n - 1)) = (x.add (lat 0 (-n))).add ⟨-12, -12, 0⟩ by
        rw [V3.ext_iff']; simp [lat, V3.add]; constructor <;> ring]; exact hj'⟩
  induction m using Int.induction_on with
  | zero => exact hn n
  | succ m ih =>
    obtain ⟨j, hj⟩ := ih
    obtain ⟨j', hj'⟩ := sitsI_latstep hP hτ hC hj (l := ⟨24, 0, 0⟩) (by simp [iLatSteps])
    exact ⟨j', by rw [show x.add (lat (m + 1) n) = (x.add (lat m n)).add ⟨24, 0, 0⟩ by
      rw [V3.ext_iff']; simp [lat, V3.add]; ring]; exact hj'⟩
  | pred m ih =>
    obtain ⟨j, hj⟩ := ih
    obtain ⟨j', hj'⟩ := sitsI_latstep hP hτ hC hj (l := ⟨-24, 0, 0⟩) (by simp [iLatSteps])
    exact ⟨j', by rw [show x.add (lat (-m - 1) n) = (x.add (lat (-m) n)).add ⟨-24, 0, 0⟩ by
      rw [V3.ext_iff']; simp [lat, V3.add]; ring]; exact hj'⟩

/-- the integer point `x` is an atom over the position `p` at height `z` -/
def IsAtZ (x : V3) (p : ZMod 3) (z : ℤ) : Prop :=
  ∃ m n r : ℤ, (r : ZMod 3) = p ∧ x = ⟨24 * m + 12 * n + 12 * r, 12 * n + 4 * r, z⟩

/-- **One height, one position, one window** (ice). -/
theorem height_unique (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks)
    {i j : ι} {x x' : V3} {w w' : IWin} {p p' : ZMod 3} {z : ℤ} (hs : SitsI τ M Ψ i x w) (hx : IsAtZ x p z)
    (hs' : SitsI τ M Ψ j x' w') (hx' : IsAtZ x' p' z) : p = p' ∧ w = w' := by
  obtain ⟨m, n, r, rfl, rfl⟩ := hx
  obtain ⟨m', n', r', rfl, rfl⟩ := hx'
  set e := r' - r with he
  set t := e / 3
  set ρ := e % 3
  have hρ : e = 3 * t + ρ := (Int.mul_ediv_add_emod e 3).symm
  have hρ0 : 0 ≤ ρ := Int.emod_nonneg e (by norm_num)
  have hρ3 : ρ < 3 := Int.emod_lt_of_pos e (by norm_num)
  obtain ⟨j0, hj0⟩ := sitsI_lat hP hτ hC hs (m' - m + t) (n' - n + t)
  obtain ⟨y, hydef⟩ : ∃ y, y = V3.add ⟨24 * m + 12 * n + 12 * r, 12 * n + 4 * r, z⟩
      (lat (m' - m + t) (n' - n + t)) := ⟨_, rfl⟩
  rw [← hydef] at hj0
  have hyx : y.x = 24 * m + 12 * n + 12 * r + (24 * (m' - m + t) + 12 * (n' - n + t)) := by rw [hydef]; rfl
  have hyy : y.y = 12 * n + 4 * r + 12 * (n' - n + t) := by rw [hydef]; rfl
  have hyz : y.z = z + 0 := by rw [hydef]; rfl
  interval_cases hρv : ρ
  · have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', z⟩ : V3) = y := by
      rw [V3.ext_iff']; refine ⟨by simp only; linarith, by simp only; linarith, by simp only; linarith⟩
    have hpos : (r : ZMod 3) = (r' : ZMod 3) := by
      have : r' = r + 3 * t := by linarith
      rw [this]; push_cast; rw [show (3 : ZMod 3) = 0 from rfl]; ring
    refine ⟨hpos, ?_⟩
    rw [hx'] at hs'
    have := same_of_interior hP (sitsI_atom_interior hj0) (sitsI_atom_interior hs')
    subst this
    exact windowI_unique hP hj0 hs'
  · exfalso
    have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', z⟩ : V3) = y.add ⟨12, 4, 0⟩ := by
      rw [V3.ext_iff']; simp only [V3.add]; refine ⟨by linarith, by linarith, by linarith⟩
    rw [hx'] at hs'
    have h1 := sitsI_half_interior hj0 (h := ⟨6, 2, 0⟩) (by simp [iHalves])
    have h2 := sitsI_half_interior hs' (h := ⟨-6, -2, 0⟩) (by simp [iHalves])
    have e : (y.add ⟨12, 4, 0⟩).toE + (⟨-6, -2, 0⟩ : V3).toE = y.toE + (⟨6, 2, 0⟩ : V3).toE := by
      rw [← V3.toE_add, ← V3.toE_add]; congr 1; rw [V3.ext_iff']; simp [V3.add] <;> omega
    rw [e] at h2
    have := same_of_interior hP h1 h2
    subst this
    have a := (sitsI_atom hj0).symm.trans (sitsI_atom hs')
    have := (V3.ext_iff' _ _).mp (V3.toE_injective (Ψ.injective a))
    simp only [V3.add] at this
    omega
  · exfalso
    have hx' : (⟨24 * m' + 12 * n' + 12 * r', 12 * n' + 4 * r', z⟩ : V3) = y.add ⟨24, 8, 0⟩ := by
      rw [V3.ext_iff']; simp only [V3.add]; refine ⟨by linarith, by linarith, by linarith⟩
    obtain ⟨j1, hj1⟩ := sitsI_latstep hP hτ hC hj0 (l := ⟨24, 0, 0⟩) (by simp [iLatSteps])
    rw [hx'] at hs'
    have h1 := sitsI_half_interior hj1 (h := ⟨0, 4, 0⟩) (by simp [iHalves])
    have h2 := sitsI_half_interior hs' (h := ⟨0, -4, 0⟩) (by simp [iHalves])
    have e : (y.add ⟨24, 8, 0⟩).toE + (⟨0, -4, 0⟩ : V3).toE = (y.add ⟨24, 0, 0⟩).toE + (⟨0, 4, 0⟩ : V3).toE := by
      rw [← V3.toE_add, ← V3.toE_add]; congr 1; rw [V3.ext_iff']; simp [V3.add] <;> omega
    rw [e] at h2
    have := same_of_interior hP h1 h2
    subst this
    have a := (sitsI_atom hj1).symm.trans (sitsI_atom hs')
    have := (V3.ext_iff' _ _).mp (V3.toE_injective (Ψ.injective a))
    simp only [V3.add] at this
    omega

end KeyedStackings
