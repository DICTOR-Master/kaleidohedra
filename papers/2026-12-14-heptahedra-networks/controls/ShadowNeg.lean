module

public import Mathlib
public import DictoHeptahedra.Statement
public import DictoHeptahedra.Seams
public import DictoHeptahedra.Lift

@[expose] public section

/-!
# The icosahedral network as the shadow of the six-dimensional cubic lattice (DICTO, 14 Dec 2026)

In the icosahedral network the cone over the face `f = (±v a, ±v b, ±v c)` carries the cut cube grid in the frame
`(2/3)(±v a), (2/3)(±v b), (2/3)(±v c)`: the point with frame coordinates `u` is `place f u = (2/3)(u₀ X + u₁ Y + u₂ Z)`.
The lift sends `u` to the point of six-dimensional space with `±u₀, ±u₁, ±u₂` on the axes `a, b, c` and `0` elsewhere,
and the projection sends `m` to `(2/3) Σ m k • v k`.
* `place_eq_proj`: in every cone, every point is the projection of its lift; so every corner of every heptahedron and
  window (frame coordinates rational) is the projection of a point of `ℚ⁶`, and the grid points of the network are the
  projections of the points of `ℤ⁶` on the coordinate faces chosen by the faces of the icosahedron.
* `proj_inj`: the projection is one to one on `ℚ⁶` (the six vectors are independent over the rationals).
* `incidence`: points of any two cones coincide in space exactly when their lifts coincide in six dimensions. So two
  pieces of the network share a corner, an edge or a face exactly when their lifts do: the network is the image, one
  to one, of pieces of the six-dimensional cubic lattice, with its incidences.

With Claude (Anthropic).
-/

namespace DictoHeptahedra.ShadowNeg

open Real Lift Props

/-- the point with frame coordinates `u` in the cone over the face `f` -/
noncomputable def place (f : List (Bool × Fin 6)) (u : Fin 3 → ℚ) : Fin 3 → ℝ :=
  frame (sc (f.getD 0 (true, 0))) (sc (f.getD 1 (true, 0))) (sc (f.getD 2 (true, 0))) (fun i => (u i : ℝ))

/-- the lift: `±u i` on the axis of the `i`-th corner of `f` -/
def lift (f : List (Bool × Fin 6)) (u : Fin 3 → ℚ) : Fin 6 → ℚ := fun k =>
  ∑ i : Fin 3, if (f.getD i (true, 0)).2 = k then (if (f.getD i (true, 0)).1 then u i else -u i) else 0

/-- the projection of six-dimensional space -/
noncomputable def proj (m : Fin 6 → ℚ) : Fin 3 → ℝ := (2 / 3 : ℝ) • ∑ k, (m k : ℝ) • v (if k = 5 then 0 else k)

/-- the signed weight of the corner `c` on the axis `k` -/
def wq (c : Bool × Fin 6) (k : Fin 6) : ℚ := if c.2 = k then (if c.1 then 1 else -1) else 0

lemma sc_eq (c : Bool × Fin 6) : sc c = ∑ k, ((wq c k : ℚ) : ℝ) • v k := by
  rcases c with ⟨b, a⟩
  simp only [sc, wq]
  cases b <;> simp [apply_ite (fun q : ℚ => (q : ℝ)), ite_smul, Finset.sum_ite_eq]

lemma lift_eq (f : List (Bool × Fin 6)) (u : Fin 3 → ℚ) (k : Fin 6) :
    lift f u k = ∑ i : Fin 3, u i * wq (f.getD i (true, 0)) k := by
  simp only [lift, wq]
  refine Finset.sum_congr rfl fun i _ => ?_
  split_ifs <;> ring

/-- **every point of every cone is the projection of its lift** -/
theorem place_eq_proj (f : List (Bool × Fin 6)) (u : Fin 3 → ℚ) : place f u = proj (lift f u) := by
  simp only [place, proj, frame]
  congr 1
  have h3 : (u 0 : ℝ) • sc (f.getD 0 (true, 0)) + (u 1 : ℝ) • sc (f.getD 1 (true, 0)) + (u 2 : ℝ) • sc (f.getD 2 (true, 0)) =
      ∑ i : Fin 3, (u i : ℝ) • sc (f.getD i (true, 0)) := by
    simp [Fin.sum_univ_three]
  rw [h3]
  simp only [sc_eq, Finset.smul_sum, smul_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [← Finset.sum_smul, lift_eq]
  push_cast
  rfl

/-- `a + b √5 = 0` with rational `a, b` forces `a = b = 0` -/
lemma rat_sqrt5 {a b : ℚ} (h : (a : ℝ) + b * √5 = 0) : a = 0 ∧ b = 0 := by
  have hirr : Irrational √5 := Nat.Prime.irrational_sqrt (by norm_num)
  by_cases hb : b = 0
  · subst hb; simp at h; exact ⟨by exact_mod_cast h, rfl⟩
  · exfalso
    have : √5 = ((-a / b : ℚ) : ℝ) := by
      push_cast; field_simp; linarith
    exact hirr ⟨-a / b, this.symm⟩

/-- **the six vectors are independent over the rationals** -/
theorem ico_indep_q (n : Fin 6 → ℚ) (h : ∑ k, (n k : ℝ) • v k = 0) : n = 0 := by
  have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
  simp [Fin.sum_univ_six, v, φ] at h0 h1 h2
  obtain ⟨a1, b1⟩ := rat_sqrt5 (a := 2 * (n 2 - n 3) + (n 4 + n 5)) (b := n 4 + n 5) (by push_cast; linarith)
  obtain ⟨a2, b2⟩ := rat_sqrt5 (a := 2 * (n 0 - n 1) + (n 2 + n 3)) (b := n 2 + n 3) (by push_cast; linarith)
  obtain ⟨a3, b3⟩ := rat_sqrt5 (a := (n 0 + n 1) + 2 * (n 4 - n 5)) (b := n 0 + n 1) (by push_cast; linarith)
  funext k; fin_cases k <;> simp <;> linarith

/-- **the projection is one to one** -/
theorem proj_inj {m m' : Fin 6 → ℚ} (h : proj m = proj m') : m = m' + 0 := by
  have h' : ∑ k, ((m - m') k : ℝ) • v k = 0 := by
    simp only [proj] at h
    have h2 : ∑ k, (m k : ℝ) • v k = ∑ k, (m' k : ℝ) • v k := by
      have := congrArg (fun x => (3 / 2 : ℝ) • x) h
      simpa [smul_smul] using this
    simp only [Pi.sub_apply, Rat.cast_sub, sub_smul, Finset.sum_sub_distrib, h2, sub_self]
  exact sub_eq_zero.mp (ico_indep_q _ h')

/-- **incidence**: points of any two cones coincide in space exactly when their lifts coincide in six dimensions -/
theorem incidence (f g : List (Bool × Fin 6)) (u w : Fin 3 → ℚ) :
    place f u = place g w ↔ lift f u = lift g w := by
  rw [place_eq_proj, place_eq_proj]
  exact ⟨proj_inj, fun h => by rw [h]⟩

end DictoHeptahedra.ShadowNeg
