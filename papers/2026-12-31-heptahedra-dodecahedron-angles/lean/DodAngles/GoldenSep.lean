import Mathlib
import DodAngles.BaseA
import DodAngles.BShift
import DodAngles.GoldenL
import DodAngles.BBase

/-!
# `GoldenSeparation` from the decomposition of `X(n)`

The paper's Theorem 4(e) with Theorem 5(b): `X(n) = 12(A(n) + B(n)) + 12 L(n) + R_X(n)` with
`Σ_{n<N} |R_X(n)| = o(N²)` (`GoldenDecomp`). Under it the golden separation holds (`goldenSeparation_of_decomp`):
on `𝒬₁` the four parts have small mixed differences (`A_small_shift`, `B_small_shift`, `L_small_shift`, Lemma 8(a));
on `𝒬₀`, `Δ_A ≥ c₀ N²` (`A_base`), `Δ_B ≥ −o(N²)` (`B_base_lower`), and `L`, `R_X` are small. So Theorem 1 rests on
`GoldenDecomp` alone (`not_inT_of_decomp`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.GoldenSep

open DodAngles.AnDef DodAngles.FormulaMixed DodAngles.Theorem1 DodAngles.GoldenL DodAngles.AShift DodAngles.BShift
  DodAngles.BnDef DodAngles.Lemma8Base DodAngles.BaseA DodAngles.BBase DodAngles.Lemma8Tools

/-- **The decomposition of `X(n)`** (paper, Theorem 4(c)–(e) with Theorem 5). -/
def GoldenDecomp : Prop :=
  ∃ R : ℕ → ℝ, (∀ n, Xr n = 12 * ((Acnt n : ℝ) + (Bcnt n : ℝ)) + 12 * Lf n + R n) ∧
    FormulaMixed.Small (fun N => ∑ n ∈ range N, |R n|)

lemma mixD_X (R : ℕ → ℝ) (hR : ∀ n, Xr n = 12 * ((Acnt n : ℝ) + (Bcnt n : ℝ)) + 12 * Lf n + R n)
    (p p' r1 r2 s1 s2 N : ℕ) :
    mixD Xr p p' r1 r2 s1 s2 N = 12 * mixD (fun n => (Acnt n : ℝ)) p p' r1 r2 s1 s2 N +
      12 * mixD (fun n => (Bcnt n : ℝ)) p p' r1 r2 s1 s2 N + mixD (fun n => 12 * Lf n) p p' r1 r2 s1 s2 N +
      mixD R p p' r1 r2 s1 s2 N := by
  have hf : Xr = fun n => ((12 * (Acnt n : ℝ) + 12 * (Bcnt n : ℝ)) + 12 * Lf n) + R n := by
    funext n; rw [hR n]; ring
  rw [hf, mixD_add, mixD_add, mixD_add, mixD_const_mul, mixD_const_mul]

lemma qside_of (p p' c c' : ℕ) (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p') (h3 : 3 < p) (h3' : 3 < p')
    (hc : c < p) (hc' : c' < p') (hF : FormsAvoid p c) (hF' : FormsAvoid p' c') : QSide p p' c c' :=
  ⟨hp, hp', hpp, h3, h3', hc, hc', avoid_of_forms p c hF, avoid_of_forms p' c' hF'⟩

/-- **The golden separation from the decomposition.** -/
theorem goldenSeparation_of_decomp (hD : GoldenDecomp) : GoldenSeparation := by
  obtain ⟨R, hR, hRs⟩ := hD
  have hRm : ∀ p p' r1 r2 s1 s2, FormulaMixed.Small (mixD R p p' r1 r2 s1 s2) :=
    fun p p' r1 r2 s1 s2 => Lemma8a.lemma8a R hRs p p' r1 r2 s1 s2
  refine ⟨fun P hP1 => ?_, fun P hP1 => ?_⟩
  · obtain ⟨B, hB⟩ := L_small_shift P hP1
    refine ⟨B, fun p p' c c' hp hp' hpp hBp hBp' hP hP' hc hc' hF hFP hF' hFP' => ?_⟩
    have hA := A_small_shift P p p' c c' hP1 hp hp' hpp hP hFP
    have hBB := B_small_shift P p p' c c' hP1 hp hp' hpp hP hFP
    have hL := hB p p' c c' hp hp' hpp hBp hBp' hP hc hc' hFP
    refine ((((hA.const_mul 12).add (hBB.const_mul 12)).add hL).add
      (hRm p p' (P % p) ((c + P) % p) ((p' - 1 + P) % p') ((c' + P) % p'))).congr'
      (Eventually.of_forall fun N => ?_)
    rw [mixD_X R hR]
  · obtain ⟨B, hB⟩ := L_small_base
    refine ⟨B + 3, fun p p' c c' hp hp' hpp hBp hBp' hP hP' hc hc' hF hFP hF' hFP' => ?_⟩
    have hQ := qside_of p p' c c' hp hp' hpp (by omega) (by omega) hc hc' hF hF'
    obtain ⟨c0, hc0, hA⟩ := A_base p p' c c' hQ
    have hBl := B_base_lower p p' c c' hQ (c0 / 4) (by positivity)
    have hL := small_ge _ (hB p p' c c' hp hp' hpp (by omega) (by omega) hc hc' hF hF') c0 hc0
    have hRg := small_ge _ (hRm p p' 0 c (p' - 1) c') c0 hc0
    refine ⟨c0, hc0, ?_⟩
    filter_upwards [hA, hBl, hL, hRg] with N h1 h2 h3 h4
    rw [mixD_X R hR]
    have hN2 : (0 : ℝ) ≤ (N : ℝ) ^ 2 := by positivity
    nlinarith

/-- **Theorem 1 from the decomposition of `X(n)`.** -/
theorem not_inT_of_decomp (hD : GoldenDecomp) : ¬ ClassT.InT ClassT.aq :=
  not_inT (goldenSeparation_of_decomp hD)

end DodAngles.GoldenSep
