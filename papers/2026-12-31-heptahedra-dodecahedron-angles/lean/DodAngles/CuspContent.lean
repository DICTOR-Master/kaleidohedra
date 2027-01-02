import DodAngles.CuspCone

/-!
# The content law, general part (step 3d)

If an integer `g` divides `K·N(θ)`, `K·Tr(θ̄x)` and `K·Tr(φθ̄x)`, with `θ = αx + βy` and `x, y` coprime in `ℤ[φ]`,
then `g ∣ 5K·N(β)·θ` in `ℤ[φ]` (`content_core`). With the per-cone identities (the three entries of the partner triple
are integer combinations of these three numbers, and conversely), the content of the triple divides a fixed multiple
of `θ`: the content law of the study record (round 14, section 1), in one direction; the other direction
(`c ∣ θ ⇒ c ∣ D·T`) is immediate from the same identities.

With Claude (Anthropic).
-/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

lemma dvd_mk (g p q : ℤ) (hp : g ∣ p) (hq : g ∣ q) : ((g : ℤ) : ZPhi) ∣ (⟨p, q⟩ : ZPhi) := by
  obtain ⟨p', rfl⟩ := hp; obtain ⟨q', rfl⟩ := hq
  exact ⟨⟨p', q'⟩, by ext <;> simp⟩

/-- From two traces to the element: `g ∣ K Tr w`, `g ∣ K Tr(φw)` give `g ∣ 5K w`. -/
lemma dvd_of_traces (g K : ℤ) (w : ZPhi) (h1 : g ∣ K * trace w) (h2 : g ∣ K * trace ((ω : ZPhi) * w)) :
    ((g : ℤ) : ZPhi) ∣ ((5 * K : ℤ) : ZPhi) * w := by
  obtain ⟨a, b⟩ := w
  have e1 : trace (⟨a, b⟩ : ZPhi) = 2 * a + b := by rw [trace_def]; ring
  have e2 : trace ((ω : ZPhi) * ⟨a, b⟩) = a + 3 * b := by
    rw [trace_def]; simp [omega_mul_mk]; ring
  rw [e1] at h1; rw [e2] at h2
  have : ((5 * K : ℤ) : ZPhi) * ⟨a, b⟩ = ⟨5 * K * a, 5 * K * b⟩ := by ext <;> simp
  rw [this]
  apply dvd_mk
  · have : 5 * K * a = 3 * (K * (2 * a + b)) - K * (a + 3 * b) := by ring
    rw [this]; exact dvd_sub (dvd_mul_of_dvd_right h1 3) h2
  · have : 5 * K * b = 2 * (K * (a + 3 * b)) - K * (2 * a + b) := by ring
    rw [this]; exact dvd_sub (dvd_mul_of_dvd_right h2 2) h1

lemma star_dvd_star {g : ℤ} {z : ZPhi} (h : ((g : ℤ) : ZPhi) ∣ z) : ((g : ℤ) : ZPhi) ∣ star z := by
  obtain ⟨w, rfl⟩ := h
  exact ⟨star w, by rw [star_mul', show star ((g : ℤ) : ZPhi) = ((g : ℤ) : ZPhi) by ext <;> simp]⟩

lemma norm_cast_eq (b : ZPhi) : star b * b = ((QuadraticAlgebra.norm b : ℤ) : ZPhi) := by
  rw [mul_comm, mul_star_eq]

/-- **The content law, general part.** -/
theorem content_core (θ x y α β : ZPhi) (hθ : θ = α * x + β * y) (hxy : IsCoprime x y) (g K : ℤ)
    (h0 : g ∣ K * QuadraticAlgebra.norm θ) (h1 : g ∣ K * trace (star θ * x))
    (h2 : g ∣ K * trace ((ω : ZPhi) * (star θ * x))) :
    ((g : ℤ) : ZPhi) ∣ ((5 * K * QuadraticAlgebra.norm β : ℤ) : ZPhi) * θ := by
  obtain ⟨u, v, huv⟩ := hxy
  have hx := dvd_of_traces g K (star θ * x) h1 h2
  have hn : ((g : ℤ) : ZPhi) ∣ ((5 * K : ℤ) : ZPhi) * (star θ * θ) := by
    rw [norm_cast_eq]
    obtain ⟨m, hm⟩ := h0
    have e : ((K * QuadraticAlgebra.norm θ : ℤ) : ZPhi) = ((g * m : ℤ) : ZPhi) := by rw [hm]
    push_cast at e
    exact ⟨5 * (m : ZPhi), by push_cast; linear_combination 5 * e⟩
  have hb : ((g : ℤ) : ZPhi) ∣ ((5 * K : ℤ) : ZPhi) * (star θ * β) := by
    have hβ : β = (u * β - v * α) * x + v * θ := by
      rw [hθ]; linear_combination (-β) * huv
    have : ((5 * K : ℤ) : ZPhi) * (star θ * β) =
        (u * β - v * α) * (((5 * K : ℤ) : ZPhi) * (star θ * x)) + v * (((5 * K : ℤ) : ZPhi) * (star θ * θ)) := by
      linear_combination ((5 * K : ℤ) : ZPhi) * star θ * hβ
    rw [this]; exact dvd_add (dvd_mul_of_dvd_right hx _) (dvd_mul_of_dvd_right hn _)
  have hs := star_dvd_star hb
  have : ((5 * K * QuadraticAlgebra.norm β : ℤ) : ZPhi) * θ = star (((5 * K : ℤ) : ZPhi) * (star θ * β)) * β := by
    rw [star_mul', star_mul', star_star, show star (((5 * K : ℤ) : ZPhi)) = ((5 * K : ℤ) : ZPhi) by ext <;> simp,
      show ((5 * K * QuadraticAlgebra.norm β : ℤ) : ZPhi) = ((5 * K : ℤ) : ZPhi) * ((QuadraticAlgebra.norm β : ℤ) : ZPhi)
        by push_cast; ring, ← norm_cast_eq]
    ring
  rw [this]; exact dvd_mul_of_dvd_left hs _

lemma trace_intCast_mul (c : ℤ) (w : ZPhi) : trace (((c : ℤ) : ZPhi) * w) = c * trace w := by
  obtain ⟨a, b⟩ := w; simp [trace_def]; ring

/-- The other direction: `c ∣ θ` gives `c` dividing the three numbers. -/
lemma dvd_three_of_dvd (c : ℤ) (θ x : ZPhi) (h : ((c : ℤ) : ZPhi) ∣ θ) :
    c ∣ QuadraticAlgebra.norm θ ∧ c ∣ trace (star θ * x) ∧ c ∣ trace ((ω : ZPhi) * (star θ * x)) := by
  obtain ⟨w, rfl⟩ := h
  have hs : star (((c : ℤ) : ZPhi) * w) = ((c : ℤ) : ZPhi) * star w := by
    rw [star_mul', show star ((c : ℤ) : ZPhi) = ((c : ℤ) : ZPhi) by ext <;> simp, mul_comm]
  refine ⟨⟨c * QuadraticAlgebra.norm w, by rw [map_mul, QuadraticAlgebra.norm_intCast, Int.cast_id]; ring⟩, ?_, ?_⟩
  · rw [hs, mul_assoc, trace_intCast_mul]; exact dvd_mul_right _ _
  · rw [hs, mul_assoc, mul_left_comm, trace_intCast_mul]; exact dvd_mul_right _ _

end DodAngles.Cusp
