import DodAngles.Thm141Core
import DodAngles.Count141

/-! Theorem 14.1, steps 2 and 4 of `THM141-SPEC.md`: a link gives a tuple of `Count141.S0`, and its ray is a function
of the tuple. Pair data are abstract (`Side`, `PairData`); the 108 instances supply them from the certificates. -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

/-- One side of a pair: the entries `x_k(m, P) = e_k m + Tr(μ_k P)` and (L), the inverse with denominator `K0`. -/
structure Side where
  e : Fin 3 → ℤ
  μ : Fin 3 → ZPhi
  K0 : ℤ
  a : Fin 3 → ℤ
  b : Fin 3 → ℤ
  c : Fin 3 → ℤ

namespace Side

def x (S : Side) (k : Fin 3) (m : ℤ) (P : ZPhi) : ℤ := S.e k * m + trace (S.μ k * P)

def esum (S : Side) : ℤ := S.e 0 + S.e 1 + S.e 2

def μsum (S : Side) : ZPhi := S.μ 0 + S.μ 1 + S.μ 2

/-- (L): `K0 m`, `K0 Tr P`, `K0 Tr(φP)` are integer combinations of the three entries. -/
def Inv (S : Side) : Prop := S.K0 ≠ 0 ∧ ∀ (m : ℤ) (P : ZPhi),
  S.K0 * m = S.a 0 * S.x 0 m P + S.a 1 * S.x 1 m P + S.a 2 * S.x 2 m P ∧
  S.K0 * trace P = S.b 0 * S.x 0 m P + S.b 1 * S.x 1 m P + S.b 2 * S.x 2 m P ∧
  S.K0 * trace ((ω : ZPhi) * P) = S.c 0 * S.x 0 m P + S.c 1 * S.x 1 m P + S.c 2 * S.x 2 m P

lemma x_sum (S : Side) (m : ℤ) (P : ZPhi) :
    S.x 0 m P + S.x 1 m P + S.x 2 m P = S.esum * m + trace (S.μsum * P) := by
  simp only [x, esum, μsum, trace_def, re_add, im_add, re_mul, im_mul]; ring

/-- The entries scale by `c` when `m` scales by `c²` and `P` by `c`·(something). -/
lemma x_scale (S : Side) (k : Fin 3) (c c' M : ℤ) (Q : ZPhi) :
    S.x k (c * c * M) (((c * c' : ℤ) : ZPhi) * Q) = c * (S.e k * c * M + c' * trace (S.μ k * Q)) := by
  simp only [x]
  rw [show S.μ k * (((c * c' : ℤ) : ZPhi) * Q) = (((c * c' : ℤ) : ZPhi)) * (S.μ k * Q) by ring, trace_intCast_mul]
  ring

end Side

/-- The data of a carrying pair: the two sides, the recovery of `Q` from `(p₁, p₂) = (Tr(μQ), Tr(ν̄Q))`, the form
`q(p₁, p₂) = δ² N(Q)`, and the size constant. -/
structure PairData where
  X : Side
  Y : Side
  δ : ℤ
  r : Fin 2 → Fin 2 → ℤ
  q11 : ℤ
  q12 : ℤ
  q22 : ℤ
  Cst : ℕ

namespace PairData

def p1 (d : PairData) (Q : ZPhi) : ℤ := trace (d.X.μsum * Q)

def p2 (d : PairData) (Q : ZPhi) : ℤ := trace (star d.Y.μsum * Q)

/-- The certificate facts of a pair. -/
def Cert (d : PairData) : Prop :=
  d.X.Inv ∧ d.Y.Inv ∧ d.δ ≠ 0 ∧ d.q22 ≠ 0 ∧
  (∀ Q : ZPhi, d.δ * Q.re = d.r 0 0 * d.p1 Q + d.r 0 1 * d.p2 Q ∧ d.δ * Q.im = d.r 1 0 * d.p1 Q + d.r 1 1 * d.p2 Q) ∧
  (∀ Q : ZPhi, d.δ ^ 2 * QuadraticAlgebra.norm Q = d.q11 * d.p1 Q ^ 2 + d.q12 * d.p1 Q * d.p2 Q + d.q22 * d.p2 Q ^ 2) ∧
  5 * (|d.X.a 0| + |d.X.a 1| + |d.X.a 2|) ≤ d.Cst ∧
  5 * ((|d.X.μsum.re| + |d.X.μsum.im|) * (|d.X.b 0| + |d.X.b 1| + |d.X.b 2| + |d.X.c 0| + |d.X.c 1| + |d.X.c 2|)) ≤ d.Cst ∧
  5 * ((|(star d.Y.μsum).re| + |(star d.Y.μsum).im|) *
    (|d.X.b 0| + |d.X.b 1| + |d.X.b 2| + |d.X.c 0| + |d.X.c 1| + |d.X.c 2|)) ≤ d.Cst

/-- `Q` from `(p₁, p₂)`. -/
def Qof (d : PairData) (p1 p2 : ℤ) : ZPhi :=
  ⟨(d.r 0 0 * p1 + d.r 0 1 * p2) / d.δ, (d.r 1 0 * p1 + d.r 1 1 * p2) / d.δ⟩

/-- The ray of a triple: entries in absolute value divided by their gcd. -/
def ray (x0 x1 x2 : ℤ) : ℕ × ℕ × ℕ :=
  let g := Nat.gcd x0.natAbs (Nat.gcd x1.natAbs x2.natAbs)
  (x0.natAbs / g, x1.natAbs / g, x2.natAbs / g)

/-- The ray of cone `j` as a function of a tuple `(c, c′, M, p₁, p₂)`. -/
def G (d : PairData) (t : ℤ × ℤ × ℤ × ℤ × ℤ) : ℕ × ℕ × ℕ :=
  let Q := d.Qof t.2.2.2.1 t.2.2.2.2
  ray (t.1 * (d.X.e 0 * t.1 * t.2.2.1 + t.2.1 * trace (d.X.μ 0 * Q)))
    (t.1 * (d.X.e 1 * t.1 * t.2.2.1 + t.2.1 * trace (d.X.μ 1 * Q)))
    (t.1 * (d.X.e 2 * t.1 * t.2.2.1 + t.2.1 * trace (d.X.μ 2 * Q)))

lemma Qof_eq (d : PairData) (hd : d.Cert) (Q : ZPhi) : d.Qof (d.p1 Q) (d.p2 Q) = Q := by
  obtain ⟨-, -, hδ, -, hr, -⟩ := hd
  obtain ⟨h1, h2⟩ := hr Q
  ext
  · simp only [Qof]; rw [← h1, Int.mul_ediv_cancel_left _ hδ]
  · simp only [Qof]; rw [← h2, Int.mul_ediv_cancel_left _ hδ]

end PairData

lemma trace_mk_mul (u v : ℤ) (Q : ZPhi) : trace ((⟨u, v⟩ : ZPhi) * Q) = u * trace Q + v * trace ((ω : ZPhi) * Q) := by
  obtain ⟨a, b⟩ := Q
  simp only [trace_def, re_mul, im_mul, omega_mul_mk]; ring

lemma abs_trace_le (μ Q : ZPhi) (c' B1 B2 : ℤ) (hc' : 0 ≤ c') (h1 : c' * |trace Q| ≤ B1)
    (h2 : c' * |trace ((ω : ZPhi) * Q)| ≤ B2) :
    c' * |trace (μ * Q)| ≤ |μ.re| * B1 + |μ.im| * B2 := by
  obtain ⟨u, v⟩ := μ
  rw [trace_mk_mul]
  calc c' * |u * trace Q + v * trace ((ω : ZPhi) * Q)|
      ≤ c' * (|u| * |trace Q| + |v| * |trace ((ω : ZPhi) * Q)|) := by
        gcongr; rw [← abs_mul, ← abs_mul]; exact abs_add_le _ _
    _ = |u| * (c' * |trace Q|) + |v| * (c' * |trace ((ω : ZPhi) * Q)|) := by ring
    _ ≤ |u| * B1 + |v| * B2 := by gcongr

namespace PairData

/-- The entries of the two partner triples of a class `(A, A′)`. -/
def xs (d : PairData) (A A' : ZPhi) (k : Fin 3) : ℤ := d.X.x k (QuadraticAlgebra.norm A) (star A * A')
def ys (d : PairData) (A A' : ZPhi) (k : Fin 3) : ℤ := d.Y.x k (QuadraticAlgebra.norm A') (star A' * A)

/-- The parameters `(σ, k, σ′, k′)` of step 2. -/
def params (d : PairData) : Finset (ℤ × ℕ × ℤ × ℕ) :=
  ({1, -1} : Finset ℤ) ×ˢ (5 * d.X.K0).natAbs.divisors ×ˢ ({1, -1} : Finset ℤ) ×ˢ (5 * d.Y.K0).natAbs.divisors

/-- All tuples of step 5 for levels `(s, s′)`. -/
def Sall (d : PairData) (s s' : ℕ) : Finset (ℤ × ℤ × ℤ × ℤ × ℤ) :=
  d.params.biUnion fun π => Count141.S0 d.X.esum d.Y.esum (d.δ ^ 2) d.q11 d.q12 d.q22
    (π.1 * π.2.1 * s) (d.δ ^ 2 * (π.2.2.1 * π.2.2.2 * s')) (d.Cst * s)

end PairData

lemma cancel_bound {K c y S k Sa : ℤ} (hK : K ≠ 0) (hc : 0 < c) (hk : k ≤ 5 * |K|) (hSa : 0 ≤ Sa)
    (hS : 0 ≤ S) (h : |K| * c * y ≤ Sa * (S * c * k)) : y ≤ 5 * Sa * S := by
  have hK' : 0 < |K| := abs_pos.mpr hK
  have h2 : Sa * (S * c * k) ≤ |K| * c * (5 * Sa * S) := by
    have : Sa * S * c * k ≤ Sa * S * c * (5 * |K|) := by
      apply mul_le_mul_of_nonneg_left hk; positivity
    nlinarith
  exact le_of_mul_le_mul_left (h.trans h2) (by positivity)

lemma rcont_pos {A : ZPhi} (hA : A ≠ 0) : (0 : ℤ) < (rcont A : ℤ) := by
  have : rcont A ≠ 0 := by
    intro h; apply hA; simp only [rcont, Int.gcd_eq_zero_iff] at h; ext <;> simp [h.1, h.2]
  omega

lemma trace_star_swap (ν Q : ZPhi) : trace (ν * star Q) = trace (star ν * Q) := by
  rw [← trace_star, star_mul, star_star, mul_comm]

lemma gcd3_dvd (x0 x1 x2 : ℤ) : ((Int.gcd x0 (Int.gcd x1 x2) : ℕ) : ℤ) ∣ x0 ∧
    ((Int.gcd x0 (Int.gcd x1 x2) : ℕ) : ℤ) ∣ x1 ∧ ((Int.gcd x0 (Int.gcd x1 x2) : ℕ) : ℤ) ∣ x2 :=
  ⟨Int.gcd_dvd_left _ _, (Int.gcd_dvd_right _ _).trans (Int.gcd_dvd_left x1 x2),
    (Int.gcd_dvd_right _ _).trans (Int.gcd_dvd_right x1 x2)⟩

lemma dvd_gcd3 {g x0 x1 x2 : ℤ} (h0 : g ∣ x0) (h1 : g ∣ x1) (h2 : g ∣ x2) :
    g ∣ ((Int.gcd x0 (Int.gcd x1 x2) : ℕ) : ℤ) :=
  Int.dvd_coe_gcd h0 (Int.dvd_coe_gcd h1 h2)

/-- Content of one side: `gcd = c·k` with `k ∣ 5K₀`, `k ≥ 1`. -/
lemma side_content (S : Side) (hS : S.Inv) (A A' : ZPhi) (hcop : IsCoprime A A') (hA : A ≠ 0)
    (h0 : S.x 0 (QuadraticAlgebra.norm A) (star A * A') ≠ 0) :
    ∃ k : ℤ, 1 ≤ k ∧ k ∣ 5 * S.K0 ∧ ((Int.gcd (S.x 0 (QuadraticAlgebra.norm A) (star A * A'))
      (Int.gcd (S.x 1 (QuadraticAlgebra.norm A) (star A * A')) (S.x 2 (QuadraticAlgebra.norm A) (star A * A'))) : ℕ) : ℤ)
        = (rcont A : ℤ) * k := by
  set x := fun k => S.x k (QuadraticAlgebra.norm A) (star A * A')
  set g : ℤ := ((Int.gcd (x 0) (Int.gcd (x 1) (x 2)) : ℕ) : ℤ)
  obtain ⟨d0, d1, d2⟩ := gcd3_dvd (x 0) (x 1) (x 2)
  have hc := rcont_pos hA
  have hcx : ∀ k, (rcont A : ℤ) ∣ x k := fun k => by
    simp only [x, Side.x]; rw [← mul_assoc]; exact rcont_dvd_entry A A' (S.μ k) (S.e k)
  have hcg : (rcont A : ℤ) ∣ g := dvd_gcd3 (hcx 0) (hcx 1) (hcx 2)
  obtain ⟨hK, hinv⟩ := hS
  obtain ⟨i1, i2, i3⟩ := hinv (QuadraticAlgebra.norm A) (star A * A')
  have comb : ∀ (a0 a1 a2 : ℤ), g ∣ a0 * x 0 + a1 * x 1 + a2 * x 2 := fun a0 a1 a2 =>
    dvd_add (dvd_add (dvd_mul_of_dvd_right d0 _) (dvd_mul_of_dvd_right d1 _)) (dvd_mul_of_dvd_right d2 _)
  have hg5 := content_pair A A' hcop g S.K0 (by rw [i1]; exact comb _ _ _) (by rw [i2]; exact comb _ _ _)
    (by rw [i3]; exact comb _ _ _)
  obtain ⟨k, hk⟩ := hcg
  have hg0 : g ≠ 0 := by
    intro h; apply h0; have d0' : g ∣ x 0 := d0; rw [h] at d0'; exact zero_dvd_iff.mp d0'
  have hk0 : 0 < k := by
    have : 0 ≤ g := Nat.cast_nonneg _
    rcases lt_trichotomy k 0 with h | h | h
    · nlinarith
    · rw [h, mul_zero] at hk; exact absurd hk hg0
    · exact h
  refine ⟨k, hk0, ?_, hk⟩
  rw [hk, mul_comm (5 * S.K0)] at hg5
  exact (mul_dvd_mul_iff_left hc.ne').mp hg5

namespace PairData

/-- **Steps 2 to 4**: a link `(A, A′)` with levels `(s, s′)` gives a tuple of `Sall s s′` whose image under `G` is
its ray in cone `j`. -/
theorem link_mem (d : PairData) (hd : d.Cert) (A A' : ZPhi) (hcop : IsCoprime A A') (hA : A ≠ 0) (hA' : A' ≠ 0)
    (hX : Open3 (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2)) (hY : Open3 (d.ys A A' 0) (d.ys A A' 1) (d.ys A A' 2))
    (s s' : ℕ)
    (hs : (s : ℤ) * ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) =
      |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2|)
    (hs' : (s' : ℤ) * ((Int.gcd (d.ys A A' 0) (Int.gcd (d.ys A A' 1) (d.ys A A' 2)) : ℕ) : ℤ) =
      |d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2|) :
    ∃ t ∈ d.Sall s s', d.G t = ray (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) := by
  have hd0 := hd
  obtain ⟨hXinv, hYinv, hδ, hq22, hr, hqf, hC1, hC2, hC3⟩ := hd
  -- decomposition
  set c : ℤ := (rcont A : ℤ) with hcdef
  set c' : ℤ := (rcont A' : ℤ) with hc'def
  have hc := rcont_pos hA
  have hc' := rcont_pos hA'
  obtain ⟨B, hB⟩ := rcont_dvd A
  obtain ⟨B', hB'⟩ := rcont_dvd A'
  have hB0 : B ≠ 0 := by rintro rfl; rw [mul_zero] at hB; exact hA hB
  have hB0' : B' ≠ 0 := by rintro rfl; rw [mul_zero] at hB'; exact hA' hB'
  set M := QuadraticAlgebra.norm B with hMdef
  set M' := QuadraticAlgebra.norm B' with hM'def
  set Q := star B * B' with hQdef
  have hM0 : M ≠ 0 := fun h => hB0 (norm_eq_zero_iff.mp h)
  have hQ0 : Q ≠ 0 := mul_ne_zero (by simpa using hB0) hB0'
  have hstarc : ∀ z : ℤ, star ((z : ℤ) : ZPhi) = ((z : ℤ) : ZPhi) := fun z => by ext <;> simp
  have hNA : QuadraticAlgebra.norm A = c * c * M := by
    rw [hB, map_mul, QuadraticAlgebra.norm_intCast]; push_cast; ring
  have hNA' : QuadraticAlgebra.norm A' = c' * c' * M' := by
    rw [hB', map_mul, QuadraticAlgebra.norm_intCast]; push_cast; ring
  have hP : star A * A' = ((c * c' : ℤ) : ZPhi) * Q := by
    rw [hB, hB', star_mul', hstarc, hQdef, hcdef, hc'def]; push_cast; ring
  have hR : star A' * A = ((c' * c : ℤ) : ZPhi) * star Q := by
    rw [hB, hB', star_mul', hstarc, hQdef, star_mul, star_star, hcdef, hc'def]; push_cast; ring
  have hNQ : QuadraticAlgebra.norm Q = M * M' := by rw [hQdef, map_mul, QuadraticAlgebra.norm_star]
  have hxk : ∀ k, d.xs A A' k = c * (d.X.e k * c * M + c' * trace (d.X.μ k * Q)) := fun k => by
    simp only [xs]; rw [hNA, hP]; exact Side.x_scale _ _ _ _ _ _
  have hyk : ∀ k, d.ys A A' k = c' * (d.Y.e k * c' * M' + c * trace (d.Y.μ k * star Q)) := fun k => by
    simp only [ys]; rw [hNA', hR]; exact Side.x_scale _ _ _ _ _ _
  set p1 := d.p1 Q with hp1def
  set p2 := d.p2 Q with hp2def
  have hsumX : d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2 = c * (d.X.esum * c * M + c' * p1) := by
    simp only [xs]; rw [Side.x_sum, hNA, hP, show d.X.μsum * (((c * c' : ℤ) : ZPhi) * Q) =
      ((c * c' : ℤ) : ZPhi) * (d.X.μsum * Q) by ring, trace_intCast_mul]; simp only [hp1def, PairData.p1]; ring
  have hsumY : d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2 = c' * (d.Y.esum * c' * M' + c * p2) := by
    simp only [ys]; rw [Side.x_sum, hNA', hR, show d.Y.μsum * (((c' * c : ℤ) : ZPhi) * star Q) =
      ((c' * c : ℤ) : ZPhi) * (d.Y.μsum * star Q) by ring, trace_intCast_mul, trace_star_swap]
    simp only [hp2def, PairData.p2]; ring
  -- contents
  have hx0 : d.xs A A' 0 ≠ 0 := by unfold Open3 at hX; omega
  have hy0 : d.ys A A' 0 ≠ 0 := by unfold Open3 at hY; omega
  obtain ⟨k, hk1, hk5, hgk⟩ := side_content d.X hXinv A A' hcop hA hx0
  obtain ⟨k', hk1', hk5', hgk'⟩ := side_content d.Y hYinv A' A hcop.symm hA' hy0
  have hgX : ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) = c * k := hgk
  have hgY : ((Int.gcd (d.ys A A' 0) (Int.gcd (d.ys A A' 1) (d.ys A A' 2)) : ℕ) : ℤ) = c' * k' := hgk'
  rw [hgX] at hs; rw [hgY] at hs'
  -- signs and relations (1), (2)
  have hsX0 : d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2 ≠ 0 := by unfold Open3 at hX; omega
  have hsY0 : d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2 ≠ 0 := by unfold Open3 at hY; omega
  obtain ⟨σ, hσ, hσeq⟩ : ∃ σ : ℤ, (σ = 1 ∨ σ = -1) ∧ d.X.esum * c * M + c' * p1 = σ * k * s := by
    rcases abs_cases (d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2) with ⟨h, _⟩ | ⟨h, _⟩
    · refine ⟨1, Or.inl rfl, ?_⟩
      have : c * (d.X.esum * c * M + c' * p1) = c * (1 * k * s) := by rw [← hsumX, ← h, ← hs]; ring
      exact mul_left_cancel₀ hc.ne' this
    · refine ⟨-1, Or.inr rfl, ?_⟩
      have : c * (d.X.esum * c * M + c' * p1) = c * (-1 * k * s) := by
        rw [← hsumX]; linear_combination h + hs
      exact mul_left_cancel₀ hc.ne' this
  obtain ⟨σ', hσ', hσeq'⟩ : ∃ σ' : ℤ, (σ' = 1 ∨ σ' = -1) ∧ d.Y.esum * c' * M' + c * p2 = σ' * k' * s' := by
    rcases abs_cases (d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2) with ⟨h, _⟩ | ⟨h, _⟩
    · refine ⟨1, Or.inl rfl, ?_⟩
      have : c' * (d.Y.esum * c' * M' + c * p2) = c' * (1 * k' * s') := by rw [← hsumY, ← h, ← hs']; ring
      exact mul_left_cancel₀ hc'.ne' this
    · refine ⟨-1, Or.inr rfl, ?_⟩
      have : c' * (d.Y.esum * c' * M' + c * p2) = c' * (-1 * k' * s') := by
        rw [← hsumY]; linear_combination h + hs'
      exact mul_left_cancel₀ hc'.ne' this
  -- sizes
  set sX : ℤ := (s : ℤ) * (c * k)
  obtain ⟨b0, b1, b2⟩ := open3_abs_le hX
  have hsX : |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2| = sX := by rw [← hs]
  rw [hsX] at b0 b1 b2
  obtain ⟨hK, hinv⟩ := hXinv
  obtain ⟨i1, i2, i3⟩ := hinv (QuadraticAlgebra.norm A) (star A * A')
  have hkle : k ≤ 5 * |d.X.K0| := by
    have := Int.le_of_dvd (abs_pos.mpr (mul_ne_zero (by norm_num) hK)) ((dvd_abs _ _).mpr hk5)
    rw [abs_mul] at this; norm_num at this; exact this
  have hs0 : (0 : ℤ) ≤ s := Nat.cast_nonneg _
  have sizeM : c * |M| ≤ 5 * (|d.X.a 0| + |d.X.a 1| + |d.X.a 2|) * s := by
    have h := lin_bound (d.X.a 0) (d.X.a 1) (d.X.a 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h; rw [← i1, abs_mul, hNA] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    rw [abs_mul, abs_mul, abs_of_pos hc] at h
    calc |d.X.K0| * c * (c * |M|) = |d.X.K0| * (c * c * |M|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  have sizeT : c' * |trace Q| ≤ 5 * (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) * s := by
    have h := lin_bound (d.X.b 0) (d.X.b 1) (d.X.b 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h; rw [← i2, abs_mul, hP, trace_intCast_mul, abs_mul, abs_mul, abs_of_pos hc,
      abs_of_pos hc'] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    calc |d.X.K0| * c * (c' * |trace Q|) = |d.X.K0| * (c * c' * |trace Q|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  have sizeW : c' * |trace ((ω : ZPhi) * Q)| ≤ 5 * (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) * s := by
    have h := lin_bound (d.X.c 0) (d.X.c 1) (d.X.c 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h
    rw [← i3, abs_mul, hP, show (ω : ZPhi) * (((c * c' : ℤ) : ZPhi) * Q) = ((c * c' : ℤ) : ZPhi) * ((ω : ZPhi) * Q)
      by ring, trace_intCast_mul, abs_mul, abs_mul, abs_of_pos hc, abs_of_pos hc'] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    calc |d.X.K0| * c * (c' * |trace ((ω : ZPhi) * Q)|) = |d.X.K0| * (c * c' * |trace ((ω : ZPhi) * Q)|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  set Sbc : ℤ := |d.X.b 0| + |d.X.b 1| + |d.X.b 2| + |d.X.c 0| + |d.X.c 1| + |d.X.c 2|
  have hSbc : Sbc = (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) + (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) := by
    simp only [Sbc]; ring
  have hSb : 5 * (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) * (s : ℤ) ≤ 5 * Sbc * s := by
    apply mul_le_mul_of_nonneg_right _ hs0
    have : 0 ≤ |d.X.c 0| + |d.X.c 1| + |d.X.c 2| := by positivity
    rw [hSbc]; linarith
  have hSc : 5 * (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) * (s : ℤ) ≤ 5 * Sbc * s := by
    apply mul_le_mul_of_nonneg_right _ hs0
    have : 0 ≤ |d.X.b 0| + |d.X.b 1| + |d.X.b 2| := by positivity
    rw [hSbc]; linarith
  have sizep : ∀ μ : ZPhi, 5 * ((|μ.re| + |μ.im|) * Sbc) ≤ d.Cst → c' * |trace (μ * Q)| ≤ d.Cst * s := by
    intro μ hμ
    have := abs_trace_le μ Q c' _ _ hc'.le (sizeT.trans hSb) (sizeW.trans hSc)
    calc c' * |trace (μ * Q)| ≤ |μ.re| * (5 * Sbc * s) + |μ.im| * (5 * Sbc * s) := this
      _ = (5 * ((|μ.re| + |μ.im|) * Sbc)) * s := by ring
      _ ≤ d.Cst * s := by gcongr
  have sp1 : c' * |p1| ≤ d.Cst * s := sizep _ hC2
  have sp2 : c' * |p2| ≤ d.Cst * s := by
    have := sizep _ hC3; simpa [hp2def, PairData.p2] using this
  have sM : c * |M| ≤ d.Cst * s := sizeM.trans (by gcongr)
  -- the tuple
  have hp12 : p1 ≠ 0 ∨ p2 ≠ 0 := by
    by_contra h; push_neg at h
    apply hQ0; rw [← Qof_eq d hd0 Q, ← hp1def, ← hp2def, h.1, h.2]; ext <;> simp [Qof]
  refine ⟨(c, c', M, p1, p2), ?_, ?_⟩
  · simp only [Sall, Finset.mem_biUnion]
    refine ⟨(σ, k.toNat, σ', k'.toNat), ?_, ?_⟩
    · simp only [params, Finset.mem_product, Finset.mem_insert, Finset.mem_singleton, Nat.mem_divisors]
      refine ⟨hσ, ⟨?_, by simpa using hK⟩, hσ', ⟨?_, by simpa using hYinv.1⟩⟩
      · have : ((k.toNat : ℕ) : ℤ) ∣ 5 * d.X.K0 := by rw [Int.toNat_of_nonneg (by omega)]; exact hk5
        exact Int.natCast_dvd.mp this
      · have : ((k'.toNat : ℕ) : ℤ) ∣ 5 * d.Y.K0 := by rw [Int.toNat_of_nonneg (by omega)]; exact hk5'
        exact Int.natCast_dvd.mp this
    · have hXs : (0 : ℤ) ≤ d.Cst * s := by positivity
      have hMb : |M| ≤ d.Cst * s := le_trans (le_mul_of_one_le_left (abs_nonneg _) (by omega)) sM
      have hcb : c ≤ d.Cst * s := le_trans (le_mul_of_one_le_right hc.le (Int.one_le_abs hM0)) sM
      have hp1b : |p1| ≤ d.Cst * s := le_trans (le_mul_of_one_le_left (abs_nonneg _) (by omega)) sp1
      have hp2b : |p2| ≤ d.Cst * s := le_trans (le_mul_of_one_le_left (abs_nonneg _) (by omega)) sp2
      have hc'b : c' ≤ d.Cst * s := by
        rcases hp12 with h | h
        · exact le_trans (le_mul_of_one_le_right hc'.le (Int.one_le_abs h)) sp1
        · exact le_trans (le_mul_of_one_le_right hc'.le (Int.one_le_abs h)) sp2
      simp only [Count141.S0, Finset.mem_filter, Finset.mem_product, Finset.mem_Icc]
      push_cast
      refine ⟨⟨⟨by omega, hcb⟩, ⟨by omega, hc'b⟩, abs_le.mp hMb, abs_le.mp hp1b, abs_le.mp hp2b⟩, hM0, sM, sp1, sp2,
        hp12, ?_, ?_⟩
      · rw [Int.toNat_of_nonneg (by omega), hσeq]
      · rw [Int.toNat_of_nonneg (by omega)]
        have hq := hqf Q
        rw [← hp1def, ← hp2def, hNQ] at hq
        linear_combination (-(d.δ ^ 2) * M) * hσeq' + (d.Y.esum * c') * hq
  · simp only [G]
    rw [show d.Qof p1 p2 = Q from Qof_eq d hd0 Q, hxk 0, hxk 1, hxk 2]

end PairData

namespace PairData

/-- **Theorem 14.1, one side, with explicit constants.** The rays of cone `j` of the links with levels `(s, s′)` number
at most `|params| · 3τ·|H(C s)|`, `τ` a bound for the divisor counts up to `(5|K₀| + C) s`. -/
theorem card_rays_le (d : PairData) (hd : d.Cert) (s s' : ℕ) (hs1 : 1 ≤ s) (τm : ℕ)
    (hτ : ∀ v : ℤ, v ≠ 0 → |v| ≤ (5 * |d.X.K0| + d.Cst) * s → v.natAbs.divisors.card ≤ τm)
    (T : Finset (ℕ × ℕ × ℕ))
    (hT : ∀ t ∈ T, ∃ A A' : ZPhi, IsCoprime A A' ∧ A ≠ 0 ∧ A' ≠ 0 ∧
      Open3 (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) ∧ Open3 (d.ys A A' 0) (d.ys A A' 1) (d.ys A A' 2) ∧
      (s : ℤ) * ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) =
        |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2| ∧
      (s' : ℤ) * ((Int.gcd (d.ys A A' 0) (Int.gcd (d.ys A A' 1) (d.ys A A' 2)) : ℕ) : ℤ) =
        |d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2| ∧
      ray (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) = t) :
    T.card ≤ d.params.card * (3 * τm * (Count141.H (d.Cst * s)).card) := by
  have hsub : T ⊆ (d.Sall s s').image d.G := by
    intro t ht
    obtain ⟨A, A', hcop, hA, hA', hX, hY, hs, hs', rfl⟩ := hT t ht
    obtain ⟨u, hu, hG⟩ := link_mem d hd A A' hcop hA hA' hX hY s s' hs hs'
    exact Finset.mem_image.mpr ⟨u, hu, hG⟩
  refine (Finset.card_le_card hsub).trans (Finset.card_image_le.trans ?_)
  refine Finset.card_biUnion_le_card_mul _ _ _ fun π hπ => ?_
  obtain ⟨hXinv, -, hδ, hq22, -⟩ := hd
  simp only [params, Finset.mem_product, Finset.mem_insert, Finset.mem_singleton, Nat.mem_divisors] at hπ
  obtain ⟨hσ, ⟨hk, hK⟩, -, -⟩ := hπ
  have hk1 : 1 ≤ π.2.1 := Nat.pos_of_dvd_of_pos hk (Nat.pos_of_ne_zero hK) |> fun h => by
    rcases Nat.eq_zero_or_pos π.2.1 with h0 | h0
    · rw [h0] at hk; exact absurd (Nat.eq_zero_of_zero_dvd hk) hK
    · exact h0
  have hkle : (π.2.1 : ℤ) ≤ 5 * |d.X.K0| := by
    have := Nat.le_of_dvd (Nat.pos_of_ne_zero hK) hk
    have h2 : ((5 * d.X.K0).natAbs : ℤ) = 5 * |d.X.K0| := by rw [Int.natCast_natAbs, abs_mul]; norm_num
    exact_mod_cast (show (π.2.1 : ℤ) ≤ ((5 * d.X.K0).natAbs : ℤ) by exact_mod_cast this).trans h2.le
  have hn : π.1 * (π.2.1 : ℤ) * s ≠ 0 := by
    apply mul_ne_zero (mul_ne_zero (by rcases hσ with h | h <;> simp [h]) (by exact_mod_cast (by omega : π.2.1 ≠ 0)))
    exact_mod_cast (by omega : s ≠ 0)
  apply Count141.card_S0 _ _ _ _ _ _ _ _ _ (pow_ne_zero 2 hδ) hq22 hn τm
  intro v hv hvb
  refine hτ v hv (hvb.trans ?_)
  have habs : |π.1 * (π.2.1 : ℤ) * s| = π.2.1 * s := by
    rcases hσ with h | h <;> simp [h, abs_mul]
  rw [habs]; push_cast
  have : (π.2.1 : ℤ) * s ≤ 5 * |d.X.K0| * s := mul_le_mul_of_nonneg_right hkle (Nat.cast_nonneg _)
  linarith

end PairData

end DodAngles.Cusp
