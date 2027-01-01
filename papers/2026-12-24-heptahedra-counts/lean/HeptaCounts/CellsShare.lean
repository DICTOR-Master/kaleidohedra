/-
# Theorem 4(b), complete: free, partly shared and wholly shared faces of whole shell n

Heptahedra counts paper, Theorem 4(b), for the tetrahedron, cube, octahedron, icosahedron and dodecahedron builds and
every n ≥ 0. 1 January 2027. With Claude (Anthropic).

The pieces of whole shell n in space: a centre tetrahedron T of the solid, moved (true) or turned (false), a position m
(`pcs`); `solid q` is the convex hull of its ten corners and `face q j` (j = 0, ..., 6) that of the corners of its j-th
face, subsets of ℝ³. A set `HasArea` when it holds three points not on a line; for a part of a flat face this is area > 0.

* `FreeF`: the face meets no other piece of the same whole shell in a set with area.
* `WholeF`: every point of the face lies on faces of other pieces of the same whole shell.
* `PartF`: it meets a face of another piece in a set with area, but not every point of it lies on such faces.

Main result: `theorem4b` (the numbers of the three kinds, every face of exactly one kind, a wholly shared face the face of
exactly one other piece, and the distinct faces); `theorem4b_kinds` (which faces they are). Proof: two pieces of one cone
are compared by a finite check of separating planes for the steps −1, 0, 1 (`check_near`) and by a coordinate plane for
longer steps; a face with area in common with a piece of another cone lies in their common wall (`cross_wall`), and there
it is a face of the piece at the matching position of that cone (`whole_of`); an inner point of every face outside the
walls lies in no other piece (`not_whole_of`).
-/
import HeptaCounts.Gluing
open Finset HeptaAngles

namespace HeptaCells

/-! ### Pieces and faces of whole shell n in space -/

/-- the ten corners of the moved (true) and of the turned (false) piece at the origin -/
def corn (b : Bool) : Finset P3 := if b then piece0.getD 0 ∅ else (piece0.getD 0 ∅).image refl2
/-- the seven faces of the moved and of the turned piece at the origin: 0, 1, 2 the pentagons, 3, 4, 5 the cut triangles,
6 the cut hexagon -/
def fc (b : Bool) (j : Fin 7) : Finset P3 := if b then faces0.getD j ∅ else (faces0.getD j ∅).image refl2

/-- a piece: its centre tetrahedron, moved (true) or turned (false), its position -/
abbrev Pc := Tet × Bool × P3
/-- the pieces of whole shell n in one cone: moved at a + b + c = n, turned at a + b + c = n − 1 -/
def conePcs (n : ℕ) : Finset (Bool × P3) := ({true} ×ˢ layer n) ∪ ({false} ×ˢ layerD n)
/-- the pieces of whole shell n -/
def pcs (B : List Tet) (n : ℕ) : Finset Pc := B.toFinset ×ˢ conePcs n
/-- the piece, as a solid in space -/
def solid (q : Pc) : Set R3 := poly q.1 (tr (dbl q.2.2) (corn q.2.1))
/-- the corners of its j-th face, in the frame of its cone -/
def fcell (q : Pc) (j : Fin 7) : Finset P3 := tr (dbl q.2.2) (fc q.2.1 j)
/-- its j-th face, as a polygon in space -/
def face (q : Pc) (j : Fin 7) : Set R3 := poly q.1 (fcell q j)
/-- the faces of the pieces of whole shell n, a piece and the number of its face: each face of each piece once -/
def faces (B : List Tet) (n : ℕ) : Finset (Pc × Fin 7) := pcs B n ×ˢ univ

/-- a set has area: it holds three points that are not on one line (for a convex plane set this is area > 0) -/
def HasArea (A : Set R3) : Prop := ∃ a ∈ A, ∃ b ∈ A, ∃ c ∈ A, ¬ Collinear ℝ ({a, b, c} : Set R3)

/-- the face touches no other piece of the same whole shell over any area -/
def FreeF (B : List Tet) (n : ℕ) (x : Pc × Fin 7) : Prop :=
  ∀ q ∈ pcs B n, q ≠ x.1 → ¬ HasArea (face x.1 x.2 ∩ solid q)
/-- every point of the face lies on faces of other pieces of the same whole shell -/
def WholeF (B : List Tet) (n : ℕ) (x : Pc × Fin 7) : Prop :=
  ∀ X ∈ face x.1 x.2, ∃ q ∈ pcs B n, q ≠ x.1 ∧ ∃ j, X ∈ face q j
/-- the face meets a face of another piece of the same whole shell over an area, but does not lie wholly on such faces -/
def PartF (B : List Tet) (n : ℕ) (x : Pc × Fin 7) : Prop :=
  (∃ q ∈ pcs B n, q ≠ x.1 ∧ ∃ j, HasArea (face x.1 x.2 ∩ face q j)) ∧ ¬ WholeF B n x

theorem mem_pcs {B : List Tet} {n : ℕ} {T : Tet} {b : Bool} {m : P3} :
    (T, b, m) ∈ pcs B n ↔ T ∈ B ∧ s3 m + (if b then 0 else 1) = n := by
  simp only [pcs, conePcs, mem_product, List.mem_toFinset, mem_union, mem_singleton, mem_layer', mem_layerD']
  cases b <;> simp

/-! ### Area and separating planes -/

theorem HasArea.mono {A A' : Set R3} (h : A ⊆ A') : HasArea A → HasArea A' :=
  fun ⟨a, ha, b, hb, c, hc, H⟩ => ⟨a, h ha, b, h hb, c, h hc, H⟩

theorem collinear_image {f : R3 →ₗ[ℝ] R3} {a b c : R3} (h : Collinear ℝ ({a, b, c} : Set R3)) :
    Collinear ℝ ({f a, f b, f c} : Set R3) := by
  rw [collinear_iff_exists_forall_eq_smul_vadd] at h ⊢
  obtain ⟨p, v, h⟩ := h
  refine ⟨f p, f v, ?_⟩
  have : ∀ x ∈ ({a, b, c} : Set R3), ∃ r : ℝ, f x = r • f v +ᵥ f p := fun x hx => by
    obtain ⟨r, e⟩ := h x hx
    exact ⟨r, by rw [e]; simp [vadd_eq_add]⟩
  intro x hx
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
  rcases hx with rfl | rfl | rfl <;> exact this _ (by simp)

theorem collinear_small {t : Finset P3} (ht : t.card ≤ 2) {a b c : R3} (ha : a ∈ hull t) (hb : b ∈ hull t)
    (hc : c ∈ hull t) : Collinear ℝ ({a, b, c} : Set R3) := by
  have : ∃ p q, t ⊆ {p, q} := by
    have h : t.card = 0 ∨ t.card = 1 ∨ t.card = 2 := by omega
    rcases h with h | h | h
    · exact ⟨(0, 0, 0), (0, 0, 0), by rw [card_eq_zero.mp h]; simp⟩
    · obtain ⟨p, rfl⟩ := card_eq_one.mp h; exact ⟨p, p, by simp⟩
    · obtain ⟨p, q, -, rfl⟩ := card_eq_two.mp h; exact ⟨p, q, by simp⟩
  obtain ⟨p, q, h⟩ := this
  have hs : hull t ⊆ line[ℝ, toR p, toR q] := by
    refine (convexHull_subset_affineSpan _).trans (affineSpan_mono ℝ ?_)
    rintro _ ⟨x, hx, rfl⟩
    have := h hx
    simp only [mem_insert, mem_singleton] at this
    rcases this with rfl | rfl <;> simp
  exact collinear_triple_of_mem_affineSpan_pair (hs ha) (hs hb) (hs hc)

/-- the part of a polygon on a supporting plane -/
theorem hull_face {s : Finset P3} (h : ℤ × ℤ × ℤ) {v : ℤ} (hs : ∀ p ∈ s, dz h p ≤ v) {x : R3} (hx : x ∈ hull s)
    (hv : dr h x = v) : x ∈ hull (s.filter (fun p => dz h p = v)) := by
  have := face_lemma (dr h) (s := toR '' (s : Set P3)) (v := v) (by
    rintro _ ⟨p, hp, rfl⟩; rw [dr_toR]; exact_mod_cast hs p hp) hx hv
  refine convexHull_mono ?_ this
  rintro _ ⟨⟨p, hp, rfl⟩, h2⟩
  rw [dr_toR] at h2
  exact ⟨p, by simp only [coe_filter, Set.mem_ofPred_eq]; exact ⟨hp, by exact_mod_cast h2⟩, rfl⟩

theorem hull_le {s : Finset P3} (h : ℤ × ℤ × ℤ) {v : ℤ} (hs : ∀ p ∈ s, dz h p ≤ v) {x : R3} (hx : x ∈ hull s) :
    dr h x ≤ v := by
  refine convexHull_min (t := {y | dr h y ≤ v}) ?_ (convex_halfSpace_le (dr h).isLinear _) hx
  rintro _ ⟨p, hp, rfl⟩; change dr h (toR p) ≤ v; rw [dr_toR]; exact_mod_cast hs p hp
theorem hull_ge {s : Finset P3} (h : ℤ × ℤ × ℤ) {v : ℤ} (hs : ∀ p ∈ s, v ≤ dz h p) {x : R3} (hx : x ∈ hull s) :
    (v : ℝ) ≤ dr h x := by
  refine convexHull_min (t := {y | (v : ℝ) ≤ dr h y}) ?_ (convex_halfSpace_ge (dr h).isLinear _) hx
  rintro _ ⟨p, hp, rfl⟩; change (v : ℝ) ≤ dr h (toR p); rw [dr_toR]; exact_mod_cast hs p hp

/-- a plane that separates two hulls and holds at most two corners of one of them: no common area -/
theorem sep_noarea {s s' : Finset P3} (h : ℤ × ℤ × ℤ) (v : ℤ) (h1 : ∀ p ∈ s, dz h p ≤ v) (h2 : ∀ p ∈ s', v ≤ dz h p)
    (h3 : (s.filter (fun p => dz h p = v)).card ≤ 2 ∨ (s'.filter (fun p => dz h p = v)).card ≤ 2) :
    ¬ HasArea (hull s ∩ hull s') := by
  rintro ⟨a, ha, b, hb, c, hc, H⟩
  apply H
  have e : ∀ x ∈ hull s ∩ hull s', dr h x = v := fun x hx => le_antisymm (hull_le h h1 hx.1) (hull_ge h h2 hx.2)
  rcases h3 with h3 | h3
  · exact collinear_small h3 (hull_face h h1 ha.1 (e a ha)) (hull_face h h1 hb.1 (e b hb)) (hull_face h h1 hc.1 (e c hc))
  · have hn : ∀ p, dz (-h.1, -h.2.1, -h.2.2) p = - dz h p := fun p => by simp only [dz]; ring
    have hn' : ∀ x, dr (-h.1, -h.2.1, -h.2.2) x = - dr h x := fun x => by simp [dr]; ring
    have h2' : ∀ p ∈ s', dz (-h.1, -h.2.1, -h.2.2) p ≤ -v := fun p hp => by rw [hn]; have := h2 p hp; omega
    have g : ∀ x ∈ hull s ∩ hull s', x ∈ hull (s'.filter (fun p => dz h p = v)) := fun x hx => by
      have := hull_face _ h2' hx.2 (by rw [hn', e x hx]; push_cast; rfl)
      simpa only [hn, neg_inj] using this
    exact collinear_small h3 (g a ha) (g b hb) (g c hc)

theorem poly_noarea {T : Tet} (hT : det T ≠ (0, 0)) {s s' : Finset P3} (h : ¬ HasArea (hull s ∩ hull s')) :
    ¬ HasArea (poly T s ∩ poly T s') := by
  rw [poly_eq, poly_eq, ← Set.image_inter (L_inj hT)]
  rintro ⟨_, ⟨a, ha, rfl⟩, _, ⟨b, hb, rfl⟩, _, ⟨c, hc, rfl⟩, H⟩
  exact h ⟨a, ha, b, hb, c, hc, fun h' => H (collinear_image h')⟩

/-- three points with a nonzero cross product are not on a line -/
theorem not_collinear {a b c : R3} (h : (b.1 - a.1) * (c.2.1 - a.2.1) - (b.2.1 - a.2.1) * (c.1 - a.1) ≠ 0 ∨
    (b.2.1 - a.2.1) * (c.2.2 - a.2.2) - (b.2.2 - a.2.2) * (c.2.1 - a.2.1) ≠ 0 ∨
    (b.2.2 - a.2.2) * (c.1 - a.1) - (b.1 - a.1) * (c.2.2 - a.2.2) ≠ 0) : ¬ Collinear ℝ ({a, b, c} : Set R3) := by
  intro H
  rw [collinear_iff_of_mem (p₀ := a) (by simp)] at H
  obtain ⟨v, H⟩ := H
  obtain ⟨r, rfl⟩ := H b (by simp)
  obtain ⟨t, rfl⟩ := H c (by simp)
  rcases h with h | h | h <;> apply h <;> simp [vadd_eq_add] <;> ring

theorem poly_area {T : Tet} (hT : det T ≠ (0, 0)) {A : Set R3} (h : HasArea A) : HasArea (L T '' A) := by
  obtain ⟨a, ha, b, hb, c, hc, H⟩ := h
  refine ⟨_, ⟨a, ha, rfl⟩, _, ⟨b, hb, rfl⟩, _, ⟨c, hc, rfl⟩, fun h' => H ?_⟩
  let e := LinearEquiv.ofInjectiveEndo (L T) (L_inj hT)
  have := collinear_image (f := e.symm.toLinearMap) h'
  simpa only [LinearEquiv.coe_coe, show ∀ x, e.symm (L T x) = x from fun x => e.symm_apply_apply x] using this

/-! ### The finite checks on two neighbouring pieces -/

def H3 : List (ℤ × ℤ × ℤ) :=
  [0, 1, -1].flatMap (fun a => [0, 1, -1].flatMap (fun b => [0, 1, -1].map (fun c => (a, b, c))))
def dd (h d : ℤ × ℤ × ℤ) : ℤ := h.1 * d.1 + h.2.1 * d.2.1 + h.2.2 * d.2.2
/-- a plane separates f from g moved by 2d, with at most two corners of one of them on it -/
def sepd (f g : Finset P3) (d : ℤ × ℤ × ℤ) : Prop :=
  ∃ h ∈ H3, ∃ v ∈ ([0, 1, 2, 3, 4, 5, -1, -2, -3, -4, -5] : List ℤ), (∀ p ∈ f, dz h p ≤ v) ∧ (∀ q ∈ g, v ≤ 2 * dd h d + dz h q) ∧
    ((f.filter (fun p => dz h p = v)).card ≤ 2 ∨ (g.filter (fun q => 2 * dd h d + dz h q = v)).card ≤ 2)
instance (f g : Finset P3) (d : ℤ × ℤ × ℤ) : Decidable (sepd f g d) := by unfold sepd; infer_instance
/-- the unit step in the direction of the pentagon j = 0, 1, 2 (the planes t₃, t₂, t₁ = const) -/
def eP (j : Fin 7) : ℤ × ℤ × ℤ := if j = 0 then (0, 0, 1) else if j = 1 then (0, 1, 0) else (1, 0, 0)
/-- the one contact over an area inside a cone: the pentagon of a turned piece at m and that of the moved piece at m + eᵢ -/
def contact (b : Bool) (j : Fin 7) (d : ℤ × ℤ × ℤ) (b' : Bool) : Prop :=
  j.val ≤ 2 ∧ ((b = true ∧ b' = false ∧ d = (-(eP j).1, -(eP j).2.1, -(eP j).2.2)) ∨ (b = false ∧ b' = true ∧ d = eP j))
instance (b : Bool) (j : Fin 7) (d : ℤ × ℤ × ℤ) (b' : Bool) : Decidable (contact b j d b') := by
  unfold contact; infer_instance
def lv (b : Bool) : ℤ := if b then 0 else 1
def dsum (d : ℤ × ℤ × ℤ) : ℤ := d.1 + d.2.1 + d.2.2

/-- six times an inner point of the face, (4c₀ + c₁ + c₂)/6 for three of its corners -/
def wc (b : Bool) (j : Fin 7) : P3 × P3 × P3 :=
  let t : P3 × P3 × P3 := (![((0, 0, 0), (2, 0, 0), (0, 2, 0)), ((0, 0, 0), (2, 0, 0), (0, 0, 2)), ((0, 0, 0), (0, 2, 0), (0, 0, 2)),
    ((2, 0, 0), (2, 1, 0), (2, 0, 1)), ((0, 2, 0), (1, 2, 0), (0, 2, 1)), ((0, 0, 2), (1, 0, 2), (0, 1, 2)),
    ((2, 1, 0), (1, 0, 2), (0, 2, 1))] : Fin 7 → P3 × P3 × P3) j
  if b then t else (refl2 t.1, refl2 t.2.1, refl2 t.2.2)
def wit (b : Bool) (j : Fin 7) : P3 :=
  add3 (add3 (dbl (dbl (wc b j).1)) (wc b j).2.1) (wc b j).2.2

/-- two different pieces of one whole shell in one cone, neighbours (each step −1, 0, 1): a face of the first has no area in
common with the second, except for the contact above; and the inner point of the face is never in the second piece -/
theorem check_near : ∀ b b' : Bool, ∀ d ∈ H3, dsum d = lv b - lv b' → ¬ (b = b' ∧ d = (0, 0, 0)) → ∀ j : Fin 7,
    (contact b j d b' ∨ sepd (fc b j) (corn b') d) ∧
      ∃ h ∈ H3, ∀ q ∈ corn b', dz h (wit b j) < 6 * (2 * dd h d + dz h q) := by decide +kernel

theorem check_box : ∀ b : Bool, ∀ i : Fin 3, (∀ j, ∀ p ∈ fc b j, g3 p i ≤ 2) ∧ (∀ p ∈ corn b, g3 p i ≤ 2) ∧
    (∀ j, g3 (wit b j) i ≤ 12) := by decide +kernel
/-- the faces that lie in a wall of the cone of the piece at the origin, and the inner points -/
theorem check_wall : ∀ b : Bool, ∀ j : Fin 7, ∀ i : Fin 3,
    (3 ≤ ((fc b j).filter (fun p => g3 p i = 0)).card → ∀ p ∈ fc b j, g3 p i = 0) ∧
    (g3 (wit b j) i = 0 → ∀ p ∈ fc b j, g3 p i = 0) ∧
    (∀ i', i' ≠ i → ¬ ((∀ p ∈ fc b j, g3 p i = 0) ∧ ∀ p ∈ fc b j, g3 p i' = 0)) := by decide +kernel
theorem check_sub : ∀ b : Bool, ∀ j : Fin 7, fc b j ⊆ corn b ∧ cvx (fc b j) ∧ (wc b j).1 ∈ fc b j ∧ (wc b j).2.1 ∈ fc b j ∧
    (wc b j).2.2 ∈ fc b j ∧ (fc b j).Nonempty := by decide +kernel
theorem check_inj : ∀ b : Bool, ∀ j j' : Fin 7, fc b j = fc b j' → j = j' := by decide +kernel
theorem check_perm : ∀ (π : Equiv.Perm (Fin 3)) (b : Bool) (j : Fin 7), ∃ j', (fc b j).image (act π) = fc b j' := by
  decide +kernel
/-- the corners c₀, c₁, c₂ of a face are not on a line -/
theorem check_area : ∀ b : Bool, ∀ j : Fin 7, let c := wc b j
    ((c.2.1.1 : ℤ) - c.1.1) * ((c.2.2.2.1 : ℤ) - c.1.2.1) - ((c.2.1.2.1 : ℤ) - c.1.2.1) * ((c.2.2.1 : ℤ) - c.1.1) ≠ 0 ∨
    ((c.2.1.2.1 : ℤ) - c.1.2.1) * ((c.2.2.2.2 : ℤ) - c.1.2.2) - ((c.2.1.2.2 : ℤ) - c.1.2.2) * ((c.2.2.2.1 : ℤ) - c.1.2.1) ≠ 0 ∨
    ((c.2.1.2.2 : ℤ) - c.1.2.2) * ((c.2.2.1 : ℤ) - c.1.1) - ((c.2.1.1 : ℤ) - c.1.1) * ((c.2.2.2.2 : ℤ) - c.1.2.2) ≠ 0 := by
  decide +kernel

/-! ### Two pieces in one cone -/

def dif3 (m m' : P3) : ℤ × ℤ × ℤ := ((m'.1 : ℤ) - m.1, (m'.2.1 : ℤ) - m.2.1, (m'.2.2 : ℤ) - m.2.2)
theorem dz_dbl (h : ℤ × ℤ × ℤ) (m m' : P3) : dz h (dbl m') = dz h (dbl m) + 2 * dd h (dif3 m m') := by
  simp only [dz, dbl, dd, dif3]; push_cast; ring

theorem mem_H3 {d : ℤ × ℤ × ℤ} (h : ∀ i, -1 ≤ g3 d i ∧ g3 d i ≤ 1) : d ∈ H3 := by
  obtain ⟨a, b, c⟩ := d
  have h0 := h 0; have h1 := h 1; have h2 := h 2
  simp only [g3_0, g3_1, g3_2] at h0 h1 h2
  obtain ⟨h0, h0'⟩ := h0; obtain ⟨h1, h1'⟩ := h1; obtain ⟨h2, h2'⟩ := h2
  interval_cases a <;> interval_cases b <;> interval_cases c <;> decide

/-- the coordinate form -/
def ei (i : Fin 3) : ℤ × ℤ × ℤ := mk3 (fun j => if j = i then 1 else 0)
theorem dz_ei (i : Fin 3) (p : P3) : dz (ei i) p = ((g3 p i : ℕ) : ℤ) := by
  fin_cases i <;> simp [dz, ei, mk3, g3]
theorem dd_ei (i : Fin 3) (p : ℤ × ℤ × ℤ) : dd (ei i) p = g3 p i := by
  fin_cases i <;> simp [dd, ei, mk3, g3]
def nei (i : Fin 3) : ℤ × ℤ × ℤ := mk3 (fun j => if j = i then -1 else 0)
theorem dz_nei (i : Fin 3) (p : P3) : dz (nei i) p = - ((g3 p i : ℕ) : ℤ) := by
  fin_cases i <;> simp [dz, nei, mk3, g3]
theorem dd_nei (i : Fin 3) (p : ℤ × ℤ × ℤ) : dd (nei i) p = - g3 p i := by
  fin_cases i <;> simp [dd, nei, mk3, g3]

theorem mem_tr {b : P3} {c : Finset P3} {p : P3} : p ∈ tr b c ↔ ∃ q ∈ c, p = add3 b q := by
  simp only [tr, mem_image, eq_comm (a := p)]

theorem card_filter_tr (b : P3) (c : Finset P3) (P : P3 → Prop) [DecidablePred P] :
    ((tr b c).filter P).card = (c.filter (fun q => P (add3 b q))).card := by
  rw [tr, filter_image, card_image_of_injective]
  rintro ⟨a1, a2, a3⟩ ⟨b1, b2, b3⟩ h
  simp only [add3, Prod.mk.injEq] at h ⊢; omega

/-- two different pieces of whole shell n in one cone: no common area, except at the contact -/
theorem cone_noarea {n : ℕ} {b b' : Bool} {m m' : P3} (h1 : s3 m + (if b then 0 else 1) = n)
    (h2 : s3 m' + (if b' then 0 else 1) = n) (hne : ¬ (b = b' ∧ m = m')) (j : Fin 7) :
    (contact b j (dif3 m m') b' ∨ ¬ HasArea (hull (tr (dbl m) (fc b j)) ∩ hull (tr (dbl m') (corn b')))) ∧
      ∃ h, ∀ q ∈ corn b', dz h (wit b j) < 6 * (2 * dd h (dif3 m m') + dz h q) := by
  by_cases hd : ∀ i, -1 ≤ g3 (dif3 m m') i ∧ g3 (dif3 m m') i ≤ 1
  · have hs : dsum (dif3 m m') = lv b - lv b' := by
      simp only [dsum, dif3, lv, s3] at *; cases b <;> cases b' <;> simp at * <;> omega
    have h0 : ¬ (b = b' ∧ dif3 m m' = (0, 0, 0)) := fun ⟨e, e'⟩ => hne ⟨e, by
      simp only [dif3, Prod.mk.injEq] at e'
      exact Prod.ext (by omega) (Prod.ext (by omega) (by omega))⟩
    obtain ⟨hc, h, -, hw⟩ := check_near b b' _ (mem_H3 hd) hs h0 j
    refine ⟨?_, h, hw⟩
    rcases hc with hc | ⟨h, -, v, -, hf, hg, hcard⟩
    · exact Or.inl hc
    · right
      refine sep_noarea h (dz h (dbl m) + v) ?_ ?_ ?_
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add]; have := hf q hq; omega
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_dbl h m m']; have := hg q hq; omega
      · rw [card_filter_tr, card_filter_tr]
        simp only [dz_add, dz_dbl h m m', add_assoc, add_right_inj]
        exact hcard
  · push Not at hd
    obtain ⟨i, hi⟩ := hd
    obtain ⟨hF, -, hW⟩ := check_box b i
    have hQ := (check_box b' i).2.1
    have hdi := fun h => dz_dbl h m m'
    by_cases hi' : g3 (dif3 m m') i ≤ 1
    · have hi2 : g3 (dif3 m m') i ≤ -2 := by by_contra hc; have := hi (by omega); omega
      refine ⟨Or.inr (sep_noarea (nei i) (dz (nei i) (dbl m) + 1) ?_ ?_ (Or.inl ?_)), nei i, ?_⟩
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_nei i q]; omega
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, hdi, dz_nei i q, dd_nei]; have := hQ q hq; omega
      · rw [card_filter_tr, filter_eq_empty_iff.mpr]
        · simp
        · intro q _; rw [dz_add, dz_nei i q]; omega
      · intro q hq; rw [dz_nei, dz_nei, dd_nei]; have := hQ q hq; omega
    · refine ⟨Or.inr (sep_noarea (ei i) (dz (ei i) (dbl m) + 3) ?_ ?_ (Or.inl ?_)), ei i, ?_⟩
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, dz_ei i q]; have := hF j q hq; omega
      · intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
        rw [dz_add, hdi, dz_ei i q, dd_ei]; omega
      · rw [card_filter_tr, filter_eq_empty_iff.mpr]
        · simp
        · intro q hq; rw [dz_add, dz_ei i q]; have := hF j q hq; omega
      · intro q hq; rw [dz_ei, dz_ei, dd_ei]; have := hW j; omega

/-! ### The kinds of faces -/

/-- the face lies in a wall of its cone -/
def isW (b : Bool) (m : P3) (j : Fin 7) : Prop := ∃ i, ∀ p ∈ tr (dbl m) (fc b j), g3 p i = 0
/-- the pentagons that are not in a wall -/
def isP (b : Bool) (m : P3) (j : Fin 7) : Prop := j.val ≤ 2 ∧ ¬ isW b m j

theorem g3_add3 (u v : P3) (i : Fin 3) : g3 (add3 u v) i = g3 u i + g3 v i := by fin_cases i <;> rfl
theorem g3_dbl (u : P3) (i : Fin 3) : g3 (dbl u) i = 2 * g3 u i := by fin_cases i <;> rfl

theorem wall_iff {b : Bool} {m : P3} {j : Fin 7} {i : Fin 3} :
    (∀ p ∈ tr (dbl m) (fc b j), g3 p i = 0) ↔ g3 m i = 0 ∧ ∀ p ∈ fc b j, g3 p i = 0 := by
  have hne := (check_sub b j).2.2.2.2.2
  constructor
  · intro h
    have h' : ∀ q ∈ fc b j, 2 * g3 m i + g3 q i = 0 := fun q hq => by
      have := h _ (mem_tr.mpr ⟨q, hq, rfl⟩); rwa [g3_add3, g3_dbl] at this
    exact ⟨by have := h' _ hne.choose_spec; omega, fun q hq => by have := h' q hq; omega⟩
  · rintro ⟨h1, h2⟩ p hp
    obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
    rw [g3_add3, g3_dbl, h1, h2 q hq]

/-- the index of the plane of the j-th face: pentagon 0, 1, 2 on t₃, t₂, t₁; triangle 3, 4, 5 on t₁, t₂, t₃ -/
def ix (j : Fin 7) : Fin 3 := (![2, 1, 0, 0, 1, 2, 0] : Fin 7 → Fin 3) j
theorem check_kind : ∀ b : Bool, ∀ j : Fin 7, ∀ i : Fin 3, (∀ p ∈ fc b j, g3 p i = 0) ↔
    (i = ix j ∧ ((b = true ∧ j.val ≤ 2) ∨ (b = false ∧ 3 ≤ j.val ∧ j.val ≤ 5))) := by decide +kernel

theorem isW_iff {b : Bool} {m : P3} {j : Fin 7} : isW b m j ↔
    g3 m (ix j) = 0 ∧ ((b = true ∧ j.val ≤ 2) ∨ (b = false ∧ 3 ≤ j.val ∧ j.val ≤ 5)) := by
  simp only [isW, wall_iff, check_kind]
  constructor
  · rintro ⟨i, h1, rfl, h2⟩; exact ⟨h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨_, h1, rfl, h2⟩

theorem eP_ix : ∀ j : Fin 7, j.val ≤ 2 → eP j = ei (ix j) := by decide
theorem contact_isP {b b' : Bool} {m m' : P3} {j : Fin 7} (h : contact b j (dif3 m m') b') : isP b m j := by
  obtain ⟨hj, h⟩ := h
  refine ⟨hj, fun hW => ?_⟩
  rw [isW_iff] at hW
  rcases hW with ⟨h0, ⟨hb, -⟩ | ⟨-, h3, -⟩⟩
  · rcases h with ⟨-, -, hd⟩ | ⟨hb', -⟩
    · rw [eP_ix j hj] at hd
      have h1 : g3 (dif3 m m') (ix j) = -1 := by rw [hd]; generalize ix j = i; fin_cases i <;> rfl
      have h2 : g3 (dif3 m m') (ix j) = ((g3 m' (ix j) : ℕ) : ℤ) - ((g3 m (ix j) : ℕ) : ℤ) := by generalize ix j = i; fin_cases i <;> rfl
      omega
    · rw [hb] at hb'; exact absurd hb' (by decide)
  · omega

/-! ### Faces and pieces of different cones -/

variable {B : List Tet} {k : ℕ}

theorem build_det (hB : IsBuild B k) {T : Tet} (hT : T ∈ B) : det T ≠ (0, 0) := by
  obtain ⟨⟨w, Ry, h⟩, -⟩ := hB; exact (h.2 T hT).1

/-- a point of two cones: its coordinates on the rays that are not common are 0 -/
theorem cross_zero (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) {a b : R3} (ha : ∀ i, 0 ≤ g3 a i)
    (hb : ∀ i, 0 ≤ g3 b i) (h : L T a = L T' b) {i : Fin 3} (hi : ∀ j, g3 T i ≠ g3 T' j) : g3 a i = 0 := by
  obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB
  by_contra h0
  obtain ⟨j, hj⟩ := fan_supp hf hT' hT hb ha h.symm i h0
  exact hi j hj

theorem missing_ray (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) (hne : T ≠ T') :
    ∃ i, ∀ j, g3 T i ≠ g3 T' j := by
  by_contra h
  push Not at h
  exact hne (hB.2.2.2 T hT T' hT' h)

theorem dr_ei (i : Fin 3) (x : R3) : dr (nei i) x = - g3 x i := by fin_cases i <;> simp [dr, nei, mk3, g3]

/-- a face with an area in common with a piece of another cone lies in the wall opposite every ray that is not common -/
theorem cross_wall (hB : IsBuild B k) {T T' : Tet} (hT : T ∈ B) (hT' : T' ∈ B) {b : Bool} {m : P3} {j : Fin 7}
    {s' : Finset P3} (h : HasArea (poly T (tr (dbl m) (fc b j)) ∩ poly T' s')) {i : Fin 3}
    (hi : ∀ j, g3 T i ≠ g3 T' j) : ∀ p ∈ tr (dbl m) (fc b j), g3 p i = 0 := by
  set s := tr (dbl m) (fc b j) with hs
  have hz : ∀ X ∈ poly T s ∩ poly T' s', ∃ x ∈ hull (s.filter (fun p => dz (nei i) p = 0)), X = L T x := by
    rintro X ⟨h1, h2⟩
    rw [poly_eq] at h1 h2
    obtain ⟨x, hx, rfl⟩ := h1
    obtain ⟨y, hy, e⟩ := h2
    have h0 := cross_zero hB hT hT' (hull_nonneg hx) (hull_nonneg hy) e.symm hi
    exact ⟨x, hull_face (nei i) (fun p _ => by rw [dz_nei]; omega) hx (by rw [dr_ei, h0]; simp), rfl⟩
  have hc : 3 ≤ (s.filter (fun p => dz (nei i) p = 0)).card := by
    by_contra hc
    obtain ⟨X, hX, Y, hY, Z, hZ, H⟩ := h
    obtain ⟨x, hx, rfl⟩ := hz X hX
    obtain ⟨y, hy, rfl⟩ := hz Y hY
    obtain ⟨z, hz, rfl⟩ := hz Z hZ
    exact H (collinear_image (collinear_small (by omega) hx hy hz))
  rw [hs, card_filter_tr] at hc
  simp only [dz_nei, g3_add3, g3_dbl] at hc
  have hm : g3 m i = 0 := by
    by_contra hm
    rw [filter_eq_empty_iff.mpr (by intro q _; push_cast; omega)] at hc
    simp at hc
  rw [hs, wall_iff]
  refine ⟨hm, (check_wall b j i).1 (hc.trans (card_le_card (fun p hp => ?_)))⟩
  rw [mem_filter] at hp ⊢
  exact ⟨hp.1, by have := hp.2; rw [hm] at this; push_cast at this; omega⟩

theorem face_sub_solid (q : Pc) (j : Fin 7) : face q j ⊆ solid q := by
  refine convexHull_mono (Set.image_mono ?_)
  exact_mod_cast image_subset_image (check_sub q.2.1 j).1

theorem face_area (hB : IsBuild B k) {q : Pc} (hT : q.1 ∈ B) (j : Fin 7) : HasArea (face q j) := by
  rw [face, poly_eq]
  refine poly_area (build_det hB hT) ?_
  obtain ⟨-, -, h0, h1, h2, -⟩ := check_sub q.2.1 j
  have key : ∀ c ∈ fc q.2.1 j, toR (add3 (dbl q.2.2) c) ∈ hull (fcell q j) := fun c hc =>
    subset_convexHull ℝ _ ⟨_, mem_coe.mpr (mem_tr.mpr ⟨c, hc, rfl⟩), rfl⟩
  refine ⟨_, key _ h0, _, key _ h1, _, key _ h2, not_collinear ?_⟩
  have := check_area q.2.1 j
  simp only [toR, add3, Nat.cast_add, add_sub_add_left_eq_sub]
  exact_mod_cast this

/-- two different pieces of whole shell n, a face of the first that is no contact pentagon and not in a wall, or in a wall
of one cone with the second in the same cone: no common area -/
theorem same_noarea (hB : IsBuild B k) {n : ℕ} {T : Tet} {b b' : Bool} {m m' : P3} (h1 : (T, b, m) ∈ pcs B n)
    (h2 : (T, b', m') ∈ pcs B n) (hne : ((T, b', m') : Pc) ≠ (T, b, m)) {j : Fin 7} (hP : ¬ isP b m j) :
    ¬ HasArea (face (T, b, m) j ∩ solid (T, b', m')) := by
  rw [mem_pcs] at h1 h2
  rcases (cone_noarea h1.2 h2.2 (fun ⟨e, e'⟩ => hne (by rw [e, e'])) j).1 with h | h
  · exact absurd (contact_isP h) hP
  · exact poly_noarea (build_det hB h1.1) h

theorem free_of (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7}
    (hP : ¬ isP b m j) (hW : ¬ isW b m j) : FreeF B n ((T, b, m), j) := by
  rintro ⟨T', b', m'⟩ h2 hne
  by_cases hT : T' = T
  · subst hT; exact same_noarea hB h1 h2 hne hP
  · intro hA
    have hT1 := (mem_pcs.mp h1).1; have hT2 := (mem_pcs.mp h2).1
    obtain ⟨i, hi⟩ := missing_ray hB hT1 hT2 (fun e => hT e.symm)
    exact hW ⟨i, cross_wall hB hT1 hT2 hA hi⟩

/-- the inner point of a face that is not in a wall lies in no other piece of the same whole shell -/
theorem not_whole_of (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7}
    (hW : ¬ isW b m j) : ¬ WholeF B n ((T, b, m), j) := by
  intro H
  obtain ⟨-, -, h0, h1', h2', -⟩ := check_sub b j
  set D := dbl m with hD
  let x : R3 := (4 / 6 : ℝ) • toR (add3 D (wc b j).1) + (1 / 6 : ℝ) • toR (add3 D (wc b j).2.1)
    + (1 / 6 : ℝ) • toR (add3 D (wc b j).2.2)
  have key : ∀ c ∈ fc b j, toR (add3 D c) ∈ hull (tr D (fc b j)) := fun c hc =>
    subset_convexHull ℝ _ ⟨_, mem_coe.mpr (mem_tr.mpr ⟨c, hc, rfl⟩), rfl⟩
  have hx : x ∈ hull (tr D (fc b j)) := by
    have hc := convex_convexHull ℝ (toR '' (tr D (fc b j) : Set P3))
    have := hc.sum_mem (t := (univ : Finset (Fin 3))) (w := ![4 / 6, 1 / 6, 1 / 6])
      (z := ![toR (add3 D (wc b j).1), toR (add3 D (wc b j).2.1), toR (add3 D (wc b j).2.2)])
      (by intro i _; fin_cases i <;> norm_num) (by simp [Fin.sum_univ_three]; norm_num)
      (by intro i _; fin_cases i <;> simp <;> [exact key _ h0; exact key _ h1'; exact key _ h2'])
    simpa [Fin.sum_univ_three, x, hull] using this
  have hd : ∀ h, 6 * dr h x = 6 * (dz h D : ℝ) + dz h (wit b j) := by
    intro h
    simp only [x, map_add, map_smul, dr_toR, smul_eq_mul, wit, dz_add, Int.cast_add]
    have e : ∀ c : P3, dz h (dbl (dbl c)) = 4 * dz h c := fun c => by simp only [dz, dbl]; push_cast; ring
    rw [e]; push_cast; ring
  obtain ⟨⟨T', b', m'⟩, h2, hne, j', hX⟩ := H (L T x) (by
    change L T x ∈ poly T _; rw [poly_eq]; exact ⟨x, hx, rfl⟩)
  have hX := face_sub_solid _ _ hX
  have hT1 := (mem_pcs.mp h1); have hT2 := (mem_pcs.mp h2)
  rw [solid, poly_eq] at hX
  obtain ⟨y, hy, e⟩ := hX
  simp only at hy e
  by_cases hT : T' = T
  · subst hT
    have := L_inj (build_det hB hT1.1) e
    subst this
    obtain ⟨-, h, hw⟩ := cone_noarea hT1.2 hT2.2 (fun ⟨e, e'⟩ => hne (by rw [e, e'])) j
    have hne' : (corn b').Nonempty := (check_sub b' 0).2.2.2.2.2.mono (check_sub b' 0).1
    obtain ⟨q0, hq0, hmin⟩ := exists_min_image (corn b') (dz h) hne'
    have g := hull_ge h (v := dz h D + 2 * dd h (dif3 m m') + dz h q0) (s := tr (dbl m') (corn b')) (by
      intro p hp; obtain ⟨q, hq, rfl⟩ := mem_tr.mp hp
      rw [dz_add, dz_dbl h m m', hD]; have := hmin q hq; omega) hy
    have g2 := hw q0 hq0
    have g3' : ((dz h (wit b j) : ℤ) : ℝ) < ((6 * (2 * dd h (dif3 m m') + dz h q0) : ℤ) : ℝ) := by exact_mod_cast g2
    have := hd h
    push_cast at g g3'
    linarith
  · obtain ⟨i, hi⟩ := missing_ray hB hT1.1 hT2.1 (fun e => hT e.symm)
    have hz := cross_zero hB hT1.1 hT2.1 (hull_nonneg hx) (hull_nonneg hy) e.symm hi
    have := hd (nei i)
    rw [dr_ei, hz, dz_nei, dz_nei, hD, g3_dbl] at this
    have e1 : (6 * (-((2 * g3 m i : ℕ) : ℤ)) + -((g3 (wit b j) i : ℕ) : ℤ) : ℤ) = 0 := by
      have h' : ((6 * (-((2 * g3 m i : ℕ) : ℤ)) + -((g3 (wit b j) i : ℕ) : ℤ) : ℤ) : ℝ) = 0 := by
        push_cast at this ⊢; linarith
      exact_mod_cast h'
    exact hW ⟨i, wall_iff.mpr ⟨by omega, (check_wall b j i).2.1 (by omega)⟩⟩

/-! ### The partly shared pentagons -/

def eN (j : Fin 7) : P3 := mk3 (fun i => if i = ix j then 1 else 0)
def pA (j : Fin 7) : P3 × P3 × P3 := if j = 0 then ((2, 0, 2), (0, 2, 2), (2, 1, 2)) else
  if j = 1 then ((2, 2, 0), (0, 2, 2), (2, 2, 1)) else ((2, 2, 0), (2, 0, 2), (2, 2, 1))
theorem check_pent : ∀ j : Fin 7, j.val ≤ 2 →
    (pA j).1 ∈ tr (dbl (eN j)) (fc true j) ∧ (pA j).2.1 ∈ tr (dbl (eN j)) (fc true j) ∧ (pA j).2.2 ∈ tr (dbl (eN j)) (fc true j) ∧
    (pA j).1 ∈ fc false j ∧ (pA j).2.1 ∈ fc false j ∧ (2, 2, 2) ∈ fc false j ∧
    dbl (pA j).2.2 = add3 (pA j).1 (2, 2, 2) := by decide +kernel
theorem check_pent2 : ∀ j : Fin 7, let c := pA j
    ((c.2.1.1 : ℤ) - c.1.1) * ((c.2.2.2.1 : ℤ) - c.1.2.1) - ((c.2.1.2.1 : ℤ) - c.1.2.1) * ((c.2.2.1 : ℤ) - c.1.1) ≠ 0 ∨
    ((c.2.1.2.1 : ℤ) - c.1.2.1) * ((c.2.2.2.2 : ℤ) - c.1.2.2) - ((c.2.1.2.2 : ℤ) - c.1.2.2) * ((c.2.2.2.1 : ℤ) - c.1.2.1) ≠ 0 ∨
    ((c.2.1.2.2 : ℤ) - c.1.2.2) * ((c.2.2.1 : ℤ) - c.1.1) - ((c.2.1.1 : ℤ) - c.1.1) * ((c.2.2.2.2 : ℤ) - c.1.2.2) ≠ 0 := by
  decide +kernel

theorem dbl_add3 (a b : P3) : dbl (add3 a b) = add3 (dbl a) (dbl b) := by
  simp only [dbl, add3, Prod.mk.injEq]; omega

/-- the pentagon of the turned piece at m and that of the moved piece at m + eᵢ have an area in common -/
theorem pent_area (m : P3) {j : Fin 7} (hj : j.val ≤ 2) :
    HasArea (hull (tr (dbl (add3 m (eN j))) (fc true j)) ∩ hull (tr (dbl m) (fc false j))) := by
  obtain ⟨a1, b1, c1, a2, b2, d2, e⟩ := check_pent j hj
  rw [dbl_add3, ← tr_tr]
  have key : ∀ {s : Finset P3} {c}, c ∈ s → toR (add3 (dbl m) c) ∈ hull (tr (dbl m) s) := fun hc =>
    subset_convexHull ℝ _ ⟨_, mem_coe.mpr (mem_tr.mpr ⟨_, hc, rfl⟩), rfl⟩
  have hC : toR (add3 (dbl m) (pA j).2.2) ∈ hull (tr (dbl m) (fc false j)) := by
    have h := (convex_convexHull ℝ (toR '' (tr (dbl m) (fc false j) : Set P3))) (key a2) (key d2)
      (a := 1 / 2) (b := 1 / 2) (by norm_num) (by norm_num) (by norm_num)
    have hh : toR (add3 (dbl m) (pA j).2.2) = (1 / 2 : ℝ) • toR (add3 (dbl m) (pA j).1) + (1 / 2 : ℝ) • toR (add3 (dbl m) (2, 2, 2)) := by
      generalize pA j = c at e ⊢
      obtain ⟨⟨a, b, c⟩, _, ⟨a', b', c'⟩⟩ := c
      simp only [dbl, add3, Prod.mk.injEq] at e
      obtain ⟨e1, e2, e3⟩ := e
      have e1 : (2 : ℝ) * a' = a + 2 := by exact_mod_cast e1
      have e2 : (2 : ℝ) * b' = b + 2 := by exact_mod_cast e2
      have e3 : (2 : ℝ) * c' = c + 2 := by exact_mod_cast e3
      simp only [toR, add3, Prod.smul_mk, Prod.mk_add_mk, smul_eq_mul, Prod.mk.injEq]
      push_cast
      exact ⟨by linarith, by linarith, by linarith⟩
    rw [hh]; exact h
  refine ⟨_, ⟨key a1, key a2⟩, _, ⟨key b1, key b2⟩, _, ⟨key c1, hC⟩, not_collinear ?_⟩
  have := check_pent2 j
  simp only [toR, add3, Nat.cast_add, add_sub_add_left_eq_sub]
  exact_mod_cast this

theorem s3_add3 (a b : P3) : s3 (add3 a b) = s3 a + s3 b := by simp only [s3, add3]; omega
theorem s3_eN : ∀ j, s3 (eN j) = 1 := by decide

theorem part_of (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7}
    (hP : isP b m j) : PartF B n ((T, b, m), j) := by
  refine ⟨?_, not_whole_of hB h1 hP.2⟩
  obtain ⟨hj, hW⟩ := hP
  have hm := mem_pcs.mp h1
  have hdet := build_det hB hm.1
  cases b
  · refine ⟨(T, true, add3 m (eN j)), mem_pcs.mpr ⟨hm.1, ?_⟩, by simp, j, ?_⟩
    · rw [s3_add3, s3_eN]; have := hm.2; simp at this ⊢; exact this
    · have := poly_area hdet (pent_area m hj)
      rw [Set.image_inter (L_inj hdet), ← poly_eq, ← poly_eq] at this
      rw [Set.inter_comm]; exact this
  · have h0 : g3 m (ix j) ≠ 0 := fun h => hW (isW_iff.mpr ⟨h, Or.inl ⟨rfl, hj⟩⟩)
    obtain ⟨m0, rfl⟩ : ∃ m0, m = add3 m0 (eN j) := by
      refine ⟨mk3 (fun i => if i = ix j then g3 m i - 1 else g3 m i), g3_ext (fun i => ?_)⟩
      rw [g3_add3, eN, g3_mk3, g3_mk3]
      split_ifs with h
      · subst h; omega
      · rfl
    refine ⟨(T, false, m0), mem_pcs.mpr ⟨hm.1, ?_⟩, by simp, j, ?_⟩
    · have := hm.2; rw [s3_add3, s3_eN] at this; simpa using this
    · have := poly_area hdet (pent_area m0 hj)
      rw [Set.image_inter (L_inj hdet), ← poly_eq, ← poly_eq] at this
      exact this

/-! ### The wholly shared faces -/

theorem nbr_mem (hB : IsBuild B k) {T : Tet} (hT : T ∈ B) (i : Fin 3) : ∃ T' ∈ B, T' ≠ T ∧
    (∀ j, j ≠ i → ∃ j', g3 T j = g3 T' j') ∧
    ∀ T'' ∈ B, T'' ≠ T → (∀ j, j ≠ i → ∃ j', g3 T j = g3 T'' j') → T'' = T' := by
  obtain ⟨T', h⟩ := List.length_eq_one_iff.mp (hB.2.2.1 T hT i)
  have hm : ∀ S, S ∈ nbrs B T i ↔ S ∈ B ∧ S ≠ T ∧ ∀ j, j ≠ i → ∃ j', g3 T j = g3 S j' := by
    intro S; simp only [nbrs, List.mem_filter, decide_eq_true_eq]
  have h1 := (hm T').mp (by rw [h]; simp)
  exact ⟨T', h1.1, h1.2.1, h1.2.2, fun S hS hne hc => by
    have := (hm S).mpr ⟨hS, hne, hc⟩; rw [h] at this; simpa using this⟩

theorem face_inj (hB : IsBuild B k) {T : Tet} (hT : T ∈ B) {b : Bool} {m : P3} {j j' : Fin 7}
    (h : face (T, b, m) j = face (T, b, m) j') : j = j' := by
  obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB
  have h1 := (poly_eq_iff hf hT hT (cvx_tr _ (check_sub b j).2.1) (cvx_tr _ (check_sub b j').2.1)).mp h
  have h2 := PhiS_inj (hf.2 T hT).2.1 h1
  refine check_inj b j j' (Finset.image_injective ?_ h2)
  rintro ⟨a1, a2, a3⟩ ⟨b1, b2, b3⟩ h
  simp only [add3, Prod.mk.injEq] at h ⊢; omega

/-- a face in a wall is the face of exactly one other piece of the whole shell, and that piece is the only other piece
that it touches over an area -/
theorem whole_of (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7}
    (hW : isW b m j) : ∃ y ∈ faces B n, y.1 ≠ (T, b, m) ∧ face y.1 y.2 = face (T, b, m) j ∧
      (∀ z ∈ faces B n, z.1 ≠ (T, b, m) → face z.1 z.2 = face (T, b, m) j → z = y) ∧
      (∀ q ∈ pcs B n, q ≠ (T, b, m) → HasArea (face (T, b, m) j ∩ solid q) → q = y.1) := by
  have hm := mem_pcs.mp h1
  obtain ⟨i, hi⟩ := hW
  have hi' := wall_iff.mp hi
  obtain ⟨T', hT', hne, hsh, huniq⟩ := nbr_mem hB hm.1 i
  have hinj : ∀ i j, g3 T i = g3 T j → i = j := by obtain ⟨⟨w, Ry, hf⟩, -⟩ := hB; exact (hf.2 T hm.1).2.1
  obtain ⟨π, hπ⟩ := match_perm (T := T') (T' := T) hinj
  obtain ⟨j', hj'⟩ := check_perm π b j
  have hcell : (tr (dbl m) (fc b j)).image (act π) = tr (dbl (act π m)) (fc b j') := by rw [image_act_tr, hj']
  have hface : face (T', b, act π m) j' = face (T, b, m) j := by
    change poly T' (tr (dbl (act π m)) (fc b j')) = poly T (tr (dbl m) (fc b j))
    rw [← hcell, poly_L, poly_L, coe_image, Set.image_image]
    congr 1
    refine Set.image_congr (fun p hp => ?_)
    rw [toR_act]
    refine L_act (fun l hl => hπ l (hsh l (fun e => hl ?_)))
    rw [g3_toR, e, hi p hp]; simp
  have hW' : isW b (act π m) j' := by
    refine ⟨π i, ?_⟩
    rw [← hcell]; intro p hp
    obtain ⟨p0, hp0, rfl⟩ := mem_image.mp hp
    rw [g3_act, Equiv.symm_apply_apply]; exact hi p0 hp0
  have hmem : (T', b, act π m) ∈ pcs B n := mem_pcs.mpr ⟨hT', by rw [s3_act]; exact hm.2⟩
  have hnP : ¬ isP b m j := fun h => h.2 ⟨i, hi⟩
  have hcone : ∀ q ∈ pcs B n, q ≠ (T, b, m) → HasArea (face (T, b, m) j ∩ solid q) → q = (T', b, act π m) := by
    rintro ⟨S, b', m'⟩ hq hqne hA
    have hS := mem_pcs.mp hq
    by_cases hST : S = T
    · subst hST; exact absurd hA (same_noarea hB h1 hq hqne hnP)
    · have hmiss : ∀ l, (∀ r, g3 T l ≠ g3 S r) → l = i := by
        intro l hl
        by_contra hli
        exact (check_wall b j i).2.2 l hli ⟨hi'.2, (wall_iff.mp (cross_wall hB hm.1 hS.1 hA hl)).2⟩
      have hST' : S = T' := huniq S hS.1 hST (fun l hl => by
        by_contra hc; push Not at hc; exact hl (hmiss l hc))
      subst hST'
      by_contra hc
      refine same_noarea hB hmem hq hc (fun h => h.2 hW') ?_
      rw [hface]; exact hA
  refine ⟨((T', b, act π m), j'), mem_product.mpr ⟨hmem, mem_univ _⟩, fun e => hne (congrArg Prod.fst e), hface, ?_, hcone⟩
  rintro ⟨q, l⟩ hz hzne he
  have hq := (mem_product.mp hz).1
  simp only at hzne he
  have hq' := hcone q hq hzne (by
    refine HasArea.mono ?_ (face_area hB (q := (T, b, m)) hm.1 j)
    exact fun X hX => ⟨hX, face_sub_solid q l (he ▸ hX)⟩)
  subst hq'
  rw [← hface] at he
  rw [face_inj hB hT' he]

/-! ### Which faces are of which kind -/

theorem wholeF_iff (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7} :
    WholeF B n ((T, b, m), j) ↔ isW b m j := by
  refine ⟨fun h => by by_contra hW; exact not_whole_of hB h1 hW h, fun hW X hX => ?_⟩
  obtain ⟨y, hy, hne, he, -⟩ := whole_of hB h1 hW
  exact ⟨y.1, (mem_product.mp hy).1, hne, y.2, he ▸ hX⟩

theorem partF_iff (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7} :
    PartF B n ((T, b, m), j) ↔ isP b m j := by
  refine ⟨fun h => ?_, part_of hB h1⟩
  have hW : ¬ isW b m j := fun hW => h.2 ((wholeF_iff hB h1).mpr hW)
  by_contra hP
  obtain ⟨⟨q, hq, hne, l, hA⟩, -⟩ := h
  exact free_of hB h1 hP hW q hq hne (hA.mono (Set.inter_subset_inter_right _ (face_sub_solid q l)))

theorem freeF_iff (hB : IsBuild B k) {n : ℕ} {T : Tet} {b : Bool} {m : P3} (h1 : (T, b, m) ∈ pcs B n) {j : Fin 7} :
    FreeF B n ((T, b, m), j) ↔ ¬ isP b m j ∧ ¬ isW b m j := by
  refine ⟨fun h => ⟨fun hP => ?_, fun hW => ?_⟩, fun h => free_of hB h1 h.1 h.2⟩
  · obtain ⟨⟨q, hq, hne, l, hA⟩, -⟩ := part_of hB h1 hP
    exact h q hq hne (hA.mono (Set.inter_subset_inter_right _ (face_sub_solid q l)))
  · obtain ⟨y, hy, hne, he, -⟩ := whole_of hB h1 hW
    refine h y.1 (mem_product.mp hy).1 hne (HasArea.mono ?_ (face_area hB (q := (T, b, m)) (mem_pcs.mp h1).1 j))
    exact fun X hX => ⟨hX, face_sub_solid y.1 y.2 (he ▸ hX)⟩

/-! ### The counts -/

theorem card_layer (n : ℕ) : 2 * (layer n).card = (n + 1) * (n + 2) := by
  have h := card_reg0 false 0 (by norm_num) n
  rw [← layer_eq] at h
  simp only [cntN] at h
  rw [h]
  have := Nat.triangle_succ (n + 1)
  simp only [Bool.false_eq_true, ite_false, Nat.sub_zero, Nat.choose_two_right]
  rw [Nat.mul_div_cancel' (by have := Nat.even_mul_pred_self (n + 2); exact this.two_dvd)]
  simp only [show n + 2 - 1 = n + 1 from rfl]; ring
theorem card_layerD (n : ℕ) : 2 * (layerD n).card = n * (n + 1) := by
  rcases n with _ | n
  · simp [layerD_zero]
  · rw [layerD_succ, card_layer]

theorem card_layer0 (n : ℕ) (i : Fin 3) : ((layer n).filter (fun m => g3 m i = 0)).card = n + 1 := by
  have h : ((layer n).filter (fun m => g3 m i = 0)) = (range (n + 1)).image
      (fun a => (![(0, a, n - a), (a, 0, n - a), (a, n - a, 0)] : Fin 3 → P3) i) := by
    ext ⟨a, b, c⟩
    simp only [mem_filter, mem_layer', mem_image, mem_range, s3]
    fin_cases i <;> simp [g3] <;> omega
  rw [h, card_image_of_injOn, card_range]
  intro x _ y _ e
  fin_cases i <;> simp at e <;> omega
theorem card_layerD0 (n : ℕ) (i : Fin 3) : ((layerD n).filter (fun m => g3 m i = 0)).card = n := by
  rcases n with _ | n
  · simp [layerD_zero]
  · rw [layerD_succ, card_layer0]

instance (b : Bool) (m : P3) (j : Fin 7) : Decidable (isW b m j) := decidable_of_iff _ isW_iff.symm
instance (b : Bool) (m : P3) (j : Fin 7) : Decidable (isP b m j) := by unfold isP; infer_instance

/-- the faces of one cone with a property that does not depend on the cone -/
theorem card_faces_filter (n : ℕ) (P : Bool → P3 → Fin 7 → Prop) [∀ b m j, Decidable (P b m j)]
    (Q : Pc × Fin 7 → Prop) [DecidablePred Q] (h : ∀ x ∈ faces B n, Q x ↔ P x.1.2.1 x.1.2.2 x.2) :
    ((faces B n).filter Q).card = B.toFinset.card * ∑ j : Fin 7,
      (((layer n).filter (fun m => P true m j)).card + ((layerD n).filter (fun m => P false m j)).card) := by
  rw [filter_congr h]
  have e : (faces B n).filter (fun x => P x.1.2.1 x.1.2.2 x.2) = (B.toFinset ×ˢ ((conePcs n ×ˢ (univ : Finset (Fin 7))).filter
      (fun y => P y.1.1 y.1.2 y.2))).image (fun z => ((z.1, z.2.1), z.2.2)) := by
    ext ⟨⟨T, q⟩, j⟩
    simp only [faces, pcs, mem_filter, mem_product, mem_image]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩; exact ⟨(T, q, j), ⟨h1, ⟨h2, h3⟩, h4⟩, rfl⟩
    · rintro ⟨⟨T', q', j'⟩, ⟨h1, ⟨h2, h3⟩, h4⟩, he⟩
      simp only [Prod.mk.injEq] at he
      obtain ⟨⟨rfl, rfl⟩, rfl⟩ := he
      exact ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩
  rw [e, card_image_of_injective _ (by
    rintro ⟨a, b, c⟩ ⟨a', b', c'⟩ h; simp only [Prod.mk.injEq] at h ⊢; exact ⟨h.1.1, h.1.2, h.2⟩), card_product]
  congr 1
  rw [card_eq_sum_card_fiberwise (f := Prod.snd) (t := univ) (fun _ _ => mem_coe.mpr (mem_univ _))]
  refine sum_congr rfl (fun j _ => ?_)
  rw [← card_image_of_injective ((layer n).filter _) (Prod.mk_right_injective true),
    ← card_image_of_injective ((layerD n).filter _) (Prod.mk_right_injective false), ← card_union_of_disjoint]
  · refine card_bij' (fun y _ => y.1) (fun q _ => (q, j)) ?_ ?_ ?_ ?_
    · rintro ⟨⟨b, m⟩, l⟩ hy
      simp only [mem_filter, mem_product, conePcs, mem_union, mem_singleton, mem_univ, and_true] at hy
      obtain ⟨⟨h1, h2⟩, rfl⟩ := hy
      simp only [mem_union, mem_image, mem_filter]
      rcases h1 with ⟨rfl, h1⟩ | ⟨rfl, h1⟩
      · exact Or.inl ⟨m, ⟨h1, h2⟩, rfl⟩
      · exact Or.inr ⟨m, ⟨h1, h2⟩, rfl⟩
    · rintro ⟨b, m⟩ hy
      simp only [mem_union, mem_image, mem_filter, Prod.mk.injEq] at hy
      simp only [mem_filter, mem_product, conePcs, mem_union, mem_singleton, mem_univ, and_true]
      rcases hy with ⟨m', ⟨h1, h2⟩, rfl, rfl⟩ | ⟨m', ⟨h1, h2⟩, rfl, rfl⟩
      · exact ⟨Or.inl ⟨rfl, h1⟩, h2⟩
      · exact ⟨Or.inr ⟨rfl, h1⟩, h2⟩
    · rintro ⟨q, l⟩ hy; simp only [mem_filter] at hy; rw [hy.2]
    · intro q _; rfl
  · rw [disjoint_left]
    intro q h1 h2
    obtain ⟨m, -, rfl⟩ := mem_image.mp h1
    obtain ⟨m', -, h⟩ := mem_image.mp h2
    simp at h

theorem card_W (n : ℕ) : ∑ j : Fin 7, (((layer n).filter (fun m => isW true m j)).card +
    ((layerD n).filter (fun m => isW false m j)).card) = 3 * (2 * n + 1) := by
  simp only [isW_iff, Fin.sum_univ_seven]
  simp [card_layer0, card_layerD0]
  ring

theorem card_not0 (S : Finset P3) (i : Fin 3) :
    (S.filter (fun m => g3 m i = 0)).card + (S.filter (fun m => ¬ g3 m i = 0)).card = S.card :=
  card_filter_add_card_filter_not _

theorem card_P (n : ℕ) : ∑ j : Fin 7, (((layer n).filter (fun m => isP true m j)).card +
    ((layerD n).filter (fun m => isP false m j)).card) = 3 * n * (n + 1) := by
  simp only [isP, isW_iff, Fin.sum_univ_seven]
  have a := fun i => card_not0 (layer n) i
  simp only [card_layer0] at a
  have h := card_layer n; have h' := card_layerD n
  have a0 := a 0; have a1 := a 1; have a2 := a 2
  simp only [g3_0, g3_1, g3_2] at a0 a1 a2
  simp [ix]
  nlinarith

/-- **Theorem 4(b)**, complete, in space. For a build with N = 2k body pieces and every whole shell n ≥ 0:
* the pieces have 7N(n+1)² faces;
* N(4n² + 5n + 4) of them touch no other piece of the same whole shell over any area;
* 3Nn(n+1) lie partly on faces of other pieces of the same whole shell;
* 3N(2n+1) lie wholly on such faces, and each of these is the face of exactly one other piece;
* every face is of exactly one of the three kinds;
* there are N(14n² + 22n + 11)/2 distinct faces. -/
theorem theorem4b (hB : IsBuild B k) (n : ℕ) [DecidablePred (FreeF B n)] [DecidablePred (PartF B n)]
    [DecidablePred (WholeF B n)] [DecidableEq (Set R3)] :
    (faces B n).card = 7 * (2 * k) * (n + 1) ^ 2 ∧
    ((faces B n).filter (FreeF B n)).card = 2 * k * (4 * n ^ 2 + 5 * n + 4) ∧
    ((faces B n).filter (PartF B n)).card = 3 * (2 * k) * n * (n + 1) ∧
    ((faces B n).filter (WholeF B n)).card = 3 * (2 * k) * (2 * n + 1) ∧
    (∀ x ∈ faces B n, WholeF B n x → ∃! y, y ∈ faces B n ∧ y.1 ≠ x.1 ∧ face y.1 y.2 = face x.1 x.2) ∧
    (∀ x ∈ faces B n, (FreeF B n x ∧ ¬ PartF B n x ∧ ¬ WholeF B n x) ∨ (¬ FreeF B n x ∧ PartF B n x ∧ ¬ WholeF B n x) ∨
      (¬ FreeF B n x ∧ ¬ PartF B n x ∧ WholeF B n x)) ∧
    ((faces B n).image (fun x => face x.1 x.2)).card = k * (14 * n ^ 2 + 22 * n + 11) := by
  have hN : B.toFinset.card = 2 * k := hB.2.1.1
  have memq : ∀ x ∈ faces B n, (x.1.1, x.1.2.1, x.1.2.2) ∈ pcs B n := fun x hx => (mem_product.mp hx).1
  have cW : ((faces B n).filter (WholeF B n)).card = 3 * (2 * k) * (2 * n + 1) := by
    rw [card_faces_filter n isW _ (fun x hx => wholeF_iff hB (memq x hx)), card_W, hN]; ring
  have cP : ((faces B n).filter (PartF B n)).card = 3 * (2 * k) * n * (n + 1) := by
    rw [card_faces_filter n isP _ (fun x hx => partF_iff hB (memq x hx)), card_P, hN]; ring
  have cT : (faces B n).card = 7 * (2 * k) * (n + 1) ^ 2 := by
    have := card_faces_filter (B := B) n (fun _ _ _ => True) (fun _ => True) (fun _ _ => Iff.rfl)
    simp only [filter_true, sum_const, card_univ, Fintype.card_fin, smul_eq_mul, hN] at this
    rw [this]
    have h := card_layer n; have h' := card_layerD n
    have : (layer n).card + (layerD n).card = (n + 1) ^ 2 := by nlinarith
    rw [this]; ring
  have tri : ∀ x ∈ faces B n, (FreeF B n x ∧ ¬ PartF B n x ∧ ¬ WholeF B n x) ∨
      (¬ FreeF B n x ∧ PartF B n x ∧ ¬ WholeF B n x) ∨ (¬ FreeF B n x ∧ ¬ PartF B n x ∧ WholeF B n x) := by
    intro x hx
    have f := freeF_iff hB (memq x hx) (j := x.2); have p := partF_iff hB (memq x hx) (j := x.2)
    have w := wholeF_iff hB (memq x hx) (j := x.2)
    have pw : isP x.1.2.1 x.1.2.2 x.2 → ¬ isW x.1.2.1 x.1.2.2 x.2 := fun h => h.2
    change (FreeF B n x ↔ _) at f; change (PartF B n x ↔ _) at p; change (WholeF B n x ↔ _) at w
    tauto
  refine ⟨cT, ?_, cP, cW, ?_, tri, ?_⟩
  · have h1 : (faces B n).card = ((faces B n).filter (FreeF B n)).card + ((faces B n).filter (PartF B n)).card
        + ((faces B n).filter (WholeF B n)).card := by
      rw [← card_union_of_disjoint, ← card_union_of_disjoint]
      · congr 1; ext x; simp only [mem_union, mem_filter]
        constructor
        · intro hx; have := tri x hx; tauto
        · tauto
      · rw [disjoint_left]; intro x h1 h2
        simp only [mem_union, mem_filter] at h1 h2; have := tri x h2.1; tauto
      · rw [disjoint_left]; intro x h1 h2
        simp only [mem_filter] at h1 h2; have := tri x h2.1; tauto
    rw [cT, cP, cW] at h1
    nlinarith
  · intro x hx hw
    obtain ⟨y, hy, hne, he, hu, -⟩ := whole_of hB (memq x hx) ((wholeF_iff hB (memq x hx)).mp hw)
    exact ⟨y, ⟨hy, hne, he⟩, fun z ⟨h1, h2, h3⟩ => hu z h1 h2 h3⟩
  · rw [← space_shell_faces hB n, spaceCells]
    congr 1
    · ext X
      simp only [mem_image, faces, pcs, mem_product, mem_univ, and_true]
      have key : ∀ b j, fc b j = if b then faces0.getD j ∅ else (faces0.getD j ∅).image refl2 := fun _ _ => rfl
      constructor
      · rintro ⟨⟨⟨T, b, m⟩, j⟩, ⟨hT, hq⟩, rfl⟩
        refine ⟨(T, tr (dbl m) (fc b j)), ⟨hT, ?_⟩, rfl⟩
        rw [shellCells_eq, mem_cellsOf]
        simp only [conePcs, mem_union, mem_product, mem_singleton] at hq
        have hj : ∀ j : Fin 7, faces0.getD j ∅ ∈ faces0 := by decide +kernel
        rcases hq with ⟨rfl, hq⟩ | ⟨rfl, hq⟩
        · exact Or.inl ⟨m, hq, _, hj j, rfl⟩
        · exact Or.inr ⟨m, hq, _, hj j, rfl⟩
      · rintro ⟨⟨T, c⟩, ⟨hT, hc⟩, rfl⟩
        have hj : ∀ a ∈ faces0, ∃ j : Fin 7, a = faces0.getD j ∅ := by decide +kernel
        simp only at hT hc
        rw [shellCells_eq, mem_cellsOf] at hc
        rcases hc with ⟨m, hm, a, ha, rfl⟩ | ⟨m, hm, a, ha, rfl⟩
        · obtain ⟨j, rfl⟩ := hj a ha
          exact ⟨((T, true, m), j), ⟨hT, by simp [conePcs, hm]⟩, rfl⟩
        · obtain ⟨j, rfl⟩ := hj a ha
          exact ⟨((T, false, m), j), ⟨hT, by simp [conePcs, hm]⟩, rfl⟩

/-- Where the kinds lie: a face lies partly on faces of other pieces exactly when it is a pentagon
outside the walls, and wholly exactly when it lies in a wall of its cone. -/
theorem theorem4b_kinds (hB : IsBuild B k) (n : ℕ) : ∀ x ∈ faces B n,
    (PartF B n x ↔ isP x.1.2.1 x.1.2.2 x.2) ∧ (WholeF B n x ↔ isW x.1.2.1 x.1.2.2 x.2) :=
  fun _ hx => ⟨partF_iff hB (mem_product.mp hx).1, wholeF_iff hB (mem_product.mp hx).1⟩

/-! ### The five solids, small cases against the paper, and controls -/

open scoped Classical in
/-- Theorem 4(b) for the five solids: N = 4, 8, 24, 20, 60 -/
theorem theorem4b_solids (n : ℕ) : ∀ x ∈ [(tetrahedron.body, 4), (octahedron.body, 8), (cube.body, 24),
    (icosahedron.body, 20), (dodecahedron.body, 60)],
    (faces x.1 n).card = 7 * x.2 * (n + 1) ^ 2 ∧
    ((faces x.1 n).filter (FreeF x.1 n)).card = x.2 * (4 * n ^ 2 + 5 * n + 4) ∧
    ((faces x.1 n).filter (PartF x.1 n)).card = 3 * x.2 * n * (n + 1) ∧
    ((faces x.1 n).filter (WholeF x.1 n)).card = 3 * x.2 * (2 * n + 1) ∧
    2 * ((faces x.1 n).image (fun y => face y.1 y.2)).card = x.2 * (14 * n ^ 2 + 22 * n + 11) := by
  have key : ∀ B k, IsBuild B k → (faces B n).card = 7 * (2 * k) * (n + 1) ^ 2 ∧
      ((faces B n).filter (FreeF B n)).card = (2 * k) * (4 * n ^ 2 + 5 * n + 4) ∧
      ((faces B n).filter (PartF B n)).card = 3 * (2 * k) * n * (n + 1) ∧
      ((faces B n).filter (WholeF B n)).card = 3 * (2 * k) * (2 * n + 1) ∧
      2 * ((faces B n).image (fun y => face y.1 y.2)).card = (2 * k) * (14 * n ^ 2 + 22 * n + 11) := by
    intro B k hB
    obtain ⟨h1, h2, h3, h4, -, -, h5⟩ := theorem4b hB n
    exact ⟨h1, h2, h3, h4, by rw [h5]; ring⟩
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl
  · exact key _ 2 build_tetrahedron
  · exact key _ 4 build_octahedron
  · exact key _ 12 build_cube
  · exact key _ 10 build_icosahedron
  · exact key _ 30 build_dodecahedron

/-- Direct count in one cone at n = 1, from the definitions: 9 = 3(n+1) + 3n faces in walls, 6 = 3n(n+1) pentagons
outside the walls, of 28 faces, 13 = 4n² + 5n + 4 left. -/
example : ((conePcs 1 ×ˢ (univ : Finset (Fin 7))).filter (fun y => isW y.1.1 y.1.2 y.2)).card = 9 ∧
    ((conePcs 1 ×ˢ (univ : Finset (Fin 7))).filter (fun y => isP y.1.1 y.1.2 y.2)).card = 6 ∧
    (conePcs 1 ×ˢ (univ : Finset (Fin 7))).card = 28 := by decide +kernel

/-- control: wrong numbers are refuted (the tetrahedron at n = 1 has 52 free, 24 partly and 36 wholly shared faces; a
count that misses the faces in the walls of the turned pieces would give 3N(n+1) = 24 wholly shared ones) -/
theorem control_whole : ¬ ∀ (_ : DecidablePred (WholeF tetrahedron.body 1)),
    ((faces tetrahedron.body 1).filter (WholeF tetrahedron.body 1)).card = 24 := by
  classical
  intro h
  have h1 := h inferInstance
  have h2 := (theorem4b build_tetrahedron 1).2.2.2.1
  rw [h1] at h2
  exact absurd h2 (by decide)

end HeptaCells

#print axioms HeptaCells.theorem4b
#print axioms HeptaCells.theorem4b_kinds
#print axioms HeptaCells.theorem4b_solids
#print axioms HeptaCells.control_whole
