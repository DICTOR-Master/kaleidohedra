import DodAngles.GeoLB3
import DodAngles.Thm142

/-! Theorem 14.2 for one carrying pair: the links present at the shells `n < N`, counted as in `Thm142.Icount`,
sum to `o(N²)`. -/

namespace DodAngles.Cusp

open HeptaAngles ZPhi QuadraticAlgebra DodAngles

lemma Gz_mul (κ l e1 e2 : ℤ) (mu mu' P : ZPhi) :
    Gz (κ * e1) (l * e2) ((κ : ZPhi) * mu) ((l : ZPhi) * mu') P = κ * l * Gz e1 e2 mu mu' P := by
  have hs : star ((l : ℤ) : ZPhi) = ((l : ℤ) : ZPhi) := by ext <;> simp
  simp only [Gz, star_mul', hs]
  rw [show (κ : ZPhi) * mu * P = (κ : ZPhi) * (mu * P) by ring,
    show (l : ZPhi) * star mu' * P = (l : ZPhi) * (star mu' * P) by ring, trace_intCast_mul, trace_intCast_mul]
  ring

lemma Gz_zero_of_mul {κ l e1 e2 : ℤ} {mu mu' P : ZPhi} (hκ : κ ≠ 0) (hl : l ≠ 0)
    (h : Gz (κ * e1) (l * e2) ((κ : ZPhi) * mu) ((l : ZPhi) * mu') P = 0) : Gz e1 e2 mu mu' P = 0 := by
  rw [Gz_mul] at h
  exact (mul_eq_zero.mp h).resolve_left (mul_ne_zero hκ hl)

theorem small_pair {d d' : PairData} (hd : d.Cert) (hd' : d'.Cert) (hsw : d'.X = d.Y ∧ d'.Y = d.X)
    (hq11 : d.q11 ≠ 0) (hE : d.X.esum ≠ 0 ∨ d.Y.esum ≠ 0)
    {Wj Wi : C3} {Dj Di : ℤ} (G : PairGeo d Wj Wi Dj Di) (G' : PairGeo d' Wi Wj Di Dj)
    (hzl : ∀ x y : ZPhi, Gz d.X.esum d.Y.esum d.X.μsum d.Y.μsum (star (thC Wj (planeV x y)) * thC Wi (planeV x y)) = 0 →
      ¬ (Open3 (TC Wj (planeV x y)).1 (TC Wj (planeV x y)).2.1 (TC Wj (planeV x y)).2.2 ∧
         Open3 (TC Wi (planeV x y)).1 (TC Wi (planeV x y)).2.1 (TC Wi (planeV x y)).2.2))
    {Tj Ti : Tet} (hj : corners Tj = Wj) (hi : corners Ti = Wi) :
    FormulaMixed.Small (fun N => ∑ n ∈ Finset.range N, (Thm142.Icount (lk Tj Ti) n : ℝ)) :=
  Thm142.small_Icount _ (fun _ hε => lk_le_first G hd hj hi hε) (fun _ hε => lk_le_second G' hd' hj hi hε)
    (fun _ hε => lk_relation hd hd' hsw hq11 hE G hzl hj hi hε)

end DodAngles.Cusp
