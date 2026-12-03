module

public import Mathlib
public import DictoStacking.Compose

@[expose] public section

/-!
# Contacts: touching along a positive area (paper #127, Proposition 4, the geometry)

Two pieces *touch* when they have three common points not on a line (`touches`). Their intersection is convex, so this is
"touch along a positive area"; `noncol` is written with squared distances only (16 times the squared area of the triangle), so
that every motion keeping squared distances (up to a fixed factor) keeps it (`touches_image`).

The reference pieces (`refPiece e`, coordinates ×6, core `e` of the reference tiling `inTh`) are given by seven half-spaces: the
regular piece `H0` around its core (`SHn`), its point reflection (`SHIn`), and their 60° turns (`STHn`, `STHIn`: the normals turned,
scaled by 3).

* `not_noncol_of_line`: points on a line (two planes with independent normals) are never three non-collinear points; the
  certificate for "no contact".
* `refPiece_box`: a reference piece lies in the box of half-width 9 (regular) or 15 (turned) around its core.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh tH tHI)

/-- Three points not on a line: `4 |u|² |v|² - (2 u·v)² ≠ 0` for `u = b - a`, `v = c - a`, written with squared distances. -/
def noncol (a b c : P) : Prop :=
  4 * sq (b - a) * sq (c - a) - (sq (b - a) + sq (c - a) - sq (c - b)) ^ 2 ≠ 0

/-- Two sets touch along a positive area: three common points not on a line. -/
def touches (A B : Set P) : Prop :=
  ∃ a b c : P, a ∈ A ∧ a ∈ B ∧ b ∈ A ∧ b ∈ B ∧ c ∈ A ∧ c ∈ B ∧ noncol a b c

/-- An integer linear form on space. -/
noncomputable def lin (n : Z3) (p : P) : ℝ := (n.1 : ℝ) * p.1 + (n.2.1 : ℝ) * p.2.1 + (n.2.2 : ℝ) * p.2.2

noncomputable def castZ (e : Z3) : P := ((e.1 : ℝ), (e.2.1 : ℝ), (e.2.2 : ℝ))

def crossZ (f g : Z3) : Z3 := (f.2.1 * g.2.2 - f.2.2 * g.2.1, f.2.2 * g.1 - f.1 * g.2.2, f.1 * g.2.1 - f.2.1 * g.1)

/-- The seven half-spaces of the regular piece around its core (×6): `n · y ≤ b`. -/
def SHn : List (Z3 × ℤ) := [((1, 1, 1), 9), ((1, -1, -1), 9), ((-1, 1, -1), 9), ((-1, -1, 1), 9), ((-1, 1, 1), 15),
  ((1, -1, 1), 15), ((1, 1, -1), 15)]
/-- Its point reflection. -/
def SHIn : List (Z3 × ℤ) := [((-1, -1, -1), 9), ((-1, 1, 1), 9), ((1, -1, 1), 9), ((1, 1, -1), 9), ((1, -1, -1), 15),
  ((-1, 1, -1), 15), ((-1, -1, 1), 15)]
/-- The turned pieces: `y ∈ rot S` iff `(R n) · y ≤ b`; normals `3 R n`, bounds `3 b`. -/
def STHn : List (Z3 × ℤ) := [((1, -1, 5), 27), ((3, -3, -3), 27), ((1, 5, -1), 27), ((-5, -1, -1), 27), ((-3, 3, 3), 45),
  ((-1, -5, 1), 45), ((5, 1, 1), 45)]
def STHIn : List (Z3 × ℤ) := [((-1, 1, -5), 27), ((-3, 3, 3), 27), ((-1, -5, 1), 27), ((5, 1, 1), 27), ((3, -3, -3), 45),
  ((1, 5, -1), 45), ((-5, -1, -1), 45)]

/-- The shape of the reference piece with core `e`, by the kind of core. -/
def shapeOf (e : Z3) : List (Z3 × ℤ) :=
  if sv e < 0 then (if sv e % 24 = 15 then SHn else SHIn) else (if sv e % 24 = 15 then STHn else STHIn)

/-- The reference piece with core `e`, in coordinates ×6. -/
def refPiece (e : Z3) : Set P := {p | ∀ nb ∈ shapeOf e, lin nb.1 (p - castZ e) ≤ nb.2}

/-! ## Points on a line -/

/-- Two vectors orthogonal to two independent vectors `f`, `g` are parallel: their cross product is zero. -/
theorem cross_zero_aux (f1 f2 f3 g1 g2 g3 u1 u2 u3 v1 v2 v3 : ℝ)
    (hN : (f2 * g3 - f3 * g2) ^ 2 + (f3 * g1 - f1 * g3) ^ 2 + (f1 * g2 - f2 * g1) ^ 2 ≠ 0)
    (fu : f1 * u1 + f2 * u2 + f3 * u3 = 0) (gu : g1 * u1 + g2 * u2 + g3 * u3 = 0)
    (fv : f1 * v1 + f2 * v2 + f3 * v3 = 0) (gv : g1 * v1 + g2 * v2 + g3 * v3 = 0) :
    u2 * v3 - u3 * v2 = 0 ∧ u3 * v1 - u1 * v3 = 0 ∧ u1 * v2 - u2 * v1 = 0 := by
  obtain ⟨n1, hn1⟩ : ∃ n1, n1 = f2 * g3 - f3 * g2 := ⟨_, rfl⟩
  obtain ⟨n2, hn2⟩ : ∃ n2, n2 = f3 * g1 - f1 * g3 := ⟨_, rfl⟩
  obtain ⟨n3, hn3⟩ : ∃ n3, n3 = f1 * g2 - f2 * g1 := ⟨_, rfl⟩
  rw [← hn1, ← hn2, ← hn3] at hN
  -- u × n = f (u·g) - g (u·f) = 0, and the same for v
  have r1u : u2 * n3 - u3 * n2 = 0 := by linear_combination f1 * gu - g1 * fu + u2 * hn3 - u3 * hn2
  have r2u : u3 * n1 - u1 * n3 = 0 := by linear_combination f2 * gu - g2 * fu + u3 * hn1 - u1 * hn3
  have r3u : u1 * n2 - u2 * n1 = 0 := by linear_combination f3 * gu - g3 * fu + u1 * hn2 - u2 * hn1
  have r1v : v2 * n3 - v3 * n2 = 0 := by linear_combination f1 * gv - g1 * fv + v2 * hn3 - v3 * hn2
  have r2v : v3 * n1 - v1 * n3 = 0 := by linear_combination f2 * gv - g2 * fv + v3 * hn1 - v1 * hn3
  have r3v : v1 * n2 - v2 * n1 = 0 := by linear_combination f3 * gv - g3 * fv + v1 * hn2 - v2 * hn1
  have key : ∀ w : ℝ, w * n1 = 0 → w * n2 = 0 → w * n3 = 0 → w = 0 := by
    intro w h1 h2 h3
    have h : w ^ 2 * (n1 ^ 2 + n2 ^ 2 + n3 ^ 2) = 0 := by
      linear_combination (w * n1) * h1 + (w * n2) * h2 + (w * n3) * h3
    rcases mul_eq_zero.mp h with h | h
    · exact (pow_eq_zero_iff (by norm_num)).mp h
    · exact absurd h hN
  refine ⟨key _ ?_ ?_ ?_, key _ ?_ ?_ ?_, key _ ?_ ?_ ?_⟩
  · linear_combination u2 * r2v + u3 * r3v + v1 * r1u
  · linear_combination v2 * r1u - u2 * r1v
  · linear_combination v3 * r1u - u3 * r1v
  · linear_combination v1 * r2u - u1 * r2v
  · linear_combination u3 * r3v + u1 * r1v + v2 * r2u
  · linear_combination v3 * r2u - u3 * r2v
  · linear_combination v1 * r3u - u1 * r3v
  · linear_combination v2 * r3u - u2 * r3v
  · linear_combination u1 * r1v + u2 * r2v + v3 * r3u

/-- Points on two planes with independent normals lie on a line: no three of them are non-collinear (the certificate for
"no contact"). -/
theorem not_noncol_of_line (f g : Z3) (hfg : crossZ f g ≠ 0) (α β : ℝ) (a b c : P)
    (ha1 : lin f a = α) (ha2 : lin g a = β) (hb1 : lin f b = α) (hb2 : lin g b = β)
    (hc1 : lin f c = α) (hc2 : lin g c = β) : ¬ noncol a b c := by
  obtain ⟨f1, f2, f3⟩ := f; obtain ⟨g1, g2, g3⟩ := g
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; obtain ⟨c1, c2, c3⟩ := c
  simp only [lin] at ha1 ha2 hb1 hb2 hc1 hc2
  have hN : ((f2 : ℝ) * g3 - f3 * g2) ^ 2 + ((f3 : ℝ) * g1 - f1 * g3) ^ 2 + ((f1 : ℝ) * g2 - f2 * g1) ^ 2 ≠ 0 := by
    intro h0
    have s1 := sq_nonneg ((f2 : ℝ) * g3 - f3 * g2)
    have s2 := sq_nonneg ((f3 : ℝ) * g1 - f1 * g3)
    have s3 := sq_nonneg ((f1 : ℝ) * g2 - f2 * g1)
    have e1 : ((f2 : ℝ) * g3 - f3 * g2) ^ 2 = 0 := by linarith
    have e2 : ((f3 : ℝ) * g1 - f1 * g3) ^ 2 = 0 := by linarith
    have e3 : ((f1 : ℝ) * g2 - f2 * g1) ^ 2 = 0 := by linarith
    have z1 := (pow_eq_zero_iff (two_ne_zero)).mp e1
    have z2 := (pow_eq_zero_iff (two_ne_zero)).mp e2
    have z3 := (pow_eq_zero_iff (two_ne_zero)).mp e3
    apply hfg
    simp only [crossZ, Prod.mk_eq_zero]
    exact ⟨by exact_mod_cast z1, by exact_mod_cast z2, by exact_mod_cast z3⟩
  obtain ⟨w1, w2, w3⟩ := cross_zero_aux f1 f2 f3 g1 g2 g3 (b1 - a1) (b2 - a2) (b3 - a3) (c1 - a1) (c2 - a2) (c3 - a3) hN
    (by linarith) (by linarith) (by linarith) (by linarith)
  simp only [noncol, sq, Prod.mk_sub_mk, ne_eq, not_not]
  linear_combination (4 * ((b2 - a2) * (c3 - a3) - (b3 - a3) * (c2 - a2))) * w1 +
    (4 * ((b3 - a3) * (c1 - a1) - (b1 - a1) * (c3 - a3))) * w2 +
    (4 * ((b1 - a1) * (c2 - a2) - (b2 - a2) * (c1 - a1))) * w3

/-! ## Motions keep contacts -/

/-- A map scaling squared distances by a fixed nonzero factor keeps non-collinearity. -/
theorem noncol_image (φ : P → P) (k : ℝ) (hk : k ≠ 0) (hφ : ∀ x y, sq (φ x - φ y) = k * sq (x - y)) (a b c : P) :
    noncol (φ a) (φ b) (φ c) ↔ noncol a b c := by
  simp only [noncol, hφ]
  constructor
  · intro h h0; apply h; linear_combination k ^ 2 * h0
  · intro h h0; apply h
    have : k ^ 2 * (4 * sq (b - a) * sq (c - a) - (sq (b - a) + sq (c - a) - sq (c - b)) ^ 2) = 0 := by
      linear_combination h0
    rcases mul_eq_zero.mp this with h1 | h1
    · exact absurd ((pow_eq_zero_iff (by norm_num)).mp h1) hk
    · exact h1

/-- Contacts are kept by a one-to-one map scaling squared distances by a fixed nonzero factor. -/
theorem touches_image (φ : P → P) (hinj : Function.Injective φ) (k : ℝ) (hk : k ≠ 0)
    (hφ : ∀ x y, sq (φ x - φ y) = k * sq (x - y)) (A B : Set P) :
    touches (φ '' A) (φ '' B) ↔ touches A B := by
  constructor
  · rintro ⟨_, _, _, ⟨a, ha, rfl⟩, ⟨a', ha', haa⟩, ⟨b, hb, rfl⟩, ⟨b', hb', hbb⟩, ⟨c, hc, rfl⟩, ⟨c', hc', hcc⟩, hn⟩
    rw [hinj haa] at ha'; rw [hinj hbb] at hb'; rw [hinj hcc] at hc'
    exact ⟨a, b, c, ha, ha', hb, hb', hc, hc', (noncol_image φ k hk hφ a b c).mp hn⟩
  · rintro ⟨a, b, c, ha, ha', hb, hb', hc, hc', hn⟩
    exact ⟨φ a, φ b, φ c, ⟨a, ha, rfl⟩, ⟨a, ha', rfl⟩, ⟨b, hb, rfl⟩, ⟨b, hb', rfl⟩, ⟨c, hc, rfl⟩, ⟨c, hc', rfl⟩,
      (noncol_image φ k hk hφ a b c).mpr hn⟩

/-! ## The reference pieces -/

/-- A reference piece lies in the box of half-width 9 (regular) or 15 (turned) around its core. -/
theorem refPiece_box (e : Z3) (p : P) (hp : p ∈ refPiece e) :
    (sv e < 0 → (e.1 : ℝ) - 9 ≤ p.1 ∧ p.1 ≤ e.1 + 9 ∧ (e.2.1 : ℝ) - 9 ≤ p.2.1 ∧ p.2.1 ≤ e.2.1 + 9 ∧
      (e.2.2 : ℝ) - 9 ≤ p.2.2 ∧ p.2.2 ≤ e.2.2 + 9) ∧
    ((e.1 : ℝ) - 15 ≤ p.1 ∧ p.1 ≤ e.1 + 15 ∧ (e.2.1 : ℝ) - 15 ≤ p.2.1 ∧ p.2.1 ≤ e.2.1 + 15 ∧
      (e.2.2 : ℝ) - 15 ≤ p.2.2 ∧ p.2.2 ≤ e.2.2 + 15) := by
  obtain ⟨p1, p2, p3⟩ := p; obtain ⟨e1, e2, e3⟩ := e
  simp only [refPiece, Set.mem_ofPred_eq, shapeOf] at hp
  split_ifs at hp with hs h15 h15 <;>
    simp only [SHn, SHIn, STHn, STHIn, List.forall_mem_cons, List.forall_mem_nil, and_true, lin, castZ,
      Prod.mk_sub_mk] at hp <;> push_cast at hp <;>
    obtain ⟨q1, q2, q3, q4, q5, q6, q7⟩ := hp <;>
    refine ⟨fun _ => ⟨?_, ?_, ?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> first | linarith | (exfalso; omega)

/-- `inTh` and the shapes are invariant under the plane lattice `12 (j, j - i, i)`. -/
theorem sv_plane (x : Z3) (i j : ℤ) : sv (x + (12 * j, 12 * (j - i), 12 * i)) = sv x := by
  obtain ⟨a, b, c⟩ := x; simp only [sv, Prod.mk_add_mk]; ring

theorem tH_plane (x : Z3) (i j : ℤ) : tH (x + (12 * j, 12 * (j - i), 12 * i)) ↔ tH x := by
  obtain ⟨a, b, c⟩ := x; simp only [tH, Prod.mk_add_mk]; constructor <;> intro h <;> omega

theorem tHI_plane (x : Z3) (i j : ℤ) : tHI (x + (12 * j, 12 * (j - i), 12 * i)) ↔ tHI x := by
  obtain ⟨a, b, c⟩ := x; simp only [tHI, Prod.mk_add_mk]; constructor <;> intro h <;> omega

theorem inTh_plane (x : Z3) (i j : ℤ) : inTh (x + (12 * j, 12 * (j - i), 12 * i)) ↔ inTh x := by
  simp only [inTh, sv_plane, DictoBonds.reg_shift, tH_plane, tHI_plane]

theorem shapeOf_plane (x : Z3) (i j : ℤ) : shapeOf (x + (12 * j, 12 * (j - i), 12 * i)) = shapeOf x := by
  simp only [shapeOf, sv_plane]

theorem refPiece_shift (x d : Z3) (h : shapeOf (x + d) = shapeOf x) :
    refPiece (x + d) = (fun p => p + castZ d) '' refPiece x := by
  ext p
  simp only [refPiece, Set.mem_ofPred_eq, Set.mem_image, h]
  constructor
  · intro hp
    refine ⟨p - castZ d, fun nb hnb => ?_, by abel⟩
    have := hp nb hnb
    obtain ⟨d1, d2, d3⟩ := d; obtain ⟨x1, x2, x3⟩ := x; obtain ⟨p1, p2, p3⟩ := p
    simp only [lin, castZ, Prod.mk_add_mk, Prod.mk_sub_mk] at this ⊢; push_cast at this; linarith
  · rintro ⟨q, hq, rfl⟩ nb hnb
    have := hq nb hnb
    obtain ⟨d1, d2, d3⟩ := d; obtain ⟨x1, x2, x3⟩ := x; obtain ⟨q1, q2, q3⟩ := q
    simp only [lin, castZ, Prod.mk_add_mk, Prod.mk_sub_mk] at this ⊢; push_cast; linarith

theorem touches_shift (t : P) (A B : Set P) :
    touches ((fun p => p + t) '' A) ((fun p => p + t) '' B) ↔ touches A B :=
  touches_image _ (fun x y h => by simpa using h) 1 one_ne_zero
    (fun x y => by rw [one_mul, show x + t - (y + t) = x - y by abel]) A B

/-- Moving the base core by the plane lattice does not change which offsets touch. -/
theorem touches_plane (e v : Z3) (i j : ℤ) :
    touches (refPiece (e + (12 * j, 12 * (j - i), 12 * i))) (refPiece (e + (12 * j, 12 * (j - i), 12 * i) + v)) ↔
      touches (refPiece e) (refPiece (e + v)) := by
  rw [refPiece_shift e _ (shapeOf_plane e i j),
    show e + (12 * j, 12 * (j - i), 12 * i) + v = (e + v) + (12 * j, 12 * (j - i), 12 * i) by abel,
    refPiece_shift (e + v) _ (shapeOf_plane (e + v) i j), touches_shift]

end DictoStacking
