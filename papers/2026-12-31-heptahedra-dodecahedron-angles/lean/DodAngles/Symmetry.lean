module

public import Solution

@[expose] public section

/-!
# The symmetry of the count: `6 ∣ a(n)` for every `n`, `12 ∣ a(n)` for every `n ≥ 1`

`a(n) = angleCount dodecahedron n` of `Challenge.lean` (real 3-space). Three symmetries of the dodecahedron keep the axis
line through `A = (φ, 0, 1/φ)`: the central inversion `X ↦ -X`, the mirror `y ↦ -y`, and the rotation by 120° about the
axis (`rot`). Each maps the corners of whole shell `n` to corners of whole shell `n`, so it permutes the directions round
the axis (`dirs_map`).

* The rotation leaves no direction fixed, so `3 ∣ a(n)`; the inversion leaves none fixed, so `2 ∣ a(n)`.
* The mirror exchanges the directions with `y > 0` and those with `y < 0`. Exactly two directions have `y = 0`, and both
  are present for `n ≥ 1`. The half-turn `(x, y, z) ↦ (-x, y, -z)` permutes the directions with `y > 0` and fixes
  exactly one of them, the positive `y`-axis (through an edge midpoint), present for `n ≥ 1`. So their number is odd and
  `a(n) = 2 + 2 · odd` is divisible by 4.

With Claude (Anthropic).
-/

namespace DodAngles

open HeptaShells Matrix

local notation "φ" => Real.goldenRatio

/-! ## Counting with a symmetry -/

/-- For a prime `p`, a map of a finite set to itself whose `p`-th iterate is the identity: the number of elements and the
number of fixed elements agree modulo `p`. -/
lemma ncard_modEq {β : Type*} {D : Set β} (hD : D.Finite) (p : ℕ) [Fact p.Prime] (f : β → β)
    (hm : ∀ x ∈ D, f x ∈ D) (hp : ∀ x ∈ D, f^[p] x = x) :
    D.ncard ≡ {x ∈ D | f x = x}.ncard [MOD p] := by
  classical
  have : Fintype D := hD.fintype
  let g : Function.End D := fun x => ⟨f x.1, hm x.1 x.2⟩
  have hit : ∀ (k : ℕ) (x : D), ((g ^ k) x).1 = f^[k] x.1 := by
    intro k
    induction k with
    | zero => intro x; rfl
    | succ k ih =>
      intro x
      rw [pow_succ, Function.iterate_succ_apply]
      exact ih (g x)
  have hg : g ^ p ^ 1 = 1 := by
    funext x
    apply Subtype.ext
    rw [pow_one, hit, hp x.1 x.2]; rfl
  have h := Equiv.Perm.card_fixedPoints_modEq (f := g) (p := p) (n := 1) hg
  have e1 : D.ncard = Fintype.card D := by rw [← Nat.card_coe_set_eq, Nat.card_eq_fintype_card]
  have e2 : {x ∈ D | f x = x}.ncard = Fintype.card (Function.fixedPoints g) := by
    rw [← Nat.card_eq_fintype_card, ← Nat.card_coe_set_eq]
    refine Nat.card_congr ⟨fun x => ⟨⟨x.1, x.2.1⟩, Subtype.ext x.2.2⟩,
      fun x => ⟨x.1.1, x.1.2, congrArg Subtype.val x.2⟩, fun _ => rfl, fun _ => rfl⟩
  rw [e1, e2]; exact h

/-! ## Symmetries of the build -/

/-- A linear isometry that keeps the dodecahedron (corners and face centres) and the axis line. -/
structure AxisSym (f : P3 → P3) : Prop where
  add : ∀ u v, f (u + v) = f u + f v
  smul : ∀ (c : ℝ) u, f (c • u) = c • f u
  dot : ∀ u v, f u ⬝ᵥ f v = u ⬝ᵥ v
  corner : ∀ v ∈ dodCorners, f v ∈ dodCorners
  centre : ∀ v ∈ dodCentres, f v ∈ dodCentres
  axis : f dodecahedron.axis = dodecahedron.axis ∨ f dodecahedron.axis = -dodecahedron.axis

namespace AxisSym

variable {f : P3 → P3} (hf : AxisSym f)
include hf

lemma zero : f 0 = 0 := by simpa using hf.smul 0 0

lemma sub (u v : P3) : f (u - v) = f u - f v := by
  have h := hf.add u ((-1 : ℝ) • v)
  rw [hf.smul] at h
  simpa [sub_eq_add_neg] using h

lemma body {T : Tet} (hT : T ∈ dodecahedron.body) : ((f T.1, f T.2.1, f T.2.2) : Tet) ∈ dodecahedron.body := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := hT
  refine ⟨hf.centre _ h1, hf.corner _ h2, hf.corner _ h3, ?_, ?_, ?_⟩
  · simpa only [hf.dot] using h4
  · simpa only [hf.dot] using h5
  · simpa only [dist2, ← hf.sub, hf.dot] using h6

lemma vert (T : Tet) (x : Fin 4) : HeptaShells.vert (f T.1, f T.2.1, f T.2.2) x = f (HeptaShells.vert T x) := by
  fin_cases x <;> simp [HeptaShells.vert, hf.zero]

lemma piece {T : Tet} {Y : P3} (hY : Y ∈ pieceCorners T) : f Y ∈ pieceCorners (f T.1, f T.2.1, f T.2.2) := by
  rcases hY with rfl | ⟨x, y, hx, hy, rfl⟩
  · exact Or.inl hf.zero
  · exact Or.inr ⟨x, y, hx, hy, by rw [hf.add, hf.smul, hf.smul, hf.vert, hf.vert]⟩

/-- A symmetry maps the corners of whole shell `n` to corners of whole shell `n`. -/
lemma nodes {n : ℕ} {X : P3} (hX : X ∈ wholeShellNodes dodecahedron.body n) :
    f X ∈ wholeShellNodes dodecahedron.body n := by
  rcases hX with ⟨T, hT, a, b, c, h, Y, hY, rfl⟩ | ⟨T, hT, a, b, c, h, Y, hY, rfl⟩
  · refine Or.inl ⟨_, hf.body hT, a, b, c, h, f Y, hf.piece hY, ?_⟩
    simp only [hf.add, hf.smul]
  · refine Or.inr ⟨_, hf.body hT, a, b, c, h, f Y, hf.piece hY, ?_⟩
    simp only [hf.add, hf.smul, hf.sub]

lemma perp (X : P3) : f (perp dodecahedron.axis X) = HeptaShells.perp dodecahedron.axis (f X) := by
  unfold HeptaShells.perp
  rw [hf.sub, hf.smul]
  have h := hf.dot X dodecahedron.axis
  rcases hf.axis with e | e <;> rw [e] at h ⊢
  · rw [h]
  · rw [dotProduct_neg] at h
    rw [← h, neg_div, smul_neg, neg_smul, neg_neg]

lemma ray (v : P3) : f '' ray v = HeptaShells.ray (f v) := by
  ext w
  constructor
  · rintro ⟨_, ⟨t, ht, rfl⟩, rfl⟩; exact ⟨t, ht, hf.smul t v⟩
  · rintro ⟨t, ht, rfl⟩; exact ⟨t • v, ⟨t, ht, rfl⟩, hf.smul t v⟩

lemma ne_zero {v : P3} (hv : v ≠ 0) : f v ≠ 0 := by
  intro h
  apply hv
  rw [← dotProduct_self_eq_zero, ← hf.dot, h, dotProduct_zero]

end AxisSym

/-- The directions round the axis of whole shell `n`; `a(n)` is their number. -/
def dirs (n : ℕ) : Set (Set P3) :=
  {r | ∃ X ∈ wholeShellNodes dodecahedron.body n, perp dodecahedron.axis X ≠ 0 ∧ r = ray (perp dodecahedron.axis X)}

lemma angleCount_eq (n : ℕ) : angleCount dodecahedron n = (dirs n).ncard := rfl

/-- A symmetry permutes the directions. -/
lemma dirs_map {f : P3 → P3} (hf : AxisSym f) {n : ℕ} {r : Set P3} (hr : r ∈ dirs n) : f '' r ∈ dirs n := by
  obtain ⟨X, hX, h0, rfl⟩ := hr
  exact ⟨f X, hf.nodes hX, by rw [← hf.perp]; exact hf.ne_zero h0, by rw [hf.ray, hf.perp]⟩

/-! ## The golden ratio, and the plane across the axis -/

lemma gsq : φ ^ 2 = φ + 1 := Real.goldenRatio_sq
lemma gpos : 0 < φ := Real.goldenRatio_pos
lemma ginv : 1 / φ = φ - 1 := by
  rw [div_eq_iff gpos.ne']; linear_combination -gsq
lemma gdiv (s : ℝ) : s / φ = s * (φ - 1) := by rw [← ginv]; ring

lemma axis_eq : dodecahedron.axis = ![φ, 0, φ - 1] := by rw [← ginv]; rfl

lemma vec_ext {u v : P3} (h0 : u 0 = v 0) (h1 : u 1 = v 1) (h2 : u 2 = v 2) : u = v := by
  funext i; fin_cases i <;> assumption

lemma dot3 (u v : P3) : u ⬝ᵥ v = u 0 * v 0 + u 1 * v 1 + u 2 * v 2 := by
  simp [dotProduct, Fin.sum_univ_three]

lemma axis_dot : dodecahedron.axis ⬝ᵥ dodecahedron.axis = 3 := by
  rw [axis_eq, dot3]; simp; linear_combination 2 * gsq

/-- A projected point `v` has `v · A = 0`, that is `z = -φ² x`. -/
lemma perp_z (X : P3) : perp dodecahedron.axis X 2 = -(φ + 1) * perp dodecahedron.axis X 0 := by
  have h : perp dodecahedron.axis X ⬝ᵥ dodecahedron.axis = 0 := by
    unfold perp
    rw [sub_dotProduct, smul_dotProduct, axis_dot, smul_eq_mul]; ring
  rw [dot3, axis_eq] at h
  simp at h
  rw [← axis_eq] at h
  linear_combination φ * h - (perp dodecahedron.axis X 0 + perp dodecahedron.axis X 2) * gsq

lemma ray_self (v : P3) : v ∈ ray v := ⟨1, one_pos, (one_smul _ _).symm⟩

lemma ray_smul {t : ℝ} (ht : 0 < t) (v : P3) : ray (t • v) = ray v := by
  ext w; constructor
  · rintro ⟨s, hs, rfl⟩; exact ⟨s * t, mul_pos hs ht, by rw [smul_smul]⟩
  · rintro ⟨s, hs, rfl⟩
    exact ⟨s / t, div_pos hs ht, by rw [smul_smul, div_mul_cancel₀ _ ht.ne']⟩

/-! ## The three symmetries -/

lemma pm_neg {s : ℝ} (h : pm s) : pm (-s) := by rcases h with rfl | rfl <;> simp [pm]

lemma corner_neg {v : P3} (hv : v ∈ dodCorners) : -v ∈ dodCorners := by
  rcases hv with ⟨a, b, c, ha, hb, hc, rfl⟩ | ⟨s, t, hs, ht, h⟩
  · exact Or.inl ⟨-a, -b, -c, pm_neg ha, pm_neg hb, pm_neg hc, by simp⟩
  · refine Or.inr ⟨-s, -t, pm_neg hs, pm_neg ht, ?_⟩
    rcases h with rfl | rfl | rfl
    · left; simp [neg_div]
    · right; left; simp [neg_div]
    · right; right; simp [neg_div]

lemma centre_neg {v : P3} (hv : v ∈ dodCentres) : -v ∈ dodCentres := by
  obtain ⟨s, t, hs, ht, h⟩ := hv
  refine ⟨-s, -t, pm_neg hs, pm_neg ht, ?_⟩
  rcases h with rfl | rfl | rfl
  · left; rw [← smul_neg]; simp
  · right; left; rw [← smul_neg]; simp
  · right; right; rw [← smul_neg]; simp

/-- The central inversion. -/
lemma sym_neg : AxisSym (fun v => -v) where
  add u v := by simp [add_comm]
  smul c u := by simp
  dot u v := by simp
  corner _ h := corner_neg h
  centre _ h := centre_neg h
  axis := Or.inr rfl

/-- The mirror `y ↦ -y`. -/
def mir (v : P3) : P3 := ![v 0, -v 1, v 2]

lemma sym_mir : AxisSym mir where
  add u v := by apply vec_ext <;> simp [mir]; ring
  smul c u := by apply vec_ext <;> simp [mir]
  dot u v := by rw [dot3, dot3]; simp [mir]
  corner v hv := by
    rcases hv with ⟨a, b, c, ha, hb, hc, rfl⟩ | ⟨s, t, hs, ht, rfl | rfl | rfl⟩
    · exact Or.inl ⟨a, -b, c, ha, pm_neg hb, hc, by simp [mir]⟩
    · exact Or.inr ⟨-s, t, pm_neg hs, ht, Or.inl (by simp [mir, neg_div])⟩
    · exact Or.inr ⟨s, -t, hs, pm_neg ht, Or.inr (Or.inl (by simp [mir]))⟩
    · exact Or.inr ⟨s, t, hs, ht, Or.inr (Or.inr (by simp [mir]))⟩
  centre v hv := by
    obtain ⟨s, t, hs, ht, rfl | rfl | rfl⟩ := hv
    · exact ⟨s, t, hs, ht, Or.inl (by simp [mir])⟩
    · exact ⟨-s, t, pm_neg hs, ht, Or.inr (Or.inl (by simp [mir]))⟩
    · exact ⟨s, -t, hs, pm_neg ht, Or.inr (Or.inr (by simp [mir]))⟩
  axis := Or.inl (by rw [axis_eq]; simp [mir])

/-- The rotation by 120° about the axis, `(1/2) (-1 + A Aᵀ + [A]×)`. -/
noncomputable def rot (v : P3) : P3 :=
  ![(φ * v 0 - (φ - 1) * v 1 + v 2) / 2, ((φ - 1) * v 0 - v 1 - φ * v 2) / 2, (v 0 + φ * v 1 - (φ - 1) * v 2) / 2]

lemma rot_add (u v : P3) : rot (u + v) = rot u + rot v := by
  apply vec_ext <;> simp [rot] <;> ring

lemma rot_smul (c : ℝ) (u : P3) : rot (c • u) = c • rot u := by
  apply vec_ext <;> simp [rot] <;> ring

lemma rot_neg (u : P3) : rot (-u) = -rot u := by
  have := rot_smul (-1) u
  simpa using this

lemma rot_dot (u v : P3) : rot u ⬝ᵥ rot v = u ⬝ᵥ v := by
  rw [dot3, dot3]; simp [rot]
  have q := gsq
  generalize φ = g at *
  linear_combination ((u 0 * v 0 + u 1 * v 1 + u 2 * v 2) / 2 -
    (u 0 * v 1 + u 1 * v 0 + u 0 * v 2 + u 2 * v 0 + u 1 * v 2 + u 2 * v 1) / 4) * q

lemma rot_eq {a b c x y z : ℝ} (h0 : φ * a - (φ - 1) * b + c = 2 * x) (h1 : (φ - 1) * a - b - φ * c = 2 * y)
    (h2 : a + φ * b - (φ - 1) * c = 2 * z) : rot ![a, b, c] = ![x, y, z] := by
  apply vec_ext
  · simp [rot]; linarith
  · simp [rot]; linarith
  · simp [rot]; linarith

lemma p1 : pm 1 := Or.inl rfl
lemma m1 : pm (-1) := Or.inr rfl

/-- The three kinds of corners beside the cube corners. -/
lemma cor1 {s t : ℝ} (hs : pm s) (ht : pm t) : ![0, s * (φ - 1), t * φ] ∈ dodCorners :=
  Or.inr ⟨s, t, hs, ht, Or.inl (by rw [gdiv])⟩
lemma cor2 {s t : ℝ} (hs : pm s) (ht : pm t) : ![s * (φ - 1), t * φ, 0] ∈ dodCorners :=
  Or.inr ⟨s, t, hs, ht, Or.inr (Or.inl (by rw [gdiv]))⟩
lemma cor3 {s t : ℝ} (hs : pm s) (ht : pm t) : ![t * φ, 0, s * (φ - 1)] ∈ dodCorners :=
  Or.inr ⟨s, t, hs, ht, Or.inr (Or.inr (by rw [gdiv]))⟩
lemma cor0 {a b c : ℝ} (ha : pm a) (hb : pm b) (hc : pm c) : ![a, b, c] ∈ dodCorners :=
  Or.inl ⟨a, b, c, ha, hb, hc, rfl⟩

lemma mem_neg {S : Set P3} (hS : ∀ v ∈ S, -v ∈ S) {v w : P3} (e : w = -v) (h : rot v ∈ S) : rot w ∈ S := by
  rw [e, rot_neg]; exact hS _ h

lemma rot_corner (v : P3) (hv : v ∈ dodCorners) : rot v ∈ dodCorners := by
  have hN := @corner_neg
  have q := gsq
  have c1 : rot ![1, 1, 1] ∈ dodCorners := by
    rw [rot_eq (x := 1) (y := -1) (z := 1) (by ring) (by ring) (by ring)]; exact cor0 p1 m1 p1
  have c2 : rot ![1, 1, -1] ∈ dodCorners := by
    rw [rot_eq (x := 0) (y := 1 * (φ - 1)) (z := 1 * φ) (by ring) (by ring) (by ring)]; exact cor1 p1 p1
  have c3 : rot ![1, -1, 1] ∈ dodCorners := by
    rw [rot_eq (x := 1 * φ) (y := 0) (z := -1 * (φ - 1)) (by ring) (by ring) (by ring)]; exact cor3 m1 p1
  have c4 : rot ![1, -1, -1] ∈ dodCorners := by
    rw [rot_eq (x := 1 * (φ - 1)) (y := 1 * φ) (z := 0) (by ring) (by ring) (by ring)]; exact cor2 p1 p1
  have d1 : rot ![0, 1 * (φ - 1), 1 * φ] ∈ dodCorners := by
    rw [rot_eq (x := 1 * (φ - 1)) (y := -1 * φ) (z := 0) (by linear_combination -q) (by linear_combination -q)
      (by ring)]; exact cor2 p1 m1
  have d2 : rot ![0, 1 * (φ - 1), -1 * φ] ∈ dodCorners := by
    rw [rot_eq (x := -1) (y := 1) (z := 1) (by linear_combination -q) (by linear_combination q)
      (by linear_combination 2 * q)]; exact cor0 m1 p1 p1
  have d3 : rot ![1 * (φ - 1), 1 * φ, 0] ∈ dodCorners := by
    rw [rot_eq (x := 0) (y := -1 * (φ - 1)) (z := 1 * φ) (by ring) (by linear_combination q)
      (by linear_combination q)]; exact cor1 m1 p1
  have d4 : rot ![1 * (φ - 1), -1 * φ, 0] ∈ dodCorners := by
    rw [rot_eq (x := 1) (y := 1) (z := -1) (by linear_combination 2 * q) (by linear_combination q)
      (by linear_combination -q)]; exact cor0 p1 p1 m1
  have d5 : rot ![1 * φ, 0, 1 * (φ - 1)] ∈ dodCorners := by
    rw [rot_eq (x := 1 * φ) (y := 0) (z := 1 * (φ - 1)) (by linear_combination q) (by ring)
      (by linear_combination -q)]; exact cor3 p1 p1
  have d6 : rot ![1 * φ, 0, -1 * (φ - 1)] ∈ dodCorners := by
    rw [rot_eq (x := 1) (y := 1) (z := 1) (by linear_combination q) (by linear_combination 2 * q)
      (by linear_combination q)]; exact cor0 p1 p1 p1
  rcases hv with ⟨a, b, c, ha, hb, hc, rfl⟩ | ⟨s, t, hs, ht, h⟩
  · rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> rcases hc with rfl | rfl
    · exact c1
    · exact c2
    · exact c3
    · exact c4
    · exact mem_neg (fun _ => hN) (by simp) c4
    · exact mem_neg (fun _ => hN) (by simp) c3
    · exact mem_neg (fun _ => hN) (by simp) c2
    · exact mem_neg (fun _ => hN) (by simp) c1
  · simp only [gdiv] at h
    rcases h with rfl | rfl | rfl <;> rcases hs with rfl | rfl <;> rcases ht with rfl | rfl
    · exact d1
    · exact d2
    · exact mem_neg (fun _ => hN) (by simp) d2
    · exact mem_neg (fun _ => hN) (by simp) d1
    · exact d3
    · exact d4
    · exact mem_neg (fun _ => hN) (by simp) d4
    · exact mem_neg (fun _ => hN) (by simp) d3
    · exact d5
    · exact mem_neg (fun _ => hN) (by simp) d6
    · exact d6
    · exact mem_neg (fun _ => hN) (by simp) d5

lemma rot_centre (v : P3) (hv : v ∈ dodCentres) : rot v ∈ dodCentres := by
  have hN := @centre_neg
  have q := gsq
  have d1 : rot ((φ / √5) • ![1, 0, 1 * φ]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := 1 * φ) (y := -1) (z := 0) (by ring) (by linear_combination -q) (by linear_combination -q)]
    exact ⟨-1, 1, m1, p1, Or.inr (Or.inl rfl)⟩
  have d2 : rot ((φ / √5) • ![1, 0, -1 * φ]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := 0) (y := 1 * φ) (z := 1) (by ring) (by linear_combination q) (by linear_combination q)]
    exact ⟨1, 1, p1, p1, Or.inr (Or.inr rfl)⟩
  have d3 : rot ((φ / √5) • ![1 * φ, 1, 0]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := 1) (y := 0) (z := 1 * φ) (by linear_combination q) (by linear_combination q) (by ring)]
    exact ⟨1, 1, p1, p1, Or.inl rfl⟩
  have d4 : rot ((φ / √5) • ![1 * φ, -1, 0]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := 1 * φ) (y := 1) (z := 0) (by linear_combination q) (by linear_combination q) (by ring)]
    exact ⟨1, 1, p1, p1, Or.inr (Or.inl rfl)⟩
  have d5 : rot ((φ / √5) • ![0, 1 * φ, 1]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := 0) (y := -1 * φ) (z := 1) (by linear_combination -q) (by ring) (by linear_combination q)]
    exact ⟨1, -1, p1, m1, Or.inr (Or.inr rfl)⟩
  have d6 : rot ((φ / √5) • ![0, 1 * φ, -1]) ∈ dodCentres := by
    rw [rot_smul, rot_eq (x := -1) (y := 0) (z := 1 * φ) (by linear_combination -q) (by ring) (by linear_combination q)]
    exact ⟨-1, 1, m1, p1, Or.inl rfl⟩
  obtain ⟨s, t, hs, ht, h⟩ := hv
  rcases h with rfl | rfl | rfl <;> rcases hs with rfl | rfl <;> rcases ht with rfl | rfl
  · exact d1
  · exact d2
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d2
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d1
  · exact d3
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d4
  · exact d4
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d3
  · exact d5
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d6
  · exact d6
  · exact mem_neg (fun _ => hN) (by rw [← smul_neg]; simp) d5

lemma sym_rot : AxisSym rot where
  add := rot_add
  smul := rot_smul
  dot := rot_dot
  corner := rot_corner
  centre := rot_centre
  axis := Or.inl (by
    rw [axis_eq]
    exact rot_eq (by linear_combination gsq) (by ring) (by linear_combination -gsq))

/-- Three turns by 120° are the identity. -/
lemma rot_three (v : P3) : rot (rot (rot v)) = v := by
  have q := gsq
  have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
  unfold rot
  generalize φ = g at *
  apply vec_ext
  · simp; ring_nf; simp only [q, q3]; ring
  · simp; ring_nf; simp only [q, q3]; ring
  · simp; ring_nf; simp only [q, q3]; ring

/-! ## `6 ∣ a(n)` -/

lemma img_img {f : P3 → P3} (p : ℕ) (h : ∀ v, f^[p] v = v) (r : Set P3) : (fun r : Set P3 => f '' r)^[p] r = r := by
  have e : ∀ (k : ℕ) (r : Set P3), (fun r : Set P3 => f '' r)^[k] r = f^[k] '' r := by
    intro k
    induction k with
    | zero => intro r; simp
    | succ k ih => intro r; rw [Function.iterate_succ_apply, ih, Function.iterate_succ, Set.image_comp]
  rw [e, show f^[p] = id from funext h, Set.image_id]

/-- The rotation fixes no direction. -/
lemma rot_free {n : ℕ} {r : Set P3} (hr : r ∈ dirs n) : rot '' r ≠ r := by
  obtain ⟨X, -, h0, rfl⟩ := hr
  rw [sym_rot.ray]
  intro h
  have hm := ray_self (rot (perp dodecahedron.axis X))
  rw [h] at hm
  obtain ⟨t, ht, e⟩ := hm
  have hz := perp_z X
  generalize perp dodecahedron.axis X = v at *
  have e3 : t ^ 3 • v = v := by
    conv_rhs => rw [← rot_three v]
    rw [e, rot_smul, e, rot_smul, rot_smul, e, smul_smul, smul_smul]
    congr 1; ring
  have ht1 : t = 1 := by
    have : (t ^ 3 - 1) • v = 0 := by rw [sub_smul, e3, one_smul, sub_self]
    rcases smul_eq_zero.mp this with h | h
    · have h' : (t - 1) * (t ^ 2 + t + 1) = 0 := by linear_combination h
      rcases mul_eq_zero.mp h' with h | h
      · linarith
      · nlinarith
    · exact absurd h h0
  rw [ht1, one_smul] at e
  have e0 : rot v 0 = v 0 := congrFun e 0
  have e1 : rot v 1 = v 1 := congrFun e 1
  simp [rot] at e0 e1
  rw [hz] at e0 e1
  have q := gsq
  have g := gpos
  have hg1 : 1 < φ := Real.one_lt_goldenRatio
  -- `-3 x = (φ - 1) y` and `3 y = (4 φ) x`-type relations force `x = y = 0`
  have a0 : (φ - 1) * v 1 = -3 * v 0 := by linear_combination -2 * e0
  have a1 : 3 * v 1 = (φ - 1 + φ * (φ + 1)) * v 0 := by linear_combination -2 * e1
  have h00 : v 0 * (9 + (φ - 1) * (φ - 1 + φ * (φ + 1))) = 0 := by linear_combination 3 * a0 - (φ - 1) * a1
  have hpos : 0 < 9 + (φ - 1) * (φ - 1 + φ * (φ + 1)) := by
    have : 0 < φ - 1 := by linarith
    positivity
  have x0 : v 0 = 0 := by
    rcases mul_eq_zero.mp h00 with h | h
    · exact h
    · exact absurd h hpos.ne'
  have y0 : v 1 = 0 := by rw [x0] at a1; linarith
  exact h0 (vec_ext x0 y0 (by rw [hz, x0]; simp))

/-- A direction is not the opposite direction. -/
lemma ray_neg_ne {v : P3} (h0 : v ≠ 0) : ray (-v) ≠ ray v := by
  intro h
  have hm := ray_self (-v)
  rw [h] at hm
  obtain ⟨t, ht, e⟩ := hm
  have : (t + 1) • v = 0 := by rw [add_smul, ← e, one_smul]; simp
  rcases smul_eq_zero.mp this with h | h
  · linarith
  · exact h0 h

lemma neg_free {n : ℕ} {r : Set P3} (hr : r ∈ dirs n) : (fun v : P3 => -v) '' r ≠ r := by
  obtain ⟨X, -, h0, rfl⟩ := hr
  rw [sym_neg.ray]
  exact ray_neg_ne h0

/-- **`a(n)` is divisible by 6 for every whole shell `n ≥ 0`.** -/
theorem six_dvd_angleCount (n : ℕ) : 6 ∣ angleCount dodecahedron n := by
  rw [angleCount_eq]
  rcases (dirs n).finite_or_infinite with hD | hD
  swap
  · rw [hD.ncard]; exact dvd_zero _
  have h3 : 3 ∣ (dirs n).ncard := by
    have : Fact (Nat.Prime 3) := ⟨Nat.prime_three⟩
    have h := ncard_modEq hD 3 (fun r => rot '' r) (fun r hr => dirs_map sym_rot hr)
      (fun r _ => img_img (f := rot) 3 rot_three r)
    have e : {x ∈ dirs n | (fun r => rot '' r) x = x} = ∅ :=
      Set.eq_empty_iff_forall_notMem.mpr fun r hr => rot_free hr.1 hr.2
    rw [e, Set.ncard_empty] at h
    exact (Nat.modEq_zero_iff_dvd).mp h
  have h2 : 2 ∣ (dirs n).ncard := by
    have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
    have h := ncard_modEq hD 2 (fun r => (fun v : P3 => -v) '' r) (fun r hr => dirs_map sym_neg hr)
      (fun r _ => img_img 2 (fun v => neg_neg v) r)
    have e : {x ∈ dirs n | (fun r => (fun v : P3 => -v) '' r) x = x} = ∅ :=
      Set.eq_empty_iff_forall_notMem.mpr fun r hr => neg_free hr.1 hr.2
    rw [e, Set.ncard_empty] at h
    exact (Nat.modEq_zero_iff_dvd).mp h
  omega

/-! ## Two corners of every whole shell `n ≥ 1` -/

lemma g5 : √5 = 2 * φ - 1 := by unfold Real.goldenRatio; ring

lemma g5pos : 0 < √5 := by positivity

lemma k_eq : φ / √5 * √5 = φ := div_mul_cancel₀ _ g5pos.ne'

/-- `k = φ/√5` in the field of the golden ratio: `5 k = φ + 2`. -/
lemma k5 : 5 * (φ / √5) = φ + 2 := by
  have h := k_eq
  rw [g5] at h ⊢
  linear_combination (2 * φ - 1) * h - (4 * (φ / (2 * φ - 1)) - 2) * gsq

/-- The cone of the face centre `(φ/√5)(φ, 1, 0)` and the edge from `(φ, 0, -1/φ)` to `A`. -/
lemma cone_mirror : ((φ / √5) • ![1 * φ, 1, 0], ![1 * φ, 0, -1 / φ], ![1 * φ, 0, 1 / φ]) ∈ dodecahedron.body := by
  have q := gsq
  have hk := k5
  refine ⟨⟨1, 1, p1, p1, Or.inr (Or.inl rfl)⟩, Or.inr ⟨-1, 1, m1, p1, Or.inr (Or.inr rfl)⟩,
    Or.inr ⟨1, 1, p1, p1, Or.inr (Or.inr rfl)⟩, ?_, ?_, ?_⟩
  · simp only [dot3]; simp; generalize φ / √5 = k at *
    obtain rfl : k = (φ + 2) / 5 := by linarith
    have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
    have q4 : φ ^ 4 = 3 * φ + 2 := by linear_combination (φ ^ 2 + φ + 2) * q
    clear hk
    generalize φ = g at *
    ring_nf; simp only [q, q3, q4]; ring
  · simp only [dot3]; simp; generalize φ / √5 = k at *
    obtain rfl : k = (φ + 2) / 5 := by linarith
    have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
    have q4 : φ ^ 4 = 3 * φ + 2 := by linear_combination (φ ^ 2 + φ + 2) * q
    clear hk
    generalize φ = g at *
    ring_nf; simp only [q, q3, q4]; ring
  · simp only [dist2, dot3, gdiv]; simp; ring

/-- The cone of the face centre `(φ/√5)(0, φ, 1)` and the edge from `(1/φ, φ, 0)` to `(-1/φ, φ, 0)`. -/
lemma cone_half : ((φ / √5) • ![0, 1 * φ, 1], ![1 / φ, 1 * φ, 0], ![-1 / φ, 1 * φ, 0]) ∈ dodecahedron.body := by
  have q := gsq
  have hk := k5
  refine ⟨⟨1, 1, p1, p1, Or.inr (Or.inr rfl)⟩, Or.inr ⟨1, 1, p1, p1, Or.inr (Or.inl rfl)⟩,
    Or.inr ⟨-1, 1, m1, p1, Or.inr (Or.inl rfl)⟩, ?_, ?_, ?_⟩
  · simp only [dot3]; simp; generalize φ / √5 = k at *
    obtain rfl : k = (φ + 2) / 5 := by linarith
    have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
    have q4 : φ ^ 4 = 3 * φ + 2 := by linear_combination (φ ^ 2 + φ + 2) * q
    clear hk
    generalize φ = g at *
    ring_nf; simp only [q, q3, q4]; ring
  · simp only [dot3]; simp; generalize φ / √5 = k at *
    obtain rfl : k = (φ + 2) / 5 := by linarith
    have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
    have q4 : φ ^ 4 = 3 * φ + 2 := by linear_combination (φ ^ 2 + φ + 2) * q
    clear hk
    generalize φ = g at *
    ring_nf; simp only [q, q3, q4]; ring
  · simp only [dist2, dot3, gdiv]; simp; ring

/-- `m = (1, 0, -φ²)`, across the axis in the mirror plane. -/
noncomputable def mv : P3 := ![1, 0, -(φ + 1)]

/-- `j = (0, 1, 0)`, the twofold axis. -/
def jv : P3 := ![0, 1, 0]

lemma mv_ne : mv ≠ 0 := fun h => by have := congrFun h 0; simp [mv] at this

/-- The mirror half-plane of `(φ, 0, -1/φ)` is present for `n ≥ 1`. -/
lemma mv_mem {n : ℕ} (hn : 1 ≤ n) : ray mv ∈ dirs n := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have hX : (2 / 3 * n : ℝ) • ![φ, 0, -(φ - 1)] ∈ wholeShellNodes dodecahedron.body n := by
    refine Or.inl ⟨_, cone_mirror, 0, n, 0, by omega, 0, Or.inl rfl, ?_⟩
    apply vec_ext
    · simp; ring
    · simp
    · simp [gdiv]; ring
  have e : perp dodecahedron.axis ((2 / 3 * n : ℝ) • ![φ, 0, -(φ - 1)]) = (2 / 3 * n * (2 / 3) * (φ - 1) : ℝ) • mv := by
    unfold perp
    rw [axis_dot, axis_eq, dot3]
    have q := gsq
    have q3 : φ ^ 3 = 2 * φ + 1 := by linear_combination (φ + 1) * q
    unfold mv
    generalize φ = g at *
    apply vec_ext
    · simp; ring_nf; simp only [q]; ring
    · simp
    · simp; ring
  have hpos : 0 < (2 / 3 * n * (2 / 3) * (φ - 1) : ℝ) := by
    have h2 : 0 < φ - 1 := by linarith [Real.one_lt_goldenRatio]
    positivity
  exact ⟨_, hX, by rw [e]; exact smul_ne_zero hpos.ne' mv_ne, by rw [e, ray_smul hpos]⟩

/-- The half-plane of the edge midpoint `(0, φ, 0)` is present for `n ≥ 1`. -/
lemma jv_mem {n : ℕ} (hn : 1 ≤ n) : ray jv ∈ dirs n := by
  have key : ∃ c : ℝ, 0 < c ∧ c • jv ∈ wholeShellNodes dodecahedron.body n := by
    have g := gpos
    have hc := cone_half
    simp only [gdiv] at hc
    rcases Nat.even_or_odd' n with ⟨j, rfl | rfl⟩
    · have hj : (0 : ℝ) < j := by exact_mod_cast (show 0 < j by omega)
      refine ⟨4 / 3 * j * φ, by positivity, Or.inl ⟨_, hc, 0, j, j, by omega, 0, Or.inl rfl, ?_⟩⟩
      apply vec_ext
      · simp [jv]; ring
      · simp [jv]; ring
      · simp [jv]
    · refine ⟨4 / 3 * (j + 1) * φ, by positivity, Or.inl ⟨_, hc, 0, j, j + 1, by omega,
        (2 / 3 : ℝ) • HeptaShells.vert _ 2 + (1 / 3 : ℝ) • HeptaShells.vert _ 0,
        Or.inr ⟨2, 0, by decide, by decide, rfl⟩, ?_⟩⟩
      apply vec_ext
      · simp [jv, HeptaShells.vert]; ring
      · simp [jv, HeptaShells.vert]; ring
      · simp [jv, HeptaShells.vert]
  obtain ⟨c, hc, hX⟩ := key
  have e : perp dodecahedron.axis (c • jv) = c • jv := by
    unfold perp
    rw [axis_dot, axis_eq, dot3]
    simp [jv]
  have hj : jv ≠ 0 := fun h => by have := congrFun h 1; simp [jv] at this
  exact ⟨_, hX, by rw [e]; exact smul_ne_zero hc.ne' hj, by rw [e, ray_smul hc]⟩

/-! ## `12 ∣ a(n)` for `n ≥ 1` -/

/-- The directions with `y > 0`. -/
def dpos (n : ℕ) : Set (Set P3) := {r ∈ dirs n | ∀ w ∈ r, 0 < w 1}
/-- The directions with `y < 0`. -/
def dneg (n : ℕ) : Set (Set P3) := {r ∈ dirs n | ∀ w ∈ r, w 1 < 0}

lemma mir_mir (v : P3) : mir (mir v) = v := by apply vec_ext <;> simp [mir]

lemma dneg_eq (n : ℕ) : dneg n = (fun r => mir '' r) '' dpos n := by
  have hmm : ∀ r : Set P3, mir '' (mir '' r) = r := fun r => by
    rw [← Set.image_comp]; rw [show mir ∘ mir = id from funext mir_mir, Set.image_id]
  ext r
  constructor
  · rintro ⟨hr, h⟩
    refine ⟨mir '' r, ⟨dirs_map sym_mir hr, ?_⟩, hmm r⟩
    rintro _ ⟨w, hw, rfl⟩
    have := h w hw
    simp [mir]; linarith
  · rintro ⟨r, ⟨hr, h⟩, rfl⟩
    refine ⟨dirs_map sym_mir hr, ?_⟩
    rintro _ ⟨w, hw, rfl⟩
    have := h w hw
    simp [mir]; linarith

lemma ncard_dneg (n : ℕ) : (dneg n).ncard = (dpos n).ncard := by
  rw [dneg_eq]
  apply Set.ncard_image_of_injective
  exact Set.image_injective.mpr (Function.LeftInverse.injective mir_mir)

/-- The half-turn `(x, y, z) ↦ (-x, y, -z)`. -/
def half (v : P3) : P3 := -mir v

lemma half_img (r : Set P3) : half '' r = (fun v : P3 => -v) '' (mir '' r) := by
  rw [← Set.image_comp]; rfl

/-- The directions in the mirror plane are the two of `± m`. -/
lemma dzero_eq {n : ℕ} (hn : 1 ≤ n) : dirs n = {ray mv, ray (-mv)} ∪ (dpos n ∪ dneg n) := by
  ext r
  constructor
  · intro hr
    obtain ⟨X, hX, h0, e⟩ := id hr
    have hz := perp_z X
    generalize perp dodecahedron.axis X = v at *
    rcases lt_trichotomy (v 1) 0 with h | h | h
    · right; right
      refine ⟨hr, ?_⟩
      rw [e]; rintro _ ⟨t, ht, rfl⟩
      simpa using mul_neg_of_pos_of_neg ht h
    · left
      have ev : v = v 0 • mv := by
        apply vec_ext
        · simp [mv]
        · simp [mv, h]
        · rw [hz]; simp [mv]; ring
      have hx : v 0 ≠ 0 := fun h' => h0 (by rw [ev, h', zero_smul])
      rcases lt_or_gt_of_ne hx with h' | h'
      · right
        show r = _
        rw [e, ev, show v 0 • mv = (-v 0) • (-mv) by simp, ray_smul (by linarith)]
      · left
        rw [e, ev, ray_smul h']
    · right; left
      refine ⟨hr, ?_⟩
      rw [e]; rintro _ ⟨t, ht, rfl⟩
      simpa using mul_pos ht h
  · rintro ((rfl | h) | h | h)
    · exact mv_mem hn
    · rw [Set.mem_singleton_iff] at h
      rw [h, ← sym_neg.ray]; exact dirs_map sym_neg (mv_mem hn)
    · exact h.1
    · exact h.1

/-- The number of directions with `y > 0` is odd. -/
lemma odd_dpos {n : ℕ} (hn : 1 ≤ n) (hD : (dirs n).Finite) : (dpos n).ncard % 2 = 1 := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have h := ncard_modEq (hD.subset (fun r (hr : r ∈ dpos n) => hr.1)) 2 (fun r => half '' r)
    (fun r hr => by
      refine ⟨by
        show half '' r ∈ dirs n
        rw [half_img]; exact dirs_map sym_neg (dirs_map sym_mir hr.1), ?_⟩
      rintro _ ⟨w, hw, rfl⟩
      simpa [half, mir] using hr.2 w hw)
    (fun r _ => img_img 2 (fun v => by
      show half (half v) = v
      apply vec_ext <;> simp [half, mir]) r)
  have hj : ∀ v : P3, 0 < v 1 → v 0 = 0 → v 2 = 0 → ray v = ray jv := by
    intro v h1 h0 h2
    have : v = v 1 • jv := by apply vec_ext <;> simp [jv, h0, h2]
    rw [this, ray_smul h1]
  have e : {x ∈ dpos n | (fun r => half '' r) x = x} = {ray jv} := by
    ext r
    constructor
    · rintro ⟨⟨hr, hy⟩, hf⟩
      obtain ⟨X, -, h0, rfl⟩ := hr
      have hz := perp_z X
      generalize perp dodecahedron.axis X = v at *
      have hv := hy v (ray_self v)
      have hm : half v ∈ ray v := by
        have : half v ∈ half '' ray v := ⟨v, ray_self v, rfl⟩
        have hf' : half '' ray v = ray v := hf
        rwa [hf'] at this
      obtain ⟨t, ht, et⟩ := hm
      have e1 := congrFun et 1
      have e0 := congrFun et 0
      simp [half, mir] at e1 e0
      have ht1 : t = 1 := by
        have : (t - 1) * v 1 = 0 := by linarith
        rcases mul_eq_zero.mp this with h | h
        · linarith
        · exact absurd h hv.ne'
      have x0 : v 0 = 0 := by rw [ht1] at e0; linarith
      exact hj v hv x0 (by rw [hz, x0, mul_zero])
    · rintro rfl
      refine ⟨⟨jv_mem hn, ?_⟩, ?_⟩
      · rintro _ ⟨t, ht, rfl⟩; simpa [jv] using ht
      · show half '' ray jv = ray jv
        rw [half_img, sym_mir.ray, sym_neg.ray]
        congr 1
        apply vec_ext <;> simp [jv, mir]
  rw [e, Set.ncard_singleton] at h
  exact h

/-- **`a(n)` is divisible by 12 for every whole shell `n ≥ 1`.** -/
theorem twelve_dvd_angleCount (n : ℕ) (hn : 1 ≤ n) : 12 ∣ angleCount dodecahedron n := by
  have h6 := six_dvd_angleCount n
  rw [angleCount_eq] at h6 ⊢
  rcases (dirs n).finite_or_infinite with hD | hD
  swap
  · rw [hD.ncard]; exact dvd_zero _
  have ho := odd_dpos hn hD
  have fp : (dpos n).Finite := hD.subset fun r hr => hr.1
  have fn : (dneg n).Finite := hD.subset fun r hr => hr.1
  have ne : ∀ r ∈ dirs n, r.Nonempty := by
    rintro _ ⟨X, -, -, rfl⟩; exact ⟨_, ray_self _⟩
  have d1 : Disjoint (dpos n) (dneg n) := by
    rw [Set.disjoint_left]
    rintro r ⟨hr, h⟩ ⟨-, h'⟩
    obtain ⟨w, hw⟩ := ne r hr
    exact absurd (h w hw) (not_lt.mpr (h' w hw).le)
  have d2 : Disjoint ({ray mv, ray (-mv)} : Set (Set P3)) (dpos n ∪ dneg n) := by
    rw [Set.disjoint_left]
    have h1 : mv 1 = 0 := by simp [mv]
    rintro r (rfl | h) h'
    · rcases h' with h' | h'
      · have := h'.2 _ (ray_self _); rw [h1] at this; exact lt_irrefl _ this
      · have := h'.2 _ (ray_self _); rw [h1] at this; exact lt_irrefl _ this
    · rw [Set.mem_singleton_iff] at h
      subst h
      rcases h' with h' | h'
      · have := h'.2 _ (ray_self _); rw [Pi.neg_apply, h1, neg_zero] at this; exact lt_irrefl _ this
      · have := h'.2 _ (ray_self _); rw [Pi.neg_apply, h1, neg_zero] at this; exact lt_irrefl _ this
  have hc : (dirs n).ncard = 2 + 2 * (dpos n).ncard := by
    conv_lhs => rw [dzero_eq hn]
    rw [Set.ncard_union_eq d2 (Set.toFinite _) (fp.union fn), Set.ncard_union_eq d1 fp fn, ncard_dneg,
      Set.ncard_pair (ray_neg_ne mv_ne).symm]
    ring
  omega

end DodAngles
