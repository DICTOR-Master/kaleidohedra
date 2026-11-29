import Mathlib

/-!
# The regular DICTO Heptahedron tiles space

The regular tetrahedron `(0,0,0), (3,3,0), (3,0,3), (0,3,3)` with its corners at `(3,3,0), (3,0,3), (0,3,3)` cut a third of
the way along each edge, parallel to the opposite faces (its corner at the origin kept), is the set `H0` of seven half-spaces
below. Its copies translated by the lattice `fcc` (even vectors with coordinate sum divisible by 4), together with the copies of
its point reflection `HI0` through the point `(2,2,2)`, tile space: every point lies in one, and no point
lies in the interiors of two. (The regular piece is Conway and Torquato's, PNAS 2006.)

The proof: with `u = -x+y+z`, `v = x-y+z`, `w = x+y-z`, the piece is the cube `0 ≤ u, v, w ≤ 4` cut by `u + v + w ≤ 6`
(half a cube, cut through its centre by the hexagonal plane), and `fcc` becomes `4ℤ³`.

With Claude (Anthropic).
-/

namespace DictoHeptahedra

abbrev P := ℝ × ℝ × ℝ

/-- The four face forms. -/
def f1 (p : P) : ℝ := p.1 + p.2.1 + p.2.2
def f2 (p : P) : ℝ := p.1 - p.2.1 - p.2.2
def f3 (p : P) : ℝ := -p.1 + p.2.1 - p.2.2
def f4 (p : P) : ℝ := -p.1 - p.2.1 + p.2.2

/-- The regular DICTO Heptahedron: seven half-spaces (3 triangles, 3 pentagons, 1 hexagon). -/
def H0 : Set P := {p | f1 p ≤ 6 ∧ f2 p ≤ 0 ∧ f3 p ≤ 0 ∧ f4 p ≤ 0 ∧ -f2 p ≤ 4 ∧ -f3 p ≤ 4 ∧ -f4 p ≤ 4}
/-- Its point reflection through `(2, 2, 2)`. -/
def HI0 : Set P := {p | -f1 p ≤ -6 ∧ f2 p ≤ 0 ∧ f3 p ≤ 0 ∧ f4 p ≤ 0 ∧ -f2 p ≤ 4 ∧ -f3 p ≤ 4 ∧ -f4 p ≤ 4}
/-- Interiors: the strict inequalities. -/
def H0o : Set P := {p | f1 p < 6 ∧ f2 p < 0 ∧ f3 p < 0 ∧ f4 p < 0 ∧ -f2 p < 4 ∧ -f3 p < 4 ∧ -f4 p < 4}
def HI0o : Set P := {p | -f1 p < -6 ∧ f2 p < 0 ∧ f3 p < 0 ∧ f4 p < 0 ∧ -f2 p < 4 ∧ -f3 p < 4 ∧ -f4 p < 4}

/-- The translation lattice: even vectors with coordinate sum divisible by 4. -/
def fcc : Set (ℤ × ℤ × ℤ) := {t | Even t.1 ∧ Even t.2.1 ∧ Even t.2.2 ∧ (4 : ℤ) ∣ t.1 + t.2.1 + t.2.2}

def shift (p : P) (t : ℤ × ℤ × ℤ) : P := (p.1 - t.1, p.2.1 - t.2.1, p.2.2 - t.2.2)

theorem HI0_eq_reflect : HI0 = {p | ((4 : ℝ) - p.1, (4 : ℝ) - p.2.1, (4 : ℝ) - p.2.2) ∈ H0} := by
  ext p; simp only [HI0, H0, Set.mem_ofPred_eq, f1, f2, f3, f4]
  constructor <;> rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩ <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- **Cover.** Every point lies in a translate of `H0` or of `HI0`. -/
theorem cover (p : P) : ∃ t ∈ fcc, shift p t ∈ H0 ∨ shift p t ∈ HI0 := by
  obtain ⟨a, ha, ha'⟩ : ∃ a : ℤ, (a : ℝ) ≤ (-f2 p) / 4 ∧ (-f2 p) / 4 < a + 1 :=
    ⟨_, Int.floor_le _, Int.lt_floor_add_one _⟩
  obtain ⟨b, hb, hb'⟩ : ∃ b : ℤ, (b : ℝ) ≤ (-f3 p) / 4 ∧ (-f3 p) / 4 < b + 1 :=
    ⟨_, Int.floor_le _, Int.lt_floor_add_one _⟩
  obtain ⟨c, hc, hc'⟩ : ∃ c : ℤ, (c : ℝ) ≤ (-f4 p) / 4 ∧ (-f4 p) / 4 < c + 1 :=
    ⟨_, Int.floor_le _, Int.lt_floor_add_one _⟩
  refine ⟨(2 * (b + c), 2 * (a + c), 2 * (a + b)), ⟨⟨b + c, by ring⟩, ⟨a + c, by ring⟩, ⟨a + b, by ring⟩, ⟨a + b + c, by ring⟩⟩, ?_⟩
  simp only [f2, f3, f4] at ha ha' hb hb' hc hc'
  by_cases h : f1 (shift p (2 * (b + c), 2 * (a + c), 2 * (a + b))) ≤ 6
  · left; refine ⟨h, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [shift, f2, f3, f4] <;> push_cast <;> linarith
  · right; push_neg at h
    refine ⟨by linarith, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [shift, f2, f3, f4] <;> push_cast <;> linarith

/-- The `u` coordinate of a lattice vector is a multiple of 4 (and likewise `v`, `w`). -/
theorem fcc_u {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (4 : ℤ) ∣ -t.1 + t.2.1 + t.2.2 ∧ (4 : ℤ) ∣ t.1 - t.2.1 + t.2.2 ∧ (4 : ℤ) ∣ t.1 + t.2.1 - t.2.2 := by
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
  refine ⟨⟨k - x, by omega⟩, ⟨k - y, by omega⟩, ⟨k - z, by omega⟩⟩

/-- Two lattice vectors with the same `u, v, w` coordinates in a window of width 4 are equal. -/
theorem eq_of_window {t s : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hs : s ∈ fcc)
    (hu : |((-t.1 + t.2.1 + t.2.2 : ℤ) : ℝ) - ((-s.1 + s.2.1 + s.2.2 : ℤ) : ℝ)| < 4)
    (hv : |((t.1 - t.2.1 + t.2.2 : ℤ) : ℝ) - ((s.1 - s.2.1 + s.2.2 : ℤ) : ℝ)| < 4)
    (hw : |((t.1 + t.2.1 - t.2.2 : ℤ) : ℝ) - ((s.1 + s.2.1 - s.2.2 : ℤ) : ℝ)| < 4) : t = s := by
  obtain ⟨⟨α, hα⟩, ⟨β, hβ⟩, ⟨γ, hγ⟩⟩ := fcc_u ht
  obtain ⟨⟨α', hα'⟩, ⟨β', hβ'⟩, ⟨γ', hγ'⟩⟩ := fcc_u hs
  rw [hα, hα'] at hu; rw [hβ, hβ'] at hv; rw [hγ, hγ'] at hw
  push_cast at hu hv hw
  have e1 : α = α' := by
    rw [abs_lt] at hu
    have h1 : α - α' < 1 := by exact_mod_cast (by push_cast; linarith : ((α - α' : ℤ) : ℝ) < 1)
    have h2 : α' - α < 1 := by exact_mod_cast (by push_cast; linarith : ((α' - α : ℤ) : ℝ) < 1)
    omega
  have e2 : β = β' := by
    rw [abs_lt] at hv
    have h1 : β - β' < 1 := by exact_mod_cast (by push_cast; linarith : ((β - β' : ℤ) : ℝ) < 1)
    have h2 : β' - β < 1 := by exact_mod_cast (by push_cast; linarith : ((β' - β : ℤ) : ℝ) < 1)
    omega
  have e3 : γ = γ' := by
    rw [abs_lt] at hw
    have h1 : γ - γ' < 1 := by exact_mod_cast (by push_cast; linarith : ((γ - γ' : ℤ) : ℝ) < 1)
    have h2 : γ' - γ < 1 := by exact_mod_cast (by push_cast; linarith : ((γ' - γ : ℤ) : ℝ) < 1)
    omega
  subst e1 e2 e3
  obtain ⟨t1, t2, t3⟩ := t; obtain ⟨s1, s2, s3⟩ := s
  simp only at hα hβ hγ hα' hβ' hγ'
  ext <;> simp <;> omega

/-- **No overlaps.** The interiors of two different pieces of the tiling are disjoint. -/
theorem disjoint (p : P) {t s : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hs : s ∈ fcc) :
    (shift p t ∈ H0o → shift p s ∈ H0o → t = s) ∧ (shift p t ∈ HI0o → shift p s ∈ HI0o → t = s) ∧
      ¬ (shift p t ∈ H0o ∧ shift p s ∈ HI0o) := by
  have key : ∀ (A B : Set P), (A = H0o ∨ A = HI0o) → (B = H0o ∨ B = HI0o) → shift p t ∈ A → shift p s ∈ B → t = s := by
    intro A B hA hB h1 h2
    have g1 : -f2 (shift p t) > 0 ∧ -f2 (shift p t) < 4 ∧ -f3 (shift p t) > 0 ∧ -f3 (shift p t) < 4 ∧
        -f4 (shift p t) > 0 ∧ -f4 (shift p t) < 4 := by
      rcases hA with rfl | rfl <;> obtain ⟨_, a2, a3, a4, a5, a6, a7⟩ := h1 <;> exact ⟨by linarith, a5, by linarith, a6, by linarith, a7⟩
    have g2 : -f2 (shift p s) > 0 ∧ -f2 (shift p s) < 4 ∧ -f3 (shift p s) > 0 ∧ -f3 (shift p s) < 4 ∧
        -f4 (shift p s) > 0 ∧ -f4 (shift p s) < 4 := by
      rcases hB with rfl | rfl <;> obtain ⟨_, a2, a3, a4, a5, a6, a7⟩ := h2 <;> exact ⟨by linarith, a5, by linarith, a6, by linarith, a7⟩
    simp only [shift, f2, f3, f4] at g1 g2
    apply eq_of_window ht hs <;> rw [abs_lt] <;> push_cast <;> constructor <;> linarith
  refine ⟨fun h1 h2 => key _ _ (Or.inl rfl) (Or.inl rfl) h1 h2, fun h1 h2 => key _ _ (Or.inr rfl) (Or.inr rfl) h1 h2, ?_⟩
  rintro ⟨h1, h2⟩
  have e := key _ _ (Or.inl rfl) (Or.inr rfl) h1 h2
  subst e
  exact absurd (lt_trans h1.1 (by linarith [h2.1])) (lt_irrefl _)

end DictoHeptahedra
