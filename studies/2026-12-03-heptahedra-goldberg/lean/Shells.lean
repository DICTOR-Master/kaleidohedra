module

public import Mathlib
public import DictoHeptahedra.Corollary

@[expose] public section
/-!
# Shells and windows (Theorem 7 of #126; DICTO's square shells)

In the cone of a centre tetrahedron, with coordinates `s, t, r ≥ 0` along the steps `a, b, c = (2/3)(Xᵢ - O)`, the growth rule
makes the translates `half1 + latv n` (`n ≥ 0`, shell `n₁ + n₂ + n₃`), and the windows are filled by the translates
`half2 + latv n`. Here: every such piece lies in the cone (`half1_shift_cone`, `half2_shift_cone`); and every cone point with
`s + t + r < d + 1` lies in a build piece of depth at most `d` or in a window piece of depth at most `d - 1` (`window_cover`).
No two of these pieces overlap inside: `disjoint11`, `disjoint12`, `disjoint22` (Corollary.lean).

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The cone of the tetrahedron from `o` over its steps. -/
def cone (o a b c : V) : Set V := {y | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ y = pt o a b c s t r}

lemma pt_add_latv (o a b c : V) (s t r : ℝ) (i j k : ℕ) :
    pt o a b c s t r + latv a b c i j k = pt o a b c (s + i) (t + j) (r + k) := by
  simp only [pt, latv, Int.cast_natCast]; module

/-- Build pieces stay in the cone. -/
theorem half1_shift_cone (o a b c : V) (i j k : ℕ) {x : V} (hx : x ∈ half1 o a b c) :
    x + latv a b c i j k ∈ cone o a b c := by
  obtain ⟨s, t, r, h1, h2, h3, -, -, -, -, rfl⟩ := hx
  exact ⟨s + i, t + j, r + k, by positivity, by positivity, by positivity, pt_add_latv o a b c s t r i j k⟩

/-- Window pieces stay in the cone. -/
theorem half2_shift_cone (o a b c : V) (i j k : ℕ) {x : V} (hx : x ∈ half2 o a b c) :
    x + latv a b c i j k ∈ cone o a b c := by
  obtain ⟨s, t, r, h1, -, h3, -, h5, -, -, rfl⟩ := hx
  exact ⟨s + i, t + j, r + k, by positivity, by positivity, by positivity, pt_add_latv o a b c s t r i j k⟩

/-- **Windows filled**: a cone point with `s + t + r < d + 1` lies in a build piece of depth `≤ d` or a window piece of
depth `≤ d - 1`. -/
theorem window_cover (o a b c : V) (d : ℕ) {s t r : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hr : 0 ≤ r)
    (hsum : s + t + r < d + 1) :
    (∃ i j k : ℕ, i + j + k ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half1 o a b c) ∨
    (∃ i j k : ℕ, i + j + k + 1 ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half2 o a b c) := by
  have hi1 : ((⌊s⌋₊ : ℕ) : ℝ) ≤ s := Nat.floor_le hs
  have hj1 : ((⌊t⌋₊ : ℕ) : ℝ) ≤ t := Nat.floor_le ht
  have hk1 : ((⌊r⌋₊ : ℕ) : ℝ) ≤ r := Nat.floor_le hr
  have hi2 : s < (⌊s⌋₊ : ℝ) + 1 := Nat.lt_floor_add_one s
  have hj2 : t < (⌊t⌋₊ : ℝ) + 1 := Nat.lt_floor_add_one t
  have hk2 : r < (⌊r⌋₊ : ℝ) + 1 := Nat.lt_floor_add_one r
  set i := ⌊s⌋₊; set j := ⌊t⌋₊; set k := ⌊r⌋₊
  have hn : i + j + k ≤ d := by
    have h' : ((i + j + k : ℕ) : ℝ) < d + 1 := by push_cast; linarith
    have h'' : i + j + k < d + 1 := by exact_mod_cast h'
    omega
  have hx : pt o a b c s t r - latv a b c i j k = pt o a b c (s - i) (t - j) (r - k) := by
    simp only [pt, latv, Int.cast_natCast]; module
  by_cases h : i + j + k + 1 ≤ d
  · by_cases hh : (s - i) + (t - j) + (r - k) ≤ 3 / 2
    · left
      exact ⟨i, j, k, by omega, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, hh, by linarith,
        by linarith, by linarith, rfl⟩⟩
    · right
      exact ⟨i, j, k, h, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, by linarith, by linarith,
        by linarith, le_of_lt (not_le.mp hh), rfl⟩⟩
  · left
    have hd : i + j + k = d := by omega
    have hd' : (i : ℝ) + j + k = d := by exact_mod_cast hd
    exact ⟨i, j, k, hn, hx ▸ ⟨s - i, t - j, r - k, by linarith, by linarith, by linarith, by linarith, by linarith,
      by linarith, by linarith, rfl⟩⟩

end DictoHeptahedraProof
