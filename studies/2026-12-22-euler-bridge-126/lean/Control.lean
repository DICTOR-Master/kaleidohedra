/- Negative control: the same counting step with the dodecahedron type (5,3) left out of the
conclusion. This file is expected to FAIL to compile. -/
import Mathlib.Tactic
import EulerBridge

open EulerBridge in
theorem false_variant (p q V E F : ℕ) (hp : 3 ≤ p) (hq : 3 ≤ q)
    (heuler : (V : ℤ) - E + F = 2) (hf : p * F = 2 * E) (hv : q * V = 2 * E) :
    (p, q, V, E, F) ∈ [(3, 3, 4, 6, 4), (3, 4, 6, 12, 8), (4, 3, 8, 12, 6), (3, 5, 12, 30, 20)] := by
  have k := key p q V E F heuler hf hv
  have h := platonic_types p q V E F hp hq heuler hf hv
  simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at h ⊢
  omega
