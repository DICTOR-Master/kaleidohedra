module

public import Mathlib
public import LoopEquality.Val18
public import LoopEquality.Data20T

@[expose] public section

/-!
# The length-20 value of a shape from the tables

As `Val18`, with sides of 6, 8 and 10 edges: the root weights and far asymmetries of the three matchings of a shape
are read from the arc tables of up to 8 edges (`wZ20`, `aZ20`), collected in two rows of nine (`rowW20`, `rowA20`), and
the (6, 10) + (8, 8) + (10, 6) value of the shape is `combZ20` of the two rows (`shapeVal20_eq`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- The arc lengths of a side of `n` edges split into two arcs. -/
def Ls20 (n : ℕ) : List ℕ := if n = 6 then [2, 4] else if n = 8 then [2, 4, 6] else [2, 4, 6, 8]

theorem mem_L10 (i : ℕ) : i ∈ [2, 4, 6, 8] ↔ (i ≤ 10 ∧ 2 ≤ i ∧ 2 ≤ 10 - i ∧ i % 2 = 0) := by
  constructor
  · intro h; simp at h; omega
  · intro h; simp; omega

theorem Ls20_props {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10) :
    (Ls20 n).Nodup ∧ (∀ i, i ∈ Ls20 n ↔ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0)) ∧ (∀ i ∈ Ls20 n, n - i ∈ Ls20 n) ∧
      (∀ i ∈ Ls20 n, i ∈ [2, 4, 6, 8]) := by
  rcases hn with rfl | rfl | rfl
  · refine ⟨by decide, mem_L6, by decide, by decide⟩
  · refine ⟨by decide, mem_L8, by decide, by decide⟩
  · refine ⟨by decide, mem_L10, by decide, by decide⟩

def wZ20 (TR : ℕ → List (List ℤ)) (w : Atom) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  wRootGZ 0 TR (Ls20 n) n m.1 m.2.1 m.2.2.1 m.2.2.2 w

def aZ20 (TF : ℕ → List (List ℤ)) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  meetGZ 0 TF (Ls20 n) n (-m.1) (-m.2.1) (-m.2.2.1) (-m.2.2.2) - meetGZ 0 TF (Ls20 n) n m.1 m.2.1 m.2.2.1 m.2.2.2

theorem wRL_eq20 {a₁ a₂ b₁ b₂ : ZMod 3} {TR : ℕ → List (List ℤ)} (hT : TabOK (sg a₁ a₂) 0 [2, 4, 6, 8] TR) {n : ℕ}
    (hn : n = 6 ∨ n = 8 ∨ n = 10) (v : Atom) {x y z t : ℤ × ℤ} (hxy : x ≠ y) (hzt : z ≠ t)
    (gx : GoodPt x) (gy : GoodPt y) (gz : GoodPt z) (gt : GoodPt t) :
    wRL (sab a₁ a₂ b₁ b₂) 0 v (x, y, z, t) n = wZ20 TR (mirA v) (x, y, z, t) n := by
  obtain ⟨hnd, hmem, hcl, hsub⟩ := Ls20_props hn
  unfold wRL wZ20
  simp only [neg_zero]
  rw [wRootL_congr (sab_root a₁ a₂ b₁ b₂), wRootL_eqG hxy hzt hnd hmem]
  exact wRootG_eq_wRootGZ (mirA v) hcl (hT.sub hsub) gy.1 gt.1 (smallP_100 gy.2) (smallP_100 gt.2)
    (smallP_sub gx.2 gy.2) (smallP_sub gz.2 gt.2)

theorem aFL_eq20 {a₁ a₂ b₁ b₂ : ZMod 3} {TF : ℕ → List (List ℤ)} (hT : TabOK (sg b₁ b₂) 0 [2, 4, 6, 8] TF) {n : ℕ}
    (hn : n = 6 ∨ n = 8 ∨ n = 10) {x y z t : ℤ × ℤ} (hxy : x ≠ y) (hzt : z ≠ t)
    (gx : GoodPt x) (gy : GoodPt y) (gz : GoodPt z) (gt : GoodPt t) :
    aFL (sab a₁ a₂ b₁ b₂) 0 (0, 0) (x, y, z, t) n = aZ20 TF (x, y, z, t) n := by
  obtain ⟨hnd, hmem, hcl, hsub⟩ := Ls20_props hn
  have e : ∀ p : ℤ × ℤ, (0, 0) - p = -p := fun p => by ext <;> simp
  unfold aFL aZ20
  simp only [e]
  have hxy' : -x ≠ -y := fun h => hxy (neg_inj.mp h)
  have hzt' : -z ≠ -t := fun h => hzt (neg_inj.mp h)
  rw [meetCountL_congr (sab_far a₁ a₂ b₁ b₂), meetCountL_congr (sab_far a₁ a₂ b₁ b₂),
    meetCountL_eqG hxy' hzt' hnd hmem, meetCountL_eqG hxy hzt hnd hmem]
  have g := fun p (h : GoodPt p) => goodPt_neg h
  rw [meetG_eq_meetGZ hcl (hT.sub hsub) (g y gy).1 (g t gt).1 (smallP_100 (g y gy).2) (smallP_100 (g t gt).2)
      (smallP_sub (g x gx).2 (g y gy).2) (smallP_sub (g z gz).2 (g t gt).2),
    meetG_eq_meetGZ hcl (hT.sub hsub) gy.1 gt.1 (smallP_100 gy.2) (smallP_100 gt.2)
      (smallP_sub gx.2 gy.2) (smallP_sub gz.2 gt.2)]

/-- The row of weighted root counts of a shape: matchings `m₁, m₂, m₃`, root sides of 6, 8, then 10 edges. -/
def rowW20 (TR : ℕ → List (List ℤ)) (w : Atom) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List ℤ :=
  let m₁ := (q.1, q.2.1, q.2.2.1, q.2.2.2); let m₂ := (q.1, q.2.2.1, q.2.1, q.2.2.2)
  let m₃ := (q.1, q.2.2.2, q.2.1, q.2.2.1)
  [wZ20 TR w m₁ 6, wZ20 TR w m₂ 6, wZ20 TR w m₃ 6, wZ20 TR w m₁ 8, wZ20 TR w m₂ 8, wZ20 TR w m₃ 8,
    wZ20 TR w m₁ 10, wZ20 TR w m₂ 10, wZ20 TR w m₃ 10]

/-- The row of far asymmetries of a shape: matchings `m₁, m₂, m₃`, far sides of 6, 8, then 10 edges. -/
def rowA20 (TF : ℕ → List (List ℤ)) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List ℤ :=
  let m₁ := (q.1, q.2.1, q.2.2.1, q.2.2.2); let m₂ := (q.1, q.2.2.1, q.2.1, q.2.2.2)
  let m₃ := (q.1, q.2.2.2, q.2.1, q.2.2.1)
  [aZ20 TF m₁ 6, aZ20 TF m₂ 6, aZ20 TF m₃ 6, aZ20 TF m₁ 8, aZ20 TF m₂ 8, aZ20 TF m₃ 8,
    aZ20 TF m₁ 10, aZ20 TF m₂ 10, aZ20 TF m₃ 10]

/-- One (r, s) part of the value: root side of `r` edges at offset `i` in `W`, far side of `s` at offset `j` in `A`. -/
def partZ (W A : List ℤ) (i j : ℕ) : ℤ :=
  let w := fun x => W.getD (i + x) 0; let a := fun x => A.getD (j + x) 0
  w 0 * (a 1 + a 2) + w 1 * (a 0 + a 2) + w 2 * (a 0 + a 1)

/-- The length-20 value of a shape from its two rows: (6, 10) + (8, 8) + (10, 6). -/
def combZ20 (W A : List ℤ) : ℤ := partZ W A 0 6 + partZ W A 3 3 + partZ W A 6 0

/-- **The length-20 value of a shape for the canonical stacking, from the tables.** -/
theorem shapeVal20_eq {a₁ a₂ b₁ b₂ : ZMod 3} {TR TF : ℕ → List (List ℤ)}
    (hR : TabOK (sg a₁ a₂) 0 [2, 4, 6, 8] TR) (hF : TabOK (sg b₁ b₂) 0 [2, 4, 6, 8] TF) (v : Atom)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) (g₁ : GoodPt p₁) (g₂ : GoodPt p₂) (g₃ : GoodPt p₃)
    (g₄ : GoodPt p₄) :
    shapeValRS (sab a₁ a₂ b₁ b₂) 0 (0, 0) v 6 10 p₁ p₂ p₃ p₄ + shapeValRS (sab a₁ a₂ b₁ b₂) 0 (0, 0) v 8 8 p₁ p₂ p₃ p₄ +
      shapeValRS (sab a₁ a₂ b₁ b₂) 0 (0, 0) v 10 6 p₁ p₂ p₃ p₄ =
      combZ20 (rowW20 TR (mirA v) (p₁, p₂, p₃, p₄)) (rowA20 TF (p₁, p₂, p₃, p₄)) := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  have s6 : (6 : ℕ) = 6 ∨ (6 : ℕ) = 8 ∨ (6 : ℕ) = 10 := Or.inl rfl
  have s8 : (8 : ℕ) = 6 ∨ (8 : ℕ) = 8 ∨ (8 : ℕ) = 10 := Or.inr (Or.inl rfl)
  have s10 : (10 : ℕ) = 6 ∨ (10 : ℕ) = 8 ∨ (10 : ℕ) = 10 := Or.inr (Or.inr rfl)
  unfold shapeValRS combZ20 partZ rowW20 rowA20
  simp only [List.getD_cons_zero, List.getD_cons_succ, zero_add, Nat.reduceAdd]
  rw [wRL_eq20 hR s6 v h12 h34 g₁ g₂ g₃ g₄, wRL_eq20 hR s6 v h13 h24 g₁ g₃ g₂ g₄, wRL_eq20 hR s6 v h14 h23 g₁ g₄ g₂ g₃,
    wRL_eq20 hR s8 v h12 h34 g₁ g₂ g₃ g₄, wRL_eq20 hR s8 v h13 h24 g₁ g₃ g₂ g₄, wRL_eq20 hR s8 v h14 h23 g₁ g₄ g₂ g₃,
    wRL_eq20 hR s10 v h12 h34 g₁ g₂ g₃ g₄, wRL_eq20 hR s10 v h13 h24 g₁ g₃ g₂ g₄,
    wRL_eq20 hR s10 v h14 h23 g₁ g₄ g₂ g₃,
    aFL_eq20 hF s6 h12 h34 g₁ g₂ g₃ g₄, aFL_eq20 hF s6 h13 h24 g₁ g₃ g₂ g₄, aFL_eq20 hF s6 h14 h23 g₁ g₄ g₂ g₃,
    aFL_eq20 hF s8 h12 h34 g₁ g₂ g₃ g₄, aFL_eq20 hF s8 h13 h24 g₁ g₃ g₂ g₄, aFL_eq20 hF s8 h14 h23 g₁ g₄ g₂ g₃,
    aFL_eq20 hF s10 h12 h34 g₁ g₂ g₃ g₄, aFL_eq20 hF s10 h13 h24 g₁ g₃ g₂ g₄,
    aFL_eq20 hF s10 h14 h23 g₁ g₄ g₂ g₃]

end LoopEqualityProof
