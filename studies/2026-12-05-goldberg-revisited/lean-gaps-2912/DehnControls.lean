module

public import GoldbergRevisited.DehnHexa2
public import DehnCanon.Dehn4Similar

@[expose] public section

/-!
# Controls for the Dehn invariant theorems

* The Dehn invariant used is not trivial: the regular tetrahedron has a non-zero invariant (DehnCanon library), so
  by `dehnSet_eq_zero_of_isTiling` it has no lattice-periodic tiling of space by congruent copies.
* A half-space certificate with one changed coefficient is rejected by the kernel check.
* The corners of one piece do not pass for another piece's half-space certificate.
* Outside the stated ranges the hypotheses of the theorems fail.
-/

namespace GoldbergRevisited

open DehnCanon.Library (dehnSet IsPoly tetraSet dehnSet_tetra_ne_zero)

/-- **control (the theorem has content)**: the regular tetrahedron, whose Dehn invariant is not zero, has no
lattice-periodic tiling by finitely many classes of congruent copies -/
theorem tetra_no_periodic_tiling (f : Frame) {m : ℕ}
    (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space) (hG : ∀ k x z, G (k, x) z = f.lat x + G (k, 0) z) :
    ¬ IsTiling (tetraSet : Set Space) G :=
  fun ht => dehnSet_tetra_ne_zero (dehnSet_eq_zero_of_isTiling f DehnCanon.Library.isPoly_tetra G hG ht)

/-- **control (changed coefficient)**: the half-space certificate of 6-VI with its first offset raised by one is
rejected -/
theorem control_pcert_offset :
    ({ pp_hvi with fb := (pp_hvi.fb.getD 0 0 + 1) :: pp_hvi.fb.tail } : PCert).check = false := by decide +kernel

/-- **control (changed coefficient)**: the half-space certificate of 6-I with one corner coordinate changed is
rejected -/
theorem control_pcert_corner :
    ({ pp_d6I with rc := (pp_d6I.rc.getD 0 0 + ![0, 0, 1 / 2]) :: pp_d6I.rc.tail } : PCert).check = false := by
  decide +kernel

/-- **control (wrong piece)**: the corners of 6-I are not those of the half-space certificate of 6-III-1 -/
theorem control_sameQ : sameQ d6ICert.corners pp_d6III1.rc = false := by decide +kernel

/-- **control (range)**: the end conditions of 5-IX (`0 ≤ a ≤ 2`) fail at `a = 3`, and those of 5-VIII-1
(`3 h c < W`) fail at the changed width `W = 1` of the representative `h = 1, c = 1/2` -/
theorem control_ranges : ¬ ((3 : ℝ) ≤ 2) ∧ ¬ (3 * ((1 : ℝ) * (1 / 2)) < 1) := by
  constructor <;> norm_num

/-- **control (changed coefficient)**: the translation certificate of the truncated octahedron with one period
vector changed from `(-2, 2, 2)` to `(-2, 2, 3)` is rejected -/
theorem control_cert_period :
    ({ tr6XIICert with basis := ![![-2, 2, 3], ![2, -2, 2], ![2, 2, -2]] } : Cert).check = false := by
  decide +kernel

/-- **control (wrong parent)**: the parallelepiped of 6-II-1 is not the piece of the certificate of 6-V-0's -/
theorem control_parent : sameQ fc6II1.reg.rc tr6V0Cert.corners = false := by decide +kernel

end GoldbergRevisited
