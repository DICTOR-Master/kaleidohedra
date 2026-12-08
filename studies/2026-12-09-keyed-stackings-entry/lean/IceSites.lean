module

public import KeyedStackings.IceLayers

@[expose] public section

/-!
# Ice: atoms of a stacking, differences of sites, Farkas certificates, the nearest atom
-/

namespace KeyedStackings

open Matrix

theorem iBoxOK_true : iBoxOK = true := by decide +kernel

theorem isAtZ_shift {x δ : V3} {p : ZMod 3} {z ρ : ℤ} (hx : IsAtZ x p z) (h1 : (12 : ℤ) ∣ δ.y - 4 * ρ)
    (h2 : (24 : ℤ) ∣ δ.x - 3 * δ.y) : IsAtZ (x.add δ) (p + ρ) (z + δ.z) := by
  obtain ⟨m, n, r, hr, rfl⟩ := hx
  obtain ⟨N, hN⟩ := h1
  obtain ⟨c, hc⟩ := h2
  refine ⟨m + c + N, n + N, r + ρ, by push_cast; rw [hr], ?_⟩
  rw [V3.ext_iff']; simp only [V3.add]
  refine ⟨by linarith, by linarith, by first | trivial | rfl | ring⟩

theorem val_dvd (r : ZMod 3) (u : ℤ) (h : ((u : ℤ) : ZMod 3) = r) : (3 : ℤ) ∣ u - (r.val : ℤ) := by
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp
  push_cast; rw [h]; simp

/-- an atom at height `24 j + b` (`b = 0` or `18`) over the position of layer `j` is a site of the stacking -/
theorem isAtZ_site (P : ℤ → ZMod 3) {x : V3} {j : ℤ} (up : Bool)
    (hx : IsAtZ x (P j) (24 * j + if up then 18 else 0)) : ∃ m n, x = iceSite P j m n up := by
  obtain ⟨m0, n0, r, hr, rfl⟩ := hx
  obtain ⟨t, ht⟩ := val_dvd (P j) r hr
  refine ⟨m0 + t, n0 + t, ?_⟩
  rw [V3.ext_iff']; simp only [iceSite]
  refine ⟨by linarith, by linarith, by first | trivial | rfl | ring⟩

theorem site_isAtZ (P : ℤ → ZMod 3) (j m n : ℤ) (up : Bool) :
    IsAtZ (iceSite P j m n up) (P j) (24 * j + if up then 18 else 0) :=
  ⟨m, n, (P j).val, by simp, rfl⟩

theorem isAtZ_lat {x : V3} {p : ZMod 3} {z : ℤ} (hx : IsAtZ x p z) {y : V3} (hy : IsAtZ y p z) :
    ∃ M N, x.add (lat M N) = y := by
  obtain ⟨m0, n0, r, hr, rfl⟩ := hx
  obtain ⟨m, n, r', hr', rfl⟩ := hy
  obtain ⟨t, ht⟩ := val_dvd ((r : ZMod 3)) r' (by rw [hr', hr])
  obtain ⟨t', ht'⟩ := val_dvd ((r : ZMod 3)) r rfl
  refine ⟨m + (t - t') - m0, n + (t - t') - n0, ?_⟩
  rw [V3.ext_iff']; simp only [V3.add, lat]
  refine ⟨by linarith, by linarith, by ring⟩

/-- the windows of a stacking -/
def UwP (P : ℤ → ZMod 3) (j : ℤ) : IWin := ⟨true, P (j - 1) - P j, P (j + 1) - P j, P (j + 2) - P j⟩
def DwP (P : ℤ → ZMod 3) (j : ℤ) : IWin := ⟨false, P (j - 2) - P j, P (j - 1) - P j, P (j + 1) - P j⟩
def WP (P : ℤ → ZMod 3) (j : ℤ) (up : Bool) : IWin := if up then UwP P j else DwP P j

theorem iRel_WP (P : ℤ → ZMod 3) (j : ℤ) (up : Bool) {K : ℤ} {r : ZMod 3} (h : iRel (WP P j up) K = some r) :
    r = P (j + K) - P j := by
  cases up <;> simp only [WP, UwP, DwP, iRel, if_true, if_false, Bool.false_eq_true] at h <;>
    split_ifs at h with h1 h2 h3 h4 <;> simp only [Option.some.injEq, reduceCtorEq] at h <;> subst h <;>
    first | (subst_vars; ring_nf) | simp_all

/-- **Decoding a site difference.** A site plus a vector passing `iSiteDiff` for the site's window is a site. -/
theorem siteDiff_site (P : ℤ → ZMod 3) (j m n : ℤ) (up : Bool) {δ : V3} (h : iSiteDiff (WP P j up) δ = true) :
    ∃ j' m' n' up', (iceSite P j m n up).add δ = iceSite P j' m' n' up' := by
  have hb : iBase (WP P j up) = if up then 18 else 0 := by cases up <;> rfl
  simp only [iSiteDiff, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
  obtain ⟨hz, hm⟩ := h
  set z := iBase (WP P j up) + δ.z with hzdef
  set K := z / 24
  have hzK : z = 24 * K + z % 24 := by simp only [K]; omega
  split at hm
  · rename_i r hr
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hm
    have hr' := iRel_WP P j up hr
    have hsh := isAtZ_shift (site_isAtZ P j m n up) hm.1 hm.2
    rw [show P j + ((r.val : ℤ) : ZMod 3) = P (j + K) by rw [hr', Int.cast_natCast, ZMod.natCast_zmod_val]; ring] at hsh
    rcases hz with h0 | h18
    · have e : 24 * j + (if up then 18 else 0) + δ.z = 24 * (j + K) + if false then 18 else 0 := by
        simp only [if_false, Bool.false_eq_true]; rw [← hb]; omega
      rw [e] at hsh
      obtain ⟨m', n', he⟩ := isAtZ_site P false hsh
      exact ⟨_, _, _, _, he⟩
    · have e : 24 * j + (if up then 18 else 0) + δ.z = 24 * (j + K) + if true then 18 else 0 := by
        simp only [if_true]; rw [← hb]; omega
      rw [e] at hsh
      obtain ⟨m', n', he⟩ := isAtZ_site P true hsh
      exact ⟨_, _, _, _, he⟩
  · exact absurd hm (by simp)

/-- **Encoding a site difference.** The difference of two sites within height `30` passes `iSiteDiff`, and its
height is one of `iDzs`. -/
theorem site_siteDiff (P : ℤ → ZMod 3) (j m n : ℤ) (up : Bool) (j' m' n' : ℤ) (up' : Bool)
    (hz : -30 ≤ ((iceSite P j' m' n' up').sub (iceSite P j m n up)).z ∧
      ((iceSite P j' m' n' up').sub (iceSite P j m n up)).z ≤ 30) :
    iSiteDiff (WP P j up) ((iceSite P j' m' n' up').sub (iceSite P j m n up)) = true ∧
      ((iceSite P j' m' n' up').sub (iceSite P j m n up)).z ∈ iDzs (WP P j up) := by
  set d := (iceSite P j' m' n' up').sub (iceSite P j m n up) with hd
  have hdz : d.z = 24 * (j' - j) + (if up' then 18 else 0) - (if up then 18 else 0) := by
    rw [hd]; simp only [V3.sub, iceSite]; ring
  have hdy : d.y = 12 * (n' - n) + 4 * (((P j').val : ℤ) - (P j).val) := by
    rw [hd]; simp only [V3.sub, iceSite]; ring
  have hdx : d.x - 3 * d.y = 24 * (m' - m) - 24 * (n' - n) := by
    rw [hd]; simp only [V3.sub, iceSite]; ring
  have hb : iBase (WP P j up) = if up then 18 else 0 := by cases up <;> rfl
  have hzz : iBase (WP P j up) + d.z = (if up' then 18 else 0) + 24 * (j' - j) := by rw [hb, hdz]; ring
  have hmod : (iBase (WP P j up) + d.z) % 24 = if up' then 18 else 0 := by
    rw [hzz, Int.add_mul_emod_self_left]; split_ifs <;> norm_num
  have hdiv : (iBase (WP P j up) + d.z) / 24 = j' - j := by
    rw [hzz, Int.add_mul_ediv_left _ _ (by norm_num)]; split_ifs <;> norm_num
  have hz' := hz
  rw [hdz] at hz'
  have hrel : iRel (WP P j up) (j' - j) = some (P j' - P j) := by
    cases up
    · have hb : -2 ≤ j' - j ∧ j' - j ≤ 1 := by cases up' <;> simp at hz' <;> omega
      simp only [WP, Bool.false_eq_true, if_false, DwP, iRel]
      have : j' - j = -2 ∨ j' - j = -1 ∨ j' - j = 0 ∨ j' - j = 1 := by omega
      rcases this with h | h | h | h <;> simp only [h] <;> norm_num <;>
        (have : j' = j + (j' - j) := by ring) <;> rw [this, h] <;> ring_nf
    · have hb : -1 ≤ j' - j ∧ j' - j ≤ 2 := by cases up' <;> simp at hz' <;> omega
      simp only [WP, if_true, UwP, iRel]
      have : j' - j = -1 ∨ j' - j = 0 ∨ j' - j = 1 ∨ j' - j = 2 := by omega
      rcases this with h | h | h | h <;> simp only [h] <;> norm_num <;>
        (have : j' = j + (j' - j) := by ring) <;> rw [this, h] <;> ring_nf
  constructor
  · simp only [iSiteDiff, hmod, hdiv, hrel, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq]
    refine ⟨by split_ifs <;> norm_num, ?_, ⟨m' - m - (n' - n), by rw [hdx]; ring⟩⟩
    obtain ⟨t, ht⟩ := val_dvd (P j' - P j) (((P j').val : ℤ) - (P j).val) (by push_cast; simp)
    exact ⟨n' - n + t, by rw [hdy]; linarith⟩
  · cases up <;> cases up' <;> simp only [WP, iDzs, UwP, DwP, if_true, if_false, Bool.false_eq_true,
      List.mem_cons, List.not_mem_nil, or_false] <;> simp only [if_true, if_false, Bool.false_eq_true] at hdz <;>
      omega

theorem V3.foldl_toE {α : Type*} (c : List α) (f : α → V3) (a : V3) :
    (c.foldl (fun acc e => acc.add (f e)) a).toE = a.toE + (c.map fun e => (f e).toE).sum := by
  induction c generalizing a with
  | nil => simp
  | cons e c ih => rw [List.foldl_cons, ih, V3.toE_add, List.map_cons, List.sum_cons]; abel

theorem gR_sum_left {α : Type*} (c : List α) (f : α → E3) (w : E3) :
    gR (c.map f).sum w = (c.map fun e => gR (f e) w).sum := by
  induction c with
  | nil => simp [gR]
  | cons e c ih => rw [List.map_cons, List.sum_cons, gR_add_left, ih, List.map_cons, List.sum_cons]

theorem sum_map_const_mul {α : Type*} (l : List α) (f : α → ℝ) (c : ℝ) :
    (l.map fun e => c * f e).sum = c * (l.map f).sum := by
  induction l with
  | nil => simp
  | cons e l ih => simp only [List.map_cons, List.sum_cons, ih]; ring

theorem face_ineq {A : Cell} {v : E3} (hv : v ∈ A.set) (i : ℕ) :
    2 * gR (A.faces.getD i default).nu.toE v ≤ gR (A.faces.getD i default).nu.toE (A.faces.getD i default).nu.toE := by
  by_cases hi : i < A.faces.length
  · rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi, Option.getD_some]
    exact hv _ (List.getElem_mem hi)
  · rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (by omega), Option.getD_none]
    have : (default : Face).nu.toE = 0 := by
      show (default : V3).toE = 0
      exact zero_toE
    rw [this]; simp [gR]

/-- **Farkas.** A certified redundant site satisfies its bisector inequality on the whole cell. -/
theorem farkas_spec {w : IWin} (hw : w ∈ iceWins) {d : V3} {c : List (ℕ × ℤ × ℕ)} (h : farkasOK w d c = true)
    {v : E3} (hv : v ∈ (iType w).set) : 2 * gR d.toE ((iKw w).toFun v) ≤ gR d.toE d.toE := by
  simp only [farkasOK, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨hL, hc⟩, hsum⟩, hle⟩ := h
  set L : ℤ := (c.map fun e => (e.2.2 : ℤ)).prod
  set nu := fun i : ℕ => ((iType w).faces.getD i default).nu
  set lam := fun e : ℕ × ℤ × ℕ => e.2.1 * (L / e.2.2)
  obtain ⟨hKG, hKt, -⟩ := ikw_facts hw
  have hKq := isG_q hKG
  have hmaps : ∀ e ∈ c, (iKw w).toFun (nu e.1).toE = ((iKw w).ap (nu e.1)).toE := fun e he =>
    (RMotion.maps_iff _ hKq _ _).mp (hc e he).2
  have hlam : ∀ e ∈ c, 0 ≤ lam e := by
    intro e he
    obtain ⟨⟨⟨h1, h2⟩, h3⟩, -⟩ := hc e he
    exact mul_nonneg h1 (Int.ediv_nonneg hL.le (Int.natCast_nonneg _))
  have hsumE := congrArg V3.toE hsum
  rw [V3.foldl_toE, zero_toE, zero_add, V3.toE_smul] at hsumE
  -- 2 L gR(d, K v) ≤ L gR(d, d)
  have key : (L : ℝ) * (2 * gR d.toE ((iKw w).toFun v)) ≤ (L : ℝ) * gR d.toE d.toE := by
    have e1 : (L : ℝ) * (2 * gR d.toE ((iKw w).toFun v)) = 2 * gR ((L : ℝ) • d.toE) ((iKw w).toFun v) := by
      rw [gR_smul_left]; ring
    rw [e1, ← hsumE, gR_sum_left]
    have e2 : ∀ e ∈ c, gR (((iKw w).ap (nu e.1)).smul (lam e)).toE ((iKw w).toFun v) =
        (lam e : ℝ) * gR (nu e.1).toE v := by
      intro e he
      rw [V3.toE_smul, gR_smul_left, ← hmaps e he, RMotion.gR_toFun _ hKG hKt]
    rw [List.map_congr_left e2]
    have hle' : ((c.map fun e => lam e * (nu e.1).g (nu e.1)).sum : ℝ) ≤ (L : ℝ) * d.g d := by exact_mod_cast hle
    have step1 : 2 * (c.map fun e => (lam e : ℝ) * gR (nu e.1).toE v).sum
        = (c.map fun e => (lam e : ℝ) * (2 * gR (nu e.1).toE v)).sum := by
      rw [← sum_map_const_mul]; congr 1; apply List.map_congr_left; intro e _; ring
    have step2 : (c.map fun e => (lam e : ℝ) * (2 * gR (nu e.1).toE v)).sum ≤
        (c.map fun e => (lam e : ℝ) * gR (nu e.1).toE (nu e.1).toE).sum := by
      apply List.sum_le_sum; intro e he
      exact mul_le_mul_of_nonneg_left (face_ineq hv e.1) (by exact_mod_cast hlam e he)
    have step3 : (c.map fun e => (lam e : ℝ) * gR (nu e.1).toE (nu e.1).toE).sum =
        (1 / 1728 : ℝ) * ((c.map fun e => lam e * (nu e.1).g (nu e.1)).sum : ℝ) := by
      rw [Int.cast_list_sum, List.map_map, ← sum_map_const_mul]; congr 1; apply List.map_congr_left
      intro e _; simp only [Function.comp_apply]; rw [gR_toE]; push_cast; ring
    rw [step1, gR_toE]
    calc _ ≤ _ := step2
      _ = _ := step3
      _ ≤ (1 / 1728 : ℝ) * ((L : ℝ) * d.g d) := by gcongr
      _ = (L : ℝ) * ((d.g d : ℝ) / 1728) := by ring
  have hLpos : (0 : ℝ) < L := by exact_mod_cast hL
  exact le_of_mul_le_mul_left key hLpos

end KeyedStackings
