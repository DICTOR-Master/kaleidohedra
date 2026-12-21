/-
Euler bridge for the five Platonic types.

Euler's formula and the face-lattice tools used here are not ours:
* `EulersGem` (Michal Wallace / tangentproofs, Apache-2.0): the main Euler–Poincaré proof,
  face finiteness (`facesOfDim_finite_of_isPolytope`), "every edge has exactly two vertices"
  (`ncard_vertices_of_edge`), and the `Set.ncard` double-counting lemma
  (`Platonic.ncard_mul_eq_ncard_mul`). Wallace's own `schlafli_pair_mem_of_regular_polytope`
  already proves this classification under an extra halfspace-presentation hypothesis.
* `EulerPolyhedron` (Kim Morrison, Apache-2.0): the final layers that remove the halfspace
  hypothesis, giving `euler_polyhedron` for every polytope with `affDim p = 3`.
The counting step (`key`, `platonic_types`, `no_four_four`) is copied from our
PlatonicTypes file (#126). Classical (Euclid XIII; Euler, Schläfli). With Claude (Anthropic).
-/
import EulerPolyhedron
import EulersGem.PlatonicOfEuler
import EdgeTwoFaces
import Mathlib.Tactic

namespace EulerBridge

/-! ## The counting step (copied from PlatonicTypes, #126) -/

/-- The key identity: `E (2p + 2q - pq) = 2pq`. -/
theorem key (p q V E F : ℕ) (heuler : (V : ℤ) - E + F = 2) (hf : p * F = 2 * E) (hv : q * V = 2 * E) :
    (E : ℤ) * (2 * p + 2 * q - p * q) = 2 * p * q := by
  have hf' : (p : ℤ) * F = 2 * E := by exact_mod_cast hf
  have hv' : (q : ℤ) * V = 2 * E := by exact_mod_cast hv
  linear_combination (↑p * ↑q : ℤ) * heuler - (↑p : ℤ) * hv' - (↑q : ℤ) * hf'

/-- The five Platonic types, `(p, q, V, E, F)`: tetrahedron, octahedron, cube, icosahedron,
dodecahedron. -/
theorem platonic_types (p q V E F : ℕ) (hp : 3 ≤ p) (hq : 3 ≤ q)
    (heuler : (V : ℤ) - E + F = 2) (hf : p * F = 2 * E) (hv : q * V = 2 * E) :
    (p, q, V, E, F) ∈ [(3, 3, 4, 6, 4), (3, 4, 6, 12, 8), (4, 3, 8, 12, 6), (3, 5, 12, 30, 20), (5, 3, 20, 30, 12)] := by
  have k := key p q V E F heuler hf hv
  have hpos : 0 < 2 * (p : ℤ) + 2 * q - p * q := by
    by_contra h
    push_neg at h
    have : (E : ℤ) * (2 * p + 2 * q - p * q) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by positivity) h
    have : (0 : ℤ) < 2 * p * q := by positivity
    linarith
  have hp' : (3 : ℤ) ≤ p := by exact_mod_cast hp
  have hq' : (3 : ℤ) ≤ q := by exact_mod_cast hq
  have hp5 : p ≤ 5 := by
    by_contra h
    push_neg at h
    have h6 : (6 : ℤ) ≤ p := by exact_mod_cast h
    nlinarith [mul_nonneg (sub_nonneg.mpr h6) (sub_nonneg.mpr hq')]
  have hq5 : q ≤ 5 := by
    by_contra h
    push_neg at h
    have h6 : (6 : ℤ) ≤ q := by exact_mod_cast h
    nlinarith [mul_nonneg (sub_nonneg.mpr h6) (sub_nonneg.mpr hp')]
  interval_cases p <;> interval_cases q <;> (try norm_num at k) <;> (try norm_num) <;> omega

/-- Control: the type of the square tiling of the plane, `(4, 4)`, has no solution. -/
theorem no_four_four (V E F : ℕ) (heuler : (V : ℤ) - E + F = 2) (hf : 4 * F = 2 * E)
    (hv : 4 * V = 2 * E) : False := by
  have k := key 4 4 V E F heuler hf hv
  push_cast at k
  omega

/-! ## The bridge: actual convex polyhedra in real three-space -/

open EulersGem EulersGem.Platonic

/-- **The five Platonic types for actual convex polyhedra.**
`p` is any convex polytope in `ℝ³` (`IsPolytope`: the convex hull of finitely many points)
of affine dimension 3. `V`, `E`, `F` are the numbers of its actual geometric faces of
dimension 0, 1, 2. If every 2-face contains exactly `a` edges and every vertex lies in
exactly `b` edges, then `(a, b, V, E, F)` is one of the five Platonic types.

Euler's formula is not assumed: it is `EulerPolyhedron.euler_polyhedron`. "Every edge has
exactly two vertices" and finiteness are proved (Wallace). Still assumed: `hedge_faces`
(every edge lies in exactly two 2-faces) and `3 ≤ a`, `3 ≤ b`. -/
theorem platonic_types_of_polytope {p : Set (EuclideanSpace ℝ (Fin 3))} {a b : ℕ}
    (hp : IsPolytope p) (hdim : affDim p = 3) (ha : 3 ≤ a) (hb : 3 ≤ b)
    (hface_edges : ∀ f ∈ facesOfDim p 2, {e ∈ facesOfDim p 1 | e ⊆ f}.ncard = a)
    (hedge_faces : ∀ e ∈ facesOfDim p 1, {f ∈ facesOfDim p 2 | e ⊆ f}.ncard = 2)
    (hvert_edges : ∀ v ∈ facesOfDim p 0, {e ∈ facesOfDim p 1 | v ⊆ e}.ncard = b) :
    (a, b, (facesOfDim p 0).ncard, (facesOfDim p 1).ncard, (facesOfDim p 2).ncard) ∈
      [(3, 3, 4, 6, 4), (3, 4, 6, 12, 8), (4, 3, 8, 12, 6), (3, 5, 12, 30, 20), (5, 3, 20, 30, 12)] := by
  have hfin0 : (facesOfDim p 0).Finite := facesOfDim_finite_of_isPolytope hp 0
  have hfin1 : (facesOfDim p 1).Finite := facesOfDim_finite_of_isPolytope hp 1
  have hfin2 : (facesOfDim p 2).Finite := facesOfDim_finite_of_isPolytope hp 2
  have hedge_verts : ∀ e ∈ facesOfDim p 1, {v ∈ facesOfDim p 0 | v ⊆ e}.ncard = 2 :=
    fun e he => ncard_vertices_of_edge hp he.1 he.2
  have hF := ncard_mul_eq_ncard_mul (fun f e : Set (EuclideanSpace ℝ (Fin 3)) => e ⊆ f)
    hfin2 hfin1 hface_edges hedge_faces
  have hV := ncard_mul_eq_ncard_mul (fun v e : Set (EuclideanSpace ℝ (Fin 3)) => v ⊆ e)
    hfin0 hfin1 hvert_edges hedge_verts
  have heuler : ((facesOfDim p 0).ncard : ℤ) - (facesOfDim p 1).ncard
      + (facesOfDim p 2).ncard = 2 := EulerPolyhedron.euler_polyhedron hp hdim
  exact platonic_types a b _ _ _ ha hb heuler
    (by rw [mul_comm a, mul_comm 2]; exact hF) (by rw [mul_comm b, mul_comm 2]; exact hV)

/-- **The five Platonic types for actual convex polyhedra, with no incidence assumption
beyond regularity.** As `platonic_types_of_polytope`, but "every edge lies in exactly two
2-faces" is now proved (`ncard_faces_of_edge`), and `3 ≤ a`, `3 ≤ b` are derived: from
double counting and Euler, with "at least four vertices" (`four_le_vertices`) and "not exactly
two 2-faces" (`no_two_faces_regular`). The only hypotheses: `p` is a convex polytope of
affine dimension 3, every 2-face has exactly `a` edges, every vertex lies in exactly `b`
edges. -/
theorem platonic_types_of_polytope' {p : Set (EuclideanSpace ℝ (Fin 3))} {a b : ℕ}
    (hp : IsPolytope p) (hdim : affDim p = 3)
    (hface_edges : ∀ f ∈ facesOfDim p 2, {e ∈ facesOfDim p 1 | e ⊆ f}.ncard = a)
    (hvert_edges : ∀ v ∈ facesOfDim p 0, {e ∈ facesOfDim p 1 | v ⊆ e}.ncard = b) :
    (a, b, (facesOfDim p 0).ncard, (facesOfDim p 1).ncard, (facesOfDim p 2).ncard) ∈
      [(3, 3, 4, 6, 4), (3, 4, 6, 12, 8), (4, 3, 8, 12, 6), (3, 5, 12, 30, 20), (5, 3, 20, 30, 12)] := by
  have hedge_faces : ∀ e ∈ facesOfDim p 1, {f ∈ facesOfDim p 2 | e ⊆ f}.ncard = 2 :=
    fun e he => ncard_faces_of_edge hp hdim he
  have hfin0 : (facesOfDim p 0).Finite := facesOfDim_finite_of_isPolytope hp 0
  have hfin1 : (facesOfDim p 1).Finite := facesOfDim_finite_of_isPolytope hp 1
  have hfin2 : (facesOfDim p 2).Finite := facesOfDim_finite_of_isPolytope hp 2
  have hedge_verts : ∀ e ∈ facesOfDim p 1, {v ∈ facesOfDim p 0 | v ⊆ e}.ncard = 2 :=
    fun e he => ncard_vertices_of_edge hp he.1 he.2
  have hF := ncard_mul_eq_ncard_mul (fun f e : Set (EuclideanSpace ℝ (Fin 3)) => e ⊆ f)
    hfin2 hfin1 hface_edges hedge_faces
  have hV := ncard_mul_eq_ncard_mul (fun v e : Set (EuclideanSpace ℝ (Fin 3)) => v ⊆ e)
    hfin0 hfin1 hvert_edges hedge_verts
  have heuler : ((facesOfDim p 0).ncard : ℤ) - (facesOfDim p 1).ncard
      + (facesOfDim p 2).ncard = 2 := EulerPolyhedron.euler_polyhedron hp hdim
  have hV4 := four_le_vertices hp hdim
  have hb3 : 3 ≤ b := by
    by_contra hlt
    rw [not_le] at hlt
    interval_cases b
    · omega
    · have hF0 : (facesOfDim p 2).ncard = 0 := by omega
      rw [hF0, zero_mul] at hF
      omega
    · exact no_two_faces_regular hp hdim (by norm_num) hvert_edges (by omega)
  have ha3 : 3 ≤ a := by
    by_contra hlt
    rw [not_le] at hlt
    interval_cases a
    · have h0 : (facesOfDim p 0).ncard * b = 0 := by omega
      rcases Nat.mul_eq_zero.mp h0 with h | h <;> omega
    · omega
    · omega
  exact platonic_types_of_polytope hp hdim ha3 hb3 hface_edges hedge_faces hvert_edges

/-- The pair form asked for: `(a, b)` is one of the five Schläfli pairs. -/
theorem schlafli_pair_of_polytope {p : Set (EuclideanSpace ℝ (Fin 3))} {a b : ℕ}
    (hp : IsPolytope p) (hdim : affDim p = 3) (ha : 3 ≤ a) (hb : 3 ≤ b)
    (hface_edges : ∀ f ∈ facesOfDim p 2, {e ∈ facesOfDim p 1 | e ⊆ f}.ncard = a)
    (hedge_faces : ∀ e ∈ facesOfDim p 1, {f ∈ facesOfDim p 2 | e ⊆ f}.ncard = 2)
    (hvert_edges : ∀ v ∈ facesOfDim p 0, {e ∈ facesOfDim p 1 | v ⊆ e}.ncard = b) :
    (a, b) ∈ [(3, 3), (4, 3), (3, 4), (5, 3), (3, 5)] := by
  have h := platonic_types_of_polytope hp hdim ha hb hface_edges hedge_faces hvert_edges
  simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at h ⊢
  omega

/-- Control: no convex polyhedron has square faces with four at every vertex. -/
theorem no_four_four_polytope {p : Set (EuclideanSpace ℝ (Fin 3))}
    (hp : IsPolytope p) (hdim : affDim p = 3)
    (hface_edges : ∀ f ∈ facesOfDim p 2, {e ∈ facesOfDim p 1 | e ⊆ f}.ncard = 4)
    (hedge_faces : ∀ e ∈ facesOfDim p 1, {f ∈ facesOfDim p 2 | e ⊆ f}.ncard = 2)
    (hvert_edges : ∀ v ∈ facesOfDim p 0, {e ∈ facesOfDim p 1 | v ⊆ e}.ncard = 4) : False := by
  have h := schlafli_pair_of_polytope hp hdim (by norm_num) (by norm_num)
    hface_edges hedge_faces hvert_edges
  simp at h

end EulerBridge

#print axioms EulerBridge.platonic_types_of_polytope
#print axioms EulerBridge.platonic_types_of_polytope'
#print axioms EulerBridge.schlafli_pair_of_polytope
#print axioms EulerBridge.no_four_four_polytope
#print axioms EulerBridge.no_four_four
