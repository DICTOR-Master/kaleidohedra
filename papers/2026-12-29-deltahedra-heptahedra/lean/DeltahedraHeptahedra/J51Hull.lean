/-
The heptahedra of the deltahedra: the union of the four pieces of J51 is the convex solid bounded by J51's
14 face planes (31 Dec 2026).

`DeltahedraHeptahedra.J51` builds J51 as the union `J51 = prism ∪ pyrA ∪ pyrB ∪ pyrC` and reads its invariant with
`dehnLocal` (the Dehn Canon's reading for finite unions of convex polytopes with disjoint interiors). Here the union
is shown to be the convex polytope `J51H`, the solution set of the 14 face inequalities of J51, so that the Dehn
Canon's bridge `dehnLocal_eq_dehnSet` (module `Dehn11Union`: for a convex polytope `dehnLocal` is `dehnSet`) gives
`dehnSet J51 = (3/2) · D(octahedron)` for the convex solid itself.

Coordinates. A point `x` has frame coordinates `p = ⟪n₁, x⟫`, `q = ⟪n₂, x⟫`, `r = ⟪n₃, x⟫` (`x = p v₁ + q v₂ + r v₃`).
On the triangle `0, v₁, v₂` the barycentric weights are `a₀ = 1 − p − q` (corner 0), `a₁ = p` (corner v₁),
`a₂ = q` (corner v₂); put `s = 2r − 1`. With `κ = √6/2`:
* prism: `a₀, a₁, a₂ ≥ 0`, `|s| ≤ 1`;
* the pyramid on the square face `aᵢ = 0` (C: i = 0, B: i = 1, A: i = 2): `aᵢ ≤ 0`, `|aⱼ − aₖ| ≤ 1 + κ aᵢ`,
  `|s| ≤ 1 + κ aᵢ` (height `−κ aᵢ`; `|y₀| + |y₁| ≤ 1 − y₂` in the half octahedron's own coordinates);
* J51 (`Jsym`): `|s| ≤ 1` (the two triangles at the ends) and, for each i, `|aⱼ − aₖ| ≤ 1 + κ aᵢ`,
  `|s| ≤ 1 + κ aᵢ` (the four triangles of the pyramid on face i): 2 + 3 · 4 = 14 faces.

Proof. Each piece satisfies the 14 inequalities (`prism_sub`, `pyrA_sub`, `pyrB_sub`, `pyrC_sub`; for a pyramid the
inequalities of the other two pyramids follow from `κ > 3/4`, `Qc_other`). Conversely a point of `J51H` with all
`aᵢ ≥ 0` lies in the prism; if some `aᵢ < 0` its own pyramid's three inequalities are among the 14, and the point
is the image of the explicit point `(y₀, y₁, y₂) = ((u + s)/2, (u − s)/2, −κ aᵢ)`, `u = aⱼ − aₖ`, of the half
octahedron (`J51H_sub`).

Uses DICTO's Dehn Canon (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003; `Dehn11Union`,
`dehnLocal_eq_dehnSet`). With Claude (Anthropic).
-/
import DeltahedraHeptahedra.J51

open scoped RealInnerProductSpace Pointwise
open Set Module DehnCanon.Library

namespace DeltaHepta.TriPrism

/-! ### The inequalities in barycentric form -/

lemma κ_gt : 3 / 4 < κ := by nlinarith [κκ, κ_pos]

/-- The pyramid on the face `aᵢ = 0`: `aᵢ ≤ 0`, `|aⱼ − aₖ| ≤ 1 + κ aᵢ`, `|s| ≤ 1 + κ aᵢ`. -/
def Qc (ai aj ak s : ℝ) : Prop := ai ≤ 0 ∧ |aj - ak| ≤ 1 + κ * ai ∧ |s| ≤ 1 + κ * ai

/-- The 14 face inequalities of J51. -/
def Jsym (a0 a1 a2 s : ℝ) : Prop :=
  |s| ≤ 1 ∧ (|a1 - a2| ≤ 1 + κ * a0 ∧ |s| ≤ 1 + κ * a0) ∧ (|a0 - a2| ≤ 1 + κ * a1 ∧ |s| ≤ 1 + κ * a1) ∧
    (|a0 - a1| ≤ 1 + κ * a2 ∧ |s| ≤ 1 + κ * a2)

/-- A point of the pyramid on face 0 satisfies the inequalities of the pyramid on face 1. -/
lemma Qc_other {a0 a1 a2 s : ℝ} (hsum : a0 + a1 + a2 = 1) (h : Qc a0 a1 a2 s) :
    |a0 - a2| ≤ 1 + κ * a1 ∧ |s| ≤ 1 + κ * a1 := by
  obtain ⟨h0, hd, hs⟩ := h
  rw [abs_le] at hd hs
  have hk := κ_pos
  have hk2 := κ_gt
  have kk := κκ
  have hka0 : κ * a0 ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hk.le h0
  have ha1 : 0 ≤ a1 := by nlinarith
  have ha2 : 0 ≤ a2 := by nlinarith
  have hka1 : 0 ≤ κ * a1 := mul_nonneg hk.le ha1
  have hp : 0 ≤ κ * (a1 - a2 + (1 + κ * a0)) := mul_nonneg hk.le (by linarith)
  have hq : 0 ≤ (2 * κ - 3 / 2) * -a0 := mul_nonneg (by linarith) (by linarith)
  have hkk0 : κ * (κ * a0) = 3 / 2 * a0 := by rw [← mul_assoc, kk]
  refine ⟨abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩
  · nlinarith
  · nlinarith
  · linarith
  · linarith

lemma Qc_swap {ai aj ak s : ℝ} (h : Qc ai aj ak s) : Qc ai ak aj s := by
  obtain ⟨h0, hd, hs⟩ := h; exact ⟨h0, by rwa [abs_sub_comm], hs⟩

lemma prism_J {a0 a1 a2 s : ℝ} (hsum : a0 + a1 + a2 = 1) (h0 : 0 ≤ a0) (h1 : 0 ≤ a1) (h2 : 0 ≤ a2)
    (hs : |s| ≤ 1) : Jsym a0 a1 a2 s := by
  have hk := κ_pos.le
  have e0 := mul_nonneg hk h0
  have e1 := mul_nonneg hk h1
  have e2 := mul_nonneg hk h2
  refine ⟨hs, ⟨?_, by linarith⟩, ⟨?_, by linarith⟩, ⟨?_, by linarith⟩⟩ <;>
    rw [abs_le] <;> constructor <;> linarith

lemma Q0_J {a0 a1 a2 s : ℝ} (hsum : a0 + a1 + a2 = 1) (h : Qc a0 a1 a2 s) : Jsym a0 a1 a2 s := by
  have h1 := Qc_other hsum h
  have h2 := Qc_other (by linarith) (Qc_swap h)
  have hk : κ * a0 ≤ 0 := mul_nonpos_of_nonneg_of_nonpos κ_pos.le h.1
  exact ⟨by linarith [h.2.2], ⟨h.2.1, h.2.2⟩, h1, h2⟩

lemma Q1_J {a0 a1 a2 s : ℝ} (hsum : a0 + a1 + a2 = 1) (h : Qc a1 a0 a2 s) : Jsym a0 a1 a2 s := by
  have h1 := Qc_other (by linarith) h
  have h2 := Qc_other (by linarith) (Qc_swap h)
  have hk : κ * a1 ≤ 0 := mul_nonpos_of_nonneg_of_nonpos κ_pos.le h.1
  exact ⟨by linarith [h.2.2], h1, ⟨h.2.1, h.2.2⟩, ⟨by rw [abs_sub_comm]; exact h2.1, h2.2⟩⟩

lemma Q2_J {a0 a1 a2 s : ℝ} (hsum : a0 + a1 + a2 = 1) (h : Qc a2 a0 a1 s) : Jsym a0 a1 a2 s := by
  have h1 := Qc_other (by linarith) h
  have h2 := Qc_other (by linarith) (Qc_swap h)
  have hk : κ * a2 ≤ 0 := mul_nonpos_of_nonneg_of_nonpos κ_pos.le h.1
  exact ⟨by linarith [h.2.2], ⟨by rw [abs_sub_comm]; exact h1.1, h1.2⟩, ⟨by rw [abs_sub_comm]; exact h2.1, h2.2⟩,
    ⟨h.2.1, h.2.2⟩⟩

/-! ### The 14 face planes -/

/-- The linear form `p ⟪n₁, ·⟫ + q ⟪n₂, ·⟫ + r ⟪n₃, ·⟫`. -/
noncomputable def fn (p q r : ℝ) : R3 := p • F.n 0 + q • F.n 1 + r • F.n 2

lemma inner_fn (p q r : ℝ) (x : R3) :
    ⟪fn p q r, x⟫ = p * ⟪F.n 0, x⟫ + q * ⟪F.n 1, x⟫ + r * ⟪F.n 2, x⟫ := by
  simp only [fn, inner_add_left, real_inner_smul_left]

/-- Outward normals of the 14 faces of J51: the two end triangles; then the four triangles of the pyramid on
face C (`a₀ = 0`), on face B (`a₁ = 0`), on face A (`a₂ = 0`). -/
noncomputable def jN : Fin 14 → R3 :=
  ![fn 0 0 1, fn 0 0 (-1),
    fn (1 + κ) (κ - 1) 0, fn (κ - 1) (1 + κ) 0, fn κ κ 2, fn κ κ (-2),
    fn (-1 - κ) (-2) 0, fn (1 - κ) 2 0, fn (-κ) 0 2, fn (-κ) 0 (-2),
    fn (-2) (-1 - κ) 0, fn 2 (1 - κ) 0, fn 0 (-κ) 2, fn 0 (-κ) (-2)]

/-- Offsets of the 14 faces. -/
noncomputable def jB : Fin 14 → ℝ := ![1, 0, 1 + κ, 1 + κ, 2 + κ, κ, 0, 2, 2, 0, 0, 2, 2, 0]

/-- **The solid bounded by the 14 face planes of J51.** -/
noncomputable def J51H : Set R3 := sol jN jB

/-- The point `x` in barycentric form. -/
lemma mem_J51H {x : R3} :
    x ∈ J51H ↔ Jsym (1 - ⟪F.n 0, x⟫ - ⟪F.n 1, x⟫) ⟪F.n 0, x⟫ ⟪F.n 1, x⟫ (2 * ⟪F.n 2, x⟫ - 1) := by
  constructor
  · intro h
    have h0 := h 0; have h1 := h 1; have h2 := h 2; have h3 := h 3; have h4 := h 4; have h5 := h 5
    have h6 := h 6; have h7 := h 7; have h8 := h 8; have h9 := h 9; have h10 := h 10; have h11 := h 11
    have h12 := h 12; have h13 := h 13
    norm_num [jN, jB, inner_fn] at h0 h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
    refine ⟨abs_le.2 ⟨?_, ?_⟩, ⟨abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩, ⟨abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩,
      ⟨abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩⟩ <;> linarith
  · rintro ⟨hs, ⟨hd0, hs0⟩, ⟨hd1, hs1⟩, ⟨hd2, hs2⟩⟩
    rw [abs_le] at hs hd0 hs0 hd1 hs1 hd2 hs2
    intro i
    fin_cases i <;> norm_num [jN, jB, inner_fn] <;> linarith

/-! ### Coordinates of the pieces -/

lemma Fn2 : F.n 2 = vc 0 0 (1 / 2) := rfl

lemma coordA (y : R3) : ⟪F.n 0, gA y⟫ = 1 / 2 + y 0 / 2 + y 1 / 2 + κ / 3 * y 2 ∧
    ⟪F.n 1, gA y⟫ = -(2 * κ / 3) * y 2 ∧ ⟪F.n 2, gA y⟫ = 1 / 2 + y 0 / 2 - y 1 / 2 := by
  refine ⟨?_, ?_, ?_⟩ <;> rw [gA, inner_place] <;> simp only [Fn0, Fn1, Fn2, inner_vc] <;> ring

lemma coordB (y : R3) : ⟪F.n 0, gB y⟫ = -(2 * κ / 3) * y 2 ∧
    ⟪F.n 1, gB y⟫ = 1 / 2 + y 0 / 2 + y 1 / 2 + κ / 3 * y 2 ∧ ⟪F.n 2, gB y⟫ = 1 / 2 + y 0 / 2 - y 1 / 2 := by
  refine ⟨?_, ?_, ?_⟩ <;> rw [gB, inner_place] <;> simp only [Fn0, Fn1, Fn2, inner_vc] <;> ring

lemma coordC (y : R3) : ⟪F.n 0, gC y⟫ = 1 / 2 - y 0 / 2 - y 1 / 2 + κ / 3 * y 2 ∧
    ⟪F.n 1, gC y⟫ = 1 / 2 + y 0 / 2 + y 1 / 2 + κ / 3 * y 2 ∧ ⟪F.n 2, gC y⟫ = 1 / 2 + y 0 / 2 - y 1 / 2 := by
  refine ⟨?_, ?_, ?_⟩ <;> rw [gC, inner_place] <;> simp only [Fn0, Fn1, Fn2, inner_vc] <;> ring

/-- The half octahedron in its own coordinates: `y₂ ≥ 0`, `|y₀ + y₁| ≤ 1 − y₂`, `|y₀ − y₁| ≤ 1 − y₂`. -/
lemma mem_H_iff {y : R3} : y ∈ H ↔ 0 ≤ y 2 ∧ |y 0 + y 1| ≤ 1 - y 2 ∧ |y 0 - y 1| ≤ 1 - y 2 := by
  constructor
  · rintro ⟨ho, hg⟩
    have hz : 0 ≤ ⟪e3, y⟫ := mem_hsGe.1 hg
    rw [e3, inner3] at hz
    have h0 : ⟪octN 0, y⟫ ≤ 1 := ho 0
    have h2 : ⟪octN 2, y⟫ ≤ 1 := ho 2
    have h4 : ⟪octN 4, y⟫ ≤ 1 := ho 4
    have h6 : ⟪octN 6, y⟫ ≤ 1 := ho 6
    simp only [octN, Matrix.cons_val, inner3] at h0 h2 h4 h6
    refine ⟨by linarith, abs_le.2 ⟨by linarith, by linarith⟩, abs_le.2 ⟨by linarith, by linarith⟩⟩
  · rintro ⟨hz, hu, hv⟩
    rw [abs_le] at hu hv
    refine ⟨fun j => ?_, mem_hsGe.2 (by rw [e3, inner3]; linarith)⟩
    fin_cases j <;> simp [octN, octB, inner3] <;> linarith

/-- Two points with the same frame coordinates are equal. -/
lemma eq_of_coords {x y : R3} (h0 : ⟪F.n 0, y⟫ = ⟪F.n 0, x⟫) (h1 : ⟪F.n 1, y⟫ = ⟪F.n 1, x⟫)
    (h2 : ⟪F.n 2, y⟫ = ⟪F.n 2, x⟫) : y = x := by
  have := F.eq_zero_of_inner (y := y - x) (by intro i; fin_cases i <;> simp [inner_sub_right, h0, h1, h2])
  exact sub_eq_zero.1 this

/-! ### Each piece lies in `J51H` -/

lemma prism_sub : prism ⊆ J51H := by
  intro x hx
  obtain ⟨h0, h1, h01⟩ := mem_prism hx
  have hc := (F.mem_cell0.1 hx.1) 2
  rw [mem_J51H]
  exact prism_J (by ring) (by linarith) h0 h1 (abs_le.2 ⟨by linarith, by linarith⟩)

lemma pyrA_sub : pyrA ⊆ J51H := by
  rintro x ⟨y, hy, rfl⟩
  obtain ⟨hz, hu, hv⟩ := mem_H_iff.1 hy
  obtain ⟨c0, c1, c2⟩ := coordA y
  rw [mem_J51H, c0, c1, c2]
  have kk := κκ
  have e : 1 + κ * (-(2 * κ / 3) * y 2) = 1 - y 2 := by linear_combination (-(2 / 3) * y 2) * kk
  rw [abs_le] at hu hv
  refine Q2_J (by ring) ⟨by nlinarith [κ_pos], abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩ <;> linarith [e]

lemma pyrB_sub : pyrB ⊆ J51H := by
  rintro x ⟨y, hy, rfl⟩
  obtain ⟨hz, hu, hv⟩ := mem_H_iff.1 hy
  obtain ⟨c0, c1, c2⟩ := coordB y
  rw [mem_J51H, c0, c1, c2]
  have kk := κκ
  have e : 1 + κ * (-(2 * κ / 3) * y 2) = 1 - y 2 := by linear_combination (-(2 / 3) * y 2) * kk
  rw [abs_le] at hu hv
  refine Q1_J (by ring) ⟨by nlinarith [κ_pos], abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩ <;> linarith [e]

lemma pyrC_sub : pyrC ⊆ J51H := by
  rintro x ⟨y, hy, rfl⟩
  obtain ⟨hz, hu, hv⟩ := mem_H_iff.1 hy
  obtain ⟨c0, c1, c2⟩ := coordC y
  rw [mem_J51H, c0, c1, c2]
  have kk := κκ
  have e : 1 + κ * (1 - (1 / 2 - y 0 / 2 - y 1 / 2 + κ / 3 * y 2) - (1 / 2 + y 0 / 2 + y 1 / 2 + κ / 3 * y 2))
      = 1 - y 2 := by linear_combination (-(2 / 3) * y 2) * kk
  rw [abs_le] at hu hv
  refine Q0_J (by ring) ⟨by nlinarith [κ_pos], abs_le.2 ⟨?_, ?_⟩, abs_le.2 ⟨?_, ?_⟩⟩ <;> linarith [e]

/-! ### Each point of `J51H` lies in a piece -/

lemma J51H_sub : J51H ⊆ J51 := by
  intro x hx
  rw [mem_J51H] at hx
  set p := ⟪F.n 0, x⟫ with hp
  set q := ⟪F.n 1, x⟫ with hq
  set r := ⟪F.n 2, x⟫ with hr
  obtain ⟨hs, ⟨hd0, hs0⟩, ⟨hd1, hs1⟩, ⟨hd2, hs2⟩⟩ := hx
  have kk := κκ
  rw [J51, mem_iUnion]
  by_cases hC : 1 - p - q < 0
  · -- the pyramid on face C
    refine ⟨3, ?_⟩
    show x ∈ gC '' H
    refine ⟨!₂[((q - p) + (2 * r - 1)) / 2, ((q - p) - (2 * r - 1)) / 2, -κ * (1 - p - q)], ?_, ?_⟩
    · rw [mem_H_iff]; simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      refine ⟨by nlinarith [κ_pos], ?_, ?_⟩
      · rw [abs_le] at hd0 ⊢; constructor <;> linarith
      · rw [abs_le] at hs0 ⊢; constructor <;> linarith
    · obtain ⟨c0, c1, c2⟩ := coordC (!₂[((q - p) + (2 * r - 1)) / 2, ((q - p) - (2 * r - 1)) / 2,
        -κ * (1 - p - q)])
      simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at c0 c1 c2
      exact eq_of_coords (by rw [c0, ← hp]; linear_combination (-(1 / 3) * (1 - p - q)) * kk)
        (by rw [c1, ← hq]; linear_combination (-(1 / 3) * (1 - p - q)) * kk) (by rw [c2, ← hr]; ring)
  by_cases hB : p < 0
  · refine ⟨2, ?_⟩
    show x ∈ gB '' H
    refine ⟨!₂[((p + 2 * q - 1) + (2 * r - 1)) / 2, ((p + 2 * q - 1) - (2 * r - 1)) / 2, -κ * p], ?_, ?_⟩
    · rw [mem_H_iff]; simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      refine ⟨by nlinarith [κ_pos], ?_, ?_⟩
      · rw [abs_le] at hd1 ⊢; constructor <;> linarith
      · rw [abs_le] at hs1 ⊢; constructor <;> linarith
    · obtain ⟨c0, c1, c2⟩ := coordB (!₂[((p + 2 * q - 1) + (2 * r - 1)) / 2,
        ((p + 2 * q - 1) - (2 * r - 1)) / 2, -κ * p])
      simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at c0 c1 c2
      exact eq_of_coords (by rw [c0, ← hp]; linear_combination (2 / 3 * p) * kk)
        (by rw [c1, ← hq]; linear_combination (-(1 / 3) * p) * kk) (by rw [c2, ← hr]; ring)
  by_cases hA : q < 0
  · refine ⟨1, ?_⟩
    show x ∈ gA '' H
    refine ⟨!₂[((2 * p + q - 1) + (2 * r - 1)) / 2, ((2 * p + q - 1) - (2 * r - 1)) / 2, -κ * q], ?_, ?_⟩
    · rw [mem_H_iff]; simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      refine ⟨by nlinarith [κ_pos], ?_, ?_⟩
      · rw [abs_le] at hd2 ⊢; constructor <;> linarith
      · rw [abs_le] at hs2 ⊢; constructor <;> linarith
    · obtain ⟨c0, c1, c2⟩ := coordA (!₂[((2 * p + q - 1) + (2 * r - 1)) / 2,
        ((2 * p + q - 1) - (2 * r - 1)) / 2, -κ * q])
      simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at c0 c1 c2
      exact eq_of_coords (by rw [c0, ← hp]; linear_combination (-(1 / 3) * q) * kk)
        (by rw [c1, ← hq]; linear_combination (2 / 3 * q) * kk) (by rw [c2, ← hr]; ring)
  · -- the prism
    refine ⟨0, ?_⟩
    show x ∈ F.cell ∩ hsLe (F.n 0 + F.n 1) ⟪F.n 0 + F.n 1, F.ctr⟫
    push Not at hC hB hA
    rw [abs_le] at hs
    refine ⟨F.mem_cell0.2 fun i => ?_, ?_⟩
    · fin_cases i
      · show 0 ≤ p ∧ p ≤ 1; exact ⟨hB, by linarith⟩
      · show 0 ≤ q ∧ q ≤ 1; exact ⟨hA, by linarith⟩
      · show 0 ≤ r ∧ r ≤ 1; exact ⟨by linarith, by linarith⟩
    · show ⟪F.n 0 + F.n 1, x⟫ ≤ ⟪F.n 0 + F.n 1, F.ctr⟫
      rw [inner_add_left, inner_add_left, F.inner_ctr, F.inner_ctr]; linarith

/-! ### J51 is the convex polytope bounded by its 14 face planes -/

/-- **The union of the prism and the three half octahedra is the solid bounded by J51's 14 face planes.** -/
theorem J51_eq_faces : J51 = J51H := by
  refine Subset.antisymm ?_ J51H_sub
  rw [J51]
  refine iUnion_subset fun k => ?_
  fin_cases k
  · exact prism_sub
  · exact pyrA_sub
  · exact pyrB_sub
  · exact pyrC_sub

/-- **J51 is a convex polytope** (bounded: a finite union of bounded pieces; the solution set of 14 inequalities). -/
theorem isPoly_J51 : IsPoly J51 := by
  refine ⟨?_, Fin 14, inferInstance, jN, jB, J51_eq_faces⟩
  rw [J51]
  exact Bornology.isBounded_iUnion.2 (fun k => (isPoly_piece k).1)

theorem convex_J51 : Convex ℝ J51 := isPoly_J51.convex

/-- **The Dehn invariant of the convex solid J51 is 3/2 that of the regular octahedron of the same edge**
(the Dehn Canon's bridge `dehnLocal_eq_dehnSet`). -/
theorem dehnSet_J51 : dehnSet J51 = (3 / 2 : ℝ) • dehnSet octSet := by
  rw [← dehnLocal_eq_dehnSet isPoly_J51]; exact dehnLocal_J51

theorem dehnSet_J51_tetra : dehnSet J51 = (-3 : ℝ) • dehnSet ((1 / 2 : ℝ) • tetraSet) := by
  rw [← dehnLocal_eq_dehnSet isPoly_J51]; exact dehnLocal_J51_tetra

theorem dehnSet_J51_ne_zero : dehnSet J51 ≠ 0 := by
  rw [← dehnLocal_eq_dehnSet isPoly_J51]; exact dehnLocal_J51_ne_zero

/-- **No similar copy of the convex solid J51 (any size, any position) has Dehn invariant zero.** -/
theorem dehnSet_J51_copy_ne_zero {a : ℝ} (ha : 0 < a) (g : R3 ≃ᵃⁱ[ℝ] R3) : dehnSet (g '' (a • J51)) ≠ 0 := by
  rw [dehnSet_image, dehnSet_smul_set ha]; exact smul_ne_zero ha.ne' dehnSet_J51_ne_zero

end DeltaHepta.TriPrism
