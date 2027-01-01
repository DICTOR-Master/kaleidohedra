/-
# The distances from the centre: tetrahedron and icosahedron, Proposition 3(a)

Heptahedra counts paper, Proposition 3(a), the part stated for every even n. 1 January 2027. With Claude (Anthropic).

`dists B n`: the distinct distances from O of the corners of whole shell n of the build B (three times the paper's, as in
`Gluing`). With s = Σtᵢ and Q = Σtᵢ² a corner has squared distance 4Q − s² in the tetrahedron build and 2Q + φs² in the
icosahedron build. φ is irrational, so the second fixes (Q, s); for even n the first does too, by residues modulo 16.

* `distances_even`: for every even n both builds have the same number of distances, the number of pairs (Q, s).
* `distances_le`: for every n the tetrahedron build has at most as many as the icosahedron build.

Not here: the rest of Proposition 3(a) (fewer at every odd n computed, to 99; n = 1 is checked below), 3(b), which rests on
the theorems of Landau and Bernays on numbers represented by a binary quadratic form, and 3(c).
-/
import HeptaCounts.Gluing
open Finset HeptaAngles

namespace HeptaCells

/-- the distance from O -/
noncomputable def len (x : R3) : ℝ := Real.sqrt (x.1 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2)
/-- the corners of whole shell n in one cone, as triples -/
def pts3 (n : ℕ) : Finset P3 := (shellCells corners0 n).biUnion id
/-- the distinct distances from O of the corners of whole shell n -/
noncomputable def dists (B : List Tet) (n : ℕ) : Finset ℝ :=
  (B.toFinset ×ˢ pts3 n).image (fun x => len (evV (lin x.1 x.2.1 x.2.2.1 x.2.2.2)))

def Q2 (p : P3) : ℕ := p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2

theorem gram_tet : ∀ T ∈ tetBody, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then (3, 0) else (-1, 0) := by decide +kernel
theorem gram_ico : ∀ T ∈ icoBody, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then (2, 1) else (0, 1) := by decide +kernel

theorem normSq_lin (T : Tet) (p : P3) {d e : ZP} (h : ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then d else e) :
    (evV (lin T p.1 p.2.1 p.2.2)).1 ^ 2 + (evV (lin T p.1 p.2.1 p.2.2)).2.1 ^ 2 + (evV (lin T p.1 p.2.1 p.2.2)).2.2 ^ 2 =
      (ev d - ev e) * (Q2 p : ℝ) + ev e * (s3 p : ℝ) ^ 2 := by
  have h' : ∀ i j, ev (zvDot (g3 T i) (g3 T j)) = ev (if i = j then d else e) := fun i j => by rw [h]
  have h00 := h' 0 0; have h11 := h' 1 1; have h22 := h' 2 2; have h01 := h' 0 1; have h02 := h' 0 2; have h12 := h' 1 2
  simp [zvDot] at h00 h11 h22 h01 h02 h12
  simp only [evV, lin, zvAdd, zvZsmul, ev_add, ev_zsmul, Q2, s3]
  push_cast
  linear_combination (p.1 : ℝ) ^ 2 * h00 + (p.2.1 : ℝ) ^ 2 * h11 + (p.2.2 : ℝ) ^ 2 * h22 + 2 * (p.1 : ℝ) * p.2.1 * h01
    + 2 * (p.1 : ℝ) * p.2.2 * h02 + 2 * (p.2.1 : ℝ) * p.2.2 * h12

theorem dists_eq {B : List Tet} (hne : B ≠ []) {d e : ZP}
    (h : ∀ T ∈ B, ∀ i j, zvDot (g3 T i) (g3 T j) = if i = j then d else e) (n : ℕ) :
    dists B n = (pts3 n).image (fun p => Real.sqrt ((ev d - ev e) * (Q2 p : ℝ) + ev e * (s3 p : ℝ) ^ 2)) := by
  ext x
  simp only [dists, mem_image, mem_product, List.mem_toFinset]
  constructor
  · rintro ⟨⟨T, p⟩, ⟨hT, hp⟩, rfl⟩; exact ⟨p, hp, by rw [len, normSq_lin T p (h T hT)]⟩
  · rintro ⟨p, hp, rfl⟩
    obtain ⟨T, hT⟩ := List.exists_mem_of_ne_nil B hne
    exact ⟨(T, p), ⟨hT, hp⟩, by rw [len, normSq_lin T p (h T hT)]⟩

/-- Proposition 1 as needed here: a corner has all entries even and level 2n, 2n + 2 or 2n + 4, or exactly one odd entry and
level 2n + 1 or 2n + 3 -/
theorem pts3_par {n : ℕ} {p : P3} (hp : p ∈ pts3 n) :
    (p.1 % 2 = 0 ∧ p.2.1 % 2 = 0 ∧ p.2.2 % 2 = 0 ∧ (s3 p = 2 * n ∨ s3 p = 2 * n + 2 ∨ s3 p = 2 * n + 4)) ∨
    (p.1 % 2 + p.2.1 % 2 + p.2.2 % 2 = 1 ∧ (s3 p = 2 * n + 1 ∨ s3 p = 2 * n + 3)) := by
  simp only [pts3, mem_biUnion, id, shellCells_eq, mem_cellsOf, mem_layer', mem_layerD'] at hp
  obtain ⟨c, h, hc⟩ := hp
  obtain ⟨m1, m2, m3⟩ := p
  rcases h with ⟨⟨a, b, c'⟩, hm, o, ho, rfl⟩ | ⟨⟨a, b, c'⟩, hm, o, ho, rfl⟩ <;>
  · simp only [corners0, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [tr, add3, dbl, refl2, s3] at hc hm ⊢ <;> omega

theorem sq_mod (a : ℕ) : a % 2 = 0 → ∃ r, a ^ 2 = 4 * r ∧ r % 2 = (a / 2) % 2 := by
  intro h
  obtain ⟨b, rfl⟩ : ∃ b, a = 2 * b := ⟨a / 2, by omega⟩
  refine ⟨b ^ 2, by ring, ?_⟩
  rw [Nat.mul_div_cancel_left _ (by norm_num), Nat.pow_mod]
  rcases Nat.mod_two_eq_zero_or_one b with h | h <;> rw [h]
theorem sq_mod1 (a : ℕ) : a % 2 = 1 → ∃ r, a ^ 2 = 4 * r + 1 := by
  intro h
  obtain ⟨b, rfl⟩ : ∃ b, a = 2 * b + 1 := ⟨a / 2, by omega⟩
  exact ⟨b ^ 2 + b, by ring⟩

theorem even_Q {p : P3} (h : p.1 % 2 = 0 ∧ p.2.1 % 2 = 0 ∧ p.2.2 % 2 = 0) : ∃ R, Q2 p = 4 * R ∧ R % 2 = (s3 p / 2) % 2 := by
  obtain ⟨r1, e1, f1⟩ := sq_mod _ h.1; obtain ⟨r2, e2, f2⟩ := sq_mod _ h.2.1; obtain ⟨r3, e3, f3⟩ := sq_mod _ h.2.2
  exact ⟨r1 + r2 + r3, by rw [Q2, e1, e2, e3]; ring, by simp only [s3]; omega⟩
theorem odd_Q {p : P3} (h : p.1 % 2 + p.2.1 % 2 + p.2.2 % 2 = 1) : ∃ K, Q2 p = 4 * K + 1 := by
  rcases Nat.mod_two_eq_zero_or_one p.1 with h1 | h1 <;> rcases Nat.mod_two_eq_zero_or_one p.2.1 with h2 | h2 <;>
    rcases Nat.mod_two_eq_zero_or_one p.2.2 with h3 | h3 <;> rw [h1, h2, h3] at h <;> try omega
  · obtain ⟨r1, e1, -⟩ := sq_mod _ h1; obtain ⟨r2, e2, -⟩ := sq_mod _ h2; obtain ⟨r3, e3⟩ := sq_mod1 _ h3
    exact ⟨r1 + r2 + r3, by rw [Q2, e1, e2, e3]; ring⟩
  · obtain ⟨r1, e1, -⟩ := sq_mod _ h1; obtain ⟨r2, e2⟩ := sq_mod1 _ h2; obtain ⟨r3, e3, -⟩ := sq_mod _ h3
    exact ⟨r1 + r2 + r3, by rw [Q2, e1, e2, e3]; ring⟩
  · obtain ⟨r1, e1⟩ := sq_mod1 _ h1; obtain ⟨r2, e2, -⟩ := sq_mod _ h2; obtain ⟨r3, e3, -⟩ := sq_mod _ h3
    exact ⟨r1 + r2 + r3, by rw [Q2, e1, e2, e3]; ring⟩

/-- for even n the number 4Q − s² of a corner of whole shell n fixes Q and s -/
theorem tet_fix {n : ℕ} (hn : Even n) {p q : P3} (hp : p ∈ pts3 n) (hq : q ∈ pts3 n)
    (h : 4 * (Q2 p : ℤ) - (s3 p : ℤ) ^ 2 = 4 * (Q2 q : ℤ) - (s3 q : ℤ) ^ 2) : Q2 p = Q2 q ∧ s3 p = s3 q := by
  obtain ⟨k, hk⟩ := hn
  rcases pts3_par hp with ⟨a1, a2, a3, ha⟩ | ⟨a1, ha⟩ <;> rcases pts3_par hq with ⟨b1, b2, b3, hb⟩ | ⟨b1, hb⟩
  · obtain ⟨R, eR, fR⟩ := even_Q ⟨a1, a2, a3⟩; obtain ⟨R', eR', fR'⟩ := even_Q ⟨b1, b2, b3⟩
    rw [eR, eR'] at h ⊢
    rcases ha with ha | ha | ha <;> rcases hb with hb | hb | hb <;> rw [ha] at h fR ⊢ <;> rw [hb] at h fR' ⊢ <;>
      push_cast at h <;> ring_nf at h <;> generalize (n : ℤ) ^ 2 = N at h <;> omega
  · obtain ⟨R, eR, fR⟩ := even_Q ⟨a1, a2, a3⟩; obtain ⟨K, eK⟩ := odd_Q b1
    exfalso; rw [eR, eK] at h
    rcases ha with ha | ha | ha <;> rcases hb with hb | hb <;> rw [ha, hb] at h <;>
      push_cast at h <;> ring_nf at h <;> generalize (n : ℤ) ^ 2 = N at h <;> omega
  · obtain ⟨R, eR, fR⟩ := even_Q ⟨b1, b2, b3⟩; obtain ⟨K, eK⟩ := odd_Q a1
    exfalso; rw [eR, eK] at h
    rcases ha with ha | ha <;> rcases hb with hb | hb | hb <;> rw [ha, hb] at h <;>
      push_cast at h <;> ring_nf at h <;> generalize (n : ℤ) ^ 2 = N at h <;> omega
  · obtain ⟨K, eK⟩ := odd_Q a1; obtain ⟨K', eK'⟩ := odd_Q b1
    rw [eK, eK'] at h ⊢
    rcases ha with ha | ha <;> rcases hb with hb | hb <;> rw [ha] at h ⊢ <;> rw [hb] at h ⊢ <;>
      push_cast at h <;> ring_nf at h <;> generalize (n : ℤ) ^ 2 = N at h <;> omega

/-- the distinct pairs (Q, s) of the corners of whole shell n -/
def pairsQs (n : ℕ) : Finset (ℕ × ℕ) := (pts3 n).image (fun p => (Q2 p, s3 p))

theorem ico_eval (p : P3) : (ev (2, 1) - ev (0, 1)) * (Q2 p : ℝ) + ev (0, 1) * (s3 p : ℝ) ^ 2
    = ev (2 * (Q2 p : ℤ), (s3 p : ℤ) ^ 2) := by simp only [ev]; push_cast; ring
theorem tet_eval (p : P3) : (ev (3, 0) - ev (-1, 0)) * (Q2 p : ℝ) + ev (-1, 0) * (s3 p : ℝ) ^ 2
    = ((4 * (Q2 p : ℤ) - (s3 p : ℤ) ^ 2 : ℤ) : ℝ) := by simp only [ev]; push_cast; ring

theorem tet_nonneg (p : P3) : 0 ≤ (4 * (Q2 p : ℤ) - (s3 p : ℤ) ^ 2 : ℤ) := by
  simp only [Q2, s3]; push_cast
  nlinarith [sq_nonneg ((p.1 : ℤ) - p.2.1), sq_nonneg ((p.1 : ℤ) - p.2.2), sq_nonneg ((p.2.1 : ℤ) - p.2.2), sq_nonneg (p.1 : ℤ),
    sq_nonneg (p.2.1 : ℤ), sq_nonneg (p.2.2 : ℤ)]

theorem card_ico (n : ℕ) : (dists icosahedron.body n).card = (pairsQs n).card := by
  rw [show icosahedron.body = icoBody from rfl, dists_eq (by decide +kernel) gram_ico, pairsQs]
  refine card_image_eq _ _ _ (fun p _ q _ => ?_)
  have h0 : ∀ p : P3, 0 ≤ ev (2 * (Q2 p : ℤ), (s3 p : ℤ) ^ 2) := fun p => by
    simp only [ev]; push_cast; have := Real.goldenRatio_pos; positivity
  simp only [ico_eval]
  rw [Real.sqrt_inj (h0 p) (h0 q), ev_injective.eq_iff, Prod.mk.injEq, Prod.mk.injEq]
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨by omega, by have h2 : (s3 p) ^ 2 = (s3 q) ^ 2 := by exact_mod_cast h2
                        exact Nat.pow_left_injective (n := 2) (by norm_num) h2⟩
  · rintro ⟨h1, h2⟩; rw [h1, h2]; exact ⟨rfl, rfl⟩

theorem tet_sqrt (p q : P3) : Real.sqrt ((ev (3, 0) - ev (-1, 0)) * (Q2 p : ℝ) + ev (-1, 0) * (s3 p : ℝ) ^ 2) =
    Real.sqrt ((ev (3, 0) - ev (-1, 0)) * (Q2 q : ℝ) + ev (-1, 0) * (s3 q : ℝ) ^ 2) ↔
    4 * (Q2 p : ℤ) - (s3 p : ℤ) ^ 2 = 4 * (Q2 q : ℤ) - (s3 q : ℤ) ^ 2 := by
  rw [tet_eval, tet_eval, Real.sqrt_inj (by exact_mod_cast tet_nonneg p) (by exact_mod_cast tet_nonneg q), Int.cast_inj]

/-- **Proposition 3(a)**, every even whole shell: the tetrahedron and the icosahedron build have the same number of
distances from the centre. -/
theorem distances_even {n : ℕ} (hn : Even n) :
    (dists tetrahedron.body n).card = (dists icosahedron.body n).card := by
  rw [card_ico, show tetrahedron.body = tetBody from rfl, dists_eq (by decide +kernel) gram_tet, pairsQs]
  refine card_image_eq _ _ _ (fun p hp q hq => ?_)
  rw [tet_sqrt, Prod.mk.injEq]
  exact ⟨tet_fix hn hp hq, fun ⟨h1, h2⟩ => by rw [h1, h2]⟩

/-- for every whole shell the tetrahedron build has at most as many distances as the icosahedron build -/
theorem distances_le (n : ℕ) : (dists tetrahedron.body n).card ≤ (dists icosahedron.body n).card := by
  rw [card_ico, show tetrahedron.body = tetBody from rfl, dists_eq (by decide +kernel) gram_tet, pairsQs]
  have : (pts3 n).image (fun p => Real.sqrt ((ev (3, 0) - ev (-1, 0)) * (Q2 p : ℝ) + ev (-1, 0) * (s3 p : ℝ) ^ 2)) =
      ((pts3 n).image (fun p => (Q2 p, s3 p))).image
        (fun y => Real.sqrt ((ev (3, 0) - ev (-1, 0)) * (y.1 : ℝ) + ev (-1, 0) * (y.2 : ℝ) ^ 2)) := by
    rw [image_image]; rfl
  rw [this]; exact card_image_le

/-- the tetrahedron's distances counted by the whole numbers 4Q − s² -/
theorem card_tet (n : ℕ) : (dists tetrahedron.body n).card =
    ((pts3 n).image (fun p => 4 * (Q2 p : ℤ) - (s3 p : ℤ) ^ 2)).card := by
  rw [show tetrahedron.body = tetBody from rfl, dists_eq (by decide +kernel) gram_tet]
  exact card_image_eq _ _ _ (fun p _ q _ => tet_sqrt p q)

/-- the first terms of Table 3: tetrahedron 3, 6, 14, 16; icosahedron 3, 8, 14, 20 -/
theorem table3_tetrahedron : ∀ n : Fin 4, (dists tetrahedron.body n).card = (![3, 6, 14, 16] : Fin 4 → ℕ) n := by
  intro n; rw [card_tet]; revert n; decide +kernel
theorem table3_icosahedron : ∀ n : Fin 4, (dists icosahedron.body n).card = (![3, 8, 14, 20] : Fin 4 → ℕ) n := by
  intro n; rw [card_ico]; revert n; decide +kernel
/-- control: the equality fails without "even": at n = 1 the numbers are 6 and 8 -/
theorem control_odd : ¬ ∀ n, (dists tetrahedron.body n).card = (dists icosahedron.body n).card := by
  intro h
  have h1 := h 1
  have a := table3_tetrahedron 1; have b := table3_icosahedron 1
  simp only [Fin.val_one] at a b
  rw [a, b] at h1; exact absurd h1 (by decide)

end HeptaCells

#print axioms HeptaCells.distances_even
#print axioms HeptaCells.distances_le
#print axioms HeptaCells.table3_tetrahedron
#print axioms HeptaCells.table3_icosahedron
#print axioms HeptaCells.control_odd
