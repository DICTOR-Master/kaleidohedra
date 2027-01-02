import DodAngles.GDWall3
import DodAngles.GoldenSep

/-! # GoldenDecomp, upper bound, G4: the sum over shells, and Theorem 1

Per shell, `R′(n) ≤ 330 · #badK(n)` and `#badK(n) ≤ #K0 + Iq(n) + W(n) + A(n)` (G2, G3). With `τ` at most `C L^ε`
(`tauMax_rpow`), `W(n) ≤ c τ³` and `A(n) ≤ c τ² (√L + 1)` at `L = 3750 (n + 1)`, so both are `O(n^{2/3})`
(`shell_bound`); `Σ_{n<N} Iq(n) = o(N²)` (`small_Iq`). So `Σ_{n<N} R′(n) = o(N²)` (`small_Rc`), which is
`GoldenDecomp` (`goldenDecomp`): **the golden separation and Theorem 1 hold without hypothesis**
(`goldenSeparation`, `dodecahedron_not_inT`).

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset Filter Topology HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

/-! ## The counts of one shell -/

noncomputable def Wb (n : ℕ) : ℕ := ∑ g ∈ wallsAll.toFinset, ∑ T ∈ CT.toFinset,
    ∑ m ∈ wallM n, ∑ f ∈ Thm142.forms, ∑ l ∈ (Thm142.lf f n).divisors, 4 * (l * (lookup g T).De.natAbs).divisors.card

noncomputable def Ab (n : ℕ) : ℕ := ∑ g ∈ axisG.toFinset, ∑ T ∈ CT.toFinset,
    ∑ f ∈ Thm142.forms, ∑ l ∈ (Thm142.lf f n).divisors,
      ∑ d ∈ (l * (lookup g T).De.natAbs).divisors, 4 * (Nat.sqrt d + 1)

set_option maxRecDepth 100000 in
lemma card_badK {n : ℕ} (hn : 1 ≤ n) : (badK n).card ≤ K0.card + Cusp.Iq n + Wb n + Ab n := by
  classical
  have h1 : badK n ⊆ K0 ∪ (QK n \ K0) ∪ WIK n ∪ AIK n := by
    intro k hk
    have := badK_sub hk
    rcases mem_union.mp this with h | h
    · rcases mem_union.mp h with h | h
      · rcases mem_union.mp h with h | h
        · exact mem_union_left _ (mem_union_left _ (mem_union_left _ h))
        · by_cases h0 : k ∈ K0
          · exact mem_union_left _ (mem_union_left _ (mem_union_left _ h0))
          · exact mem_union_left _ (mem_union_left _ (mem_union_right _ (mem_sdiff.mpr ⟨h, h0⟩)))
      · exact mem_union_left _ (mem_union_right _ h)
    · exact mem_union_right _ h
  have e1 := (card_le_card (QK_sub hn)).trans (card_QKset n)
  have e2 : (WIK n).card ≤ Wb n := card_WIK hn
  have e3 : (AIK n).card ≤ Ab n := card_AIK hn
  have u1 := card_union_le (K0 ∪ (QK n \ K0) ∪ WIK n) (AIK n)
  have u2 := card_union_le (K0 ∪ (QK n \ K0)) (WIK n)
  have u3 := card_union_le K0 (QK n \ K0)
  have := card_le_card h1
  omega

/-! ## Integer bounds by `τ` -/

def Lb (n : ℕ) : ℕ := 3750 * (n + 1)
noncomputable def tb (n : ℕ) : ℕ := tauMax (Lb n)

lemma getD_prop {α : Type*} (P : α → Prop) (l : List α) (d : α) (hd : P d) (hl : ∀ x ∈ l, P x) (i : ℕ) :
    P (l.getD i d) := by
  induction l generalizing i with
  | nil => simpa using hd
  | cons a l ih =>
    cases i with
    | zero => simpa using hl a (by simp)
    | succ i => simpa using ih (fun x hx => hl x (by simp [hx])) i

lemma cert_De : pcL.all (fun row => row.all (fun c => decide (c.De.natAbs ≤ 750))) = true := by decide +kernel

lemma De_le (g : ZV × ZV) (T : Tet) : (lookup g T).De.natAbs ≤ 750 := by
  unfold lookup lookupL
  refine getD_prop (fun c : PC => c.De.natAbs ≤ 750) _ pc0 (by simp [pc0]) ?_ _
  refine getD_prop (fun r : List PC => ∀ x ∈ r, x.De.natAbs ≤ 750) pcL [] (by simp) ?_ _
  intro r hr x hx
  have := List.all_eq_true.mp (List.all_eq_true.mp cert_De r hr) x hx
  simpa using this

lemma lf_le {f : ℕ × ℕ} (hf : f ∈ Thm142.forms) (n : ℕ) : Thm142.lf f n ≤ 2 * n + 3 := by
  have := Thm142.forms_bound hf
  unfold Thm142.lf
  nlinarith

lemma lD_le {f : ℕ × ℕ} (hf : f ∈ Thm142.forms) {n l : ℕ} (hl : l ∈ (Thm142.lf f n).divisors) (g : ZV × ZV) (T : Tet) :
    l * (lookup g T).De.natAbs ≤ Lb n := by
  have h1 := Nat.divisor_le hl
  have h2 := lf_le hf n
  have h3 := De_le g T
  unfold Lb
  nlinarith

lemma card_forms : Thm142.forms.card = 5 := by decide

lemma card_wallM {n : ℕ} (hn : 1 ≤ n) : (wallM n).card ≤ 4 * tb n := by
  classical
  have hs : wallM n ⊆ n.divisors ∪ (n + 1).divisors ∪ (2 * n + 1).divisors ∪ (2 * n + 3).divisors := by
    intro m hm
    unfold wallM at hm
    obtain ⟨-, h⟩ := mem_filter.mp hm
    simp only [mem_union, Nat.mem_divisors]
    rcases h with h | h | h | h
    · exact Or.inl (Or.inl (Or.inl ⟨h, by omega⟩))
    · exact Or.inl (Or.inl (Or.inr ⟨h, by omega⟩))
    · exact Or.inl (Or.inr ⟨h, by omega⟩)
    · exact Or.inr ⟨h, by omega⟩
  have t1 : n.divisors.card ≤ tb n := tau_le (by unfold Lb; omega)
  have t2 : (n + 1).divisors.card ≤ tb n := tau_le (by unfold Lb; omega)
  have t3 : (2 * n + 1).divisors.card ≤ tb n := tau_le (by unfold Lb; omega)
  have t4 : (2 * n + 3).divisors.card ≤ tb n := tau_le (by unfold Lb; omega)
  have := card_le_card hs
  have u1 := card_union_le (n.divisors ∪ (n + 1).divisors ∪ (2 * n + 1).divisors) (2 * n + 3).divisors
  have u2 := card_union_le (n.divisors ∪ (n + 1).divisors) (2 * n + 1).divisors
  have u3 := card_union_le n.divisors (n + 1).divisors
  omega

lemma Wb_le {n : ℕ} (hn : 1 ≤ n) :
    Wb n ≤ wallsAll.toFinset.card * (CT.toFinset.card * (4 * tb n * (5 * (tb n * (4 * tb n))))) := by
  have i1 : ∀ g T f, f ∈ Thm142.forms →
      ∑ l ∈ (Thm142.lf f n).divisors, 4 * (l * (lookup g T).De.natAbs).divisors.card ≤ tb n * (4 * tb n) := by
    intro g T f hf
    calc _ ≤ ∑ l ∈ (Thm142.lf f n).divisors, 4 * tb n :=
          sum_le_sum fun l hl => Nat.mul_le_mul_left 4 (tau_le (lD_le hf hl g T))
      _ = (Thm142.lf f n).divisors.card * (4 * tb n) := by rw [sum_const, smul_eq_mul]
      _ ≤ tb n * (4 * tb n) := Nat.mul_le_mul_right _ (tau_le (le_trans (lf_le hf n) (by unfold Lb; omega)))
  unfold Wb
  refine (sum_le_sum fun g _ => ?_).trans (by rw [sum_const, smul_eq_mul])
  refine (sum_le_sum fun T _ => ?_).trans (by rw [sum_const, smul_eq_mul])
  calc _ ≤ ∑ m ∈ wallM n, 5 * (tb n * (4 * tb n)) := sum_le_sum fun m _ => by
        calc _ ≤ ∑ f ∈ Thm142.forms, tb n * (4 * tb n) := sum_le_sum fun f hf => i1 g T f hf
          _ = _ := by rw [sum_const, smul_eq_mul, card_forms]
    _ = (wallM n).card * (5 * (tb n * (4 * tb n))) := by rw [sum_const, smul_eq_mul]
    _ ≤ 4 * tb n * (5 * (tb n * (4 * tb n))) := Nat.mul_le_mul_right _ (card_wallM hn)

lemma Ab_le {n : ℕ} :
    Ab n ≤ axisG.toFinset.card * (CT.toFinset.card * (5 * (tb n * (tb n * (4 * (Nat.sqrt (Lb n) + 1)))))) := by
  have i1 : ∀ g T f l, f ∈ Thm142.forms → l ∈ (Thm142.lf f n).divisors →
      ∑ d ∈ (l * (lookup g T).De.natAbs).divisors, 4 * (Nat.sqrt d + 1) ≤ tb n * (4 * (Nat.sqrt (Lb n) + 1)) := by
    intro g T f l hf hl
    have hL := lD_le hf hl g T
    calc _ ≤ ∑ d ∈ (l * (lookup g T).De.natAbs).divisors, 4 * (Nat.sqrt (Lb n) + 1) := sum_le_sum fun d hd => by
          have := Nat.sqrt_le_sqrt ((Nat.divisor_le hd).trans hL)
          omega
      _ = (l * (lookup g T).De.natAbs).divisors.card * (4 * (Nat.sqrt (Lb n) + 1)) := by rw [sum_const, smul_eq_mul]
      _ ≤ _ := Nat.mul_le_mul_right _ (tau_le hL)
  unfold Ab
  refine (sum_le_sum fun g _ => ?_).trans (by rw [sum_const, smul_eq_mul])
  refine (sum_le_sum fun T _ => ?_).trans (by rw [sum_const, smul_eq_mul])
  calc _ ≤ ∑ f ∈ Thm142.forms, tb n * (tb n * (4 * (Nat.sqrt (Lb n) + 1))) := sum_le_sum fun f hf => by
        calc _ ≤ ∑ l ∈ (Thm142.lf f n).divisors, tb n * (4 * (Nat.sqrt (Lb n) + 1)) :=
              sum_le_sum fun l hl => i1 g T f l hf hl
          _ = (Thm142.lf f n).divisors.card * (tb n * (4 * (Nat.sqrt (Lb n) + 1))) := by rw [sum_const, smul_eq_mul]
          _ ≤ _ := Nat.mul_le_mul_right _ (tau_le (le_trans (lf_le hf n) (by unfold Lb; omega)))
    _ = _ := by rw [sum_const, smul_eq_mul, card_forms]

/-- The shell polynomial in `τ`. -/
noncomputable def Psh (n : ℕ) : ℕ := K0.card +
  wallsAll.toFinset.card * (CT.toFinset.card * (4 * tb n * (5 * (tb n * (4 * tb n))))) +
  axisG.toFinset.card * (CT.toFinset.card * (5 * (tb n * (tb n * (4 * (Nat.sqrt (Lb n) + 1))))))

lemma Rc_shell {n : ℕ} (hn : 1 ≤ n) : Rc n ≤ 330 * (Cusp.Iq n + Psh n) := by
  have h1 := Rc_le hn
  have h2 := card_badK hn
  have h3 := Wb_le hn
  have h4 := Ab_le (n := n)
  unfold Psh
  calc Rc n ≤ 330 * (badK n).card := h1
    _ ≤ 330 * (Cusp.Iq n + Psh n) := by unfold Psh; omega

/-! ## Real bounds -/

lemma tauMax_rpow {ε : ℝ} (hε : 0 < ε) : ∃ C : ℝ, 0 ≤ C ∧ ∀ L : ℕ, 1 ≤ L → (tauMax L : ℝ) ≤ C * (L : ℝ) ^ ε := by
  obtain ⟨C, hC0, hC⟩ := Cusp.tau_le_rpow hε
  refine ⟨C, hC0, fun L hL => ?_⟩
  obtain ⟨m, hm, e⟩ := Finset.exists_mem_eq_sup (range (L + 1)) ⟨0, by simp⟩ (fun m : ℕ => m.divisors.card)
  unfold tauMax
  rw [e]
  have hmL : m ≤ L := by have := mem_range.mp hm; omega
  rcases Nat.eq_zero_or_pos m with h0 | h0
  · subst h0; simp; positivity
  · refine (hC m h0).trans (mul_le_mul_of_nonneg_left ?_ hC0)
    exact Real.rpow_le_rpow (by positivity) (by exact_mod_cast hmL) hε.le

lemma small_of_le {u v : ℕ → ℝ} (h0 : ∀ N, 0 ≤ u N) (h : ∀ N, u N ≤ v N) (hv : FormulaMixed.Small v) :
    FormulaMixed.Small u := by
  unfold FormulaMixed.Small at *
  exact squeeze_zero (fun N => div_nonneg (h0 N) (sq_nonneg _))
    (fun N => div_le_div_of_nonneg_right (h N) (sq_nonneg _)) hv

lemma small_of_shell (a : ℕ → ℝ) (A θ : ℝ) (hθ0 : 0 ≤ θ) (hθ : θ < 1) (h0 : ∀ n, 0 ≤ a n)
    (h : ∀ n, a n ≤ A * ((n : ℝ) + 1) ^ θ) : FormulaMixed.Small (fun N => ∑ n ∈ range N, a n) := by
  have hA : 0 ≤ A := by
    have := (h0 0).trans (h 0)
    have hp : (0 : ℝ) < ((0 : ℕ) : ℝ) + 1 := by norm_num
    exact nonneg_of_mul_nonneg_left this (Real.rpow_pos_of_pos hp θ)
  refine Thm142.small_of_rpow _ A (1 - θ) (by linarith) (Filter.Eventually.of_forall fun N => ?_)
  rw [abs_of_nonneg (sum_nonneg fun n _ => h0 n)]
  calc ∑ n ∈ range N, a n ≤ ∑ n ∈ range N, A * (N : ℝ) ^ θ := sum_le_sum fun n hn => (h n).trans
        (mul_le_mul_of_nonneg_left (Real.rpow_le_rpow (by positivity)
          (by have := mem_range.mp hn; exact_mod_cast (show n + 1 ≤ N by omega)) hθ0) hA)
    _ = A * ((N : ℝ) * (N : ℝ) ^ θ) := by rw [sum_const, card_range, nsmul_eq_mul]; ring
    _ = A * (N : ℝ) ^ (2 - (1 - θ)) := by
        congr 1
        rcases Nat.eq_zero_or_pos N with h | h
        · subst h; simp; rw [Real.zero_rpow (by linarith)]
        · rw [show (2 : ℝ) - (1 - θ) = 1 + θ by ring, Real.rpow_add (by exact_mod_cast h), Real.rpow_one]

lemma real_shell {k0 cW cA C x t s : ℝ} (hk0 : 0 ≤ k0) (hcW : 0 ≤ cW) (hcA : 0 ≤ cA) (hC0 : 0 ≤ C) (hx1 : 1 ≤ x)
    (ht0 : 0 ≤ t) (ht : t ≤ C * x) (hs0 : 0 ≤ s) (hs : s ≤ x ^ 6) :
    k0 + cW * t ^ 3 + cA * t ^ 2 * (s + 1) ≤ (k0 + cW * C ^ 3 + 2 * cA * C ^ 2) * x ^ 8 := by
  have p3 : x ^ 3 ≤ x ^ 8 := pow_le_pow_right₀ hx1 (by norm_num)
  have p2 : x ^ 2 ≤ x ^ 8 := pow_le_pow_right₀ hx1 (by norm_num)
  have hx8 : 1 ≤ x ^ 8 := one_le_pow₀ hx1
  have hx0 : 0 ≤ x := by linarith
  have e68 : x ^ 2 * x ^ 6 = x ^ 8 := by ring
  have t3 : t ^ 3 ≤ C ^ 3 * x ^ 3 := by rw [← mul_pow]; exact pow_le_pow_left₀ ht0 ht 3
  have t2 : t ^ 2 ≤ C ^ 2 * x ^ 2 := by rw [← mul_pow]; exact pow_le_pow_left₀ ht0 ht 2
  have q1 : cW * t ^ 3 ≤ cW * C ^ 3 * x ^ 8 := by
    calc cW * t ^ 3 ≤ cW * (C ^ 3 * x ^ 3) := mul_le_mul_of_nonneg_left t3 hcW
      _ ≤ cW * (C ^ 3 * x ^ 8) := by gcongr
      _ = _ := by ring
  have q2 : cA * t ^ 2 * (s + 1) ≤ 2 * cA * C ^ 2 * x ^ 8 := by
    have a1 : t ^ 2 * (s + 1) ≤ C ^ 2 * x ^ 2 * (x ^ 6 + 1) := by
      have := sq_nonneg t
      gcongr
    have a2 : x ^ 2 * (x ^ 6 + 1) ≤ 2 * x ^ 8 := by nlinarith
    have a3 : C ^ 2 * x ^ 2 * (x ^ 6 + 1) ≤ C ^ 2 * (2 * x ^ 8) := by
      rw [mul_assoc]; exact mul_le_mul_of_nonneg_left a2 (sq_nonneg C)
    calc cA * t ^ 2 * (s + 1) = cA * (t ^ 2 * (s + 1)) := by ring
      _ ≤ cA * (C ^ 2 * (2 * x ^ 8)) := mul_le_mul_of_nonneg_left (a1.trans a3) hcA
      _ = _ := by ring
  have q0 : k0 ≤ k0 * x ^ 8 := le_mul_of_one_le_right hk0 hx8
  nlinarith

set_option maxRecDepth 100000 in
/-- **The shell polynomial is `O(n^{2/3})`.** -/
lemma shell_bound : ∃ A : ℝ, ∀ n, (Psh n : ℝ) ≤ A * ((n : ℝ) + 1) ^ ((2 : ℝ) / 3) := by
  obtain ⟨C, hC0, hC⟩ := tauMax_rpow (ε := 1 / 12) (by norm_num)
  refine ⟨(((K0.card : ℕ) : ℝ) + (((wallsAll.toFinset.card : ℕ) : ℝ) * ((CT.toFinset.card : ℕ) : ℝ) * 80) * C ^ 3 +
    2 * (((axisG.toFinset.card : ℕ) : ℝ) * ((CT.toFinset.card : ℕ) : ℝ) * 20) * C ^ 2) *
      (3750 : ℝ) ^ ((2 : ℝ) / 3), fun n => ?_⟩
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have hL1 : (1 : ℝ) ≤ (Lb n : ℝ) := by unfold Lb; push_cast; nlinarith
  obtain ⟨x, hx⟩ : ∃ x : ℝ, x = (Lb n : ℝ) ^ ((1 : ℝ) / 12) := ⟨_, rfl⟩
  have hx1 : 1 ≤ x := hx ▸ Real.one_le_rpow hL1 (by norm_num)
  have pw : ∀ k : ℕ, x ^ k = (Lb n : ℝ) ^ ((k : ℝ) / 12) := by
    intro k
    rw [hx, ← Real.rpow_natCast, ← Real.rpow_mul (by linarith)]
    congr 1; ring
  have ht : (tb n : ℝ) ≤ C * x := hx ▸ hC (Lb n) (by unfold Lb; omega)
  have hs : ((Nat.sqrt (Lb n) : ℕ) : ℝ) ≤ x ^ 6 := by
    rw [pw 6]
    refine (Real.nat_sqrt_le_real_sqrt).trans (le_of_eq ?_)
    rw [Real.sqrt_eq_rpow]; norm_num
  have h8 : x ^ 8 = (3750 : ℝ) ^ ((2 : ℝ) / 3) * ((n : ℝ) + 1) ^ ((2 : ℝ) / 3) := by
    rw [pw 8, ← Real.mul_rpow (by norm_num) (by linarith)]
    unfold Lb; push_cast; norm_num
  have eP : (Psh n : ℝ) = ((K0.card : ℕ) : ℝ) +
      (((wallsAll.toFinset.card : ℕ) : ℝ) * ((CT.toFinset.card : ℕ) : ℝ) * 80) * (tb n : ℝ) ^ 3 +
      (((axisG.toFinset.card : ℕ) : ℝ) * ((CT.toFinset.card : ℕ) : ℝ) * 20) * (tb n : ℝ) ^ 2 *
        (((Nat.sqrt (Lb n) : ℕ) : ℝ) + 1) := by
    unfold Psh; push_cast; ring
  rw [eP]
  refine (real_shell (Nat.cast_nonneg _) (mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (by norm_num))
    (mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (by norm_num)) hC0 hx1 (Nat.cast_nonneg _) ht
    (Nat.cast_nonneg _) hs).trans (le_of_eq ?_)
  rw [h8]; ring

/-! ## The sum over shells -/

theorem small_Rc : FormulaMixed.Small (fun N => ∑ n ∈ range N, (Rc n : ℝ)) := by
  obtain ⟨A, hA⟩ := shell_bound
  have hP : FormulaMixed.Small (fun N => ∑ n ∈ range N, (Psh n : ℝ)) :=
    small_of_shell _ A (2 / 3) (by norm_num) (by norm_num) (fun n => by positivity) hA
  have hv : FormulaMixed.Small (fun N => (Rc 0 : ℝ) + (330 * ∑ n ∈ range N, (Cusp.Iq n : ℝ) +
      330 * ∑ n ∈ range N, (Psh n : ℝ))) :=
    (FormulaMixed.small_const _).add ((Cusp.small_Iq.const_mul 330).add (hP.const_mul 330))
  refine small_of_le (fun N => sum_nonneg fun n _ => by positivity) (fun N => ?_) hv
  have key : ∀ n, (Rc n : ℝ) ≤ (if n = 0 then (Rc 0 : ℝ) else 0) + (330 * (Cusp.Iq n : ℝ) + 330 * (Psh n : ℝ)) := by
    intro n
    rcases Nat.eq_zero_or_pos n with h | h
    · subst h
      rw [if_pos rfl]
      have : (0 : ℝ) ≤ 330 * (Cusp.Iq 0 : ℝ) + 330 * (Psh 0 : ℝ) := by positivity
      linarith
    · rw [if_neg h.ne']
      have := Rc_shell h
      have : (Rc n : ℝ) ≤ 330 * ((Cusp.Iq n : ℝ) + (Psh n : ℝ)) := by exact_mod_cast this
      linarith
  calc ∑ n ∈ range N, (Rc n : ℝ) ≤ ∑ n ∈ range N, ((if n = 0 then (Rc 0 : ℝ) else 0) +
        (330 * (Cusp.Iq n : ℝ) + 330 * (Psh n : ℝ))) := sum_le_sum fun n _ => key n
    _ = (∑ n ∈ range N, (if n = 0 then (Rc 0 : ℝ) else 0)) + (330 * ∑ n ∈ range N, (Cusp.Iq n : ℝ) +
        330 * ∑ n ∈ range N, (Psh n : ℝ)) := by rw [sum_add_distrib, sum_add_distrib, mul_sum, mul_sum]
    _ ≤ _ := by
        gcongr
        rw [sum_ite_eq' (range N) 0 (fun _ => (Rc 0 : ℝ))]
        split_ifs <;> simp

/-! ## Theorem 1 -/

/-- **`GoldenDecomp` holds.** -/
theorem goldenDecomp : GoldenSep.GoldenDecomp := by
  set R : ℕ → ℝ := fun n => Theorem1.Xr n - 12 * ((AnDef.Acnt n : ℝ) + (BnDef.Bcnt n : ℝ)) - 12 * GoldenL.Lf n
  refine ⟨R, fun n => by simp only [R]; ring, ?_⟩
  have hR : ∀ n, 2 ≤ n → R n = Rc n := by
    intro n hn
    have e := X_split (n := n) (by omega)
    have l := Lfin_eq_Lf hn
    simp only [R, Theorem1.Xr, ClassT.Xq]
    rw [← l, e]
    push_cast; ring
  have hv : FormulaMixed.Small (fun N => (|R 0| + |R 1|) + ∑ n ∈ range N, (Rc n : ℝ)) :=
    (FormulaMixed.small_const _).add small_Rc
  refine small_of_le (fun N => sum_nonneg fun n _ => abs_nonneg _) (fun N => ?_) hv
  have key : ∀ n, |R n| ≤ (if n = 0 then |R 0| else 0) + (if n = 1 then |R 1| else 0) + (Rc n : ℝ) := by
    intro n
    rcases lt_or_ge n 2 with h | h
    · interval_cases n <;> simp <;> positivity
    · rw [if_neg (by omega), if_neg (by omega), hR n h, abs_of_nonneg (by positivity)]; simp
  calc ∑ n ∈ range N, |R n| ≤ ∑ n ∈ range N, ((if n = 0 then |R 0| else 0) + (if n = 1 then |R 1| else 0) +
        (Rc n : ℝ)) := sum_le_sum fun n _ => key n
    _ = (∑ n ∈ range N, (if n = 0 then |R 0| else 0)) + (∑ n ∈ range N, (if n = 1 then |R 1| else 0)) +
        ∑ n ∈ range N, (Rc n : ℝ) := by rw [sum_add_distrib, sum_add_distrib]
    _ ≤ _ := by
        rw [sum_ite_eq' (range N) 0 (fun _ => |R 0|), sum_ite_eq' (range N) 1 (fun _ => |R 1|)]
        have a0 := abs_nonneg (R 0)
        have a1 := abs_nonneg (R 1)
        split_ifs <;> linarith

/-- **The golden separation**, without hypothesis. -/
theorem goldenSeparation : Theorem1.GoldenSeparation := GoldenSep.goldenSeparation_of_decomp goldenDecomp

/-- **Theorem 1.** The dodecahedron direction count is not a totient formula. -/
theorem dodecahedron_not_inT : ¬ ClassT.InT ClassT.aq := GoldenSep.not_inT_of_decomp goldenDecomp

end DodAngles.GDec
