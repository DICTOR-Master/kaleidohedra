module

public import Mathlib

@[expose] public section

/-!
# The DICTO Heptahedra in every diamond stacking: the layers and the turned tilings (paper #127, draft)

The regular heptahedron `H0` (the tetrahedron `(0,0,0), (3,3,0), (3,0,3), (0,3,3)` with three corners cut a third of the
way along the edges; Conway and Torquato's piece) tiles space with its point reflection `HI0` by the lattice `fcc` (paper #126,
Theorem 1; the definitions and the proofs of `cover` and `disjoint` are those of #126's module `Regular`).

Here (paper #127):
* `free_planes`, `free_planes_f3`, `free_planes_f4` (Proposition 1): every piece lies in one slab `4m - 4 ≤ s ≤ 4m` of
  `s = x - y - z` (and of the two other forms); `no_free_plane_f1`: no plane `x + y + z = c` is free.
* `rot`: the turn by 60° about the direction `(1, -1, -1)`, a rational matrix; it keeps `s`, keeps squared distances, has
  order 6; `turn M`: the same turn about the line through `M`.
* `turned_cover`, `turned_disjoint` (Theorem 2 (a), in general): moving the pieces of each slab by any bijection that keeps `s`
  gives again a cover of space whose open pieces do not overlap.
* `word_tiling` (Theorem 2 (a)): for every word in c and h (`w : ℕ → Bool`, `true` = h) and every choice of axes, turning
  everything above each h plane by 60° gives a tiling, each tile an exact copy (by a motion keeping squared distances) of a piece.

With Claude (Anthropic).
-/

namespace DictoStacking

abbrev P := ℝ × ℝ × ℝ

/-- The four face forms; `f2 = x - y - z` is the layer coordinate `s`. -/
def f1 (p : P) : ℝ := p.1 + p.2.1 + p.2.2
def f2 (p : P) : ℝ := p.1 - p.2.1 - p.2.2
def f3 (p : P) : ℝ := -p.1 + p.2.1 - p.2.2
def f4 (p : P) : ℝ := -p.1 - p.2.1 + p.2.2

/-- The regular heptahedron (Conway and Torquato): seven half-spaces (3 triangles, 3 pentagons, 1 hexagon). -/
def H0 : Set P := {p | f1 p ≤ 6 ∧ f2 p ≤ 0 ∧ f3 p ≤ 0 ∧ f4 p ≤ 0 ∧ -f2 p ≤ 4 ∧ -f3 p ≤ 4 ∧ -f4 p ≤ 4}
/-- Its point reflection through `(2, 2, 2)`. -/
def HI0 : Set P := {p | -f1 p ≤ -6 ∧ f2 p ≤ 0 ∧ f3 p ≤ 0 ∧ f4 p ≤ 0 ∧ -f2 p ≤ 4 ∧ -f3 p ≤ 4 ∧ -f4 p ≤ 4}
/-- Open pieces: the strict inequalities. -/
def H0o : Set P := {p | f1 p < 6 ∧ f2 p < 0 ∧ f3 p < 0 ∧ f4 p < 0 ∧ -f2 p < 4 ∧ -f3 p < 4 ∧ -f4 p < 4}
def HI0o : Set P := {p | -f1 p < -6 ∧ f2 p < 0 ∧ f3 p < 0 ∧ f4 p < 0 ∧ -f2 p < 4 ∧ -f3 p < 4 ∧ -f4 p < 4}

/-- The translation lattice: even vectors with coordinate sum divisible by 4. -/
def fcc : Set (ℤ × ℤ × ℤ) := {t | Even t.1 ∧ Even t.2.1 ∧ Even t.2.2 ∧ (4 : ℤ) ∣ t.1 + t.2.1 + t.2.2}

def shift (p : P) (t : ℤ × ℤ × ℤ) : P := (p.1 - t.1, p.2.1 - t.2.1, p.2.2 - t.2.2)

/-! ## The regular tiling (from #126) -/

theorem fcc_u {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (4 : ℤ) ∣ -t.1 + t.2.1 + t.2.2 ∧ (4 : ℤ) ∣ t.1 - t.2.1 + t.2.2 ∧ (4 : ℤ) ∣ t.1 + t.2.1 - t.2.2 := by
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
  refine ⟨⟨k - x, by omega⟩, ⟨k - y, by omega⟩, ⟨k - z, by omega⟩⟩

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

/-- **No overlaps** in the regular tiling (#126). -/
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

/-- **Cover, inside a chosen slab.** A point with `4m - 4 ≤ s ≤ 4m` lies in a piece of that slab: a translate by a lattice
vector with `s = 4m`. (The cover of #126, with the slab chosen: on a plane `s = 4m` either neighbouring slab will do.) -/
theorem cover_slab (p : P) (m : ℤ) (h1 : 4 * (m : ℝ) - 4 ≤ f2 p) (h2 : f2 p ≤ 4 * (m : ℝ)) :
    ∃ t ∈ fcc, t.1 - t.2.1 - t.2.2 = 4 * m ∧ (shift p t ∈ H0 ∨ shift p t ∈ HI0) := by
  obtain ⟨b, hb, hb'⟩ : ∃ b : ℤ, (b : ℝ) ≤ (-f3 p) / 4 ∧ (-f3 p) / 4 < b + 1 :=
    ⟨_, Int.floor_le _, Int.lt_floor_add_one _⟩
  obtain ⟨c, hc, hc'⟩ : ∃ c : ℤ, (c : ℝ) ≤ (-f4 p) / 4 ∧ (-f4 p) / 4 < c + 1 :=
    ⟨_, Int.floor_le _, Int.lt_floor_add_one _⟩
  set a : ℤ := -m with hadef
  have ha : (a : ℝ) ≤ (-f2 p) / 4 := by rw [hadef]; push_cast; linarith
  have ha' : (-f2 p) / 4 ≤ (a : ℝ) + 1 := by rw [hadef]; push_cast; linarith
  refine ⟨(2 * (b + c), 2 * (a + c), 2 * (a + b)), ⟨⟨b + c, by ring⟩, ⟨a + c, by ring⟩, ⟨a + b, by ring⟩, ⟨a + b + c, by ring⟩⟩,
    by simp only; rw [hadef]; ring, ?_⟩
  simp only [f2, f3, f4] at ha ha' hb hb' hc hc'
  by_cases h : f1 (shift p (2 * (b + c), 2 * (a + c), 2 * (a + b))) ≤ 6
  · left; refine ⟨h, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [shift, f2, f3, f4] <;> push_cast <;> linarith
  · right; push Not at h
    refine ⟨by linarith, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [shift, f2, f3, f4] <;> push_cast <;> linarith

/-! ## Proposition 1: free planes -/

/-- `s = x - y - z` of a lattice vector is a multiple of 4. -/
theorem fcc_f2 {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) : (4 : ℤ) ∣ t.1 - t.2.1 - t.2.2 := by
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
  exact ⟨k - y - z, by omega⟩

theorem f2_shift (p : P) (t : ℤ × ℤ × ℤ) : f2 (shift p t) = f2 p - ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) := by
  simp only [f2, shift]; push_cast; ring

/-- **Proposition 1 (free planes).** The piece at lattice vector `t` lies in the slab `s(t) - 4 ≤ s ≤ s(t)`, and `s(t)` is a
multiple of 4: no piece crosses a plane `x - y - z = 4m`. -/
theorem free_planes {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) {p : P} (hp : shift p t ∈ H0 ∨ shift p t ∈ HI0) :
    (4 : ℤ) ∣ t.1 - t.2.1 - t.2.2 ∧
      ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) - 4 ≤ f2 p ∧ f2 p ≤ ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) := by
  have key : -4 ≤ f2 (shift p t) ∧ f2 (shift p t) ≤ 0 := by
    rcases hp with h | h
    · exact ⟨by linarith [h.2.2.2.2.1], h.2.1⟩
    · exact ⟨by linarith [h.2.2.2.2.1], h.2.1⟩
  rw [f2_shift] at key
  exact ⟨fcc_f2 ht, by linarith [key.1], by linarith [key.2]⟩

/-- The same for `-x + y - z`. -/
theorem free_planes_f3 {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) {p : P} (hp : shift p t ∈ H0 ∨ shift p t ∈ HI0) :
    (4 : ℤ) ∣ -t.1 + t.2.1 - t.2.2 ∧
      ((-t.1 + t.2.1 - t.2.2 : ℤ) : ℝ) - 4 ≤ f3 p ∧ f3 p ≤ ((-t.1 + t.2.1 - t.2.2 : ℤ) : ℝ) := by
  have key : -4 ≤ f3 (shift p t) ∧ f3 (shift p t) ≤ 0 := by
    rcases hp with h | h
    · exact ⟨by linarith [h.2.2.2.2.2.1], h.2.2.1⟩
    · exact ⟨by linarith [h.2.2.2.2.2.1], h.2.2.1⟩
  have hdiv : (4 : ℤ) ∣ -t.1 + t.2.1 - t.2.2 := by
    obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
    exact ⟨k - x - z, by omega⟩
  simp only [f3, shift] at key
  refine ⟨hdiv, ?_, ?_⟩ <;> simp only [f3] <;> push_cast <;> linarith [key.1, key.2]

/-- The same for `-x - y + z`. -/
theorem free_planes_f4 {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) {p : P} (hp : shift p t ∈ H0 ∨ shift p t ∈ HI0) :
    (4 : ℤ) ∣ -t.1 - t.2.1 + t.2.2 ∧
      ((-t.1 - t.2.1 + t.2.2 : ℤ) : ℝ) - 4 ≤ f4 p ∧ f4 p ≤ ((-t.1 - t.2.1 + t.2.2 : ℤ) : ℝ) := by
  have key : -4 ≤ f4 (shift p t) ∧ f4 (shift p t) ≤ 0 := by
    rcases hp with h | h
    · exact ⟨by linarith [h.2.2.2.2.2.2], h.2.2.2.1⟩
    · exact ⟨by linarith [h.2.2.2.2.2.2], h.2.2.2.1⟩
  have hdiv : (4 : ℤ) ∣ -t.1 - t.2.1 + t.2.2 := by
    obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, ⟨k, hk⟩⟩ := ht
    exact ⟨k - x - y, by omega⟩
  simp only [f4, shift] at key
  refine ⟨hdiv, ?_, ?_⟩ <;> simp only [f4] <;> push_cast <;> linarith [key.1, key.2]

/-- **No free plane across `(1,1,1)`**, the direction of the pieces' axes: every plane `x + y + z = c` passes through the
inside of some piece. -/
theorem no_free_plane_f1 (c : ℝ) : ∃ t ∈ fcc, ∃ p : P, shift p t ∈ H0o ∧ f1 p = c := by
  set k : ℤ := ⌈c / 4⌉ - 1 with hk
  have hk1 : 4 * (k : ℝ) < c := by
    have := Int.ceil_lt_add_one (c / 4); rw [hk]; push_cast; linarith
  have hk2 : c ≤ 4 * (k : ℝ) + 4 := by
    have := Int.le_ceil (c / 4); rw [hk]; push_cast; linarith
  set e : ℝ := c - 4 * k with he
  refine ⟨(2 * k, 2 * k, 0), ⟨⟨k, by ring⟩, ⟨k, by ring⟩, ⟨0, by ring⟩, ⟨k, by ring⟩⟩,
    (e / 3 + 2 * k, e / 3 + 2 * k, e / 3), ?_, ?_⟩
  · refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp only [shift, f1, f2, f3, f4] <;> push_cast <;> linarith
  · simp only [f1]; rw [he]; ring

/-! ## The turn by 60° -/

/-- The turn by 60° about the direction `(1, -1, -1)`: the matrix `½ I + ½ [N]ₓ + ⅙ N Nᵀ`, `N = (1, -1, -1)`. -/
noncomputable def rot (p : P) : P :=
  ((2 * p.1 + p.2.1 - 2 * p.2.2) / 3, (-2 * p.1 + 2 * p.2.1 - p.2.2) / 3, (p.1 + 2 * p.2.1 + 2 * p.2.2) / 3)

/-- Its inverse (the transpose). -/
noncomputable def rotInv (p : P) : P :=
  ((2 * p.1 - 2 * p.2.1 + p.2.2) / 3, (p.1 + 2 * p.2.1 + 2 * p.2.2) / 3, (-2 * p.1 - p.2.1 + 2 * p.2.2) / 3)

theorem rot_rotInv (p : P) : rot (rotInv p) = p := by
  obtain ⟨x, y, z⟩ := p; simp only [rot, rotInv, Prod.mk.injEq]; refine ⟨?_, ?_, ?_⟩ <;> ring

theorem rotInv_rot (p : P) : rotInv (rot p) = p := by
  obtain ⟨x, y, z⟩ := p; simp only [rot, rotInv, Prod.mk.injEq]; refine ⟨?_, ?_, ?_⟩ <;> ring

/-- The turn fixes its axis `(1, -1, -1)`. -/
theorem rot_axis : rot (1, -1, -1) = (1, -1, -1) := by simp only [rot, Prod.mk.injEq]; norm_num

/-- The turn keeps the layer coordinate `s = x - y - z`. -/
theorem f2_rot (p : P) : f2 (rot p) = f2 p := by simp only [f2, rot]; ring

/-- The squared length. -/
def sq (p : P) : ℝ := p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2

/-- The turn keeps lengths. -/
theorem sq_rot (p : P) : sq (rot p) = sq p := by simp only [sq, rot]; ring

/-- Six turns are the identity: the turn is by 60° (its trace is 2, so its angle is 60°, and `rot^[3]` is not the identity). -/
theorem rot_six (p : P) : rot (rot (rot (rot (rot (rot p))))) = p := by
  obtain ⟨x, y, z⟩ := p; simp only [rot, Prod.mk.injEq]; refine ⟨?_, ?_, ?_⟩ <;> ring

theorem rot_three_ne : rot (rot (rot (1, 0, 0))) ≠ (1, 0, 0) := by
  simp only [rot, ne_eq, Prod.mk.injEq]; norm_num

/-- The turn about the line through `M` along `(1, -1, -1)`. -/
noncomputable def turn (M p : P) : P := M + rot (p - M)
noncomputable def turnInv (M p : P) : P := M + rotInv (p - M)

theorem f2_turn (M p : P) : f2 (turn M p) = f2 p := by
  obtain ⟨x, y, z⟩ := p; obtain ⟨a, b, c⟩ := M; simp only [turn, f2, rot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]; ring

theorem sq_turn (M p q : P) : sq (turn M p - turn M q) = sq (p - q) := by
  obtain ⟨x, y, z⟩ := p; obtain ⟨x', y', z'⟩ := q; obtain ⟨a, b, c⟩ := M
  simp only [sq, turn, rot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]; ring

/-- The turn as a bijection of space. -/
noncomputable def turnEquiv (M : P) : P ≃ P where
  toFun := turn M
  invFun := turnInv M
  left_inv p := by
    obtain ⟨x, y, z⟩ := p; obtain ⟨a, b, c⟩ := M
    simp only [turn, turnInv, rot, rotInv, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub, Prod.mk.injEq, Prod.mk_add_mk,
      Prod.mk_sub_mk]; refine ⟨?_, ?_, ?_⟩ <;> ring
  right_inv p := by
    obtain ⟨x, y, z⟩ := p; obtain ⟨a, b, c⟩ := M
    simp only [turn, turnInv, rot, rotInv, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub, Prod.mk.injEq, Prod.mk_add_mk,
      Prod.mk_sub_mk]; refine ⟨?_, ?_, ?_⟩ <;> ring

/-! ## Theorem 2 (a), in general: move each layer by a motion that keeps its slab -/

section Turned

variable (g : ℤ → P ≃ P) (hg : ∀ m p, f2 (g m p) = f2 p)

/-- The slab index of a lattice vector: `x - y - z = 4 · idx`. -/
def idx (t : ℤ × ℤ × ℤ) : ℤ := (t.1 - t.2.1 - t.2.2) / 4

include hg in
theorem f2_symm (m : ℤ) (p : P) : f2 ((g m).symm p) = f2 p := by
  have := hg m ((g m).symm p); rw [Equiv.apply_symm_apply] at this; exact this.symm

include hg in
/-- **Cover.** Every point lies in a moved piece: the piece at `t` (of `H0` or `HI0`) moved by the motion of its slab. -/
theorem turned_cover (p : P) :
    ∃ t ∈ fcc, shift ((g (idx t)).symm p) t ∈ H0 ∨ shift ((g (idx t)).symm p) t ∈ HI0 := by
  set m : ℤ := ⌈f2 p / 4⌉ with hm
  have h1 : 4 * (m : ℝ) - 4 ≤ f2 p := by
    have := Int.ceil_lt_add_one (f2 p / 4); rw [hm]; linarith
  have h2 : f2 p ≤ 4 * (m : ℝ) := by
    have := Int.le_ceil (f2 p / 4); rw [hm]; linarith
  set q := (g m).symm p with hq
  have hfq : f2 q = f2 p := f2_symm g hg m p
  obtain ⟨t, ht, hts, hmem⟩ := cover_slab q m (by rw [hfq]; exact h1) (by rw [hfq]; exact h2)
  have hidx : idx t = m := by simp only [idx]; rw [hts]; omega
  exact ⟨t, ht, by rw [hidx]; exact hmem⟩

include hg in
/-- An open moved piece lies strictly inside its slab. -/
theorem open_in_slab {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) {p : P}
    (hp : shift ((g (idx t)).symm p) t ∈ H0o ∨ shift ((g (idx t)).symm p) t ∈ HI0o) :
    ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) - 4 < f2 p ∧ f2 p < ((t.1 - t.2.1 - t.2.2 : ℤ) : ℝ) := by
  have key : -4 < f2 (shift ((g (idx t)).symm p) t) ∧ f2 (shift ((g (idx t)).symm p) t) < 0 := by
    rcases hp with h | h
    · exact ⟨by linarith [h.2.2.2.2.1], h.2.1⟩
    · exact ⟨by linarith [h.2.2.2.2.1], h.2.1⟩
  rw [f2_shift, f2_symm g hg] at key
  exact ⟨by linarith [key.1], by linarith [key.2]⟩

include hg in
/-- **No overlaps.** Two different moved pieces have disjoint open pieces. -/
theorem turned_disjoint (p : P) {t s : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (hs : s ∈ fcc) :
    (shift ((g (idx t)).symm p) t ∈ H0o → shift ((g (idx s)).symm p) s ∈ H0o → t = s) ∧
    (shift ((g (idx t)).symm p) t ∈ HI0o → shift ((g (idx s)).symm p) s ∈ HI0o → t = s) ∧
    ¬ (shift ((g (idx t)).symm p) t ∈ H0o ∧ shift ((g (idx s)).symm p) s ∈ HI0o) := by
  -- both open pieces lie strictly inside their slabs, so the slabs are the same and so is the motion
  have same : (shift ((g (idx t)).symm p) t ∈ H0o ∨ shift ((g (idx t)).symm p) t ∈ HI0o) →
      (shift ((g (idx s)).symm p) s ∈ H0o ∨ shift ((g (idx s)).symm p) s ∈ HI0o) → idx t = idx s := by
    intro a b
    obtain ⟨a1, a2⟩ := open_in_slab g hg ht a
    obtain ⟨b1, b2⟩ := open_in_slab g hg hs b
    obtain ⟨u, hu⟩ := fcc_f2 ht; obtain ⟨v, hv⟩ := fcc_f2 hs
    rw [hu] at a1 a2; rw [hv] at b1 b2; push_cast at a1 a2 b1 b2
    have e1 : u - v < 1 := by exact_mod_cast (by push_cast; linarith : ((u - v : ℤ) : ℝ) < 1)
    have e2 : v - u < 1 := by exact_mod_cast (by push_cast; linarith : ((v - u : ℤ) : ℝ) < 1)
    simp only [idx]; rw [hu, hv]; omega
  refine ⟨fun h1 h2 => ?_, fun h1 h2 => ?_, fun ⟨h1, h2⟩ => ?_⟩
  · have e := same (Or.inl h1) (Or.inl h2); rw [e] at h1; exact (disjoint _ ht hs).1 h1 h2
  · have e := same (Or.inr h1) (Or.inr h2); rw [e] at h1; exact (disjoint _ ht hs).2.1 h1 h2
  · have e := same (Or.inl h1) (Or.inr h2); rw [e] at h1; exact (disjoint _ ht hs).2.2 ⟨h1, h2⟩

end Turned

/-! ## Theorem 2 (a): every word -/

/-- The motions for a word `w` (`true` = h) and axes through `M n`: `gw n` is the product of the turns at the h planes
`s = 4k`, `1 ≤ k ≤ n`; the layer between `s = 4(m - 1)` and `s = 4m` (slab index `m`) is moved by `gw (m - 1)`. -/
noncomputable def gw (w : ℕ → Bool) (M : ℕ → P) : ℕ → P ≃ P
  | 0 => Equiv.refl P
  | n + 1 => if w (n + 1) then (turnEquiv (M (n + 1))).trans (gw w M n) else gw w M n

theorem f2_gw (w : ℕ → Bool) (M : ℕ → P) (n : ℕ) (p : P) : f2 (gw w M n p) = f2 p := by
  induction n generalizing p with
  | zero => rfl
  | succ n ih =>
    simp only [gw]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact f2_turn _ _
    · exact ih p

theorem sq_gw (w : ℕ → Bool) (M : ℕ → P) (n : ℕ) (p q : P) : sq (gw w M n p - gw w M n q) = sq (p - q) := by
  induction n generalizing p q with
  | zero => rfl
  | succ n ih =>
    simp only [gw]; split
    · simp only [Equiv.trans_apply]; rw [ih]; exact sq_turn _ _ _
    · exact ih p q

/-- The motion of slab `m`: identity for `m ≤ 1`, else `gw (m - 1)`. -/
noncomputable def gZ (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) : P ≃ P := gw w M (m - 1).toNat

/-- **Theorem 2 (a).** For every word in c and h and every choice of axes, the turned pieces cover space, their open pieces do
not overlap, and each is moved by a motion keeping squared distances (an exact copy of `H0` or `HI0`, the point reflection of
`H0`). -/
theorem word_tiling (w : ℕ → Bool) (M : ℕ → P) :
    (∀ p : P, ∃ t ∈ fcc, shift ((gZ w M (idx t)).symm p) t ∈ H0 ∨ shift ((gZ w M (idx t)).symm p) t ∈ HI0) ∧
    (∀ (p : P) (t s : ℤ × ℤ × ℤ), t ∈ fcc → s ∈ fcc →
      (shift ((gZ w M (idx t)).symm p) t ∈ H0o → shift ((gZ w M (idx s)).symm p) s ∈ H0o → t = s) ∧
      (shift ((gZ w M (idx t)).symm p) t ∈ HI0o → shift ((gZ w M (idx s)).symm p) s ∈ HI0o → t = s) ∧
      ¬ (shift ((gZ w M (idx t)).symm p) t ∈ H0o ∧ shift ((gZ w M (idx s)).symm p) s ∈ HI0o)) ∧
    (∀ (m : ℤ) (p q : P), sq (gZ w M m p - gZ w M m q) = sq (p - q)) := by
  have hg : ∀ m p, f2 (gZ w M m p) = f2 p := fun m p => f2_gw w M _ p
  exact ⟨turned_cover (gZ w M) hg, fun p t s ht hs => turned_disjoint (gZ w M) hg p ht hs, fun m p q => sq_gw w M _ p q⟩

end DictoStacking
