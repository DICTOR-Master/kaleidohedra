module

public import Mathlib
public import LoopEquality.Prep18
public import LoopEquality.ShapeVal18

@[expose] public section

/-!
# Length-18 shape values from the tables

For the canonical stacking `sab a₁ a₂ b₁ b₂` (root letters `a₁ = σ (-1)`, `a₂ = σ (-2)`, far letters `b₁ = σ 1`,
`b₂ = σ 2`, all others `0`) the weighted root counts and far asymmetries of a shape are the table counts `wZ`, `aZ`
(far arcs from the far letters' table, root arcs from the root letters' table, through the mirror), and the length-18
value of a shape is `combZ` of its two rows (`shapeVal18_eq`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- The canonical stacking with root letters `a₁, a₂` (bilayers `-1, -2`) and far letters `b₁, b₂` (bilayers `1, 2`). -/
def sab (a₁ a₂ b₁ b₂ : ZMod 3) (j : ℤ) : ZMod 3 :=
  if j = -2 then a₂ else if j = -1 then a₁ else if j = 1 then b₁ else if j = 2 then b₂ else 0

/-- Letters `x, y` at bilayers `1, 2`, all others `0`. -/
def sg (x y : ZMod 3) (j : ℤ) : ZMod 3 := if j = 1 then x else if j = 2 then y else 0

theorem sab_far (a₁ a₂ b₁ b₂ : ZMod 3) : ∀ j, (0 : ℤ) ≤ j → sab a₁ a₂ b₁ b₂ j = sg b₁ b₂ j := by
  intro j hj; unfold sab sg; split_ifs <;> first | rfl | omega

theorem sab_root (a₁ a₂ b₁ b₂ : ZMod 3) : ∀ j, (0 : ℤ) ≤ j → mirS (sab a₁ a₂ b₁ b₂) j = sg a₁ a₂ j := by
  intro j hj; unfold mirS sab sg; split_ifs <;> first | rfl | omega

theorem wRootL_congr {τ τ' : ℤ → ZMod 3} {k : ℤ} (h : ∀ j, k ≤ j → τ j = τ' j) (a b c d : ℤ × ℤ) (n : ℕ) (w : Atom) :
    wRootL τ k a b c d n w = wRootL τ' k a b c d n w := by
  unfold wRootL; simp only [arcList_congr h]

theorem meetCountL_congr {τ τ' : ℤ → ZMod 3} {k : ℤ} (h : ∀ j, k ≤ j → τ j = τ' j) (a b c d : ℤ × ℤ) (n : ℕ) :
    meetCountL τ k a b c d n = meetCountL τ' k a b c d n := by
  unfold meetCountL; simp only [arcList_congr h]

/-- The arc lengths for sides of `n = 6` and `n = 8` edges. -/
def Ls (n : ℕ) : List ℕ := if n = 6 then [2, 4] else [2, 4, 6]

theorem Ls_props {n : ℕ} (hn : n = 6 ∨ n = 8) :
    (Ls n).Nodup ∧ (∀ i, i ∈ Ls n ↔ (i ≤ n ∧ 2 ≤ i ∧ 2 ≤ n - i ∧ i % 2 = 0)) ∧ (∀ i ∈ Ls n, n - i ∈ Ls n) ∧
      (∀ i ∈ Ls n, i ∈ [2, 4, 6]) := by
  rcases hn with rfl | rfl
  · refine ⟨by decide, mem_L6, by decide, by decide⟩
  · refine ⟨by decide, mem_L8, by decide, by decide⟩

theorem TabOK.sub {τ : ℤ → ZMod 3} {k : ℤ} {L L' : List ℕ} {T : ℕ → List (List ℤ)} (h : TabOK τ k L T)
    (hs : ∀ i ∈ L', i ∈ L) : TabOK τ k L' T :=
  ⟨fun i hi => h.eq i (hs i hi), fun i hi => h.near i (hs i hi)⟩

def wZ (TR : ℕ → List (List ℤ)) (w : Atom) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  wRootGZ 0 TR (Ls n) n m.1 m.2.1 m.2.2.1 m.2.2.2 w

def aZ (TF : ℕ → List (List ℤ)) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) : ℤ :=
  meetGZ 0 TF (Ls n) n (-m.1) (-m.2.1) (-m.2.2.1) (-m.2.2.2) - meetGZ 0 TF (Ls n) n m.1 m.2.1 m.2.2.1 m.2.2.2

/-- A point of a shape: on the lattice of the letter `0` and near the origin. -/
def GoodPt (p : ℤ × ℤ) : Prop := GoodVec p ∧ SmallP 50 p

instance (p : ℤ × ℤ) : Decidable (GoodPt p) := by unfold GoodPt GoodVec; infer_instance

theorem smallP_sub {p q : ℤ × ℤ} (hp : SmallP 50 p) (hq : SmallP 50 q) : SmallP 100 (p - q) := by
  unfold SmallP at *
  have a1 := abs_le.mp hp.1; have a2 := abs_le.mp hp.2; have a3 := abs_le.mp hq.1; have a4 := abs_le.mp hq.2
  simp only [Prod.fst_sub, Prod.snd_sub]
  exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩

theorem smallP_100 {p : ℤ × ℤ} (hp : SmallP 50 p) : SmallP 100 p := by
  unfold SmallP at *
  exact ⟨(hp.1).trans (by norm_num), (hp.2).trans (by norm_num)⟩

theorem goodPt_neg {p : ℤ × ℤ} (h : GoodPt p) : GoodPt (-p) := by
  refine ⟨goodVec_neg h.1, ?_⟩
  unfold SmallP at *; simp only [Prod.fst_neg, Prod.snd_neg, abs_neg]; exact h.2

theorem wRL_eq {a₁ a₂ b₁ b₂ : ZMod 3} {TR : ℕ → List (List ℤ)} (hT : TabOK (sg a₁ a₂) 0 [2, 4, 6] TR) {n : ℕ}
    (hn : n = 6 ∨ n = 8) (v : Atom) {x y z t : ℤ × ℤ} (hxy : x ≠ y) (hzt : z ≠ t)
    (gx : GoodPt x) (gy : GoodPt y) (gz : GoodPt z) (gt : GoodPt t) :
    wRL (sab a₁ a₂ b₁ b₂) 0 v (x, y, z, t) n = wZ TR (mirA v) (x, y, z, t) n := by
  obtain ⟨hnd, hmem, hcl, hsub⟩ := Ls_props hn
  unfold wRL wZ
  simp only [neg_zero]
  rw [wRootL_congr (sab_root a₁ a₂ b₁ b₂), wRootL_eqG hxy hzt hnd hmem]
  exact wRootG_eq_wRootGZ (mirA v) hcl (hT.sub hsub) gy.1 gt.1 (smallP_100 gy.2) (smallP_100 gt.2)
    (smallP_sub gx.2 gy.2) (smallP_sub gz.2 gt.2)

theorem aFL_eq {a₁ a₂ b₁ b₂ : ZMod 3} {TF : ℕ → List (List ℤ)} (hT : TabOK (sg b₁ b₂) 0 [2, 4, 6] TF) {n : ℕ}
    (hn : n = 6 ∨ n = 8) {x y z t : ℤ × ℤ} (hxy : x ≠ y) (hzt : z ≠ t)
    (gx : GoodPt x) (gy : GoodPt y) (gz : GoodPt z) (gt : GoodPt t) :
    aFL (sab a₁ a₂ b₁ b₂) 0 (0, 0) (x, y, z, t) n = aZ TF (x, y, z, t) n := by
  obtain ⟨hnd, hmem, hcl, hsub⟩ := Ls_props hn
  have e : ∀ p : ℤ × ℤ, (0, 0) - p = -p := fun p => by ext <;> simp
  unfold aFL aZ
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

/-- The row of weighted root counts of a shape: matchings `m₁, m₂, m₃`, root sides of 6 then 8 edges. -/
def rowW (TR : ℕ → List (List ℤ)) (w : Atom) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List ℤ :=
  let m₁ := (q.1, q.2.1, q.2.2.1, q.2.2.2); let m₂ := (q.1, q.2.2.1, q.2.1, q.2.2.2)
  let m₃ := (q.1, q.2.2.2, q.2.1, q.2.2.1)
  [wZ TR w m₁ 6, wZ TR w m₂ 6, wZ TR w m₃ 6, wZ TR w m₁ 8, wZ TR w m₂ 8, wZ TR w m₃ 8]

/-- The row of far asymmetries of a shape: matchings `m₁, m₂, m₃`, far sides of 6 then 8 edges. -/
def rowA (TF : ℕ → List (List ℤ)) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List ℤ :=
  let m₁ := (q.1, q.2.1, q.2.2.1, q.2.2.2); let m₂ := (q.1, q.2.2.1, q.2.1, q.2.2.2)
  let m₃ := (q.1, q.2.2.2, q.2.1, q.2.2.1)
  [aZ TF m₁ 6, aZ TF m₂ 6, aZ TF m₃ 6, aZ TF m₁ 8, aZ TF m₂ 8, aZ TF m₃ 8]

/-- The length-18 value of a shape from its two rows: (6, 8) part plus (8, 6) part. -/
def combZ (W A : List ℤ) : ℤ :=
  let w := fun i => W.getD i 0; let a := fun i => A.getD i 0
  (w 0 * (a 4 + a 5) + w 1 * (a 3 + a 5) + w 2 * (a 3 + a 4)) +
    (w 3 * (a 1 + a 2) + w 4 * (a 0 + a 2) + w 5 * (a 0 + a 1))

/-- **The length-18 value of a shape for the canonical stacking, from the tables.** -/
theorem shapeVal18_eq {a₁ a₂ b₁ b₂ : ZMod 3} {TR TF : ℕ → List (List ℤ)}
    (hR : TabOK (sg a₁ a₂) 0 [2, 4, 6] TR) (hF : TabOK (sg b₁ b₂) 0 [2, 4, 6] TF) (v : Atom)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) (g₁ : GoodPt p₁) (g₂ : GoodPt p₂) (g₃ : GoodPt p₃)
    (g₄ : GoodPt p₄) :
    shapeValRS (sab a₁ a₂ b₁ b₂) 0 (0, 0) v 6 8 p₁ p₂ p₃ p₄ + shapeValRS (sab a₁ a₂ b₁ b₂) 0 (0, 0) v 8 6 p₁ p₂ p₃ p₄ =
      combZ (rowW TR (mirA v) (p₁, p₂, p₃, p₄)) (rowA TF (p₁, p₂, p₃, p₄)) := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  have s6 : (6 : ℕ) = 6 ∨ (6 : ℕ) = 8 := Or.inl rfl
  have s8 : (8 : ℕ) = 6 ∨ (8 : ℕ) = 8 := Or.inr rfl
  unfold shapeValRS combZ rowW rowA
  simp only [List.getD_cons_zero, List.getD_cons_succ]
  rw [wRL_eq hR s6 v h12 h34 g₁ g₂ g₃ g₄, wRL_eq hR s6 v h13 h24 g₁ g₃ g₂ g₄, wRL_eq hR s6 v h14 h23 g₁ g₄ g₂ g₃,
    wRL_eq hR s8 v h12 h34 g₁ g₂ g₃ g₄, wRL_eq hR s8 v h13 h24 g₁ g₃ g₂ g₄, wRL_eq hR s8 v h14 h23 g₁ g₄ g₂ g₃,
    aFL_eq hF s6 h12 h34 g₁ g₂ g₃ g₄, aFL_eq hF s6 h13 h24 g₁ g₃ g₂ g₄, aFL_eq hF s6 h14 h23 g₁ g₄ g₂ g₃,
    aFL_eq hF s8 h12 h34 g₁ g₂ g₃ g₄, aFL_eq hF s8 h13 h24 g₁ g₃ g₂ g₄, aFL_eq hF s8 h14 h23 g₁ g₄ g₂ g₃]

/-- Sums of `combZ` over a list of shapes, from the two lists of rows. -/
theorem sum_combZ {α : Type*} (U : List α) (f g : α → List ℤ) :
    (U.map (fun q => combZ (f q) (g q))).sum = (List.zipWith combZ (U.map f) (U.map g)).sum := by
  induction U with
  | nil => rfl
  | cons q U ih => simp [ih]

end LoopEqualityProof
