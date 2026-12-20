import Mathlib

/-!
# Hybrid-Vacuus at depth zero: the framework

A **Hybrid-Vacuus** (DICTO's term) is a solid whose convex hull keeps some faces whole and has pits on
the others. The pit over a face `F` at depth `t` is the cone from the apex `t • c_F` (`c_F` the centre
of `F`) over `F`; at `t = 1` the pit is flat, at `t = 0` the apex is the centre `O` of the solid.

This file holds the exact number model and the combinatorial checks used for the five hulls of the
possibility part and for the hulls of the impossibility part. The members at `t = 0` turn out to be
the uniform hemipolyhedra, first found by Badoureau (1881) and listed by Coxeter, Longuet-Higgins
and Miller (1954).

## Number model
`Q d` is `ℤ[√d]`, an element `a + b√d` kept as the integer pair `(a, b)`. It is mapped into `ℝ` by
`Q.val`. We prove that `val` respects `+`, `-`, `*` (`val_add`, `val_sub`, `val_neg`, `val_mul`), that it
is injective when `√d` is irrational (`eq_zero_of_val_eq_zero`), and that the decision procedure
`posB` is sound (`val_pos_of_posB`). So every equation `x = 0` and every `posB x = true` checked
exactly in `Q d` is the same statement about the real number `val x`.
-/

namespace HybridHemi

/-- An element `a + b√d` of `ℤ[√d]`, as the integer pair `(a, b)`. -/
structure Q (d : ℕ) where
  a : ℤ
  b : ℤ
deriving DecidableEq

namespace Q
variable {d : ℕ}

instance : Zero (Q d) := ⟨⟨0, 0⟩⟩
instance : Add (Q d) := ⟨fun x y => ⟨x.a + y.a, x.b + y.b⟩⟩
instance : Neg (Q d) := ⟨fun x => ⟨-x.a, -x.b⟩⟩
instance : Sub (Q d) := ⟨fun x y => ⟨x.a - y.a, x.b - y.b⟩⟩
instance : Mul (Q d) := ⟨fun x y => ⟨x.a * y.a + (d : ℤ) * x.b * y.b, x.a * y.b + x.b * y.a⟩⟩

@[simp] theorem zero_a : (0 : Q d).a = 0 := rfl
@[simp] theorem zero_b : (0 : Q d).b = 0 := rfl
@[simp] theorem add_a (x y : Q d) : (x + y).a = x.a + y.a := rfl
@[simp] theorem add_b (x y : Q d) : (x + y).b = x.b + y.b := rfl
@[simp] theorem neg_a (x : Q d) : (-x).a = -x.a := rfl
@[simp] theorem neg_b (x : Q d) : (-x).b = -x.b := rfl
@[simp] theorem sub_a (x y : Q d) : (x - y).a = x.a - y.a := rfl
@[simp] theorem sub_b (x y : Q d) : (x - y).b = x.b - y.b := rfl
@[simp] theorem mul_a (x y : Q d) : (x * y).a = x.a * y.a + (d : ℤ) * x.b * y.b := rfl
@[simp] theorem mul_b (x y : Q d) : (x * y).b = x.a * y.b + x.b * y.a := rfl

/-- Exact sign test: `posB x = true` exactly when `a + b√d > 0` (soundness: `val_pos_of_posB`). -/
def posB (x : Q d) : Bool :=
  if 0 ≤ x.a ∧ 0 ≤ x.b then decide (0 < x.a ∨ 0 < x.b)
  else if x.a ≤ 0 ∧ x.b ≤ 0 then false
  else if 0 < x.a then decide ((d : ℤ) * x.b * x.b < x.a * x.a)
  else decide (x.a * x.a < (d : ℤ) * x.b * x.b)

/-- The real number `a + b√d`. -/
noncomputable def val (x : Q d) : ℝ := x.a + x.b * Real.sqrt d

theorem val_zero : (0 : Q d).val = 0 := by simp [val]
theorem val_add (x y : Q d) : (x + y).val = x.val + y.val := by simp [val]; ring
theorem val_neg (x : Q d) : (-x).val = -x.val := by simp [val]; ring
theorem val_sub (x y : Q d) : (x - y).val = x.val - y.val := by simp [val]; ring
theorem val_mul (x y : Q d) : (x * y).val = x.val * y.val := by
  have h := Real.mul_self_sqrt (Nat.cast_nonneg (α := ℝ) d)
  simp only [val, mul_a, mul_b]
  push_cast
  linear_combination (-((x.b : ℝ) * y.b)) * h

/-- `val` is injective when `√d` is irrational. -/
theorem eq_zero_of_val_eq_zero (hirr : Irrational (Real.sqrt d)) (x : Q d) (h : x.val = 0) :
    x = 0 := by
  rcases x with ⟨a, b⟩
  simp only [val] at h
  by_cases hb : b = 0
  · subst hb
    have ha : a = 0 := by simpa using h
    subst ha
    rfl
  · exfalso
    have hb' : (b : ℝ) ≠ 0 := by exact_mod_cast hb
    have hs : Real.sqrt d = -(a : ℝ) / b := eq_div_of_mul_eq hb' (by linear_combination h)
    exact hirr ⟨(-a / b : ℚ), by push_cast; rw [hs]⟩

/-- Soundness of the sign test. -/
theorem val_pos_of_posB (hd : 0 < d) (x : Q d) (h : x.posB = true) : 0 < x.val := by
  have hs : Real.sqrt d * Real.sqrt d = d := Real.mul_self_sqrt (Nat.cast_nonneg d)
  have hs1 : 0 < Real.sqrt d := Real.sqrt_pos.2 (by exact_mod_cast hd)
  unfold posB at h
  unfold val
  split_ifs at h with h1 h2 h3
  · have h' : 0 < x.a ∨ 0 < x.b := by simpa using h
    have ha' : (0 : ℝ) ≤ x.a := by exact_mod_cast h1.1
    have hb' : (0 : ℝ) ≤ x.b := by exact_mod_cast h1.2
    rcases h' with h' | h'
    · have : (0 : ℝ) < x.a := by exact_mod_cast h'
      nlinarith [mul_nonneg hb' hs1.le]
    · have : (0 : ℝ) < x.b := by exact_mod_cast h'
      nlinarith [mul_pos this hs1]
  · have hb : x.b < 0 := by
      by_contra hb; push_neg at hb; exact h1 ⟨h3.le, hb⟩
    have h' : (d : ℤ) * x.b * x.b < x.a * x.a := by simpa using h
    have h'' : (d : ℝ) * x.b * x.b < x.a * x.a := by exact_mod_cast h'
    have ha' : (0 : ℝ) < x.a := by exact_mod_cast h3
    have hb' : (x.b : ℝ) < 0 := by exact_mod_cast hb
    have hq : 0 < (x.a : ℝ) - x.b * Real.sqrt d := by nlinarith [mul_neg_of_neg_of_pos hb' hs1]
    have e : (x.b : ℝ) * x.b * (Real.sqrt d * Real.sqrt d) = d * x.b * x.b := by rw [hs]; ring
    by_contra hneg
    push_neg at hneg
    have hm := mul_nonneg (by linarith : 0 ≤ -((x.a : ℝ) + x.b * Real.sqrt d)) hq.le
    nlinarith [hm, e, h'']
  · have h3' : x.a ≤ 0 := not_lt.1 h3
    have ha : x.a < 0 := by
      by_contra hc
      push_neg at hc
      have hb : x.b < 0 := by
        by_contra hb; push_neg at hb; exact h1 ⟨hc, hb⟩
      exact h2 ⟨h3', hb.le⟩
    have hb : 0 < x.b := by
      by_contra hb; push_neg at hb; exact h2 ⟨ha.le, hb⟩
    have h' : x.a * x.a < (d : ℤ) * x.b * x.b := by simpa using h
    have h'' : (x.a : ℝ) * x.a < d * x.b * x.b := by exact_mod_cast h'
    have ha' : (x.a : ℝ) < 0 := by exact_mod_cast ha
    have hb' : (0 : ℝ) < x.b := by exact_mod_cast hb
    have hq : 0 < (x.b : ℝ) * Real.sqrt d - x.a := by nlinarith [mul_pos hb' hs1]
    have e : (x.b : ℝ) * x.b * (Real.sqrt d * Real.sqrt d) = d * x.b * x.b := by rw [hs]; ring
    by_contra hneg
    push_neg at hneg
    have hm := mul_nonneg (by linarith : 0 ≤ -((x.a : ℝ) + x.b * Real.sqrt d)) hq.le
    nlinarith [hm, e, h'']

end Q

/-- A point of `ℤ[√d]³`. -/
structure V3 (d : ℕ) where
  x : Q d
  y : Q d
  z : Q d
deriving DecidableEq

namespace V3
variable {d : ℕ}
instance : Add (V3 d) := ⟨fun u v => ⟨u.x + v.x, u.y + v.y, u.z + v.z⟩⟩
instance : Sub (V3 d) := ⟨fun u v => ⟨u.x - v.x, u.y - v.y, u.z - v.z⟩⟩
instance : Neg (V3 d) := ⟨fun u => ⟨-u.x, -u.y, -u.z⟩⟩
/-- Dot product. -/
def dot (u v : V3 d) : Q d := u.x * v.x + u.y * v.y + u.z * v.z
/-- Cross product. -/
def cross (u v : V3 d) : V3 d :=
  ⟨u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x⟩
/-- Squared length. -/
def normSq (u : V3 d) : Q d := dot u u
/-- `det3 u v w = 0` iff `O, u, v, w` are coplanar. -/
def det3 (u v w : V3 d) : Q d := dot (cross u v) w

/-- The dot product computed in `ℤ[√d]` is the real dot product of the real points. -/
theorem val_dot (u v : V3 d) :
    (dot u v).val = u.x.val * v.x.val + u.y.val * v.y.val + u.z.val * v.z.val := by
  simp [dot, Q.val_add, Q.val_mul]

/-- The determinant computed in `ℤ[√d]` is the real determinant of the real points. -/
theorem val_det3 (u v w : V3 d) :
    (det3 u v w).val =
      (u.y.val * v.z.val - u.z.val * v.y.val) * w.x.val
      + (u.z.val * v.x.val - u.x.val * v.z.val) * w.y.val
      + (u.x.val * v.y.val - u.y.val * v.x.val) * w.z.val := by
  simp [det3, dot, cross, Q.val_add, Q.val_mul, Q.val_sub]

end V3

open V3

/-- The cyclic sides `(C₀,C₁), (C₁,C₂), …, (C_{n-1},C₀)` of a cyclic list. -/
def sides {α : Type*} (C : List α) : List (α × α) := C.zip (C.rotate 1)

theorem mem_sides {α : Type*} (C : List α) (i : ℕ) (hi : i < C.length) :
    (C[i], C[(i + 1) % C.length]'(Nat.mod_lt _ (by omega))) ∈ sides C := by
  have hl : i < (sides C).length := by simp [sides, hi]
  have h := List.getElem_mem hl
  simp only [sides, List.getElem_zip, List.getElem_rotate] at h
  exact h

theorem mem_sides' {α : Type*} (C : List α) (i j : ℕ) (hi : i < C.length) (hj : j < C.length)
    (e : j = (i + 1) % C.length) : (C[i], C[j]) ∈ sides C := by
  subst e; exact mem_sides C i hi

/-- In a polygon (a cyclic list without repetition, at least three corners) every corner has two
different neighbours. -/
theorem two_nbrs {α : Type*} (C : List α) (hnd : C.Nodup) (h3 : 3 ≤ C.length) (a : α)
    (ha : a ∈ C) :
    ∃ x y, x ≠ y ∧ x ∈ C ∧ y ∈ C ∧ ((a, x) ∈ sides C ∨ (x, a) ∈ sides C) ∧
      ((a, y) ∈ sides C ∨ (y, a) ∈ sides C) := by
  obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem ha
  have hp : (i + 1) % C.length < C.length := Nat.mod_lt _ (by omega)
  have hq : (i + C.length - 1) % C.length < C.length := Nat.mod_lt _ (by omega)
  have hpv : (i + 1) % C.length = if i + 1 < C.length then i + 1 else 0 := by
    split_ifs with h
    · exact Nat.mod_eq_of_lt h
    · have : i + 1 = C.length := by omega
      rw [this, Nat.mod_self]
  have hqv : (i + C.length - 1) % C.length = if i = 0 then C.length - 1 else i - 1 := by
    split_ifs with h
    · subst h; rw [Nat.zero_add]; exact Nat.mod_eq_of_lt (by omega)
    · have : i + C.length - 1 = (i - 1) + C.length := by omega
      rw [this, Nat.add_mod_right]; exact Nat.mod_eq_of_lt (by omega)
  have hqi : i = ((i + C.length - 1) % C.length + 1) % C.length := by
    rw [hqv]
    split_ifs with h
    · subst h; rw [Nat.sub_add_cancel (by omega), Nat.mod_self]
    · rw [Nat.sub_add_cancel (by omega), Nat.mod_eq_of_lt hi]
  have hpq : (i + 1) % C.length ≠ (i + C.length - 1) % C.length := by
    rw [hpv, hqv]; split_ifs <;> omega
  refine ⟨C[(i + 1) % C.length], C[(i + C.length - 1) % C.length], ?_, List.getElem_mem _,
    List.getElem_mem _, Or.inl (mem_sides C i hi), Or.inr (mem_sides' C _ i hq hi hqi)⟩
  intro hxy
  exact hpq ((hnd.getElem_inj_iff).1 hxy)

/-- A hull given exactly: vertices `V`, dug faces `D`, kept faces `K` (faces as cyclic lists of
vertex indices, counter-clockwise seen from outside), and a list `E` of candidate central polygons. -/
structure Hull (d : ℕ) where
  V : List (V3 d)
  D : List (List ℕ)
  K : List (List ℕ)
  E : List (List ℕ)

namespace Hull
variable {d : ℕ} (H : Hull d)

/-- All faces. -/
def F : List (List ℕ) := H.D ++ H.K
/-- Vertex number `i`. -/
def vtx (i : ℕ) : V3 d := H.V.getD i ⟨0, 0, 0⟩
/-- The directed sides of all faces. -/
def dsides : List (ℕ × ℕ) := H.F.flatMap sides
/-- Hull edge: a side of a face (in either direction). -/
abbrev IsEdge (p q : ℕ) : Prop := (p, q) ∈ H.dsides ∨ (q, p) ∈ H.dsides
/-- Vertex `i` lies in the plane through `O` and the vertices `a`, `b`. -/
abbrev inPlane (a b i : ℕ) : Prop := det3 (H.vtx a) (H.vtx b) (H.vtx i) = 0
/-- Normal of a face from its first three corners. -/
def nrm (f : List ℕ) : V3 d :=
  cross (H.vtx (f.getD 1 0) - H.vtx (f.getD 0 0)) (H.vtx (f.getD 2 0) - H.vtx (f.getD 0 0))
/-- Sum of the corners of a face (`k • c_F` for a face with `k` corners). -/
def vsum (f : List ℕ) : V3 d := f.foldr (fun i acc => H.vtx i + acc) ⟨0, 0, 0⟩

/-- `f` is a face of the convex hull of `V`: at least three distinct corners, all on one plane; every
other vertex strictly on the inner side of that plane; and the corners in convex cyclic order (each
other corner strictly to the left of each side, seen from outside). -/
abbrev FaceOK (f : List ℕ) : Prop :=
  3 ≤ f.length ∧ f.Nodup ∧ (∀ i ∈ f, i < H.V.length) ∧
  (∀ i ∈ f, dot (H.nrm f) (H.vtx i - H.vtx (f.getD 0 0)) = 0) ∧
  (∀ i ∈ List.range H.V.length, i ∉ f →
      (-(dot (H.nrm f) (H.vtx i - H.vtx (f.getD 0 0)))).posB = true) ∧
  (∀ s ∈ sides f, ∀ k ∈ f, k ≠ s.1 → k ≠ s.2 →
      (dot (H.nrm f) (cross (H.vtx s.2 - H.vtx s.1) (H.vtx k - H.vtx s.1))).posB = true)

/-- Every listed face is a face of the hull, and the listed faces close up: each directed side occurs
exactly once and its reverse exactly once. A closed surface made of faces of a convex polytope is its
whole boundary, so the list contains every face, and `IsEdge` is exactly the edge relation. -/
abbrev FacesValid : Prop :=
  (∀ f ∈ H.F, H.FaceOK f) ∧ ∀ s ∈ H.dsides, H.dsides.count s = 1 ∧ H.dsides.count s.swap = 1

/-- (a) Alternation: across every side of a dug face lies a kept face, and across every side of a
kept face lies a dug face. -/
abbrev Alternates : Prop :=
  (∀ f ∈ H.D, ∀ s ∈ sides f, ∃ g ∈ H.K, s.swap ∈ sides g) ∧
  (∀ g ∈ H.K, ∀ s ∈ sides g, ∃ f ∈ H.D, s.swap ∈ sides f)

/-- `C` is a polygon whose sides are hull edges and whose corners are exactly the vertices in the
plane through `O` and the vertices `a`, `b`. -/
def IsEquatorOf (a b : ℕ) (C : List ℕ) : Prop :=
  C.Nodup ∧ 3 ≤ C.length ∧ (∀ s ∈ sides C, H.IsEdge s.1 s.2) ∧
  ∀ i, (i < H.V.length ∧ H.inPlane a b i) ↔ i ∈ C

/-- (b) For every hull edge `ab`, the plane through `O`, `a`, `b` meets the vertex set in exactly the
corners of one polygon whose sides are all hull edges. -/
def CentralPlanesArePolygons : Prop := ∀ p q, H.IsEdge p q → ∃ C, H.IsEquatorOf p q C

/-- Decidable certificate for (b), with the polygons taken from the list `E`. -/
abbrev EqGood (e : ℕ × ℕ) (C : List ℕ) : Prop :=
  (e ∈ sides C ∨ e.swap ∈ sides C) ∧ C.Nodup ∧ 3 ≤ C.length ∧ (∀ s ∈ sides C, H.IsEdge s.1 s.2) ∧
  (∀ i ∈ C, i < H.V.length) ∧ ∀ i ∈ List.range H.V.length, (H.inPlane e.1 e.2 i ↔ i ∈ C)

abbrev EquatorCert : Prop :=
  ∀ e ∈ H.dsides, (∃ C ∈ H.E, H.EqGood e C) ∧ (∃ C ∈ H.E, H.EqGood e.swap C)

/-- (c) Walls at `t = 0`: every hull edge is a side of exactly one dug face (so the wall triangles
`(O, a, b)` over the sides of the dug faces use every edge exactly once) and lies on exactly one
polygon of `E`; every polygon of `E` is centrally symmetric; all vertices lie on one sphere about
`O`. -/
abbrev WallCert : Prop :=
  (∀ e ∈ H.dsides, (H.D.flatMap sides).count e + (H.D.flatMap sides).count e.swap = 1) ∧
  (∀ e ∈ H.dsides, (H.E.flatMap sides).count e + (H.E.flatMap sides).count e.swap = 1) ∧
  (∀ C ∈ H.E, ∀ i ∈ C, ∃ j ∈ C, H.vtx j = -(H.vtx i)) ∧
  (∀ i ∈ List.range H.V.length, normSq (H.vtx i) = normSq (H.vtx 0))

/-- (d) The data of the equal-edge stop: every dug face has `k` corners, `|k c_F|² = A`,
`(k c_F)·v = B` and `|v|² = C` for each corner `v`, and every edge has squared length `L`. Then
`|t c_F - v|² = t² A / k² - 2 t B / k + C` for every dug face and corner. -/
abbrev StopCert (k : ℕ) (A B C L : Q d) : Prop :=
  (∀ f ∈ H.D, f.length = k ∧ normSq (H.vsum f) = A ∧
      ∀ i ∈ f, dot (H.vsum f) (H.vtx i) = B ∧ normSq (H.vtx i) = C) ∧
  ∀ s ∈ H.dsides, normSq (H.vtx s.1 - H.vtx s.2) = L

/-- Decidable witness that (b) fails at the edge `ab`: the only hull-edge neighbour of `a` in the
plane through `O`, `a`, `b` is `b`. -/
abbrev Witness (a b : ℕ) : Prop :=
  H.IsEdge a b ∧ a < H.V.length ∧ H.inPlane a b a ∧
  ∀ x ∈ List.range H.V.length, H.inPlane a b x → H.IsEdge a x → x = b

theorem equators_of_cert (h : H.EquatorCert) :
    ∀ p q, H.IsEdge p q → ∃ C ∈ H.E, H.IsEquatorOf p q C ∧ ((p, q) ∈ sides C ∨ (q, p) ∈ sides C) := by
  have conv : ∀ e : ℕ × ℕ, ∀ C, H.EqGood e C →
      H.IsEquatorOf e.1 e.2 C ∧ (e ∈ sides C ∨ e.swap ∈ sides C) := by
    rintro e C ⟨hs, hnd, h3, hed, hlt, hiff⟩
    refine ⟨⟨hnd, h3, hed, fun i => ⟨fun ⟨hi, hp⟩ => (hiff i (List.mem_range.2 hi)).1 hp,
      fun hC => ⟨hlt i hC, (hiff i (List.mem_range.2 (hlt i hC))).2 hC⟩⟩⟩, hs⟩
  intro p q hpq
  rcases hpq with hpq | hpq
  · obtain ⟨C, hC, hg⟩ := (h _ hpq).1
    exact ⟨C, hC, conv (p, q) C hg⟩
  · obtain ⟨C, hC, hg⟩ := (h _ hpq).2
    have := conv (q, p).swap C hg
    exact ⟨C, hC, this.1, this.2⟩

/-- (b) holds whenever the certificate holds. -/
theorem planes_of_cert (h : H.EquatorCert) : H.CentralPlanesArePolygons := fun p q hpq =>
  let ⟨C, _, hC, _⟩ := H.equators_of_cert h p q hpq; ⟨C, hC⟩

/-- (b) fails whenever a witness exists. -/
theorem not_planes_of_witness (a b : ℕ) (hw : H.Witness a b) : ¬ H.CentralPlanesArePolygons := by
  obtain ⟨hab, ha, hpa, hw⟩ := hw
  intro hP
  obtain ⟨C, hnd, h3, hed, hiff⟩ := hP a b hab
  have haC : a ∈ C := (hiff a).1 ⟨ha, hpa⟩
  obtain ⟨x, y, hxy, hx, hy, hax, hay⟩ := two_nbrs C hnd h3 a haC
  have key : ∀ z ∈ C, ((a, z) ∈ sides C ∨ (z, a) ∈ sides C) → z = b := by
    intro z hz hs
    have hz' := (hiff z).2 hz
    apply hw z (List.mem_range.2 hz'.1) hz'.2
    rcases hs with hs | hs
    · exact hed _ hs
    · exact Or.symm (hed _ hs)
  exact hxy ((key x hx hax).trans (key y hy hay).symm)

end Hull

/-- (B)(i) Around a vertex of degree `n`, list the faces cyclically as `c 0, c 1, …, c n = c 0`
(`true` = dug, `false` = kept). Consecutive faces share an edge, so alternation means
`c (i+1) ≠ c i`. Then `n` is even. -/
theorem alternation_forces_even (n : ℕ) (c : ℕ → Bool) (hper : c n = c 0)
    (halt : ∀ i < n, c (i + 1) ≠ c i) : Even n := by
  have key : ∀ i ≤ n, (c i = c 0 ↔ Even i) := by
    intro i
    induction i with
    | zero => intro _; simp
    | succ k ih =>
      intro hk
      rw [Nat.even_add_one, ← ih (by omega)]
      have h2 := halt k (by omega)
      revert h2
      generalize c (k + 1) = x
      generalize c k = y
      generalize c 0 = z
      cases x <;> cases y <;> cases z <;> simp
  exact (key n le_rfl).1 hper

end HybridHemi
