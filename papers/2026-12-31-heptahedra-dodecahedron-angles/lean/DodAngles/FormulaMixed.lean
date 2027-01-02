import Mathlib
import DodAngles.FormulaTerm

/-!
# The formula side of Theorem 1, part 3: mixed differences

For primes `p ≠ p′` and residues `r₁, r₂` modulo `p`, `s₁, s₂` modulo `p′`, the mixed difference of `f` is
`Δ_f(N) = S(r₁,s₁) − S(r₂,s₁) − S(r₁,s₂) + S(r₂,s₂)`, `S(r,s)` the sum of `f(n)` over `n < N` in the class (`mixD`).
`Small u` says `u(N) = o(N²)`.

* `row_periodic_linear`: for `f(n) = e(n) n + e′(n)` with `e, e′` periodic of a period prime to `p`, the difference of
  two rows is `O(N)` (a shift by a multiple of `p′` times the period).
* `quasi_linear`: a quasi-polynomial that is `o(n²)` has the form `e(n) n + e′(n)` (each of its polynomials has degree
  at most 1, as a polynomial of degree at least 2 is not `o(x²)`).
* `term_mixD_p`: one totient term, from `FormulaTerm.term_row_littleO`.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.FormulaMixed

open DodAngles.ClassT DodAngles.TotClass DodAngles.FormulaSide DodAngles.FormulaTerm

/-- `u(N) = o(N²)`. -/
def Small (u : ℕ → ℝ) : Prop := Tendsto (fun N : ℕ => u N / (N : ℝ) ^ 2) atTop (𝓝 0)

lemma Small.add {u v : ℕ → ℝ} (hu : Small u) (hv : Small v) : Small (fun N => u N + v N) := by
  unfold Small at *; simpa [add_div] using hu.add hv

lemma Small.sub {u v : ℕ → ℝ} (hu : Small u) (hv : Small v) : Small (fun N => u N - v N) := by
  unfold Small at *; simpa [sub_div] using hu.sub hv

lemma Small.const_mul {u : ℕ → ℝ} (hu : Small u) (c : ℝ) : Small (fun N => c * u N) := by
  unfold Small at *; simpa [mul_div_assoc] using hu.const_mul c

lemma Small.congr' {u v : ℕ → ℝ} (hu : Small u) (h : ∀ᶠ N in atTop, u N = v N) : Small v := by
  unfold Small at *; exact hu.congr' (h.mono fun N hN => by rw [hN])

lemma small_of_bound (u : ℕ → ℝ) (A B : ℝ) (h : ∀ᶠ N in atTop, |u N| ≤ A * N + B) : Small u := by
  unfold Small
  have h1 : Tendsto (fun n : ℕ => 1 / (n : ℝ)) atTop (𝓝 0) := tendsto_one_div_atTop_nhds_zero_nat
  have hlim : Tendsto (fun N : ℕ => |A| * (1 / (N : ℝ)) + |B| * (1 / (N : ℝ)) ^ 2) atTop (𝓝 0) := by
    simpa using (h1.const_mul |A|).add ((h1.pow 2).const_mul |B|)
  refine squeeze_zero_norm' ?_ hlim
  filter_upwards [h, eventually_ge_atTop 1] with N hN hN1
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN1
  rw [Real.norm_eq_abs, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2),
    div_le_iff₀ (by positivity)]
  have e : (|A| * (1 / (N : ℝ)) + |B| * (1 / (N : ℝ)) ^ 2) * (N : ℝ) ^ 2 = |A| * N + |B| := by
    field_simp
  rw [e]
  have : A * N ≤ |A| * N := mul_le_mul_of_nonneg_right (le_abs_self A) hN0.le
  linarith [le_abs_self B]

lemma small_const (c : ℝ) : Small (fun _ => c) :=
  small_of_bound _ 0 |c| (Eventually.of_forall fun N => by simp)

lemma small_sum {ι : Type*} (s : Finset ι) (u : ι → ℕ → ℝ) (hu : ∀ i ∈ s, Small (u i)) :
    Small (fun N => ∑ i ∈ s, u i N) := by
  unfold Small at *
  have := tendsto_finset_sum s hu
  simpa [sum_div] using this

/-! ### Rows and mixed differences -/

lemma rowSum_add (f g : ℕ → ℝ) (p p' r s N : ℕ) :
    rowSum (fun n => f n + g n) p p' r s N = rowSum f p p' r s N + rowSum g p p' r s N := by
  unfold rowSum; rw [← sum_add_distrib]; exact sum_congr rfl (fun n _ => by split_ifs <;> ring)

lemma rowSum_const_mul (f : ℕ → ℝ) (c : ℝ) (p p' r s N : ℕ) :
    rowSum (fun n => c * f n) p p' r s N = c * rowSum f p p' r s N := by
  unfold rowSum; rw [mul_sum]; exact sum_congr rfl (fun n _ => by split_ifs <;> ring)

lemma rowSum_swap (f : ℕ → ℝ) (p p' r s N : ℕ) : rowSum f p p' r s N = rowSum f p' p s r N := by
  unfold rowSum
  refine sum_congr rfl (fun n _ => ?_)
  by_cases h : n % p = r ∧ n % p' = s
  · rw [if_pos h, if_pos ⟨h.2, h.1⟩]
  · rw [if_neg h, if_neg (fun h' => h ⟨h'.2, h'.1⟩)]

/-- The mixed difference on `{r₁, r₂} × {s₁, s₂}`. -/
noncomputable def mixD (f : ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) : ℝ :=
  (rowSum f p p' r1 s1 N - rowSum f p p' r2 s1 N) - (rowSum f p p' r1 s2 N - rowSum f p p' r2 s2 N)

lemma mixD_add (f g : ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD (fun n => f n + g n) p p' r1 r2 s1 s2 N = mixD f p p' r1 r2 s1 s2 N + mixD g p p' r1 r2 s1 s2 N := by
  simp only [mixD, rowSum_add]; ring

lemma mixD_const_mul (f : ℕ → ℝ) (c : ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD (fun n => c * f n) p p' r1 r2 s1 s2 N = c * mixD f p p' r1 r2 s1 s2 N := by
  simp only [mixD, rowSum_const_mul]; ring

lemma mixD_swap (f : ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD f p p' r1 r2 s1 s2 N = mixD f p' p s1 s2 r1 r2 N := by
  simp only [mixD, rowSum_swap f p p']; ring

lemma mixD_of_rows (f : ℕ → ℝ) (p p' r1 r2 s1 s2 : ℕ)
    (h1 : Small (fun N => rowSum f p p' r1 s1 N - rowSum f p p' r2 s1 N))
    (h2 : Small (fun N => rowSum f p p' r1 s2 N - rowSum f p p' r2 s2 N)) :
    Small (mixD f p p' r1 r2 s1 s2) := h1.sub h2

lemma rowSum_eventually (f g : ℕ → ℝ) (n0 : ℕ) (h : ∀ n, n0 ≤ n → f n = g n) (p p' r s N : ℕ) (hN : n0 ≤ N) :
    rowSum f p p' r s N - rowSum g p p' r s N = rowSum f p p' r s n0 - rowSum g p p' r s n0 := by
  unfold rowSum
  rw [← sum_range_add_sum_Ico _ hN, ← sum_range_add_sum_Ico (fun n => if n % p = r ∧ n % p' = s then g n else 0) hN]
  have : ∑ n ∈ Ico n0 N, (if n % p = r ∧ n % p' = s then f n else 0) =
      ∑ n ∈ Ico n0 N, (if n % p = r ∧ n % p' = s then g n else 0) :=
    sum_congr rfl (fun n hn => by rw [h n (mem_Ico.1 hn).1])
  rw [this]; ring

lemma mixD_congr (f g : ℕ → ℝ) (n0 : ℕ) (h : ∀ n, n0 ≤ n → f n = g n) (p p' r1 r2 s1 s2 : ℕ)
    (hg : Small (mixD g p p' r1 r2 s1 s2)) : Small (mixD f p p' r1 r2 s1 s2) := by
  refine (hg.add (small_const (mixD f p p' r1 r2 s1 s2 n0 - mixD g p p' r1 r2 s1 s2 n0))).congr'
    (eventually_atTop.2 ⟨n0, fun N hN => ?_⟩)
  have e1 := rowSum_eventually f g n0 h p p' r1 s1 N hN
  have e2 := rowSum_eventually f g n0 h p p' r2 s1 N hN
  have e3 := rowSum_eventually f g n0 h p p' r1 s2 N hN
  have e4 := rowSum_eventually f g n0 h p p' r2 s2 N hN
  simp only [mixD]; linarith

/-! ### Periodic-linear functions -/

lemma e_progR {e : ℕ → ℝ} {L : ℕ} (hL : ∀ n, e (n + L) = e n) (u j : ℕ) : e (u + L * j) = e u := by
  induction j with
  | zero => simp
  | succ j ih => rw [show u + L * (j + 1) = u + L * j + L by ring, hL, ih]

lemma periodic_bound (e : ℕ → ℝ) (P0 : ℕ) (hP0 : 0 < P0) (he : ∀ n, e (n + P0) = e n) :
    ∃ E, 0 ≤ E ∧ ∀ n, |e n| ≤ E := by
  refine ⟨∑ i ∈ range P0, |e i|, sum_nonneg (fun _ _ => abs_nonneg _), fun n => ?_⟩
  have h1 : e n = e (n % P0) := by
    conv_lhs => rw [← Nat.mod_add_div n P0]
    exact e_progR he _ _
  rw [h1]
  exact single_le_sum (f := fun i => |e i|) (fun i _ => abs_nonneg (e i)) (mem_range.2 (Nat.mod_lt n hP0))

/-- **Two rows of a periodic-linear function differ by `O(N)`.** -/
theorem row_periodic_linear (e e' : ℕ → ℝ) (P0 : ℕ) (hP0 : 0 < P0) (he : ∀ n, e (n + P0) = e n)
    (he' : ∀ n, e' (n + P0) = e' n) {p p' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p') (hpP : ¬ p ∣ P0)
    (r1 r2 s : ℕ) (hr1 : r1 < p) (hr2 : r2 < p) :
    Small (fun N => rowSum (fun n => e n * n + e' n) p p' r1 s N - rowSum (fun n => e n * n + e' n) p p' r2 s N) := by
  obtain ⟨E, hE0, hE⟩ := periodic_bound e P0 hP0 he
  obtain ⟨E', hE0', hE'⟩ := periodic_bound e' P0 hP0 he'
  have hpM : ¬ p ∣ p' * P0 := fun h =>
    (hp.dvd_mul.1 h).elim (fun h => hpp ((Nat.prime_dvd_prime_iff_eq hp hp').1 h)) hpP
  obtain ⟨ρ, hρp, hρ⟩ := mod_iff_of_coprime hp hpM r1 r2 hr2
  set δ := p' * P0 * ρ with hδdef
  have hδ : (r1 + δ) % p = r2 := (hρ ρ).2 (Nat.mod_eq_of_lt hρp)
  have hz : (r1 : ZMod p) + δ = r2 := by
    have := (ZMod.natCast_eq_natCast_iff' (r1 + δ) r2 p).2 (by rw [hδ, Nat.mod_eq_of_lt hr2])
    push_cast at this; exact this
  have key : ∀ j, (j + δ) % p = r2 ↔ j % p = r1 := by
    intro j
    conv_lhs => rw [← Nat.mod_eq_of_lt hr2]
    conv_rhs => rw [← Nat.mod_eq_of_lt hr1]
    rw [← ZMod.natCast_eq_natCast_iff', ← ZMod.natCast_eq_natCast_iff']
    push_cast
    constructor
    · intro h; linear_combination h - hz
    · intro h; linear_combination h + hz
  have key' : ∀ j, (j + δ) % p' = j % p' := fun j => by
    rw [show j + δ = j + p' * (P0 * ρ) by rw [hδdef]; ring, Nat.add_mul_mod_self_left]
  have hshift : ∀ j, e (j + δ) = e j ∧ e' (j + δ) = e' j := fun j => by
    rw [show j + δ = j + P0 * (p' * ρ) by rw [hδdef]; ring]
    exact ⟨e_progR he _ _, e_progR he' _ _⟩
  refine small_of_bound _ (E * δ + 2 * δ * E) (2 * δ * E') (Eventually.of_forall fun N => ?_)
  have := shift_sum (fun j => j % p = r1 ∧ j % p' = s) (fun j => j % p = r2 ∧ j % p' = s)
    (fun n => e n * n + e' n) δ N (E * N + E') (E * δ) (by positivity) (by positivity)
    (fun j => by simp only [key, key'])
    (fun j hj => by
      have hjN : (j : ℝ) ≤ N := by exact_mod_cast hj.le
      calc |e j * j + e' j| ≤ |e j| * j + |e' j| := by
            refine (abs_add_le _ _).trans ?_; rw [abs_mul, Nat.abs_cast]
        _ ≤ E * N + E' := by
            have := mul_le_mul (hE j) hjN (Nat.cast_nonneg j) hE0
            linarith [hE' j])
    (fun j _ => by
      rw [(hshift j).1, (hshift j).2]
      push_cast
      rw [show e j * (j + δ) + e' j - (e j * j + e' j) = e j * δ by ring, abs_mul, Nat.abs_cast]
      exact mul_le_mul_of_nonneg_right (hE j) (Nat.cast_nonneg _))
  unfold rowSum
  refine this.trans (le_of_eq ?_)
  ring

/-! ### Quasi-polynomials that are `o(n²)` -/

lemma natDegree_le_one_of (R : Polynomial ℝ) (x : ℕ → ℝ) (hx : Tendsto x atTop atTop)
    (h : Tendsto (fun j => R.eval (x j) / (x j) ^ 2) atTop (𝓝 0)) : R.natDegree ≤ 1 := by
  by_contra hd
  rw [not_le] at hd
  have hQ : (Polynomial.X ^ 2 : Polynomial ℝ) ≠ 0 := pow_ne_zero _ Polynomial.X_ne_zero
  have hdegQ : (Polynomial.X ^ 2 : Polynomial ℝ).degree = 2 := by simp
  have hR0 : R ≠ 0 := by rintro rfl; simp at hd
  have hdegR : (2 : WithBot ℕ) ≤ R.degree := by
    rw [Polynomial.degree_eq_natDegree hR0]; exact_mod_cast hd
  rcases hdegR.lt_or_eq with hlt | heq
  · have h1 := (Polynomial.abs_div_tendsto_atTop_atTop_of_degree_gt (P := R) (Q := Polynomial.X ^ 2)
      (by rwa [hdegQ]) hQ).comp hx
    have h2 : Tendsto (fun j => |R.eval (x j) / (x j) ^ 2|) atTop (𝓝 0) := by simpa using h.abs
    simp only [Function.comp_def, Polynomial.eval_pow, Polynomial.eval_X] at h1
    exact not_tendsto_nhds_of_tendsto_atTop h1 0 h2
  · have h1 := (Polynomial.div_tendsto_atTop_leadingCoeff_div_of_degree_eq (P := R) (Q := Polynomial.X ^ 2)
      (by rw [hdegQ, heq])).comp hx
    simp only [Function.comp_def, Polynomial.eval_pow, Polynomial.eval_X, Polynomial.leadingCoeff_X_pow,
      div_one] at h1
    exact hR0 (Polynomial.leadingCoeff_eq_zero.1 (tendsto_nhds_unique h1 h))

/-- **A quasi-polynomial that is `o(n²)` is periodic-linear.** -/
theorem quasi_linear (q : ℕ → ℚ) (hq : QuasiPoly q)
    (hs : Tendsto (fun n : ℕ => (q n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 0)) :
    ∃ P0, 0 < P0 ∧ ∃ e e' : ℕ → ℝ, (∀ n, e (n + P0) = e n) ∧ (∀ n, e' (n + P0) = e' n) ∧
      ∀ n, (q n : ℝ) = e n * n + e' n := by
  obtain ⟨P0, hP0, pp, hpp⟩ := hq
  have hdeg : ∀ i < P0, (pp i).natDegree ≤ 1 := by
    intro i hi
    set R := (pp i).map (Rat.castHom ℝ)
    have hR : R.natDegree = (pp i).natDegree := Polynomial.natDegree_map _
    rw [← hR]
    have hj : Tendsto (fun j : ℕ => i + P0 * j) atTop atTop :=
      tendsto_atTop_atTop.2 (fun b => ⟨b, fun j hj => by nlinarith⟩)
    refine natDegree_le_one_of R (fun j => ((i + P0 * j : ℕ) : ℝ)) (tendsto_natCast_atTop_atTop.comp hj) ?_
    refine (hs.comp hj).congr (fun j => ?_)
    simp only [Function.comp_def]
    congr 1
    rw [hpp, show (i + P0 * j) % P0 = i by rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hi]]
    simp only [R, Polynomial.eval_map]
    rw [show ((i + P0 * j : ℕ) : ℝ) = Rat.castHom ℝ ((i + P0 * j : ℕ) : ℚ) by simp,
      Polynomial.eval₂_at_apply]
    rfl
  refine ⟨P0, hP0, fun n => ((pp (n % P0)).coeff 1 : ℝ), fun n => ((pp (n % P0)).coeff 0 : ℝ),
    fun n => by simp only [Nat.add_mod_right], fun n => by simp only [Nat.add_mod_right], fun n => ?_⟩
  rw [hpp, Polynomial.eq_X_add_C_of_natDegree_le_one (hdeg _ (Nat.mod_lt n hP0))]
  simp

/-! ### Bounds for terms -/

lemma phiRho_le (ρ : ℝ) (hρ : ρ ≤ 1) (m : ℕ) : phiRho ρ m ≤ m := by
  unfold phiRho coprimeUpTo
  calc _ ≤ #(Icc 1 ⌊ρ * m⌋₊) := card_filter_le _ _
    _ = ⌊ρ * m⌋₊ := by simp
    _ ≤ m := Nat.floor_le_of_le (by nlinarith [(Nat.cast_nonneg m : (0 : ℝ) ≤ m)])

lemma totTerm_abs_le (ρ a b : ℚ) (hρ : ρ ≤ 1) (n : ℕ) : |totTerm ρ a b n| ≤ |a| * n + |b| := by
  unfold totTerm
  split_ifs with h
  · obtain ⟨m, hm, hmq⟩ := (natVal_iff _).1 h
    rw [← hmq, Rat.num_natCast, Int.toNat_natCast, abs_of_nonneg (Nat.cast_nonneg _)]
    have h1 : phiRho (ρ : ℝ) m ≤ m := phiRho_le _ (by exact_mod_cast hρ) m
    have h2 : ((phiRho (ρ : ℝ) m : ℕ) : ℚ) ≤ m := by exact_mod_cast h1
    have h3 : a * n + b ≤ |a| * n + |b| := by
      have := mul_le_mul_of_nonneg_right (le_abs_self a) (Nat.cast_nonneg n : (0 : ℚ) ≤ n)
      linarith [le_abs_self b]
    linarith
  · simp only [abs_zero]; positivity

lemma evalL_bound (L : List Term) (hL : ∀ t ∈ L, t.ok) :
    ∃ A B : ℝ, ∀ n, |(evalL L n : ℝ)| ≤ A * n + B := by
  induction L with
  | nil => exact ⟨0, 0, fun n => by simp [evalL]⟩
  | cons t L ih =>
    obtain ⟨A, B, hAB⟩ := ih (fun t' ht' => hL t' (List.mem_cons_of_mem _ ht'))
    obtain ⟨⟨P, hP, he⟩, -, -, hρ1⟩ := hL t List.mem_cons_self
    obtain ⟨E, hE0, hE⟩ := periodic_bound (fun n => (t.e n : ℝ)) P hP (fun n => by simp only [he])
    refine ⟨A + E * |(t.a : ℝ)|, B + E * |(t.b : ℝ)|, fun n => ?_⟩
    have hs : (evalL (t :: L) n : ℝ) = (t.e n : ℝ) * (totTerm t.ρ t.a t.b n : ℝ) + (evalL L n : ℝ) := by
      simp only [evalL, List.map_cons, List.sum_cons, Term.eval]; push_cast; ring
    have ht : |(totTerm t.ρ t.a t.b n : ℝ)| ≤ |(t.a : ℝ)| * n + |(t.b : ℝ)| := by
      have := totTerm_abs_le t.ρ t.a t.b hρ1 n
      exact_mod_cast this
    rw [hs]
    calc _ ≤ |(t.e n : ℝ)| * |(totTerm t.ρ t.a t.b n : ℝ)| + |(evalL L n : ℝ)| := by
          rw [← abs_mul]; exact abs_add_le _ _
      _ ≤ E * (|(t.a : ℝ)| * n + |(t.b : ℝ)|) + (A * n + B) :=
          add_le_add (mul_le_mul (hE n) ht (abs_nonneg _) hE0) (hAB n)
      _ = _ := by ring

/-! ### One term -/

lemma term_period (t : Term) (ht : t.ok) :
    ∃ L, 1 ≤ L ∧ (∀ n, t.e (n + L) = t.e n) ∧ ∃ A : ℕ, (A : ℚ) = t.a * L := by
  obtain ⟨⟨P, hP, he⟩, ha, -, -⟩ := ht
  refine ⟨P * t.a.den, Nat.mul_pos hP t.a.den_pos, fun n => e_prog he n t.a.den, t.a.num.toNat * P, ?_⟩
  have hnum : 0 < t.a.num := Rat.num_pos.2 ha
  have h1 : ((t.a.num.toNat : ℕ) : ℚ) = t.a.num := by exact_mod_cast Int.toNat_of_nonneg hnum.le
  push_cast; rw [h1, ← Rat.mul_den_eq_num t.a]; ring

lemma ndvd_of_lt {p L : ℕ} (hL : 1 ≤ L) (h : L < p) : ¬ p ∣ L := fun hd =>
  absurd (Nat.le_of_dvd (by omega) hd) (by omega)

theorem term_mixD_p (t : Term) (ht : t.ok) {p p' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p')
    (L : ℕ) (hL : 1 ≤ L) (hLe : ∀ n, t.e (n + L) = t.e n) (A : ℕ) (hA : (A : ℚ) = t.a * L)
    (hpL : L < p) (hp'L : L < p') (r1 r2 s1 s2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p) (hs1 : s1 < p') (hs2 : s2 < p')
    (hdiv : ∀ (n m : ℕ), (n % p = r1 ∨ n % p = r2) → (m : ℚ) = t.a * n + t.b → ¬ p ∣ m) :
    Small (mixD (fun n => (t.eval n : ℝ)) p p' r1 r2 s1 s2) :=
  mixD_of_rows _ _ _ _ _ _ _
    (term_row_littleO t ht hp hp' hpp L hL hLe A hA (ndvd_of_lt hL hpL) (ndvd_of_lt hL hp'L) r1 r2 s1 hr1 hr2 hs1 hdiv)
    (term_row_littleO t ht hp hp' hpp L hL hLe A hA (ndvd_of_lt hL hpL) (ndvd_of_lt hL hp'L) r1 r2 s2 hr1 hr2 hs2 hdiv)

theorem term_mixD_p' (t : Term) (ht : t.ok) {p p' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p')
    (L : ℕ) (hL : 1 ≤ L) (hLe : ∀ n, t.e (n + L) = t.e n) (A : ℕ) (hA : (A : ℚ) = t.a * L)
    (hpL : L < p) (hp'L : L < p') (r1 r2 s1 s2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p) (hs1 : s1 < p') (hs2 : s2 < p')
    (hdiv : ∀ (n m : ℕ), (n % p' = s1 ∨ n % p' = s2) → (m : ℚ) = t.a * n + t.b → ¬ p' ∣ m) :
    Small (mixD (fun n => (t.eval n : ℝ)) p p' r1 r2 s1 s2) := by
  have e : mixD (fun n => (t.eval n : ℝ)) p p' r1 r2 s1 s2 = mixD (fun n => (t.eval n : ℝ)) p' p s1 s2 r1 r2 :=
    funext (mixD_swap _ p p' r1 r2 s1 s2)
  rw [e]
  exact term_mixD_p t ht hp' hp hpp.symm L hL hLe A hA hp'L hpL s1 s2 r1 r2 hs1 hs2 hr1 hr2 hdiv

/-- `p` divides no integer value `a n + b` with `n ≡ c (mod p)`. -/
def Avoid (t : Term) (p c : ℕ) : Prop := ∀ n m : ℕ, n % p = c → (m : ℚ) = t.a * n + t.b → ¬ p ∣ m

lemma int_eq (a b : ℚ) (n m : ℕ) (h : (m : ℚ) = a * n + b) :
    (m : ℤ) * a.den * b.den = a.num * b.den * n + b.num * a.den := by
  have h' : (m : ℚ) * a.den * b.den = a.num * b.den * n + b.num * a.den := by
    rw [h, ← Rat.mul_den_eq_num a, ← Rat.mul_den_eq_num b]; ring
  exact_mod_cast h'

lemma natAbs_lt_ndvd {p : ℕ} {z : ℤ} (hz : z ≠ 0) (h : z.natAbs < p) : ¬ (p : ℤ) ∣ z := fun hd => by
  have := Int.natAbs_dvd_natAbs.2 hd
  simp only [Int.natAbs_natCast] at this
  have := Nat.le_of_dvd (Int.natAbs_pos.2 hz) this
  omega

lemma ndvd_at_zero (t : Term) (hb : t.b ≠ 0) {p : ℕ} (hp : p.Prime) (h1 : t.b.num.natAbs < p)
    (h2 : t.a.den < p) (n m : ℕ) (hn : n % p = 0) (hm : (m : ℚ) = t.a * n + t.b) : ¬ p ∣ m := by
  intro hpm
  have e := int_eq t.a t.b n m hm
  have hpn : (p : ℤ) ∣ n := Int.natCast_dvd_natCast.2 (Nat.dvd_of_mod_eq_zero hn)
  have hpm' : (p : ℤ) ∣ m := Int.natCast_dvd_natCast.2 hpm
  have h3 : (p : ℤ) ∣ (m : ℤ) * t.a.den * t.b.den := dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpm' _) _
  rw [e] at h3
  have h4 : (p : ℤ) ∣ t.a.num * t.b.den * n := dvd_mul_of_dvd_right hpn _
  have h5 := (dvd_add_right h4).1 h3
  rcases (Nat.prime_iff_prime_int.1 hp).dvd_or_dvd h5 with h | h
  · exact natAbs_lt_ndvd (Rat.num_ne_zero.2 hb) h1 h
  · have : p ∣ t.a.den := by exact_mod_cast h
    have := Nat.le_of_dvd t.a.den_pos this; omega

lemma ndvd_at_minus_one (t : Term) (ht : t.ok) (hb : t.b = 0) {p : ℕ} (hp : p.Prime) (h1 : t.a.num.natAbs < p)
    (n m : ℕ) (hn : n % p = p - 1) (hm : (m : ℚ) = t.a * n + t.b) : ¬ p ∣ m := by
  intro hpm
  have e := int_eq t.a t.b n m hm
  rw [hb] at e
  simp only [Rat.num_zero, zero_mul, add_zero, Rat.den_zero, Nat.cast_one, mul_one] at e
  have hpm' : (p : ℤ) ∣ m := Int.natCast_dvd_natCast.2 hpm
  have h3 : (p : ℤ) ∣ (m : ℤ) * t.a.den := dvd_mul_of_dvd_left hpm' _
  rw [e] at h3
  rcases (Nat.prime_iff_prime_int.1 hp).dvd_or_dvd h3 with h | h
  · exact natAbs_lt_ndvd (Rat.num_ne_zero.2 ht.2.1.ne') h1 h
  · have : p ∣ n := by exact_mod_cast h
    have := Nat.mod_eq_zero_of_dvd this
    have := hp.two_le; omega

/-! ### All terms and the whole formula -/

theorem terms_mixD (L : List Term) (hL : ∀ t ∈ L, t.ok) :
    ∃ B : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B < p → B < p' → c < p → c' < p' →
      (∀ t ∈ L, Avoid t p c ∧ Avoid t p' c') →
      Small (mixD (fun n => (evalL L n : ℝ)) p p' 0 c (p' - 1) c') := by
  induction L with
  | nil =>
    refine ⟨0, fun p p' c c' _ _ _ _ _ _ _ _ => small_of_bound _ 0 0 (Eventually.of_forall fun N => ?_)⟩
    simp [mixD, rowSum, evalL]
  | cons t L ih =>
    obtain ⟨BL, hBL⟩ := ih (fun t' ht' => hL t' (List.mem_cons_of_mem _ ht'))
    have ht := hL t List.mem_cons_self
    obtain ⟨Lt, hLt1, hLe, A, hA⟩ := term_period t ht
    refine ⟨BL + Lt + t.a.num.natAbs + t.a.den + t.b.num.natAbs,
      fun p p' c c' hp hp' hpp hBp hBp' hc hc' hav => ?_⟩
    have hsplit : mixD (fun n => (evalL (t :: L) n : ℝ)) p p' 0 c (p' - 1) c' =
        fun N => mixD (fun n => (t.eval n : ℝ)) p p' 0 c (p' - 1) c' N +
          mixD (fun n => (evalL L n : ℝ)) p p' 0 c (p' - 1) c' N := by
      funext N
      rw [← mixD_add]
      congr 1
      funext n
      simp only [evalL, List.map_cons, List.sum_cons]; push_cast; ring
    rw [hsplit]
    refine Small.add ?_ (hBL p p' c c' hp hp' hpp (by omega) (by omega) hc hc'
      (fun t' ht' => hav t' (List.mem_cons_of_mem _ ht')))
    have hp2 := hp.two_le
    have hp'2 := hp'.two_le
    by_cases hb : t.b = 0
    · refine term_mixD_p' t ht hp hp' hpp Lt hLt1 hLe A hA (by omega) (by omega) 0 c (p' - 1) c'
        (by omega) hc (by omega) hc' ?_
      rintro n m (hn | hn) hm
      · exact ndvd_at_minus_one t ht hb hp' (by omega) n m hn hm
      · exact (hav t List.mem_cons_self).2 n m hn hm
    · refine term_mixD_p t ht hp hp' hpp Lt hLt1 hLe A hA (by omega) (by omega) 0 c (p' - 1) c'
        (by omega) hc (by omega) hc' ?_
      rintro n m (hn | hn) hm
      · exact ndvd_at_zero t hb hp (by omega) (by omega) n m hn hm
      · exact (hav t List.mem_cons_self).1 n m hn hm

/-- **The formula side of Theorem 1.** If `G = o(n²)` has a representation of the kind of `𝒯`, then for all large
primes `p ≠ p′` and residues `c`, `c′` avoiding the zeros of the terms, the mixed difference of `G` on
`{0, c} × {−1, c′}` is `o(N²)`. -/
theorem formula_side (G : ℕ → ℝ) (hG : Small G) (q : ℕ → ℚ) (hq : QuasiPoly q) (L : List Term)
    (hL : ∀ t ∈ L, t.ok) (hrep : ∀ᶠ n in atTop, G n = q n + evalL L n) :
    ∃ B : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B < p → B < p' → c < p → c' < p' →
      (∀ t ∈ L, Avoid t p c ∧ Avoid t p' c') → Small (mixD G p p' 0 c (p' - 1) c') := by
  obtain ⟨A0, B0, hAB⟩ := evalL_bound L hL
  have hqs : Small (fun n => (q n : ℝ)) :=
    (hG.sub (small_of_bound _ A0 B0 (Eventually.of_forall hAB))).congr' (hrep.mono fun n hn => by rw [hn]; ring)
  obtain ⟨P0, hP0, e, e', he, he', hqe⟩ := quasi_linear q hq hqs
  obtain ⟨BL, hBL⟩ := terms_mixD L hL
  obtain ⟨n0, hn0⟩ := eventually_atTop.1 hrep
  refine ⟨BL + P0, fun p p' c c' hp hp' hpp hBp hBp' hc hc' hav => ?_⟩
  refine mixD_congr G (fun n => (e n * n + e' n) + (evalL L n : ℝ)) n0
    (fun n hn => by rw [hn0 n hn, hqe]) p p' 0 c (p' - 1) c' ?_
  have hsplit : mixD (fun n => (e n * n + e' n) + (evalL L n : ℝ)) p p' 0 c (p' - 1) c' =
      fun N => mixD (fun n => e n * n + e' n) p p' 0 c (p' - 1) c' N +
        mixD (fun n => (evalL L n : ℝ)) p p' 0 c (p' - 1) c' N := funext fun N => mixD_add _ _ _ _ _ _ _ _ N
  rw [hsplit]
  have hpP : ¬ p ∣ P0 := ndvd_of_lt hP0 (by omega)
  exact (mixD_of_rows _ _ _ _ _ _ _
    (row_periodic_linear e e' P0 hP0 he he' hp hp' hpp hpP 0 c (p' - 1) hp.pos hc)
    (row_periodic_linear e e' P0 hP0 he he' hp hp' hpp hpP 0 c c' hp.pos hc)).add
    (hBL p p' c c' hp hp' hpp (by omega) (by omega) hc hc' hav)

end DodAngles.FormulaMixed
