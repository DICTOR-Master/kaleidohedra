import Mathlib
import DodAngles.FormulaMixed
import DodAngles.XSmall

/-!
# Theorem 1: the dodecahedron count is not in the class `𝒯`

`not_inT`: if `a(n)` had a formula in `𝒯`, then so would the step differences of `X = F − a` (`ClassT`), and the
formula side (`FormulaMixed.formula_side`) makes the mixed difference of `X(n + P) − X(n)` on `𝒬₀ = {0, c} × {−1, c′}`
`o(N²)`. By the transfer (`transfer`) this is `Δ_X(𝒬₁) − Δ_X(𝒬₀) + o(N²)` with `𝒬₁ = 𝒬₀ + P`.

The golden part of the paper (Lemmas 7 and 8, Theorem 4(e), proved by hand in the paper) enters as one named
hypothesis, `GoldenSeparation`: `Δ_X(𝒬₁) = o(N²)` and `Δ_X(𝒬₀) ≥ c₀ N²`, for all primes `p ≠ p′` larger than
`2P + 5` and than a bound `B₀` depending on `P` and residues `c`, `c′` at which none of the five forms `n, n + 1, n + 2, 2n + 1, 2n + 3` of the presence
rule vanishes modulo `p` at `c`, `c + P`, or modulo `p′` at `c′`, `c′ + P`. Everything else is proved here: the
choice of the primes and residues, the formula side, the transfer, and the size bound `X(n) = o(n²)` (Theorem 3,
`DodAngles.X_pow`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.Theorem1

open DodAngles.ClassT DodAngles.FormulaTerm DodAngles.FormulaMixed

/-- `X(n)` as a real sequence. -/
noncomputable def Xr (n : ℕ) : ℝ := (Xq n : ℝ)

/-- None of the five forms of the presence rule vanishes modulo `p` at `c`. -/
def FormsAvoid (p c : ℕ) : Prop :=
  ¬ p ∣ c ∧ ¬ p ∣ c + 1 ∧ ¬ p ∣ c + 2 ∧ ¬ p ∣ 2 * c + 1 ∧ ¬ p ∣ 2 * c + 3

/-- **The golden part of Theorem 1** (paper, Lemmas 7 and 8 with Theorem 4(e); proved by hand). -/
structure GoldenSeparation : Prop where
  shifted : ∀ P : ℕ, 1 ≤ P → ∃ B0 : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B0 < p → B0 < p' →
    2 * P + 5 < p → 2 * P + 5 < p' →
    c < p → c' < p' → FormsAvoid p c → FormsAvoid p (c + P) → FormsAvoid p' c' → FormsAvoid p' (c' + P) →
    FormulaMixed.Small (mixD Xr p p' (P % p) ((c + P) % p) ((p' - 1 + P) % p') ((c' + P) % p'))
  base : ∀ P : ℕ, 1 ≤ P → ∃ B0 : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B0 < p → B0 < p' →
    2 * P + 5 < p → 2 * P + 5 < p' →
    c < p → c' < p' → FormsAvoid p c → FormsAvoid p (c + P) → FormsAvoid p' c' → FormsAvoid p' (c' + P) →
    ∃ c0 : ℝ, 0 < c0 ∧ ∀ᶠ N : ℕ in atTop, c0 * (N : ℝ) ^ 2 ≤ mixD Xr p p' 0 c (p' - 1) c' N

/-! ### Size -/

lemma _root_.DodAngles.FormulaMixed.Small.of_abs_le {u v : ℕ → ℝ} (hv : FormulaMixed.Small v) (h : ∀ N, |u N| ≤ |v N|) : FormulaMixed.Small u := by
  unfold FormulaMixed.Small at *
  refine squeeze_zero_norm' (Eventually.of_forall fun N => ?_) (by simpa using hv.abs)
  rw [Real.norm_eq_abs, abs_div, abs_div]
  exact div_le_div_of_nonneg_right (h N) (abs_nonneg _)

lemma _root_.DodAngles.FormulaMixed.Small.shift {u : ℕ → ℝ} (hu : FormulaMixed.Small u) (k : ℕ) : FormulaMixed.Small (fun N => u (N + k)) := by
  unfold FormulaMixed.Small at *
  have h1 := hu.comp (tendsto_add_atTop_nat k)
  have h2 : Tendsto (fun N : ℕ => (1 + (k : ℝ) * (1 / (N : ℝ))) ^ 2) atTop (𝓝 1) := by
    have := ((tendsto_one_div_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul (k : ℝ)).const_add 1
    simpa using this.pow 2
  have h3 : Tendsto (fun N : ℕ => u (N + k) / ((N : ℝ) + k) ^ 2 * (1 + (k : ℝ) * (1 / (N : ℝ))) ^ 2) atTop
      (𝓝 0) := by
    have := h1.mul h2
    simp only [Function.comp_def, zero_mul] at this
    push_cast at this
    exact this
  refine h3.congr' (eventually_atTop.2 ⟨1, fun N hN => ?_⟩)
  have hN : (0 : ℝ) < N := by exact_mod_cast hN
  have hNk : (0 : ℝ) < N + k := by positivity
  field_simp

lemma X_small : FormulaMixed.Small Xr := by
  obtain ⟨C, hC⟩ := DodAngles.X_pow (ε := 1 / 4) (by norm_num)
  have hlim : Tendsto (fun n : ℕ => |C| * (n : ℝ) ^ (-(1 / 4 : ℝ))) atTop (𝓝 0) := by
    simpa using ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 4)).comp
      tendsto_natCast_atTop_atTop).const_mul |C|
  unfold FormulaMixed.Small
  refine squeeze_zero_norm' (eventually_atTop.2 ⟨1, fun n hn => ?_⟩) hlim
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  have hX := hC n hn
  have hX0 : (0 : ℝ) ≤ (X n : ℝ) := Nat.cast_nonneg _
  have hsplit : (n : ℝ) ^ (3 / 2 + 1 / 4 : ℝ) = (n : ℝ) ^ 2 * (n : ℝ) ^ (-(1 / 4 : ℝ)) := by
    rw [show (3 / 2 + 1 / 4 : ℝ) = 2 + (-(1 / 4)) by norm_num, Real.rpow_add hn0, Real.rpow_two]
  rw [hsplit] at hX
  simp only [Xr, Xq]
  push_cast
  rw [Real.norm_eq_abs, abs_div, abs_of_nonneg hX0, abs_of_pos (by positivity : (0 : ℝ) < (n : ℝ) ^ 2),
    div_le_iff₀ (by positivity)]
  have hr : 0 ≤ (n : ℝ) ^ (-(1 / 4 : ℝ)) := Real.rpow_nonneg hn0.le _
  nlinarith [le_abs_self C, mul_le_mul_of_nonneg_right (le_abs_self C) (mul_nonneg (sq_nonneg (n : ℝ)) hr)]

/-! ### The transfer -/

lemma shift_cond (p P n r : ℕ) (hr : r < p) : (n + P) % p = (r + P) % p ↔ n % p = r := by
  constructor
  · intro h
    have := Nat.ModEq.add_right_cancel' P h
    unfold Nat.ModEq at this; rwa [Nat.mod_eq_of_lt hr] at this
  · intro h
    have : n ≡ r [MOD p] := by unfold Nat.ModEq; rw [h, Nat.mod_eq_of_lt hr]
    exact this.add_right P

lemma rowSum_shift (f : ℕ → ℝ) (P p p' r s N : ℕ) (hr : r < p) (hs : s < p') :
    rowSum (fun n => f (n + P)) p p' r s N = rowSum f p p' ((r + P) % p) ((s + P) % p') N +
      (∑ k ∈ range P, (if (N + k) % p = (r + P) % p ∧ (N + k) % p' = (s + P) % p' then f (N + k) else 0) -
        ∑ m ∈ range P, (if m % p = (r + P) % p ∧ m % p' = (s + P) % p' then f m else 0)) := by
  set g : ℕ → ℝ := fun m => if m % p = (r + P) % p ∧ m % p' = (s + P) % p' then f m else 0 with hg
  have h0 : rowSum (fun n => f (n + P)) p p' r s N = ∑ n ∈ range N, g (P + n) := by
    unfold rowSum
    refine sum_congr rfl (fun n _ => ?_)
    simp only [hg, add_comm P n, shift_cond p P n r hr, shift_cond p' P n s hs]
  have h1 := sum_range_add g P N
  have h2 := sum_range_add g N P
  rw [add_comm P N] at h1
  rw [h0]
  show _ = ∑ n ∈ range N, g n + (∑ k ∈ range P, g (N + k) - ∑ m ∈ range P, g m)
  linarith

lemma small_rowSum_shift (f : ℕ → ℝ) (hf : FormulaMixed.Small f) (P p p' r s : ℕ) (hr : r < p) (hs : s < p') :
    FormulaMixed.Small (fun N => rowSum (fun n => f (n + P)) p p' r s N - rowSum f p p' ((r + P) % p) ((s + P) % p') N) := by
  have hb : FormulaMixed.Small (fun N => ∑ k ∈ range P,
      (if (N + k) % p = (r + P) % p ∧ (N + k) % p' = (s + P) % p' then f (N + k) else 0)) :=
    FormulaMixed.small_sum _ _ (fun k _ => (hf.shift k).of_abs_le (fun N => by split_ifs <;> simp))
  refine (hb.sub (small_const (∑ m ∈ range P,
      (if m % p = (r + P) % p ∧ m % p' = (s + P) % p' then f m else 0)))).congr' (Eventually.of_forall fun N => ?_)
  rw [rowSum_shift f P p p' r s N hr hs]; ring

/-- **The transfer.** -/
theorem transfer (f : ℕ → ℝ) (hf : FormulaMixed.Small f) (P p p' r1 r2 s1 s2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p)
    (hs1 : s1 < p') (hs2 : s2 < p') :
    FormulaMixed.Small (fun N => mixD (fun n => f (n + P) - f n) p p' r1 r2 s1 s2 N -
      (mixD f p p' ((r1 + P) % p) ((r2 + P) % p) ((s1 + P) % p') ((s2 + P) % p') N - mixD f p p' r1 r2 s1 s2 N)) := by
  have hsub : ∀ N, mixD (fun n => f (n + P) - f n) p p' r1 r2 s1 s2 N =
      mixD (fun n => f (n + P)) p p' r1 r2 s1 s2 N - mixD f p p' r1 r2 s1 s2 N := fun N => by
    have := mixD_add (fun n => f (n + P)) (fun n => -1 * f n) p p' r1 r2 s1 s2 N
    rw [mixD_const_mul] at this
    rw [show (fun n => f (n + P) - f n) = (fun n => f (n + P) + -1 * f n) by funext n; ring, this]; ring
  have a1 := small_rowSum_shift f hf P p p' r1 s1 hr1 hs1
  have a2 := small_rowSum_shift f hf P p p' r2 s1 hr2 hs1
  have a3 := small_rowSum_shift f hf P p p' r1 s2 hr1 hs2
  have a4 := small_rowSum_shift f hf P p p' r2 s2 hr2 hs2
  refine (((a1.sub a2).sub (a3.sub a4))).congr' (Eventually.of_forall fun N => ?_)
  rw [hsub N]
  simp only [mixD]; ring

/-! ### The choice of the residues -/

lemma lin_bad (p : ℕ) (hp : p.Prime) (u v : ℕ) (hu : ¬ p ∣ u) :
    ((range p).filter (fun c => p ∣ u * c + v)).card ≤ 1 := by
  rw [card_le_one]
  intro c1 h1 c2 h2
  simp only [mem_filter, mem_range] at h1 h2
  have hd : (p : ℤ) ∣ (u : ℤ) * ((c1 : ℤ) - c2) := by
    have := dvd_sub (Int.natCast_dvd_natCast.2 h1.2) (Int.natCast_dvd_natCast.2 h2.2)
    push_cast at this; convert this using 1; ring
  rcases (Nat.prime_iff_prime_int.1 hp).dvd_or_dvd hd with h | h
  · exact absurd (Int.natCast_dvd_natCast.1 h) hu
  · have := Nat.modEq_iff_dvd.2 h
    unfold Nat.ModEq at this
    rw [Nat.mod_eq_of_lt h1.1, Nat.mod_eq_of_lt h2.1] at this
    exact this.symm

lemma lin_bad_list (p : ℕ) (hp : p.Prime) (l : List (ℕ × ℕ)) (hl : ∀ x ∈ l, ¬ p ∣ x.1) :
    ∃ T : Finset ℕ, T.card ≤ l.length ∧ ∀ c < p, (∃ x ∈ l, p ∣ x.1 * c + x.2) → c ∈ T := by
  induction l with
  | nil => exact ⟨∅, by simp, fun c _ ⟨x, hx, _⟩ => by simp at hx⟩
  | cons y l ih =>
    obtain ⟨T, hT, hTc⟩ := ih (fun x hx => hl x (List.mem_cons_of_mem _ hx))
    refine ⟨T ∪ (range p).filter (fun c => p ∣ y.1 * c + y.2), ?_, fun c hc ⟨x, hx, hd⟩ => ?_⟩
    · calc _ ≤ T.card + _ := card_union_le _ _
        _ ≤ l.length + 1 := add_le_add hT (lin_bad p hp y.1 y.2 (hl y List.mem_cons_self))
        _ = _ := by simp
    · rcases List.mem_cons.1 hx with rfl | hx
      · exact mem_union_right _ (mem_filter.2 ⟨mem_range.2 hc, hd⟩)
      · exact mem_union_left _ (hTc c hc ⟨x, hx, hd⟩)

open Classical in
lemma term_bad (t : Term) (ht : t.ok) {p : ℕ} (hp : p.Prime) (h1 : t.a.num.natAbs < p) (h2 : t.b.den < p) :
    ((range p).filter (fun c => ¬ Avoid t p c)).card ≤ 1 := by
  classical
  rw [card_le_one]
  intro c1 hc1 c2 hc2
  simp only [mem_filter, mem_range, Avoid, not_forall, not_not] at hc1 hc2
  obtain ⟨hc1p, n1, m1, hn1, hm1, hd1⟩ := hc1
  obtain ⟨hc2p, n2, m2, hn2, hm2, hd2⟩ := hc2
  have e1 := int_eq t.a t.b n1 m1 hm1
  have e2 := int_eq t.a t.b n2 m2 hm2
  have hd : (p : ℤ) ∣ t.a.num * t.b.den * ((n1 : ℤ) - n2) := by
    have h1' : (p : ℤ) ∣ (m1 : ℤ) * t.a.den * t.b.den :=
      dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.2 hd1) _) _
    have h2' : (p : ℤ) ∣ (m2 : ℤ) * t.a.den * t.b.den :=
      dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.2 hd2) _) _
    have := dvd_sub h1' h2'
    rw [e1, e2] at this; convert this using 1; ring
  have hpz := Nat.prime_iff_prime_int.1 hp
  rcases hpz.dvd_or_dvd hd with h | h
  · rcases hpz.dvd_or_dvd h with h | h
    · exact absurd h (natAbs_lt_ndvd (Rat.num_ne_zero.2 ht.2.1.ne') h1)
    · have : p ∣ t.b.den := by exact_mod_cast h
      have := Nat.le_of_dvd t.b.den_pos this; omega
  · have := Nat.modEq_iff_dvd.2 h
    unfold Nat.ModEq at this
    omega

open Classical in
lemma terms_bad (L : List Term) (hL : ∀ t ∈ L, t.ok) {p : ℕ} (hp : p.Prime)
    (hb : ∀ t ∈ L, t.a.num.natAbs < p ∧ t.b.den < p) :
    ∃ T : Finset ℕ, T.card ≤ L.length ∧ ∀ c < p, (¬ ∀ t ∈ L, Avoid t p c) → c ∈ T := by
  classical
  induction L with
  | nil => exact ⟨∅, by simp, fun c _ h => absurd (fun t ht => by simp at ht) h⟩
  | cons y L ih =>
    obtain ⟨T, hT, hTc⟩ := ih (fun t ht => hL t (List.mem_cons_of_mem _ ht))
      (fun t ht => hb t (List.mem_cons_of_mem _ ht))
    have hy := hb y List.mem_cons_self
    refine ⟨T ∪ (range p).filter (fun c => ¬ Avoid y p c), ?_, fun c hc h => ?_⟩
    · calc _ ≤ T.card + _ := card_union_le _ _
        _ ≤ L.length + 1 := add_le_add hT (term_bad y (hL y List.mem_cons_self) hp hy.1 hy.2)
        _ = _ := by simp
    · by_cases hy' : Avoid y p c
      · refine mem_union_left _ (hTc c hc (fun hall => h (fun t ht => ?_)))
        rcases List.mem_cons.1 ht with rfl | ht
        · exact hy'
        · exact hall t ht
      · exact mem_union_right _ (mem_filter.2 ⟨mem_range.2 hc, hy'⟩)

open Classical in
lemma exists_good (p P : ℕ) (hp : p.Prime) (L : List Term) (hL : ∀ t ∈ L, t.ok) (hbig : 10 + L.length < p)
    (hp2 : 2 < p) (hb : ∀ t ∈ L, t.a.num.natAbs < p ∧ t.b.den < p) :
    ∃ c < p, FormsAvoid p c ∧ FormsAvoid p (c + P) ∧ ∀ t ∈ L, Avoid t p c := by
  classical
  set l : List (ℕ × ℕ) := [(1, 0), (1, 1), (1, 2), (2, 1), (2, 3), (1, P), (1, P + 1), (1, P + 2),
    (2, 2 * P + 1), (2, 2 * P + 3)] with hl
  have hu : ∀ x ∈ l, ¬ p ∣ x.1 := by
    intro x hx
    have : x.1 = 1 ∨ x.1 = 2 := by simp only [hl, List.mem_cons, List.not_mem_nil] at hx; rcases hx with
      rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | h <;> simp_all
    rcases this with h | h <;> rw [h] <;> intro hd <;> have := Nat.le_of_dvd (by norm_num) hd <;> omega
  obtain ⟨T1, hT1, hT1c⟩ := lin_bad_list p hp l hu
  obtain ⟨T2, hT2, hT2c⟩ := terms_bad L hL hp hb
  have hcard : (T1 ∪ T2).card < (range p).card := by
    have := card_union_le T1 T2
    have : l.length = 10 := by simp [hl]
    simp only [card_range]; omega
  obtain ⟨c, hc, hcT⟩ := exists_mem_notMem_of_card_lt_card hcard
  rw [mem_range] at hc
  have hF : ∀ x ∈ l, ¬ p ∣ x.1 * c + x.2 := fun x hx hd =>
    hcT (mem_union_left _ (hT1c c hc ⟨x, hx, hd⟩))
  have hm : ∀ u v, (u, v) ∈ l → ∀ w, w = u * c + v → ¬ p ∣ w := fun u v h w hw => by
    rw [hw]; exact hF (u, v) h
  refine ⟨c, hc, ⟨?_, ?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_, ?_⟩,
    by_contra fun h => hcT (mem_union_right _ (hT2c c hc h))⟩
  · exact hm 1 0 (by simp [hl]) _ (by ring)
  · exact hm 1 1 (by simp [hl]) _ (by ring)
  · exact hm 1 2 (by simp [hl]) _ (by ring)
  · exact hm 2 1 (by simp [hl]) _ (by ring)
  · exact hm 2 3 (by simp [hl]) _ (by ring)
  · exact hm 1 P (by simp [hl]) _ (by ring)
  · exact hm 1 (P + 1) (by simp [hl]) _ (by ring)
  · exact hm 1 (P + 2) (by simp [hl]) _ (by ring)
  · exact hm 2 (2 * P + 1) (by simp [hl]) _ (by ring)
  · exact hm 2 (2 * P + 3) (by simp [hl]) _ (by ring)

lemma terms_size (L : List Term) : ∃ B : ℕ, ∀ t ∈ L, t.a.num.natAbs + t.b.den ≤ B := by
  induction L with
  | nil => exact ⟨0, fun t ht => by simp at ht⟩
  | cons y L ih =>
    obtain ⟨B, hB⟩ := ih
    refine ⟨B + y.a.num.natAbs + y.b.den, fun t ht => ?_⟩
    rcases List.mem_cons.1 ht with rfl | ht
    · omega
    · have := hB t ht; omega

/-! ### Theorem 1 -/

/-- **Theorem 1.** Under the golden separation (paper, Lemmas 7 and 8), the dodecahedron count `a(n)` is not in the
class `𝒯`. -/
theorem not_inT (hG : GoldenSeparation) : ¬ InT aq := by
  rintro ⟨P, hP, ha⟩
  obtain ⟨q, hq, L, hL, hrep⟩ := X_hasStep_of_a ha
  set P2 := 2 * P with hP2
  have hG' : FormulaMixed.Small (fun n => Xr (n + P2) - Xr n) := (X_small.shift P2).sub X_small
  obtain ⟨B, hB⟩ := formula_side (fun n => Xr (n + P2) - Xr n) hG' q hq L hL
    (hrep.mono fun n hn => by simp only [Xr]; exact_mod_cast hn)
  obtain ⟨Bt, hBt⟩ := terms_size L
  have hP1 : 1 ≤ P2 := by omega
  obtain ⟨B1, hB1⟩ := hG.shifted P2 hP1
  obtain ⟨B2, hB2⟩ := hG.base P2 hP1
  set M := B + 2 * P2 + 5 + L.length + 10 + Bt + B1 + B2 with hM
  obtain ⟨p, hMp, hp⟩ := Nat.exists_infinite_primes (M + 1)
  obtain ⟨p', hpp', hp'⟩ := Nat.exists_infinite_primes (p + 1)
  have hne : p ≠ p' := by omega
  have hsz : ∀ p0, M < p0 → ∀ t ∈ L, t.a.num.natAbs < p0 ∧ t.b.den < p0 := fun p0 h t ht => by
    have := hBt t ht; constructor <;> omega
  obtain ⟨c, hc, hcF, hcF2, hcT⟩ := exists_good p P2 hp L hL (by omega) (by omega) (hsz p (by omega))
  obtain ⟨c', hc', hc'F, hc'F2, hc'T⟩ := exists_good p' P2 hp' L hL (by omega) (by omega) (hsz p' (by omega))
  have h1 := hB p p' c c' hp hp' hne (by omega) (by omega) hc hc' (fun t ht => ⟨hcT t ht, hc'T t ht⟩)
  have h2 := transfer Xr X_small P2 p p' 0 c (p' - 1) c' hp.pos hc (by have := hp'.two_le; omega) hc'
  simp only [zero_add] at h2
  have h3 := hB1 p p' c c' hp hp' hne (by omega) (by omega) (by omega) (by omega) hc hc' hcF hcF2 hc'F hc'F2
  have h4 : FormulaMixed.Small (mixD Xr p p' 0 c (p' - 1) c') :=
    ((h3.sub h1).add h2).congr' (Eventually.of_forall fun N => by ring)
  obtain ⟨c0, hc0, hlow⟩ := hB2 p p' c c' hp hp' hne (by omega) (by omega) (by omega) (by omega) hc hc' hcF hcF2 hc'F hc'F2
  have hle : ∀ᶠ N in atTop, c0 ≤ mixD Xr p p' 0 c (p' - 1) c' N / (N : ℝ) ^ 2 :=
    (hlow.and (eventually_ge_atTop 1)).mono fun N ⟨h, hN⟩ => by
      have : (0 : ℝ) < (N : ℝ) ^ 2 := by have : (1 : ℝ) ≤ N := by exact_mod_cast hN
                                         positivity
      rw [le_div_iff₀ this]; exact h
  have := ge_of_tendsto h4 hle
  linarith

end DodAngles.Theorem1
