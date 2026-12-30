module

public import Mathlib
public import DictoHeptahedra.Corollary

@[expose] public section
/-!
# Corollary 2 assembled: the tiling, with topological interiors

For a tetrahedron `O, X₁, X₂, X₃` (edges from `O` independent and spanning), the tiles are the lattice translates of the cut
tetrahedron `cutTet` (first half) and of its point reflection (second half). They cover space, and two different tiles have
disjoint interiors (`corollary2`). The interior of a translated half lies in its strict part (`interior_half1_sub`,
`interior_half2_sub`), which ties the strict parts of Corollary.lean to the topology.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

lemma pt_inj (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {s t r s' t' r' : ℝ} (h : pt o a b c s t r = pt o a b c s' t' r') : s = s' ∧ t = t' ∧ r = r' := by
  have h0 : pt o a b c s t r - pt o a b c s' t' r' = 0 := sub_eq_zero.mpr h
  have : (s - s') • a + (t - t') • b + (r - r') • c = 0 := by rw [← h0]; simp only [pt]; module
  obtain ⟨e1, e2, e3⟩ := hind _ _ _ this
  exact ⟨by linarith, by linarith, by linarith⟩

/-- A translate of a set by `v`. -/
def tshift (v : V) (S : Set V) : Set V := (fun z => z + v) '' S

lemma mem_tshift {v : V} {S : Set V} {x : V} : x ∈ tshift v S ↔ x - v ∈ S := by
  constructor
  · rintro ⟨z, hz, rfl⟩; simpa using hz
  · intro h; exact ⟨x - v, h, by simp⟩

/-- The step of the tiling along an edge: two thirds of the edge. -/
noncomputable def stp (O X : V) : V := (2 / 3 : ℝ) • (X - O)

variable [TopologicalSpace V] [IsTopologicalAddGroup V] [ContinuousSMul ℝ V]

/-- From an interior point one can step a little in any direction and stay in the set. -/
lemma step_of_interior {S : Set V} {x : V} (hx : x ∈ interior S) (w : V) : ∃ ε : ℝ, 0 < ε ∧ x + ε • w ∈ S := by
  have hc : Continuous fun e : ℝ => x + e • w := continuous_const.add (continuous_id.smul continuous_const)
  have hmem : interior S ∈ nhds (x + (0 : ℝ) • w) := by simpa using isOpen_interior.mem_nhds hx
  have h0 : (fun e : ℝ => x + e • w) ⁻¹' interior S ∈ nhds (0 : ℝ) := hc.continuousAt.preimage_mem_nhds hmem
  obtain ⟨δ, hδ, hball⟩ := Metric.mem_nhds_iff.mp h0
  refine ⟨δ / 2, by linarith, interior_subset (hball ?_)⟩
  rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos (by linarith)]; linarith

/-- The interior of a translated first half lies in its strict part. -/
theorem interior_half1_sub (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (v : V) {x : V} (hx : x ∈ interior (tshift v (half1 o a b c))) : x - v ∈ open1 o a b c := by
  obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, e⟩ := mem_tshift.mp (interior_subset hx)
  have key : ∀ (w : V) (ds dt dr : ℝ), w = ds • a + dt • b + dr • c → ∃ ε : ℝ, 0 < ε ∧
      0 ≤ s + ε * ds ∧ 0 ≤ t + ε * dt ∧ 0 ≤ r + ε * dr ∧ (s + ε * ds) + (t + ε * dt) + (r + ε * dr) ≤ 3 / 2 ∧
      s + ε * ds ≤ 1 ∧ t + ε * dt ≤ 1 ∧ r + ε * dr ≤ 1 := by
    intro w ds dt dr hw
    obtain ⟨ε, hε, hS⟩ := step_of_interior hx w
    obtain ⟨s', t', r', g1, g2, g3, g4, g5, g6, g7, e'⟩ := mem_tshift.mp hS
    have hpt : pt o a b c s' t' r' = pt o a b c (s + ε * ds) (t + ε * dt) (r + ε * dr) := by
      rw [← e', show x + ε • w - v = (x - v) + ε • w by abel, e, hw]; simp only [pt]; module
    obtain ⟨q1, q2, q3⟩ := pt_inj o a b c hind hpt
    exact ⟨ε, hε, q1 ▸ g1, q2 ▸ g2, q3 ▸ g3, q1 ▸ q2 ▸ q3 ▸ g4, q1 ▸ g5, q2 ▸ g6, q3 ▸ g7⟩
  obtain ⟨e4, he4, -, -, -, -, f1, -, -⟩ := key a 1 0 0 (by simp)
  obtain ⟨e5, he5, -, -, -, -, -, f2, -⟩ := key b 0 1 0 (by simp)
  obtain ⟨e6, he6, -, -, -, -, -, -, f3⟩ := key c 0 0 1 (by simp)
  obtain ⟨e7, he7, -, -, -, f4, -, -, -⟩ := key (a + b + c) 1 1 1 (by simp)
  refine ⟨s, t, r, ?_, ?_, ?_, ?_, ?_, ?_, ?_, e⟩
  · obtain ⟨ε, hε, k, -, -, -, -, -, -⟩ := key (-a) (-1) 0 0 (by simp); nlinarith
  · nlinarith
  · obtain ⟨ε, hε, -, k, -, -, -, -, -⟩ := key (-b) 0 (-1) 0 (by simp); nlinarith
  · nlinarith
  · obtain ⟨ε, hε, -, -, k, -, -, -, -⟩ := key (-c) 0 0 (-1) (by simp); nlinarith
  · nlinarith
  · nlinarith

/-- The interior of a translated second half lies in its strict part. -/
theorem interior_half2_sub (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (v : V) {x : V} (hx : x ∈ interior (tshift v (half2 o a b c))) : x - v ∈ open2 o a b c := by
  obtain ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, e⟩ := mem_tshift.mp (interior_subset hx)
  have key : ∀ (w : V) (ds dt dr : ℝ), w = ds • a + dt • b + dr • c → ∃ ε : ℝ, 0 < ε ∧
      0 ≤ s + ε * ds ∧ s + ε * ds ≤ 1 ∧ 0 ≤ t + ε * dt ∧ t + ε * dt ≤ 1 ∧ 0 ≤ r + ε * dr ∧ r + ε * dr ≤ 1 ∧
      3 / 2 ≤ (s + ε * ds) + (t + ε * dt) + (r + ε * dr) := by
    intro w ds dt dr hw
    obtain ⟨ε, hε, hS⟩ := step_of_interior hx w
    obtain ⟨s', t', r', g1, g2, g3, g4, g5, g6, g7, e'⟩ := mem_tshift.mp hS
    have hpt : pt o a b c s' t' r' = pt o a b c (s + ε * ds) (t + ε * dt) (r + ε * dr) := by
      rw [← e', show x + ε • w - v = (x - v) + ε • w by abel, e, hw]; simp only [pt]; module
    obtain ⟨q1, q2, q3⟩ := pt_inj o a b c hind hpt
    exact ⟨ε, hε, q1 ▸ g1, q1 ▸ g2, q2 ▸ g3, q2 ▸ g4, q3 ▸ g5, q3 ▸ g6, q1 ▸ q2 ▸ q3 ▸ g7⟩
  obtain ⟨e1, he1, k1, -, -, -, -, -, -⟩ := key (-a) (-1) 0 0 (by simp)
  obtain ⟨e2, he2, -, -, k2, -, -, -, -⟩ := key (-b) 0 (-1) 0 (by simp)
  obtain ⟨e3, he3, -, -, -, -, k3, -, -⟩ := key (-c) 0 0 (-1) (by simp)
  obtain ⟨e4, he4, -, f1, -, -, -, -, -⟩ := key a 1 0 0 (by simp)
  obtain ⟨e5, he5, -, -, -, f2, -, -, -⟩ := key b 0 1 0 (by simp)
  obtain ⟨e6, he6, -, -, -, -, -, f3, -⟩ := key c 0 0 1 (by simp)
  obtain ⟨e7, he7, -, -, -, -, -, -, f4⟩ := key (-(a + b + c)) (-1) (-1) (-1) (by simp; abel)
  exact ⟨s, t, r, by nlinarith, by nlinarith, by nlinarith, by nlinarith, by nlinarith, by nlinarith, by nlinarith, e⟩

/-- **Corollary 2 (every tetrahedron), assembled.** The lattice translates of the cut tetrahedron and of its point reflection
cover space, and two different tiles have disjoint interiors. -/
theorem corollary2 (O X₁ X₂ X₃ : V)
    (hspan : ∀ x : V, ∃ l₁ l₂ l₃ : ℝ, x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O))
    (hind : ∀ l₁ l₂ l₃ : ℝ, l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O) = 0 → l₁ = 0 ∧ l₂ = 0 ∧ l₃ = 0) :
    (∀ x : V, ∃ i j k : ℤ,
        x ∈ tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃) ∨
        x ∈ tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k)
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)) ∧
    (∀ i j k i' j' k' : ℤ, (i, j, k) ≠ (i', j', k') →
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k') (cutTet O X₁ X₂ X₃)))) ∧
    (∀ i j k i' j' k' : ℤ, (i, j, k) ≠ (i', j', k') →
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k)
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k')
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))) ∧
    (∀ i j k i' j' k' : ℤ,
      Disjoint (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) (cutTet O X₁ X₂ X₃)))
        (interior (tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i' j' k')
          (refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃)))) := by
  have hi := corollary2_indep O X₁ X₂ X₃ hind
  simp only [stp] at hi ⊢
  rw [cutTet_eq_half1, ← half2_eq_refl]
  refine ⟨fun x => ?_, fun i j k i' j' k' hne => ?_, fun i j k i' j' k' hne => ?_, fun i j k i' j' k' => ?_⟩
  · obtain ⟨i, j, k, h⟩ := corollary2_cover O X₁ X₂ X₃ hspan x
    rw [cutTet_eq_half1, ← half2_eq_refl] at h
    exact ⟨i, j, k, h.imp (fun h => mem_tshift.mpr h) (fun h => mem_tshift.mpr h)⟩
  · refine Set.disjoint_left.mpr fun y h1 h2 => hne ?_
    obtain ⟨e1, e2, e3⟩ := disjoint11 _ _ _ _ hi y i j k i' j' k' (interior_half1_sub _ _ _ _ hi _ h1)
      (interior_half1_sub _ _ _ _ hi _ h2)
    rw [e1, e2, e3]
  · refine Set.disjoint_left.mpr fun y h1 h2 => hne ?_
    obtain ⟨e1, e2, e3⟩ := disjoint22 _ _ _ _ hi y i j k i' j' k' (interior_half2_sub _ _ _ _ hi _ h1)
      (interior_half2_sub _ _ _ _ hi _ h2)
    rw [e1, e2, e3]
  · exact Set.disjoint_left.mpr fun y h1 h2 => disjoint12 _ _ _ _ hi y i j k i' j' k'
      (interior_half1_sub _ _ _ _ hi _ h1) (interior_half2_sub _ _ _ _ hi _ h2)

end DictoHeptahedraProof
